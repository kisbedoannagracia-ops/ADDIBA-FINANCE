import { createClient } from "npm:@supabase/supabase-js@2";

const cors = {
  "Access-Control-Allow-Origin": "https://kisbedoannagracia-ops.github.io",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type, idempotency-key",
  "Access-Control-Allow-Methods": "GET, POST, OPTIONS",
  "Vary": "Origin",
  "Content-Type": "application/json",
};


function jwtHasAal2(token: string): boolean {
  try {
    const part = token.split(".")[1];
    if (!part) return false;
    const normalized = part.replace(/-/g, "+").replace(/_/g, "/");
    const payload = JSON.parse(atob(normalized.padEnd(Math.ceil(normalized.length / 4) * 4, "=")));
    return payload.aal === "aal2";
  } catch { return false; }
}

function reply(status: number, payload: unknown) {
  return new Response(JSON.stringify(payload), { status, headers: cors });
}

Deno.serve(async (req: Request) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: cors });
  if (req.method !== "GET" && req.method !== "POST") return reply(405, { error: "Méthode non autorisée." });

  const authHeader = req.headers.get("Authorization") || "";
  const token = authHeader.startsWith("Bearer ") ? authHeader.slice(7) : "";
  if (!token) return reply(401, { error: "Authentification requise." });

  const url = Deno.env.get("SUPABASE_URL");
  const serviceKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY");
  if (!url || !serviceKey) return reply(500, { error: "Configuration serveur incomplète." });

  const admin = createClient(url, serviceKey, { auth: { persistSession: false, autoRefreshToken: false } });

  // ADDIBA principal is the sole credential authority. Never accept a Finance
  // project access token or trust an email supplied in the request body.
  const mainAuth = createClient("https://anvbmvrsvulcikkewzrz.supabase.co", "sb_publishable_jMVDUGXVl_9m5F0wHTyTmw_oQxNRq9-", {
    auth: { persistSession: false, autoRefreshToken: false, detectSessionInUrl: false }
  });
  const { data: authData, error: authError } = await mainAuth.auth.getUser(token);
  if (authError || !authData.user) return reply(401, { error: "Session ADDIBA invalide ou expirée." });
  const externalUser = authData.user;
  if (!externalUser.email || !externalUser.email_confirmed_at) {
    return reply(403, { error: "Confirme d’abord ton adresse e-mail dans ADDIBA pour accéder à ADDIBA FINANCE." });
  }

  try {
  const providerProjectId = "anvbmvrsvulcikkewzrz";
  const links = admin.schema("identity").from("external_auth_links");
  let { data: link, error: linkError } = await links
    .select("finance_user_id")
    .eq("provider_project_id", providerProjectId)
    .eq("external_user_id", externalUser.id)
    .maybeSingle();
  if (linkError) throw linkError;

  if (!link) {
    // Preserve an existing Finance identity (and its existing records/roles)
    // only when both projects independently confirm the exact same email.
    const { data: existingUsers, error: listUsersError } = await admin.auth.admin.listUsers({ page: 1, perPage: 1000 });
    if (listUsersError) throw listUsersError;
    const legacyMatches = (existingUsers.users || []).filter((candidate: any) =>
      candidate.email?.toLowerCase() === externalUser.email!.toLowerCase() && !!candidate.email_confirmed_at
    );

    let financeUserId = "";
    let createdShadowId = "";
    if (legacyMatches.length === 1) {
      const legacy = legacyMatches[0];
      const claimed = await links.select("external_user_id")
        .eq("provider_project_id", providerProjectId)
        .eq("finance_user_id", legacy.id)
        .maybeSingle();
      if (claimed.error) throw claimed.error;
      if (!claimed.data) financeUserId = legacy.id;
    }

    if (!financeUserId) {
      // No safe legacy match: create a non-login shadow identity. It has no
      // user-chosen password and its .invalid address cannot receive mail.
      const syntheticEmail = externalUser.id + "@identity.addiba.invalid";
      const { data: created, error: createError } = await admin.auth.admin.createUser({
        email: syntheticEmail,
        email_confirm: true,
        user_metadata: {
          display_name: String(externalUser.user_metadata?.display_name || "").slice(0, 120),
          identity_provider: "ADDIBA",
          external_user_id: externalUser.id
        }
      });
      if (createError || !created.user) {
        const retry = await links.select("finance_user_id")
          .eq("provider_project_id", providerProjectId)
          .eq("external_user_id", externalUser.id).maybeSingle();
        if (retry.error || !retry.data) throw createError || retry.error || new Error("Provisionnement Finance impossible.");
        link = retry.data;
      } else {
        financeUserId = created.user.id;
        createdShadowId = created.user.id;
      }
    }

    if (!link) {
      const inserted = await links.insert({
        provider_project_id: providerProjectId,
        external_user_id: externalUser.id,
        finance_user_id: financeUserId,
        external_email: externalUser.email
      }).select("finance_user_id").single();
      if (inserted.error) {
        if (createdShadowId) await admin.auth.admin.deleteUser(createdShadowId);
        const retry = await links.select("finance_user_id")
          .eq("provider_project_id", providerProjectId)
          .eq("external_user_id", externalUser.id).maybeSingle();
        if (retry.error || !retry.data) throw inserted.error;
        link = retry.data;
      } else {
        link = inserted.data;
      }
    }
  } else {
    const { error: updateEmailError } = await links.update({
      external_email: externalUser.email,
      updated_at: new Date().toISOString()
    }).eq("provider_project_id", providerProjectId).eq("external_user_id", externalUser.id);
    if (updateEmailError) throw updateEmailError;
  }

  const user = { ...externalUser, id: link.finance_user_id };

    const body = req.method === "POST" ? await req.json() : {};
    const action = req.method === "GET" ? (new URL(req.url).searchParams.get("action") || "me") : body.action;

    if (action === "me") {
      const [profile, addibaId] = await Promise.all([
        admin.schema("identity").from("profiles").select("user_id,display_name,phone_e164,country_code,account_status,created_at").eq("user_id", user.id).maybeSingle(),
        admin.schema("identity").from("addiba_ids").select("addiba_id,status,issued_at").eq("user_id", user.id).maybeSingle(),
      ]);
      if (profile.error || addibaId.error) throw new Error("Impossible de charger le profil.");
      return reply(200, { profile: profile.data, identity: addibaId.data, email: user.email });
    }

    if (action === "currencies") {
      const { data, error } = await admin.schema("finance").from("currencies").select("code,name,minor_unit").eq("active", true).order("code");
      if (error) throw error;
      return reply(200, { currencies: data ?? [] });
    }

    if (action === "wallets") {
      const [personal, businesses] = await Promise.all([
        admin.schema("finance").from("wallets")
          .select("id,wallet_kind,status,created_at,business_id").eq("owner_user_id", user.id),
        admin.schema("identity").from("businesses")
          .select("id,legal_name").eq("owner_user_id", user.id)
      ]);
      if (personal.error || businesses.error) throw new Error("Impossible de charger les portefeuilles.");
      const businessIds = (businesses.data ?? []).map((b: {id:string}) => b.id);
      let merchantWallets: any[] = [];
      if (businessIds.length) {
        const result = await admin.schema("finance").from("wallets")
          .select("id,wallet_kind,status,created_at,business_id")
          .in("business_id", businessIds);
        if (result.error) throw result.error;
        merchantWallets = result.data ?? [];
      }
      const businessNames = new Map((businesses.data ?? []).map((b: {id:string,legal_name:string}) => [b.id,b.legal_name]));
      const wallets = [...(personal.data ?? []), ...merchantWallets].map((w: any) => ({
        ...w, business_name: w.business_id ? businessNames.get(w.business_id) ?? null : null
      })).sort((a: any,b: any) => new Date(b.created_at).getTime()-new Date(a.created_at).getTime());
      const ids = wallets.map((w: {id:string}) => w.id);
      let balances: unknown[] = [];
      if (ids.length) {
        const result = await admin.schema("finance").from("wallet_balances")
          .select("wallet_id,currency_code,balance_minor").in("wallet_id", ids);
        if (result.error) throw result.error;
        balances = result.data ?? [];
      }
      return reply(200, { wallets, balances });
    }

    if (action === "open_wallet") {
      const currency = String(body.currency_code || "").trim().toUpperCase();
      if (!/^[A-Z]{3}$/.test(currency)) return reply(400, { error: "Code devise invalide." });
      const { data: currencyRow, error: currencyError } = await admin.schema("finance").from("currencies")
        .select("code").eq("code", currency).eq("active", true).maybeSingle();
      if (currencyError) throw currencyError;
      if (!currencyRow) return reply(400, { error: "Cette devise n'est pas configurée." });

      const { data, error } = await admin.schema("finance").rpc("request_personal_wallet", {
        p_user_id: user.id,
        p_currency_code: currency
      });
      if (error) {
        if (error.message.includes("existe déjà")) return reply(409, { error: error.message });
        throw error;
      }
      return reply(201, {
        request: data,
        message: "Demande d'ouverture enregistrée. Elle reste en attente de vérification et d'approbation. Aucun solde ni paiement n'est activé."
      });
    }


    if (action === "admin_review_queue") {
      if (!jwtHasAal2(token)) return reply(403, { error: "Une authentification multifacteur (AAL2) est requise pour la console d'administration." });
      const { data, error } = await admin.schema("identity").rpc("admin_review_queue", { p_actor_user_id: user.id });
      if (error) {
        if (error.message.includes("Accès administrateur refusé")) return reply(403, { error: "Accès administrateur refusé." });
        throw error;
      }
      return reply(200, { queue: data });
    }

    if (action === "admin_review_verification") {
      const caseId = String(body.case_id || "");
      const decision = String(body.decision || "");
      if (!caseId || !["approved","rejected"].includes(decision)) return reply(400, { error: "Décision ou dossier invalide." });
      if (!jwtHasAal2(token)) return reply(403, { error: "Une authentification multifacteur (AAL2) est requise pour les décisions administratives." });
      const { data, error } = await admin.schema("compliance").rpc("submit_admin_verification_decision", {
        p_actor_user_id: user.id, p_case_id: caseId, p_decision: decision
      });
      if (error) {
        if (error.message.includes("Accès administrateur refusé")) return reply(403, { error: "Accès administrateur refusé." });
        return reply(409, { error: error.message });
      }
      return reply(200, { result: data });
    }

    if (action === "admin_review_wallet") {
      const requestId = String(body.request_id || "");
      const decision = String(body.decision || "");
      if (!requestId || !["approved","rejected"].includes(decision)) return reply(400, { error: "Décision ou demande invalide." });
      if (!jwtHasAal2(token)) return reply(403, { error: "Une authentification multifacteur (AAL2) est requise pour les décisions administratives." });
      const { data, error } = await admin.schema("finance").rpc("submit_admin_wallet_decision", {
        p_actor_user_id: user.id, p_request_id: requestId, p_decision: decision
      });
      if (error) {
        if (error.message.includes("Accès administrateur refusé")) return reply(403, { error: "Accès administrateur refusé." });
        return reply(409, { error: error.message });
      }
      return reply(200, { result: data });
    }

    if (action === "request_merchant_wallet") {
      const businessId = String(body.business_id || "");
      const currency = String(body.currency_code || "").trim().toUpperCase();
      if (!businessId || !/^[A-Z]{3}$/.test(currency)) return reply(400, { error: "Entreprise ou devise invalide." });
      const { data, error } = await admin.schema("finance").rpc("request_merchant_wallet", {
        p_user_id: user.id, p_business_id: businessId, p_currency_code: currency
      });
      if (error) return reply(409, { error: error.message });
      return reply(201, { request: data, message: "Demande de portefeuille marchand enregistrée, en attente de contrôle." });
    }

    if (action === "verification_status") {
      const [kyc, businesses] = await Promise.all([
        admin.schema("compliance").from("verification_cases")
          .select("id,case_type,status,country_code,created_at,reviewed_at")
          .eq("user_id", user.id).order("created_at", { ascending: false }).limit(20),
        admin.schema("identity").from("businesses")
          .select("id,legal_name,country_code,verification_status,created_at")
          .eq("owner_user_id", user.id).order("created_at", { ascending: false }).limit(20)
      ]);
      if (kyc.error || businesses.error) throw new Error("Impossible de charger les demandes de vérification.");
      const { data: docs, error: docsError } = await admin.schema("compliance").from("documents")
        .select("id,case_id,document_type,status,mime_type,file_size_bytes,created_at")
        .eq("user_id",user.id).order("created_at",{ascending:false}).limit(50);
      if(docsError) throw docsError;
      return reply(200, { verification_cases: kyc.data ?? [], businesses: businesses.data ?? [], documents: docs ?? [] });
    }

    if (action === "request_kyc") {
      const { data, error } = await admin.schema("compliance").rpc("submit_kyc_request", { p_user_id: user.id });
      if (error) {
        if (error.message.includes("verification_one_open_kyc_per_user") || error.code === "23505") {
          return reply(409, { error: "Une demande de vérification personnelle est déjà en cours." });
        }
        throw error;
      }
      return reply(201, { request: data, message: "Demande KYC enregistrée. La vérification doit être effectuée par l'équipe habilitée." });
    }

    if (action === "register_business") {
      const legalName = String(body.legal_name || "").trim();
      const country = String(body.country_code || "").trim().toUpperCase();
      const registrationNumber = body.registration_number == null ? null : String(body.registration_number).trim();
      if (legalName.length < 2 || legalName.length > 160 || !/^[A-Z]{2}$/.test(country)
          || (registrationNumber && registrationNumber.length > 80)) {
        return reply(400, { error: "Informations de l'entreprise invalides." });
      }
      const { data, error } = await admin.schema("compliance").rpc("submit_business_application", {
        p_user_id: user.id,
        p_legal_name: legalName,
        p_country_code: country,
        p_registration_number: registrationNumber
      });
      if (error) {
        if (error.message.includes("verification_one_open_kyb_per_business") || error.code === "23505") {
          return reply(409, { error: "Une demande de vérification est déjà en cours." });
        }
        throw error;
      }
      return reply(201, { request: data, message: "Entreprise enregistrée. Son statut reste en attente de vérification." });
    }

    if (action === "request_kyc_document_upload") {
      const caseId = String(body.case_id || "");
      const docType = String(body.document_type || "other");
      const mime = String(body.mime_type || "");
      const size = Number(body.file_size_bytes);
      const allowedTypes = ["identity_front","identity_back","proof_of_address","business_registration","beneficial_owner","other"];
      const allowedMime = ["application/pdf","image/jpeg","image/png"];
      if (!caseId || !allowedTypes.includes(docType) || !allowedMime.includes(mime) || !Number.isInteger(size) || size < 1 || size > 8388608) {
        return reply(400, { error: "Type de document, format ou taille invalide (8 Mo maximum)." });
      }
      const { data: verificationCase, error: caseError } = await admin.schema("compliance").from("verification_cases")
        .select("id,user_id,status").eq("id",caseId).eq("user_id",user.id).maybeSingle();
      if (caseError) throw caseError;
      if (!verificationCase || !["pending","in_review"].includes(verificationCase.status)) return reply(404, { error: "Dossier de vérification introuvable ou fermé." });
      const extension = mime === "application/pdf" ? "pdf" : mime === "image/jpeg" ? "jpg" : "png";
      const path = user.id + "/" + caseId + "/" + crypto.randomUUID() + "." + extension;
      const { data: signed, error: signedError } = await admin.storage.from("addiba-kyc-private").createSignedUploadUrl(path);
      if (signedError) throw signedError;
      const { data: document, error: documentError } = await admin.schema("compliance").from("documents").insert({
        case_id: caseId,user_id:user.id,document_type:docType,object_path:path,mime_type:mime,file_size_bytes:size,status:"upload_pending"
      }).select("id,document_type,status,created_at").single();
      if (documentError) throw documentError;
      return reply(201, { document, path:signed.path, token:signed.token, message:"Lien d'envoi sécurisé créé. Le document sera contrôlé après son téléversement." });
    }

    if (action === "confirm_kyc_document_upload") {
      const documentId = String(body.document_id || "");
      const { data: document, error: documentError } = await admin.schema("compliance").from("documents")
        .select("id,object_path,status,user_id").eq("id",documentId).eq("user_id",user.id).maybeSingle();
      if (documentError) throw documentError;
      if (!document || document.status !== "upload_pending") return reply(404, { error: "Document introuvable ou déjà traité." });
      const parts = document.object_path.split("/");
      const fileName = parts.pop();
      const folder = parts.join("/");
      const { data: files, error: listError } = await admin.storage.from("addiba-kyc-private").list(folder,{search:fileName,limit:10});
      if (listError) throw listError;
      const storedFile = (files || []).find((file:any)=>file.name===fileName && !file.id?.startsWith("."));
      if (!storedFile) return reply(409,{error:"Le fichier n'a pas encore été reçu."});
      const { data: expectedDoc, error: expectedError } = await admin.schema("compliance").from("documents")
        .select("file_size_bytes,mime_type").eq("id",documentId).single();
      if (expectedError) throw expectedError;
      const actualSize = Number(storedFile.metadata?.size ?? 0);
      const actualMime = String(storedFile.metadata?.mimetype ?? storedFile.metadata?.contentType ?? "");
      if (!actualSize || actualSize !== expectedDoc.file_size_bytes || (actualMime && actualMime !== expectedDoc.mime_type)) {
        await admin.storage.from("addiba-kyc-private").remove([document.object_path]);
        await admin.schema("compliance").from("documents").update({status:"rejected",reviewed_at:new Date().toISOString()}).eq("id",documentId);
        return reply(400,{error:"Le fichier reçu ne correspond pas au type ou à la taille déclarés. Il a été refusé."});
      }
      const { data: updated, error: updateError } = await admin.schema("compliance").from("documents")
        .update({status:"uploaded"}).eq("id",documentId).eq("user_id",user.id).select("id,status,document_type").single();
      if (updateError) throw updateError;
      return reply(200,{document:updated,message:"Document reçu dans le stockage privé. Il reste à examiner."});
    }

    if (action === "admin_document_queue") {
      if (!jwtHasAal2(token)) return reply(403, { error: "Une authentification multifacteur (AAL2) est requise." });
      const { error: roleError } = await admin.schema("identity").rpc("assert_admin", {
        p_actor_user_id:user.id,p_allowed_roles:["super_admin","compliance_admin"]
      });
      if (roleError) return reply(403,{error:"Accès conformité administrateur refusé."});
      const { data: docs, error } = await admin.schema("compliance").from("documents")
        .select("id,case_id,user_id,document_type,mime_type,file_size_bytes,status,created_at")
        .eq("status","uploaded").order("created_at",{ascending:true}).limit(50);
      if (error) throw error;
      const documents = await Promise.all((docs||[]).map(async (doc:any)=>{
        const {data: stored,error:storedError}=await admin.schema("compliance").from("documents").select("object_path").eq("id",doc.id).single();
        if(storedError) return {...doc,review_url:null};
        const {data: signed,error:signedError}=await admin.storage.from("addiba-kyc-private").createSignedUrl(stored.object_path,120);
        return {...doc,review_url:signedError?null:signed?.signedUrl};
      }));
      return reply(200,{documents});
    }

    if (action === "admin_document_review") {
      if (!jwtHasAal2(token)) return reply(403, { error: "Une authentification multifacteur (AAL2) est requise." });
      const { error: roleError } = await admin.schema("identity").rpc("assert_admin", {
        p_actor_user_id:user.id,p_allowed_roles:["super_admin","compliance_admin"]
      });
      if (roleError) return reply(403,{error:"Accès conformité administrateur refusé."});
      const documentId = String(body.document_id || "");
      const decision = String(body.decision || "");
      if (!documentId || !["accepted","rejected"].includes(decision)) return reply(400,{error:"Document ou décision invalide."});
      const { data: doc, error: docError } = await admin.schema("compliance").from("documents")
        .select("id,case_id,user_id,status").eq("id",documentId).maybeSingle();
      if (docError) throw docError;
      if (!doc || doc.status !== "uploaded") return reply(404,{error:"Document introuvable ou non téléversé."});
      const { data, error } = await admin.schema("compliance").rpc("submit_admin_document_decision",{
        p_actor_user_id:user.id,p_document_id:documentId,p_decision:decision
      });
      if(error) return reply(409,{error:error.message});
      return reply(200,{result:data,message:data.status==="awaiting_second_approver"?"Première décision enregistrée. Un autre administrateur doit confirmer.":"Deuxième décision enregistrée et journalisée."});
    }

    if (action === "admin_connect_client_queue") {
      if(!jwtHasAal2(token)) return reply(403,{error:"Une authentification multifacteur (AAL2) est requise."});
      const {error:roleError}=await admin.schema("identity").rpc("assert_admin",{p_actor_user_id:user.id,p_allowed_roles:["super_admin","compliance_admin"]});
      if(roleError) return reply(403,{error:"Accès administrateur refusé."});
      const {data,error}=await admin.schema("payments").from("connect_clients").select("id,business_id,client_name,scopes,status,created_at").eq("status","pending_review").order("created_at",{ascending:true}).limit(50);
      if(error) throw error;
      const ids=[...new Set((data||[]).map((x:any)=>x.business_id))];
      const {data:businesses,error:be}=ids.length?await admin.schema("identity").from("businesses").select("id,legal_name").in("id",ids):{data:[],error:null};
      if(be) throw be; const names=new Map((businesses||[]).map((b:any)=>[b.id,b.legal_name]));
      return reply(200,{clients:(data||[]).map((c:any)=>({...c,business_name:names.get(c.business_id)||"Entreprise"}))});
    }
    if (action === "admin_review_connect_client") {
      if(!jwtHasAal2(token)) return reply(403,{error:"Une authentification multifacteur (AAL2) est requise."});
      const clientId=String(body.client_id||""),decision=String(body.decision||"");
      if(!clientId||!["approved","rejected"].includes(decision)) return reply(400,{error:"Clé ou décision invalide."});
      const {data,error}=await admin.schema("payments").rpc("submit_admin_connect_client_decision",{p_actor_user_id:user.id,p_client_id:clientId,p_decision:decision});
      if(error) return reply(409,{error:error.message});
      return reply(200,{result:data,message:data.status==="awaiting_second_approver"?"Première décision enregistrée. Un second administrateur distinct doit confirmer.":"Deuxième décision enregistrée; le statut de la clé a été mis à jour."});
    }

    if (action === "connect_clients_list") {
      const {data:businesses,error:be}=await admin.schema("identity").from("businesses").select("id,legal_name").eq("owner_user_id",user.id);
      if(be) throw be; const ids=(businesses||[]).map((b:any)=>b.id); if(!ids.length) return reply(200,{clients:[]});
      const {data,error}=await admin.schema("payments").from("connect_clients").select("id,business_id,client_name,scopes,status,created_at,last_used_at").in("business_id",ids).order("created_at",{ascending:false});
      if(error) throw error; const names=new Map((businesses||[]).map((b:any)=>[b.id,b.legal_name]));
      return reply(200,{clients:(data||[]).map((c:any)=>({...c,business_name:names.get(c.business_id)||"Entreprise"}))});
    }
    if (action === "connect_clients_create") {
      if(!jwtHasAal2(token)) return reply(403,{error:"Une authentification multifacteur (AAL2) est requise."});
      const businessId=String(body.business_id||""),clientName=String(body.client_name||"").trim(),allowed=["read:currencies","read:business_status"];
      const scopes=Array.isArray(body.scopes)?[...new Set(body.scopes.map((s:any)=>String(s)))]:[];
      if(!businessId||clientName.length<2||clientName.length>80||!scopes.length||scopes.some((s:string)=>!allowed.includes(s))) return reply(400,{error:"Paramètres de clé API invalides."});
      const {data:biz,error:be}=await admin.schema("identity").from("businesses").select("id,verification_status").eq("id",businessId).eq("owner_user_id",user.id).maybeSingle();
      if(be) throw be; if(!biz||biz.verification_status!=="verified") return reply(403,{error:"Une entreprise vérifiée dont tu es propriétaire est requise."});
      const bytes=new Uint8Array(32);crypto.getRandomValues(bytes);const apiKey="addiba_connect_"+Array.from(bytes).map((b)=>b.toString(16).padStart(2,"0")).join("");
      const digest=await crypto.subtle.digest("SHA-256",new TextEncoder().encode(apiKey));const keyHash=Array.from(new Uint8Array(digest)).map((b)=>b.toString(16).padStart(2,"0")).join("");
      const {data:client,error}=await admin.schema("payments").from("connect_clients").insert({business_id:businessId,client_name:clientName,key_hash:keyHash,scopes,status:"pending_review"}).select("id,client_name,scopes,status,created_at").single();
      if(error) throw error;
      await admin.schema("payments").from("connect_api_events").insert({client_id:client.id,event_type:"key.created",request_id:crypto.randomUUID(),response_status:201});
      return reply(201,{client,api_key:apiKey,message:"Clé créée et mise en attente de double approbation administrative. Elle ne fonctionnera pas avant validation."});
    }
    if (action === "connect_clients_revoke") {
      if(!jwtHasAal2(token)) return reply(403,{error:"Une authentification multifacteur (AAL2) est requise."});
      const clientId=String(body.client_id||"");if(!clientId) return reply(400,{error:"Identifiant de clé manquant."});
      const {data:businesses,error:be}=await admin.schema("identity").from("businesses").select("id").eq("owner_user_id",user.id);
      if(be) throw be;const ids=(businesses||[]).map((b:any)=>b.id);if(!ids.length) return reply(404,{error:"Clé introuvable."});
      const {data:client,error}=await admin.schema("payments").from("connect_clients").update({status:"revoked"}).eq("id",clientId).in("business_id",ids).neq("status","revoked").select("id,status").maybeSingle();
      if(error) throw error;if(!client) return reply(404,{error:"Clé introuvable ou déjà révoquée."});
      await admin.schema("payments").from("connect_api_events").insert({client_id:client.id,event_type:"key.revoked",request_id:crypto.randomUUID(),response_status:200});
      return reply(200,{client,message:"Clé révoquée."});
    }

    if (action === "transfer_history") {
      const { data, error } = await admin.schema("finance").from("transfer_requests")
        .select("id,reference,sender_wallet_id,recipient_wallet_id,amount_minor,currency_code,status,created_at")
        .eq("requested_by", user.id)
        .order("created_at", { ascending: false })
        .limit(50);
      if (error) throw error;
      return reply(200, { requests: data ?? [] });
    }

    if (action === "request_transfer") {
      const senderId = String(body.sender_wallet_id || "");
      let recipientId = String(body.recipient_wallet_id || "");
      const recipientAddibaId = String(body.recipient_addiba_id || "").trim().toUpperCase();
      const currency = String(body.currency_code || "").trim().toUpperCase();
      if(recipientAddibaId){
        const {data:identity,error:ie}=await admin.schema("identity").from("addiba_ids").select("user_id,status").eq("addiba_id",recipientAddibaId).maybeSingle();
        if(ie) throw ie;if(!identity||identity.status!=="active"||identity.user_id===user.id) return reply(404,{error:"Identifiant ADDIBA introuvable ou non éligible."});
        const {data:accounts,error:ae}=await admin.schema("finance").from("ledger_accounts").select("wallet_id").eq("currency_code",currency).eq("account_kind","customer_liability").eq("status","active");
        if(ae) throw ae;
        const walletIds=[...new Set((accounts||[]).map((a:any)=>a.wallet_id))];
        if(!walletIds.length) return reply(409,{error:"Aucun portefeuille du bénéficiaire n'est disponible dans cette devise."});
        const {data:wallet,error:we}=await admin.schema("finance").from("wallets").select("id").eq("owner_user_id",identity.user_id).eq("wallet_kind","personal").eq("status","active").in("id",walletIds).limit(1).maybeSingle();
        if(we) throw we;if(!wallet) return reply(409,{error:"Le bénéficiaire ne possède pas de portefeuille actif dans cette devise."});recipientId=wallet.id;
      }
      const amount = body.amount_minor;
      const idem = String(req.headers.get("Idempotency-Key") || body.idempotency_key || "");
      if (!senderId || !recipientId || senderId === recipientId || !/^[A-Z]{3}$/.test(currency)
          || !Number.isSafeInteger(amount) || amount <= 0 || idem.length < 16 || idem.length > 128) {
        return reply(400, { error: "Informations de transfert invalides." });
      }

      const { data, error } = await admin.schema("finance").rpc("request_internal_transfer", {
        p_user_id: user.id,
        p_sender_wallet_id: senderId,
        p_recipient_wallet_id: recipientId,
        p_amount_minor: amount,
        p_currency_code: currency,
        p_idempotency_key: idem
      });
      if (error) {
        const msg = error.message || "Transfert refusé.";
        if (/insuffisant|indisponible|pas activés|invalide|déjà utilisée/i.test(msg)) {
          return reply(409, { error: msg });
        }
        throw error;
      }
      return reply(202, {
        transfer: data,
        message: "Demande enregistrée après contrôles. Aucun débit ni crédit n'a été exécuté."
      });
    }


    return reply(400, { error: "Action inconnue." });
  } catch (error) {
    console.error("finance-api-error", error);
    return reply(500, { error: "Une erreur serveur est survenue." });
  }
});