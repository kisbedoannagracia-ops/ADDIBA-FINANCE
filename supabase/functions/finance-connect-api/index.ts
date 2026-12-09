import { createClient } from "npm:@supabase/supabase-js@2";

const json = (status:number, body:unknown) => new Response(JSON.stringify(body), {status, headers:{"Content-Type":"application/json","Cache-Control":"no-store"}});
const equal = (a:string,b:string) => { if(a.length!==b.length) return false; let x=0; for(let i=0;i<a.length;i++) x |= a.charCodeAt(i)^b.charCodeAt(i); return x===0; };

Deno.serve(async (req:Request) => {
  if(req.method!=="GET") return json(405,{error:"Méthode non autorisée."});
  const url=Deno.env.get("SUPABASE_URL"), serviceKey=Deno.env.get("SUPABASE_SERVICE_ROLE_KEY");
  if(!url||!serviceKey) return json(500,{error:"Configuration serveur incomplète."});
  const bearer=req.headers.get("Authorization")||"";
  const apiKey=bearer.startsWith("Bearer ")?bearer.slice(7):"";
  if(!apiKey.startsWith("addiba_connect_")||apiKey.length!==79) return json(401,{error:"Clé API invalide."});
  const digest=await crypto.subtle.digest("SHA-256",new TextEncoder().encode(apiKey));
  const keyHash=Array.from(new Uint8Array(digest)).map(b=>b.toString(16).padStart(2,"0")).join("");
  const db=createClient(url,serviceKey,{auth:{persistSession:false,autoRefreshToken:false}});
  const {data:client,error:clientError}=await db.schema("payments").from("connect_clients").select("id,business_id,scopes,status").eq("key_hash",keyHash).maybeSingle();
  if(clientError) return json(500,{error:"Erreur de vérification de la clé."});
  if(!client||client.status!=="active") return json(401,{error:"Clé API révoquée ou inconnue."});
  const path=new URL(req.url).pathname;
  let requiredScope="";
  if(path.endsWith("/v1/currencies")) requiredScope="read:currencies";
  else if(path.endsWith("/v1/business/status")) requiredScope="read:business_status";
  else return json(404,{error:"Route API inconnue."});
  if(!(client.scopes||[]).includes(requiredScope)) return json(403,{error:"Autorisation insuffisante pour cette route."});

  const {data:rateId,error:rateError}=await db.schema("payments").rpc("register_connect_api_request",{p_client_id:client.id});
  if(rateError) {
    if(rateError.message?.includes("Limite de 60")) return json(429,{error:"Limite de 60 requêtes par minute atteinte."});
    if(rateError.message?.includes("inactive ou révoquée")) return json(401,{error:"Clé API inactive ou révoquée."});
    return json(503,{error:"Contrôle de débit indisponible."});
  }

  let payload:unknown=null, responseStatus=200;
  if(requiredScope==="read:currencies") {
    const {data,error}=await db.schema("finance").from("currencies").select("code,name,minor_unit").eq("active",true).order("code");
    if(error){responseStatus=503;payload={error:"Catalogue temporairement indisponible."};}
    else payload={currencies:data||[]};
  } else {
    const {data,error}=await db.schema("identity").from("businesses").select("legal_name,country_code,verification_status").eq("id",client.business_id).maybeSingle();
    if(error){responseStatus=503;payload={error:"Statut entreprise temporairement indisponible."};}
    else if(!data){responseStatus=404;payload={error:"Entreprise introuvable."};}
    else payload={business:data};
  }
  await db.schema("payments").from("connect_api_events").update({response_status:responseStatus}).eq("id",rateId);
  await db.schema("payments").from("connect_clients").update({last_used_at:new Date().toISOString()}).eq("id",client.id);
  if(responseStatus!==200) return json(responseStatus,payload);
  return json(200,{request_id:rateId,...(payload as object)});
});