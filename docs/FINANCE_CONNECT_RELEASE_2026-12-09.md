# Livraison FINANCE CONNECT et demandes de transfert — 9 décembre 2026

## Contenu restauré dans cette PR
- Interface avec formulaire de demande de transfert via identifiant ADDIBA.
- Interface FINANCE CONNECT : création, liste et révocation des clés, file de double approbation.
- Sources Edge Functions : `finance-api` v15 (JWT requis) et `finance-connect-api` v4 (clé API).
- Guide d'intégration et snapshot documentaire du schéma.
- Sept scripts SQL historiques exacts disponibles dans l'historique Git : idempotence de transfert, cinq évolutions Connect et révocation EXECUTE de la fonction trigger.

## État de Supabase vérifié
- 21 migrations appliquées.
- 31 tables métier réparties sur `identity`, `finance`, `payments`, `compliance`, `audit`; RLS activée sur les 31.
- 29 politiques explicites; neuf tables sensibles sans politique restent en refus par défaut.
- `finance-api` v15 et `finance-connect-api` v4 actives.
- Aucun finding Health; 9 INFO RLS et 52 INFO d'index inutilisés.
- Migration 21 : écritures directes entreprise et transfert fermées aux rôles `anon` et `authenticated`, suivies dans la PR #18.

## Limites avant production
- Le dépôt ne contient toujours pas les 14 scripts SQL initiaux exacts. Les sept scripts restaurés ne constituent pas une chaîne complète de migration.
- Le snapshot `supabase/schema-snapshot.sql` est une référence, pas une migration d'installation ni une restauration validée.
- CORS de `finance-api` reste `*` jusqu'à confirmation du domaine officiel.
- Aucun administrateur actif, devise active, portefeuille ou compte prestataire actif n'a été constaté lors du dernier contrôle opérationnel.
- Tests d'intégration, restauration isolée, audit indépendant et tests d'intrusion restent à faire.
- Aucun prestataire Mobile Money/bancaire, contrat ou autorisation réglementaire n'a été vérifié.
- Aucun encaissement, débit ou crédit réel n'est activé.

Cette PR est en brouillon. Ne pas la fusionner avant revue des changements et tests.
