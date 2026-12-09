# Audit technique ADDIBA FINANCE — 9 décembre 2026

## Périmètre et vérifications effectuées
- Dépôt backend : `kisbedoannagracia-ops/ADDIBA-FINANCE`, privé.
- Dépôt du portail : `kisbedoannagracia-ops/ADDIBA-FINANCE-PUBLIC`, public.
- Projet Supabase : `rmowhbhemspyrgyonwag`, PostgreSQL 17.12, état `ACTIVE_HEALTHY`, région `eu-central-1`.
- 31 tables métier réparties entre `identity`, `finance`, `payments`, `compliance` et `audit`; RLS activée sur les 31 tables.
- 9 tables métier n'ont aucune politique RLS explicite. Elles restent donc refusées par défaut aux rôles clients ordinaires : `compliance.documents`, `compliance.risk_alerts`, `identity.admin_decision_approvals`, `identity.admin_members`, `payments.connect_api_events`, `payments.connect_clients`, `payments.provider_adapter_configs`, `payments.reconciliation_batches`, `payments.reconciliation_items`. Ne pas leur ajouter de politiques génériques.
- 22 tables disposent d'au moins une politique explicite; les contrôles d'accès doivent continuer à être vérifiés fonction par fonction et rôle par rôle.
- Edge Functions actives : `finance-api` version 16 (JWT obligatoire) et `finance-connect-api` version 4 (clé API interne vérifiée par hachage).
- Les deux fichiers Edge Functions du dépôt ont été comparés aux sources actuellement déployées : correspondance exacte vérifiée le 9 décembre 2026 (`finance-api` : 27 513 caractères; `finance-connect-api` : 3 519 caractères).
- 21 migrations figurent dans l'historique Supabase.
- Contrôles Supabase Security, Performance et Health exécutés. L'avertissement de sécurité restant est la protection contre les mots de passe compromis désactivée. Aucun problème critique n'a été signalé dans le contrôle au seuil WARNING.

## Données opérationnelles observées
Les requêtes de lecture exécutées le 9 décembre 2026 ont retourné :
- 1 compte utilisateur Supabase Auth.
- 1 profil fondateur, dont le statut reste à confirmer dans le processus de validation.
- 6 devises configurées, mais 0 devise active.
- 0 portefeuille.
- 0 entreprise enregistrée.
- 0 compte client FINANCE CONNECT actif.
- 0 configuration de prestataire de paiement.
- 0 demande de transfert et 0 ordre de paiement.

Aucun flux Mobile Money ou bancaire réel n'est actif. Aucun paiement ni transfert d'argent réel n'a été exécuté.

## Stockage documentaire
Le bucket `addiba-kyc-private` est privé (`public=false`), limité à 8 Mio par fichier et accepte uniquement PDF, JPEG et PNG. Les liens signés sont temporaires. La validation antivirus et la détection indépendante du contenu réel des fichiers restent à ajouter avant une exploitation en production.

## Correctifs de sécurité déjà présents
- Le trigger `finance.guard_posting()` est attaché à `finance.postings`.
- Les droits EXECUTE directs de cette fonction ont été révoqués pour `PUBLIC`, `anon` et `authenticated`; le trigger continue de l'appeler dans son contexte normal.
- Les écritures directes client sur les entreprises et les demandes de transfert ont été restreintes; les opérations sensibles passent par les fonctions serveur et RPC prévues.
- La fonction `finance-api` exige un JWT valide et les contrôles administratifs sensibles exigent le niveau AAL2 ainsi que la double approbation prévue.
- `finance-connect-api` contrôle les clés API par leur empreinte, leur statut, leurs portées et un quota de requêtes.

## Écarts de livraison et de reproductibilité
- Le dépôt GitHub contient les sources des deux Edge Functions, mais l'arborescence contrôlée ne contient pas les 21 scripts SQL historiques de migration ni un fichier `supabase/schema-snapshot.sql`. L'historique des migrations existe dans le projet Supabase, mais le dépôt ne permet pas encore de reconstruire intégralement la base à partir de zéro.
- Le document d'état d'avancement reste la référence pour les migrations manquantes; ne pas reconstituer les scripts historiques à partir de leurs seuls noms.
- Le portail public est un fichier HTML statique unique. Il ne contient actuellement ni manifeste PWA ni service worker. Une installation PWA complète et ses icônes de marque restent donc à réaliser.
- Le parcours complet du navigateur n'a pas été validé de bout en bout dans cette vérification. Les réponses des fonctions, les e-mails, l'inscription, la connexion, les parcours KYC, la MFA et les doubles approbations doivent être testés avec des comptes de test distincts.
- Les tests automatisés, tests de pénétration, audit de sécurité indépendant, restauration à blanc et tests de charge restent à faire.

## Conditions impératives avant ouverture au public financier
- Terminer et vérifier le TOTP du compte fondateur et valider le statut du profil fondateur.
- Tester l'inscription, la connexion, la récupération de compte, les sessions, la MFA, les autorisations inter-utilisateurs et les doubles approbations.
- Récupérer les migrations exactes depuis leur source fiable ou établir une base de référence restaurable, puis tester une restauration sur un projet isolé.
- Ajouter le contrôle antivirus, la détection de type réelle, les règles de conservation et la suppression sécurisée des documents.
- Définir les procédures de conformité, KYC/KYB, lutte contre la fraude, gestion des litiges, rapprochement et continuité d'activité.
- Identifier et contractualiser des prestataires agréés, obtenir les identifiants de production, réaliser leurs tests et certifications, puis intégrer leurs webhooks de façon idempotente.
- Obtenir les avis juridiques et autorisations réglementaires applicables au Burkina Faso, dans l'UEMOA/CEDEAO/AES et dans chaque pays ciblé.
- N'activer aucune devise, aucun portefeuille réel, aucun dépôt, retrait ou transfert avant que ces conditions soient remplies.

## Conclusion
ADDIBA FINANCE possède un socle logiciel actif : base de données, schémas métier, contrôles RLS, deux fonctions serveur et portail d'accès. Il ne s'agit pas encore d'un service financier opérationnel. Les portefeuilles, devises actives, connecteurs de paiement, partenaires agréés, tests complets et autorisations de production restent absents ou à valider.
