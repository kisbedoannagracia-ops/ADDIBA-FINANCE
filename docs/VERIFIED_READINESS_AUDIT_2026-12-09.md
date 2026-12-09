# Audit technique vérifié — 9 décembre 2026

## Périmètre
- Dépôt : `kisbedoannagracia-ops/ADDIBA-FINANCE`
- Supabase : `rmowhbhemspyrgyonwag`
- Edge Function : `finance-api`, ACTIVE, version 12, vérification JWT activée.
- Contrôles réalisés sur le schéma PostgreSQL, les politiques RLS, les privilèges SQL, les fonctions privilégiées, les routes API, le portail web et les Advisors Supabase.

## Résultats de sécurité base de données
- 31 tables métier recensées dans `identity`, `finance`, `payments`, `compliance` et `audit`.
- RLS activée sur les 31 tables.
- 29 politiques RLS explicites recensées.
- 9 tables n'ont volontairement aucune politique RLS et restent donc en refus par défaut pour les rôles ordinaires :
  - `compliance.documents`
  - `compliance.risk_alerts`
  - `identity.admin_decision_approvals`
  - `identity.admin_members`
  - `payments.connect_api_events`
  - `payments.connect_clients`
  - `payments.provider_adapter_configs`
  - `payments.reconciliation_batches`
  - `payments.reconciliation_items`
- Pour ces neuf tables, les privilèges directs observés sont réservés à `service_role`; aucune politique générique n'a été ajoutée.
- Les fonctions métier `SECURITY DEFINER` contrôlées ont un `search_path` vide. Les fonctions privilégiées examinées ne sont pas exécutables directement par `anon` ou `authenticated`; elles sont réservées à `service_role` (la fonction de déclenchement de création de compte est appelée par son trigger).
- Les contrôles d'administration passent par une vérification de rôle en base et par l'exigence AAL2 dans l'API après validation du JWT par Supabase Auth.

## État opérationnel mesuré
- Administrateurs actifs : 0.
- Devises actives : 0.
- Portefeuilles : 0.
- Comptes prestataires actifs : 0.
- Les demandes de portefeuille sont bloquées tant qu'aucune devise n'est activée.
- La demande de transfert crée une demande contrôlée; elle ne débite ni ne crédite de portefeuille.
- Aucun connecteur bancaire ou Mobile Money actif n'a été constaté.
- Aucun flux de fonds réels n'est disponible ou déclaré actif.

## API et interface
- L'interface appelle les routes d'identité, portefeuilles, historique, KYC/KYB, documents et administration.
- L'interface comporte maintenant un formulaire de demande de transfert par identifiant ADDIBA. Le serveur résout le destinataire et exige un portefeuille actif avec un compte comptable dans la devise demandée. Le transfert reste une demande sans mouvement de fonds.
- Le portail FINANCE CONNECT comporte maintenant la création et la révocation de clés API, un affichage unique du secret et une file d'approbation. Les clés sont créées en `pending_review` et ne sont utilisables qu'après deux approbations concordantes par deux administrateurs distincts avec AAL2. Les routes externes actuellement déployées sont limitées à la lecture du catalogue des devises et du statut de l'entreprise. Aucun encaissement, paiement ou transfert réel n'est exposé.
- L'en-tête CORS de l'Edge Function autorise actuellement toutes les origines (`*`). À resserrer sur les origines de production retenues avant ouverture publique.
- La clé publishable est utilisée côté navigateur; aucune clé `service_role` n'a été trouvée dans le fichier `index.html`.

## Advisors Supabase au moment du contrôle
- Security : 9 observations de niveau INFO (`rls_enabled_no_policy`), correspondant aux tables en refus par défaut listées plus haut; aucun avertissement de niveau WARNING/ERROR retourné.
- Performance : 51 observations de niveau INFO (`unused_index`). Le projet a encore très peu ou pas de trafic métier; ne pas supprimer ces index sans mesures de charge et analyse de requêtes.
- Health : aucun élément retourné.

## Migrations et reproductibilité
- Supabase recense 13 migrations appliquées, jusqu'à `20261209113333_add_foreign_key_supporting_indexes`.
- L'arborescence GitHub actuelle ne contient pas encore de répertoire `supabase/migrations`. Le schéma appliqué en base n'est donc pas encore entièrement reproductible depuis le dépôt.
- Ne pas reconstruire artificiellement des migrations historiques à partir de leurs seuls noms. Récupérer les scripts SQL sources exacts ou effectuer un export contrôlé du schéma avant de versionner une baseline.

## Travaux restant à réaliser
1. Récupérer et versionner les migrations SQL exactes, puis vérifier une reconstruction sur une branche/projet isolé.
2. Ajouter un formulaire de demande de transfert dans l'interface, avec contrôles de propriétaire, montant, devise et idempotence; conserver le statut « demande » tant qu'aucun prestataire n'exécute le paiement.
3. Construire FINANCE CONNECT côté serveur et portail développeur : création/révocation de clés, scopes, quotas, webhooks signés, anti-rejeu, journalisation et documentation.
4. Finaliser les règles de validation des documents (inspection réelle du type, antivirus, chiffrement, conservation et suppression).
5. Mettre en place des tests automatisés d'isolation inter-comptes, MFA et double approbation avec deux administrateurs distincts.
6. Restreindre CORS aux origines retenues et ajouter des contrôles de débit/monitoring.
7. Obtenir les avis et autorisations réglementaires applicables, les contrats signés et les certifications des prestataires agréés avant toute opération sur fonds réels.
8. Faire réaliser un audit indépendant, des tests d'intrusion et des tests de sauvegarde/restauration.

## Limites
Cet audit technique ne constitue ni une certification, ni un avis juridique, ni une autorisation d'exercer une activité financière. Aucune devise, aucun administrateur, aucun prestataire et aucun flux d'argent réel n'a été activé pendant ce contrôle.


## Correctif de contrôle des demandes de transfert — 11:40 UTC
- Migration `20261209114006_transfer_idempotency_payload_integrity` appliquée et vérifiée dans Supabase.
- Une clé d'idempotence est désormais verrouillée transactionnellement; une répétition identique retourne la demande initiale même si le solde a changé.
- La réutilisation de la même clé avec un propriétaire, un portefeuille, un montant ou une devise différents est rejetée.
- Le correctif n'effectue toujours aucun débit/crédit. Les tests d'intégration avec comptes et portefeuilles actifs restent à faire; le projet ne dispose actuellement d'aucun portefeuille ni devise active.

## Livraison FINANCE CONNECT et demandes de transfert — 9 décembre 2026
- `finance-api` déployée en version 15, JWT obligatoire.
- `finance-connect-api` déployée en version 4, authentification par clé API Bearer (hachage SHA-256 en base); le JWT Supabase n'est pas exigé sur cette fonction, car elle valide son propre secret d'API. Le contrôle de débit revalide également en base que la clé est toujours active, avec verrou transactionnel lors de l'enregistrement de la requête.
- Routes de lecture FINANCE CONNECT : `GET /functions/v1/finance-connect-api/v1/currencies` et `GET /functions/v1/finance-connect-api/v1/business/status`.
- Portail : création de clés avec AAL2, scopes minimaux, révocation, affichage du secret une seule fois et file d'approbation administrative.
- Les nouvelles clés restent `pending_review`; activation ou refus nécessite deux administrateurs distincts avec MFA, même décision, et contrôle anti-auto-approbation. Aucun administrateur actif n'est actuellement enregistré; aucune clé ne peut donc être activée aujourd'hui.
- Limitation de débit atomique : maximum 60 requêtes par client sur 60 secondes via verrou transactionnel PostgreSQL; le contrôle bloque aussi une clé révoquée ou désactivée entre son authentification et le comptage.
- Formulaire de demande de transfert ajouté; le bénéficiaire est recherché via son identifiant ADDIBA et le portefeuille correspondant à la devise doit être actif.
- La clé d'idempotence du formulaire est conservée lors d'une tentative répétée, puis effacée uniquement après réponse réussie.
- Migrations FINANCE CONNECT versionnées dans `supabase/migrations` pour les versions 20261209122545, 20261209122656 et 20261209122815. Les sources déployées sont versionnées dans `supabase/functions`.
- Limite importante : ces fonctions et écrans n'ont pas encore subi une suite complète de tests d'intégration multi-comptes ou un audit d'intrusion. Ne pas communiquer de clés réelles ni ouvrir le portail aux partenaires avant ces tests.
- CORS de `finance-api` est encore configuré en `*`; il faut confirmer les origines de production et le restreindre avant l'ouverture publique. L'API Connect doit être appelée depuis un serveur partenaire et non exposée dans un navigateur public.
