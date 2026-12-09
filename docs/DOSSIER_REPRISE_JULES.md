# Dossier de reprise technique — ADDIBA FINANCE
## Destinataire : Jules (JulesC07)
Date de préparation : 9 décembre 2026

## 1. Objectif et périmètre
Aider à terminer le véritable produit ADDIBA FINANCE dans le dépôt privé `kisbedoannagracia-ops/ADDIBA-FINANCE`, et non seulement son site de présentation.

Le travail demandé porte sur le produit ADDIBA FINANCE uniquement. Le dépôt du portail public est séparé : `kisbedoannagracia-ops/ADDIBA-FINANCE-PUBLIC`.

Le dépôt backend doit rester privé. Ne jamais publier de clés secrètes, jetons, variables d'environnement, clés de service Supabase, données personnelles ou documents KYC dans GitHub, dans les issues ou dans les journaux.

## 2. Architecture et état vérifié
- Projet Supabase : `rmowhbhemspyrgyonwag` (PostgreSQL 17, région eu-central-1, état ACTIVE_HEALTHY).
- Edge Function `finance-api` : active, version 16, JWT obligatoire.
- Edge Function `finance-connect-api` : active, version 4, clé API interne.
- Les sources de ces deux Edge Functions dans le dépôt ont été comparées aux versions déployées le 9 décembre 2026 : correspondance exacte.
- Base métier : 31 tables dans les schémas `identity`, `finance`, `payments`, `compliance`, `audit`; RLS activée sur les 31.
- Stockage KYC : bucket `addiba-kyc-private`, privé, maximum 8 Mio, PDF/JPEG/PNG.
- Le portail web est publié séparément par GitHub Pages.

## 3. État opérationnel mesuré
Au dernier contrôle de lecture :
- 6 devises configurées, 0 activée.
- 0 portefeuille.
- 0 entreprise enregistrée.
- 0 configuration de prestataire de paiement.
- 0 client FINANCE CONNECT actif.
- 0 demande de transfert et 0 ordre de paiement.
- Aucun flux Mobile Money ou bancaire réel actif.
- Aucun paiement ni transfert réel exécuté.

Il s'agit d'un socle logiciel en cours de réalisation, pas encore d'un établissement ou service financier opérationnel.

## 4. Plan de travail priorisé

### P0 — Revue du code et sécurité avant toute évolution
1. Cloner le dépôt privé et lire `README.md`, `docs/API.md`, `docs/ARCHITECTURE.md`, `docs/IMPLEMENTATION_STATUS.md` et `docs/SECURITY_AND_SCHEMA_AUDIT_2026-12-09.md`.
2. Examiner chaque route/action de `finance-api` et `finance-connect-api`; documenter les entrées, autorisations, contrôles, erreurs et effets de bord.
3. Vérifier que chaque action utilisateur contrôle le propriétaire des ressources et que les actions administratives vérifient rôle, AAL2 et double approbation.
4. Ne pas créer de politique RLS générique. Les neuf tables sans politique explicite sont actuellement en refus par défaut pour les rôles clients ordinaires; examiner chaque accès prévu et ajouter uniquement des règles minimales justifiées.
5. Examiner les limites de taux, la validation des entrées, l'idempotence, les journaux sans données sensibles, la gestion des erreurs et les protections contre les appels concurrents.
6. Produire un rapport de revue avec références de fichiers, gravité, preuve et proposition de correctif. Corriger par petites PR révisables; ne pas remplacer les fonctions en production sans tests et accord du propriétaire.

### P1 — Reproductibilité de la base et tests
1. Récupérer les 21 migrations SQL originales depuis une source fiable (historique du projet, sauvegarde ou source de déploiement). Ne pas reconstruire les migrations depuis leurs seuls noms.
2. Vérifier l'ordre, les empreintes et la cohérence avec le schéma actuellement déployé.
3. Tester une restauration complète sur un projet Supabase isolé, jamais directement sur le projet de production.
4. Ajouter des tests unitaires et d'intégration pour Auth, profils, identifiants ADDIBA, devises, ouverture de portefeuille, KYC/KYB, documents, transferts, audit, FINANCE CONNECT, permissions et double approbation.
5. Ajouter des tests multi-utilisateurs pour confirmer l'isolation entre particuliers, entreprises et administrateurs.
6. Ajouter des tests de concurrence et d'idempotence : requêtes répétées, doubles clics, retries, révocation simultanée et opérations en double.
7. Configurer une intégration continue qui exécute formatage, analyse statique, tests et contrôles de sécurité avant fusion.

### P2 — Parcours web et expérience utilisateur
1. Tester sur téléphone Android et navigateur desktop : création de compte, confirmation e-mail, connexion, déconnexion, récupération du compte, changement de mot de passe et gestion de session.
2. Vérifier les erreurs réseau, états de chargement, messages utilisateur et reprise après expiration de session.
3. Tester le parcours TOTP du fondateur sans demander ni enregistrer ses codes secrets dans GitHub ou dans les échanges de développement.
4. Vérifier les parcours KYC/KYB, l'envoi signé, le contrôle des formats et tailles, le statut des demandes et les liens temporaires de revue.
5. Compléter l'installation PWA : manifeste, icônes correctes ADDIBA FINANCE, service worker, stratégie de mise à jour, mode hors ligne limité et tests d'installation Android. Ne pas prétendre qu'un mode hors ligne autorise des opérations financières.
6. Vérifier l'affichage mobile, l'accessibilité, la navigation clavier et les messages en français.

### P3 — Documents, conformité et opérations
1. Ajouter une inspection antivirus et une validation réelle du type de fichier avant qu'un document soit présenté à l'administration.
2. Définir chiffrement, conservation, accès, journalisation, suppression et procédure d'incident pour les pièces KYC/KYB.
3. Documenter les procédures de rapprochement, litiges, remboursements, réclamations, alertes de risque, clôture et continuité d'activité.
4. FINANCE CONNECT : compléter le portail développeur, les scopes, quotas, création/révocation de clés, documentation, environnement de test, journaux et exemples d'intégration.
5. Préparer un dossier d'intégration pour les prestataires agréés, sans activer de flux réels avant contrats, autorisations, identifiants de production, webhooks signés, certification et tests.

## 5. Dépendances qui ne peuvent pas être résolues uniquement par du code
- Identifier et contractualiser un prestataire Mobile Money ou bancaire agréé pour chaque pays et service visé.
- Obtenir les avis juridiques et autorisations réglementaires applicables au Burkina Faso, dans l'UEMOA/CEDEAO/AES et dans chaque autre marché ciblé.
- Définir les responsabilités conformité, KYC/KYB, lutte contre le blanchiment et le financement du terrorisme, fraude, réclamations et protection des données.
- Faire réaliser des tests d'intrusion et un audit indépendant avant toute mise en production financière.

Aucune devise, aucun portefeuille réel, dépôt, retrait ou transfert ne doit être activé avant validation de ces conditions.

## 6. Sécurité de la collaboration
- Travailler dans le dépôt privé avec des branches et Pull Requests.
- Commencer par des changements petits, testés et documentés.
- Ne jamais demander au fondateur de transmettre un mot de passe, code MFA, QR TOTP, clé secrète ou code de récupération.
- Ne pas demander l'accès Supabase si le travail peut se faire avec le dépôt et un environnement de test. Tout accès supplémentaire au projet Supabase doit faire l'objet d'une décision séparée du propriétaire et être limité au rôle nécessaire.
- Ne jamais lancer de migration destructive, supprimer des données ou changer les paramètres de production sans approbation explicite du propriétaire.
- Ne pas déployer une modification sur la production sans revue, tests et accord explicite.
- Signaler immédiatement toute fuite potentielle de secret et proposer sa rotation sécurisée.

## 7. Livrables attendus de Jules
1. Rapport de revue initiale du code et de la sécurité.
2. Liste priorisée des anomalies avec preuve et proposition de correction.
3. Ensemble de tests automatisés reproductibles.
4. Restauration de base validée sur environnement isolé, à partir des migrations exactes.
5. Pull Requests séparées pour les correctifs frontend, backend, base de données et PWA.
6. Rapport de tests mobile et desktop.
7. Dossier des dépendances prestataires/réglementaires, clairement séparées des tâches de développement.
8. Liste finale des points vérifiés, non vérifiés et bloquants avant production.

## 8. Définition de « terminé »
ADDIBA FINANCE ne pourra être déclaré prêt pour un lancement financier que lorsque les parcours Auth et MFA auront passé les tests, les permissions et l'isolation auront été auditées, la base pourra être restaurée, les flux prestataires auront été certifiés dans un environnement de test, les contrôles conformité et sécurité auront été validés, les autorisations et contrats nécessaires seront obtenus et un pilote contrôlé aura réussi.

**Important :** le site public accessible sur GitHub Pages est le portail web; il ne prouve pas que les transferts, portefeuilles ou paiements réels sont disponibles.
