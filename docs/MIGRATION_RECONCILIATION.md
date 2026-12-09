# Rapprochement des migrations — ADDIBA FINANCE

Contrôle effectué le 9 décembre 2026 sur le projet Supabase `rmowhbhemspyrgyonwag` et la branche GitHub `main`.

## Constat

Supabase déclare 21 migrations appliquées. Au contrôle du contenu du dépôt, aucun fichier SQL de migration n'était présent dans `supabase/migrations/`. Les sources des deux Edge Functions ont été ajoutées séparément sous `supabase/functions/`.

**Conséquence :** l'état de la base en production est présent, mais le dépôt ne permet pas encore de reconstruire cette base depuis zéro. Ne pas présenter la restauration comme reproductible et ne pas recréer les scripts à partir des seuls noms.

## Historique déclaré par Supabase

| Version | Nom |
|---|---|
| 20261209093505 | initial_financial_core |
| 20261209093519 | ledger_integrity_and_audit_hardening |
| 20261209093717 | addiba_id_auth_and_financial_operations |
| 20261209093818 | explicit_default_deny_policies |
| 20261209103719 | wallet_access_and_balance_read_model |
| 20261209103737 | secure_wallet_transfer_request_policies |
| 20261209103833 | qualify_transfer_currency_policy |
| 20261209103854 | wallet_access_business_and_currency_catalog |
| 20261209104420 | wallet_opening_requests_currency_link |
| 20261209104504 | wallet_opening_request_uniqueness |
| 20261209105033 | atomic_personal_wallet_opening_workflow |
| 20261209110535 | atomic_internal_transfer_request_controls |
| 20261209113333 | add_foreign_key_supporting_indexes |
| 20261209114006 | transfer_idempotency_payload_integrity |
| 20261209122545 | connect_client_dual_admin_approval |
| 20261209122656 | connect_api_atomic_rate_limit |
| 20261209122815 | connect_client_pending_only_approval |
| 20261209123610 | connect_api_events_rate_window_index |
| 20261209123633 | connect_api_rate_limit_requires_active_key |
| 20261209124720 | revoke_public_execute_from_ledger_trigger |
| 20261209130324 | close_direct_business_and_transfer_writes |

## Plan de récupération

1. Retrouver les 21 scripts SQL exacts depuis l'historique Git, les commits, les sauvegardes ou l'environnement source d'origine.
2. Comparer chaque script au schéma réellement déployé et à l'historique Supabase.
3. Ne pas réappliquer sur la base active des migrations déjà appliquées.
4. Valider l'ordre, les dépendances et la restauration sur un environnement isolé avant toute procédure de reprise.
5. Ajouter les scripts exacts au dépôt privé sous `supabase/migrations/` et documenter les empreintes/versions.
6. Si un script exact est irrécupérable, préparer une migration de référence validée et une procédure de baseline contrôlée; ne pas fabriquer un faux historique.

## Interdictions de sécurité

- Ne jamais vider ou réinitialiser la base active pour « faire correspondre » les migrations.
- Ne jamais modifier l'historique `schema_migrations` à la main pour masquer un écart.
- Ne jamais déduire le SQL d'une migration de son nom.
- Ne jamais copier des données personnelles ou documents KYC dans Git.
