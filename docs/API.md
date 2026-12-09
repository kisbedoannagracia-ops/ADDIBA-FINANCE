# Contrat de l'API ADDIBA FINANCE

Base URL : `https://rmowhbhemspyrgyonwag.supabase.co/functions/v1/finance-api`

La fonction exige un JWT utilisateur Supabase valide. Le navigateur doit appeler la fonction avec `supabase.functions.invoke('finance-api', { body: { action, ... } })`. Aucun appel financier ne doit être exécuté avec une clé privilégiée depuis le navigateur.

## Actions disponibles

| Action | Entrée | Résultat |
|---|---|---|
| `me` | aucune | Profil, ADDIBA ID et e-mail |
| `currencies` | aucune | Devises actives uniquement |
| `wallets` | aucune | Portefeuilles appartenant à l'utilisateur et soldes comptables |
| `open_wallet` | `currency_code` | Demande de portefeuille en attente |
| `transfer_history` | aucune | 50 dernières demandes initiées par l'utilisateur |
| `request_transfer` | portefeuilles source/destination, `amount_minor`, devise et clé d'idempotence | Demande de transfert après contrôles, sans exécution de fonds |

## États et garde-fous
- Une demande de portefeuille n'est pas un portefeuille actif.
- Une demande de transfert ne débite ni ne crédite de portefeuille.
- Les devises inactives sont refusées.
- Les montants sont fournis en unités mineures entières; ne jamais utiliser de nombres flottants.
- Les transferts nécessitent un portefeuille expéditeur appartenant à l'utilisateur, deux portefeuilles actifs, des comptes dans la même devise et un solde comptable disponible suffisant.
- Une clé d'idempotence doit contenir 16 à 128 caractères.
- Les réponses de transfert restent au statut de demande; aucun journal comptable de débit/crédit n'est posté.
- Les autorisations administratives, contrôles réglementaires, partenaires et tests indépendants sont des préalables aux services financiers réels.

## Codes de réponse usuels
- `200` consultation réussie ou répétition idempotente.
- `201` demande de portefeuille enregistrée.
- `202` demande de transfert enregistrée, sans exécution.
- `400` paramètres invalides.
- `401` authentification absente ou invalide.
- `403` portefeuille expéditeur non accessible.
- `409` demande refusée par un contrôle métier.
- `500` erreur serveur inattendue.

## À ne pas confondre
Cette API est un socle de développement. Elle ne constitue pas une autorisation de paiement, un compte de monnaie électronique, un service de conservation de fonds ou une intégration à un prestataire.
