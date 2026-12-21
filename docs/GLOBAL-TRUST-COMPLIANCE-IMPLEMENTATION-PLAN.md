# ADDIBA FINANCE — registre d'exécution GLOBAL TRUST & COMPLIANCE

**État :** inventaire documentaire initial; contrôles techniques non réexécutés le 21 décembre 2026. Ce registre complète les documents existants sans les remplacer.

## Périmètre inventorié
Les documents décrivent Supabase/PostgreSQL, schémas identity, finance, payments, compliance et audit, Edge Functions, portail web et migrations. Références à préserver : `docs/ARCHITECTURE.md`, `docs/SECURITY.md`, `docs/SECURITY_AND_SCHEMA_AUDIT_2026-12-09.md`, `docs/IMPLEMENTATION_STATUS.md`, `docs/API.md`, `docs/MIGRATION_RECONCILIATION.md`.

## Constats historiques à revalider
Les constats ci-dessous proviennent des audits du 9 décembre 2026 et ne sont pas des mesures actuelles :
- 31 tables métier avec RLS; 9 tables sans policy explicite, donc refus par défaut pour les rôles clients ordinaires.
- `finance-api` version 16 avec JWT obligatoire; `finance-connect-api` version 4 avec clé API vérifiée par hash.
- 21 migrations présentes dans l'historique Supabase, mais scripts SQL historiques incomplets dans le dépôt.
- Bucket KYC privé, limite 8 Mio, PDF/JPEG/PNG; antivirus et détection indépendante du type réel à compléter.
- TOTP fondateur non vérifié à la date de l'audit; AAL2 requis côté serveur pour actions sensibles.
- 0 devise active, 0 portefeuille, 0 prestataire, 0 paiement/transfert observé à la date de l'audit.
- Tests complets, tests d'intrusion, restauration et charge restent à faire selon les documents.

**Règle absolue :** ne pas activer de devise, portefeuille, paiement, transfert ou flux de fonds réels dans ce plan. Ne pas reconstruire les migrations manquantes à partir de leurs noms.

## Cartographie de travail
| Domaine | OWASP ASVS 5.0.0 | NIST CSF 2.0 | WCAG 2.2 |
|---|---|---|---|
| Authentification/sessions | Authentification, sessions, récupération | PR.AA | Authentification accessible, erreurs |
| API/permissions | Contrôle d'accès, API, validation | PR.AA, PR.PS | Libellés, retours d'état |
| Ledger/opérations | Intégrité, logique métier, concurrence | PR.DS, PR.PS | Montants et confirmations compréhensibles |
| KYC/KYB | Fichiers, données, cryptographie | PR.DS | Formulaires, erreurs, alternatives |
| Journaux/incidents | Journalisation, erreurs | DE.CM, RS.MA | Notifications accessibles |
| Résilience | Configuration, disponibilité | PR.IR, RC.RP | Clavier, zoom, reflow |
| Gouvernance | Vérification transversale | GV, ID | Conception inclusive |

Cette cartographie est initiale; elle ne constitue pas un mapping exhaustif ASVS ni une preuve de conformité.

## Contrôles financiers obligatoires
Prouver avant toute mise en service : identité/statut/rôle/AAL vérifiés côté serveur; isolation inter-clients et inter-entreprises; ledger équilibré par devise, immuable après validation, corrections par contre-écriture; montants en unités mineures entières; idempotence, protection contre rejeu et concurrence; états stricts; rapprochement indépendant; signatures webhook vérifiées; limites et alertes; séparation initiation/approbation/rapprochement; KYC/KYB, conservation et suppression; partenaires agréés, contrats et autorisations par juridiction.

## Champs et statuts de preuve
Chaque contrôle contient ID, référentiel/version, exigence, composant, scénario, criticité, responsable, méthode, fréquence, environnement, commit, résultat attendu/observé, date UTC, exécutant, preuve minimisée, empreinte d'intégrité, ticket, approbateur et échéance.

Statuts : **Non évalué**, **Conforme vérifié** (preuve suffisante et revue), **Écart constaté**, **Bloqué**, **Non applicable justifié**. Un contrôle non exécuté ne peut être conforme. Ne jamais verser dans Git les documents KYC, secrets, clés API, PIN, mots de passe ou données financières personnelles.

## Plan complet
1. Réconcilier dépôt, migrations, schémas et Edge Functions déployées en lecture seule.
2. Cartographier données, flux, rôles, prestataires et juridictions.
3. Contrôler dépendances, secrets, configuration et sources de fonctions.
4. Tester RLS et permissions avec comptes fictifs et organisations isolées.
5. Tester ledger, idempotence, rejeu, concurrence et rapprochement en environnement de test.
6. Vérifier stockage KYC, détection réelle de type, antivirus et cycle de vie documentaire.
7. Tester MFA, AAL2, double approbation, sessions et révocation.
8. Auditer WCAG 2.2 automatiquement et manuellement.
9. Tester sauvegarde/restauration, charge, reprise et gestion d'incidents.
10. Préparer chaque correction dans une branche dédiée avec tests et PR.
11. Concevoir le module central : registres, rôles séparés, coffre de preuves privé, journal append-only, rapports filtrés et collecteurs en lecture seule.
12. Envisager la production seulement après validations juridiques, contractuelles, techniques et opérationnelles indépendantes.

## Architecture et garde-fous
Ne pas copier les documents KYC ou données financières dans le registre général : conserver uniquement des références protégées et métadonnées minimales. Séparer rôles conformité, audit, approbation, support et administration technique.

Aucun changement au ledger, migrations, RLS, RPC, Edge Functions, secrets, Auth ou paramètres Supabase n'est autorisé par ce document. Aucun paiement, transfert, activation de devise ou connexion réelle de prestataire. Aucun test destructif en production. Toute évolution future passe par branche isolée, tests, revue et PR.

## État réel
Ce registre est documentaire. Il ne constitue ni audit indépendant, ni certification, ni autorisation financière. Aucun test complet ou contrôle de production n'est déclaré effectué par sa création.
