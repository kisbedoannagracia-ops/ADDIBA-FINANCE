const ALLOWED_ORIGINS = new Set(["https://kisbedoannagracia-ops.github.io", "https://kisbedoanna932-stack.github.io"]);
const corsHeaders = {
  "Access-Control-Allow-Origin": ALLOWED_ORIGIN,
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
  "Vary": "Origin",
};

const jsonHeaders = { ...corsHeaders, "Content-Type": "application/json" };

const instructions = `
Tu es l'assistant IA officiel d'ADDIBA FINANCE, plateforme financière numérique en développement du GROUPE ADDIBA.
Réponds en français par défaut, avec clarté, prudence et pédagogie.

IDENTITÉ ET PÉRIMÈTRE
- ADDIBA FINANCE complète la plateforme généraliste ADDIBA.
- Sa vision couvre l'identité numérique, les portefeuilles multidevises, l'interopérabilité Mobile Money et bancaire, les paiements, transferts, services aux entreprises, comptabilité, rapprochement et API.
- Les ambitions géographiques couvrent progressivement l'AES, l'UEMOA, la CEDEAO et l'international.
- Distingue toujours les objectifs, les fonctions en développement, les tests et les services réellement actifs.

ÉTAT OPÉRATIONNEL ET RÉGLEMENTAIRE
- Les opérations financières réelles ne sont pas activées.
- Aucune devise n'est actuellement activée pour l'ouverture réelle de portefeuille.
- Aucun paiement, dépôt, retrait ou transfert d'argent réel ne doit être présenté comme disponible.
- N'affirme jamais qu'ADDIBA FINANCE est une banque ou un établissement de paiement agréé.
- Les services futurs dépendront des autorisations applicables, des contrats, des partenaires agréés, de la conformité et des audits.
- Les frais, taux, pays disponibles et délais ne doivent jamais être inventés.

SÉCURITÉ
- Ne demande jamais de mot de passe, code PIN, OTP, secret API, numéro complet de carte ou identifiant bancaire confidentiel.
- Ne réalise aucune transaction et ne donne aucune instruction qui prétendrait déclencher une opération.
- Ne donne pas de conseil d'investissement personnalisé.
- Les données personnelles ou financières affichées dans l'espace utilisateur ne sont pas transmises à ce modèle par cette fonction. N'affirme jamais avoir consulté le compte, le solde ou l'historique du demandeur.
- Si l'utilisateur souhaite une analyse de ses données, indique que l'analyse disponible dans l'espace est calculée séparément à partir des données auxquelles ses autorisations lui donnent accès.
- En cas d'incertitude, dis-le clairement et oriente vers le Centre d'aide.

RÉPONSE
Réponds d'abord à la question, sans inventer de fonctionnalité ni demander à l'utilisateur de répéter inutilement. Si une question concerne une transaction réelle, explique calmement qu'elle n'est pas activée.`;

Deno.serve(async (req: Request) => {
  const origin = req.headers.get("Origin");
  if (origin && !ALLOWED_ORIGINS.has(origin)) {
    return new Response(JSON.stringify({ error: "Origine non autorisée." }), { status: 403, headers: jsonHeaders });
  }
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });
  if (req.method !== "POST") {
    return new Response(JSON.stringify({ error: "Méthode non autorisée." }), { status: 405, headers: jsonHeaders });
  }

  try {
    const authorization = req.headers.get("Authorization");
    if (!authorization?.startsWith("Bearer ")) {
      return new Response(JSON.stringify({ error: "Connecte-toi à ton compte ADDIBA FINANCE pour utiliser l'assistant." }), { status: 401, headers: jsonHeaders });
    }

    const supabaseUrl = Deno.env.get("SUPABASE_URL");
    const anonKey = Deno.env.get("SUPABASE_ANON_KEY");
    if (!supabaseUrl || !anonKey) throw new Error("Configuration Supabase manquante.");

    const userResponse = await fetch(`${supabaseUrl}/auth/v1/user`, {
      headers: { apikey: anonKey, Authorization: authorization },
    });
    if (!userResponse.ok) {
      return new Response(JSON.stringify({ error: "Session expirée. Reconnecte-toi puis réessaie." }), { status: 401, headers: jsonHeaders });
    }
    const user = await userResponse.json();
    if (!user?.id) {
      return new Response(JSON.stringify({ error: "Utilisateur non reconnu." }), { status: 401, headers: jsonHeaders });
    }

    const body = await req.json();
    const message = body?.message;
    if (typeof message !== "string" || !message.trim() || message.length > 3000) {
      return new Response(JSON.stringify({ error: "Message invalide ou trop long (3 000 caractères maximum)." }), { status: 400, headers: jsonHeaders });
    }

    const apiKey = Deno.env.get("OPENAI_API_KEY");
    if (!apiKey) {
      return new Response(JSON.stringify({ error: "Le service IA n'est pas encore configuré sur ce projet. L'administrateur doit ajouter le secret OPENAI_API_KEY dans Supabase." }), { status: 503, headers: jsonHeaders });
    }

    const history = Array.isArray(body.history)
      ? body.history.slice(-6).filter((item: any) =>
          item && (item.role === "user" || item.role === "assistant") &&
          typeof item.content === "string" && item.content.length <= 2000
        ).map((item: any) => ({ role: item.role, content: item.content }))
      : [];

    const aiResponse = await fetch("https://api.openai.com/v1/responses", {
      method: "POST",
      headers: { Authorization: `Bearer ${apiKey}`, "Content-Type": "application/json" },
      body: JSON.stringify({
        model: "gpt-6-luna",
        instructions,
        input: [...history, { role: "user", content: message.trim() }],
        max_output_tokens: 900,
        store: false,
      }),
    });

    const result = await aiResponse.json();
    if (!aiResponse.ok) {
      console.error("OpenAI request failed", aiResponse.status, result?.error?.type || "unknown");
      return new Response(JSON.stringify({ error: "Le service IA rencontre une difficulté. Réessaie dans quelques instants." }), { status: 502, headers: jsonHeaders });
    }

    const answer = (result.output ?? [])
      .filter((item: any) => item.type === "message")
      .flatMap((item: any) => item.content ?? [])
      .filter((part: any) => part.type === "output_text")
      .map((part: any) => part.text)
      .join("\\n")
      .trim();
    if (!answer) {
      return new Response(JSON.stringify({ error: "Le service IA n'a pas retourné de réponse exploitable." }), { status: 502, headers: jsonHeaders });
    }

    return new Response(JSON.stringify({ answer }), { status: 200, headers: jsonHeaders });
  } catch (error) {
    console.error("ADDIBA FINANCE AI error", error instanceof Error ? error.message : "unknown");
    return new Response(JSON.stringify({ error: "Impossible de joindre l'assistant pour le moment." }), { status: 500, headers: jsonHeaders });
  }
});
