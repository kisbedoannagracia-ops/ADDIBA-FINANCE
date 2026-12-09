# ADDIBA FINANCE

Plateforme financière du Groupe ADDIBA — dépôt privé de développement.

## Environnements

- **Application web :** `index.html` (interface navigateur).
- **Backend :** Supabase, projet `rmowhbhemspyrgyonwag` (région `eu-central-1`).
- **API utilisateur :** Edge Function `finance-api` (version active 15, JWT obligatoire).
- **API FINANCE CONNECT :** Edge Function `finance-connect-api` (version active 4, authentification par clé API interne).
- **Sources backend versionnées :** `supabase/functions/` contient les sources récupérées depuis les fonctions déployées et comparées octet pour octet le 9 décembre 2026.
- **Documentation :** voir `docs/`.

## État opérationnel

Au contrôle du 9 décembre 2026, le projet Supabase est `ACTIVE_HEALTHY` (PostgreSQL 17). Un compte Auth, un profil fondateur (statut `pending`) et un rôle `super_admin` actif sont présents. Aucune devise active, aucun portefeuille actif, aucune entreprise, aucune demande de transfert ni aucun compte prestataire actif n'est enregistré. Aucun transfert ou paiement réel n'est activé.

Ce dépôt ne constitue donc pas un service financier ouvert au public. Les interfaces et fonctions disponibles sont un socle technique en cours de construction.

## Développement et déploiement

- Conserver ce dépôt **privé**.
- Ne jamais publier une clé `service_role`, un secret API, une clé privée ou des données KYC.
- Ne pas activer de paiement réel, devise ou portefeuille sans autorisations, partenaires agréés, contrats, procédures et audits requis.
- Aucun hébergement Hostinger n'est acheté ni configuré à ce stade.
- Les migrations historiques Supabase doivent être rapprochées du dépôt avant de déclarer une restauration complète reproductible.

## Documents essentiels

- `docs/IMPLEMENTATION_STATUS.md` — état vérifié et blocages.
- `docs/SECURITY.md` — exigences de sécurité.
- `docs/API.md` — contrat API.
- `docs/ARCHITECTURE.md` — architecture.
- `docs/ROADMAP.md` — étapes de construction.
