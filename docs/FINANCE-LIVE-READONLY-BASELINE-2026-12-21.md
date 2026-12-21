# ADDIBA FINANCE — état Supabase en lecture seule

Date de vérification : 21 décembre 2026 (UTC)
Projet : `rmowhbhemspyrgyonwag` — `ACTIVE_HEALTHY`, PostgreSQL 17.12.
Méthode : connecteur Supabase, inventaire des tables, Security/Performance/Health issues et requête SELECT sur le catalogue PostgreSQL. Aucun secret n'a été lu.

## Résultats vérifiés

- 31 tables métier recensées dans `identity`, `finance`, `payments`, `compliance` et `audit`.
- RLS activée sur les 31 tables.
- 22 tables ont au moins une policy RLS.
- 9 tables ont RLS activée sans policy : `compliance.documents`, `compliance.risk_alerts`, `identity.admin_decision_approvals`, `identity.admin_members`, `payments.connect_api_events`, `payments.connect_clients`, `payments.provider_adapter_configs`, `payments.reconciliation_batches`, `payments.reconciliation_items`.
- Pour ces 9 tables sans policy, aucun privilège direct SELECT/INSERT/UPDATE/DELETE n'a été trouvé pour `anon` ou `authenticated`. Ce constat ne démontre pas à lui seul la sécurité de tous les chemins indirects (RPC, fonctions Edge, service role).
- Security Advisor : avertissement `auth_leaked_password_protection` — protection contre les mots de passe compromis désactivée.
- Performance Advisor : 47 index signalés inutilisés ; aucune suppression recommandée sans analyse des requêtes et des charges.
- Health Advisor : aucun problème signalé dans la collecte courante.
- Edge Functions actives : `addiba-finance-ai-assistant` v7 (JWT requis), `finance-api` v17 (JWT requis), `finance-connect-api` v4 (JWT non requis, authentification par clé API dans le code).

## Interprétation

Les tables sans policy sont actuellement protégées contre l'accès direct des rôles `anon` et `authenticated` par l'absence de privilèges SQL directs observée. Elles ne doivent pas recevoir une policy générique « pour faire disparaître l'avertissement » : il faut d'abord confirmer le modèle d'accès voulu, car ces tables semblent être des tables internes utilisées par des fonctions privilégiées.

L'avertissement sur les mots de passe compromis reste à traiter dans les paramètres Auth après validation du propriétaire. Aucun paramètre n'a été changé pendant cet audit.

## Limites

- Contrôle de catalogue et advisors uniquement ; aucun test de deux utilisateurs, d'isolation métier, d'AAL2, de double approbation, de webhook ou de transaction n'a été exécuté.
- Aucune transaction, écriture, migration, modification de fonction ou déploiement n'a été lancé.
- Les tests pgTAP ajoutés dans cette branche sont des tests de base à exécuter sur une reconstruction locale/sandbox ; ils n'ont pas encore été exécutés.
- Ce rapport n'est ni un pentest ni une attestation ASVS, NIST CSF, WCAG ou réglementaire.
