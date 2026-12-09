# Audit technique vérifié — ADDIBA FINANCE — 9 décembre 2026

## Périmètre
- Dépôt : `kisbedoannagracia-ops/ADDIBA-FINANCE`.
- Projet Supabase : `rmowhbhemspyrgyonwag`, PostgreSQL 17.
- Edge Functions actives : `finance-api` v15 (JWT requis) et `finance-connect-api` v4 (clé API interne).
- Les sources exactes des deux Edge Functions ont été comparées aux versions déployées.

## Base de données et accès
- 31 tables métier dans cinq schémas : `identity`, `finance`, `payments`, `compliance`, `audit`.
- RLS activée sur les 31 tables; 29 politiques explicites.
- Neuf tables sensibles n'ont aucune politique RLS et restent en refus par défaut pour les rôles ordinaires : `compliance.documents`, `compliance.risk_alerts`, `identity.admin_decision_approvals`, `identity.admin_members`, `payments.connect_api_events`, `payments.connect_clients`, `payments.provider_adapter_configs`, `payments.reconciliation_batches`, `payments.reconciliation_items`.
- Les fonctions privilégiées examinées utilisent un `search_path` vide et ne sont pas exécutables directement par `anon` ou `authenticated`.
- La vue `finance.wallet_balances` utilise `security_invoker=true`.
- La migration 20 retire EXECUTE sur `finance.guard_posting()` aux rôles ordinaires.
- La migration 21 retire INSERT/UPDATE sur `identity.businesses` et INSERT sur `finance.transfer_requests` à `anon` et `authenticated`; les droits `service_role` restent disponibles pour l'API serveur. Vérification des privilèges effectuée après application.

## Stockage KYC
- Bucket `addiba-kyc-private` : privé, limite 8 Mo, PDF/JPEG/PNG.
- Les rôles ordinaires n'ont aucun accès SELECT direct à `compliance.documents`.
- Inspection antivirus, validation du contenu réel des fichiers, conservation et suppression restent à formaliser.

## API et interface
- L'interface restaurée dans cette PR contient le formulaire de demande de transfert ADDIBA ID et l'espace FINANCE CONNECT.
- Les transferts créent uniquement une demande; ils ne débitent ni ne créditent de portefeuille.
- FINANCE CONNECT expose uniquement la lecture des devises et du statut de l'entreprise; les clés requièrent une double approbation.
- CORS de `finance-api` autorise encore toutes les origines (`*`); le domaine de production doit être confirmé avant restriction.

## Migrations et reproductibilité
- Supabase recense 21 migrations appliquées.
- Sept scripts exacts sont restaurés dans cette PR; les 14 scripts initiaux ne sont pas présents dans l'historique Git disponible.
- `supabase/schema-snapshot.sql` est un instantané documentaire, pas une migration d'installation ni une garantie de restauration.
- Une reconstruction sur un projet isolé n'a pas encore été exécutée.

## État opérationnel au dernier contrôle
- Administrateurs actifs : 0.
- Devises actives : 0.
- Portefeuilles : 0.
- Comptes prestataires actifs : 0.
- Aucun partenaire bancaire/Mobile Money actif n'a été vérifié.
- Aucun mouvement d'argent réel n'est activé.

## Advisors Supabase au dernier contrôle
- Sécurité : 9 observations INFO RLS sans politique; elles correspondent aux tables volontairement fermées.
- Performance : 52 observations INFO d'index inutilisés. Ne pas supprimer ces index sans trafic réel et analyse.
- Health : aucun finding retourné.

## Conditions avant ouverture
1. Récupérer les 14 migrations historiques exactes ou établir une baseline validée sur un projet isolé.
2. Restreindre CORS à l'origine de production confirmée.
3. Ajouter tests d'intégration, multi-comptes, double approbation, quotas concurrents et révocation.
4. Ajouter analyse antivirus et validation réelle des documents.
5. Réaliser tests de sauvegarde/restauration et audit indépendant.
6. Obtenir les contrats et autorisations réglementaires applicables avec des prestataires agréés.

Cet audit n'est ni une certification, ni un avis juridique, ni une autorisation d'exercer une activité financière.
