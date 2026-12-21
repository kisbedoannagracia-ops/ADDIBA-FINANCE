# Tests pgTAP — sécurité de base

Ces tests vérifient uniquement le catalogue PostgreSQL : activation RLS, présence de policies et absence de privilèges directs anon/authenticated sur les tables sans policy.

## Exécution sûre
1. Ne pas lancer avant d'avoir une reconstruction locale/sandbox complète des schémas `identity`, `finance`, `payments`, `compliance` et `audit`.
2. Le dépôt ne contient actuellement pas l'historique complet des migrations métier. Récupérer et réconcilier les migrations autorisées avant d'initialiser une base locale.
3. Vérifier la version de la Supabase CLI avec `supabase --version` et consulter `supabase test db --help`.
4. Activer pgTAP uniquement dans la base locale, puis exécuter `supabase test db`.
5. Conserver la sortie expurgée avec commit, date UTC et version CLI.

## Limites
- Ne jamais exécuter sur la base de production.
- Ces tests ne prouvent pas l'isolation entre utilisateurs, l'autorisation métier des RPC, la sécurité Edge, ni la conformité ASVS.
- Aucun test n'est réputé réussi avant exécution et conservation de sa sortie.
