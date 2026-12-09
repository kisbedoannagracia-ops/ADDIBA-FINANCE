# Audit technique ADDIBA FINANCE — 9 décembre 2026

## État contrôlé
- Supabase project `rmowhbhemspyrgyonwag`, PostgreSQL 17.12, état `ACTIVE_HEALTHY`.
- 31 tables métier sur cinq schémas : `identity`, `finance`, `payments`, `compliance`, `audit`.
- RLS activée sur les 31 tables; 29 politiques explicites.
- 9 tables RLS sans politique : `compliance.documents`, `compliance.risk_alerts`, `identity.admin_decision_approvals`, `identity.admin_members`, `payments.connect_api_events`, `payments.connect_clients`, `payments.provider_adapter_configs`, `payments.reconciliation_batches`, `payments.reconciliation_items`. Ces tables demeurent en refus par défaut pour les rôles ordinaires; ne pas créer de politiques génériques.
- 21 fonctions métier dans ces schémas; les fonctions `SECURITY DEFINER` inspectées utilisent un `search_path` vide et les RPC privilégiées sont réservées à `service_role`.
- Edge Functions actives : `finance-api` v15 (JWT requis) et `finance-connect-api` v4 (authentification par clé API interne).
- Advisors sécurité : 9 INFO de type RLS sans politique; aucun Health finding; performance : 52 INFO d'index inutilisés. Un contrôle ultérieur avec seuil WARNING n'a retourné aucun avertissement ni problème critique; les observations INFO restent à examiner séparément. Aucun WARNING/ERROR de sécurité retourné.
- Migrations Supabase appliquées : 21, de `20261209093505` à `20261209130324` (liste vérifiée dans l'historique Supabase le 9 décembre 2026). Le dépôt ne contient pas encore tous les scripts historiques correspondants; la restauration reproductible reste bloquée jusqu'à récupération des scripts exacts.

## Correctif appliqué
La fonction `finance.guard_posting()` est un trigger sur `finance.postings`. L'audit a constaté que le droit EXECUTE lui était implicitement disponible pour `anon` et `authenticated`. Une migration a révoqué les droits directs pour `PUBLIC`, `anon` et `authenticated`. Vérification après migration : EXECUTE = false pour ces rôles. Le trigger reste attaché à la table. Aucun droit de service-role n'est nécessaire pour exécuter le trigger lui-même.

## Snapshot du schéma
`supabase/schema-snapshot.sql` contient un snapshot généré depuis le catalogue PostgreSQL : tables, contraintes, index non liés à une contrainte, vue, fonctions, triggers, RLS, politiques et grants de table.
**Ce snapshot n'est pas une migration d'installation ni une garantie de restauration.** Il ne remplace pas les 20 scripts de migration originaux. Il doit être testé sur un projet Supabase isolé avant tout usage de restauration.

## Limites et blocages production
- Le dépôt contient seulement une partie des migrations appliquées. Les scripts initiaux exacts doivent être récupérés depuis les sources de déploiement ou un export fiable; ne pas les recréer à partir des noms.
- Le CORS de `finance-api` doit être limité aux origines réellement choisies avant une ouverture publique.
- Tests automatisés multi-utilisateurs, séparation entre entreprises, MFA, double approbation, révocation concurrente, quota concurrent, restauration et tests d'intrusion restent à faire.
- Les Advisors ne constituent pas une certification de sécurité.
- Aucun administrateur actif, aucune devise active, aucun portefeuille et aucun compte prestataire actif n'ont été relevés dans le contrôle précédent. La double approbation ne peut pas être testée de bout en bout sans environnement contrôlé et comptes autorisés.
- Aucun prestataire Mobile Money ou bancaire, contrat, licence ou autorisation d'activité financière n'a été vérifié. Aucun paiement réel n'est activé.

## Références
- Edge Functions : `supabase/functions/finance-api/index.ts` et `supabase/functions/finance-connect-api/index.ts`.
- Snapshot de schéma : `supabase/schema-snapshot.sql`.
- Migration de sécurité : `supabase/migrations/20261209124720_revoke_public_execute_from_ledger_trigger.sql`.
