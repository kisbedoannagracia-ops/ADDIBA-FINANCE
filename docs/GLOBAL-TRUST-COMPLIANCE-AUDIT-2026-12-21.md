# ADDIBA FINANCE — constats techniques GLOBAL TRUST & COMPLIANCE
**Date de collecte : 21 décembre 2026 (UTC).**  
**Périmètre :** dépôt GitHub privé accessible en lecture seule. Le projet Supabase FINANCE n'est pas accessible dans la connexion actuelle; ce rapport ne prétend donc pas décrire son état de production actuel.

## Résumé
- Dépôt GitHub FINANCE accessible; sources de trois fonctions Edge versionnées.
- Projet Supabase FINANCE : accès refusé par l'intégration actuelle; impossible de relancer les inventaires de tables, migrations, Edge Functions, Advisors ou journaux.
- Le dépôt ne contient pas de dossier `supabase/migrations/`; il contient `supabase/functions/`.
- La documentation de rapprochement du 9 décembre 2026 déclarait 21 migrations appliquées et aucun script SQL versionné. Ce constat reste historique et doit être revalidé dès que l'accès Supabase sera rétabli.
- Aucun changement de code, de base ou de configuration n'a été réalisé.

## Constats et vérifications sur les sources GitHub

### F1 — Migrations non reproductibles depuis le dépôt
Le document `docs/MIGRATION_RECONCILIATION.md` rapporte 21 migrations Supabase appliquées au 9 décembre 2026, mais le dépôt ne contient pas les scripts SQL correspondants. Le répertoire `supabase/` versionné ne contient que les fonctions Edge.

**Action :** rétablir l'accès en lecture seule au projet, récupérer les scripts exacts depuis l'historique source ou les sauvegardes, comparer schéma et historique, puis valider une restauration isolée. Ne jamais reconstruire le SQL à partir des noms des migrations ni réinitialiser la base active.

### F2 — API utilisateur : contrôles d'identité côté serveur présents dans le code
La source `finance-api/index.ts` récupère le jeton Bearer, valide l'utilisateur via `admin.auth.getUser(token)`, puis exécute les opérations serveur avec le secret privilégié conservé côté Edge Function. Les actions administratives observées exigent AAL2 et des vérifications de rôle via RPC. La lecture du claim AAL intervient après validation du jeton par Supabase Auth.

**À vérifier côté projet :** statut exact de la fonction déployée, `verify_jwt`, secrets disponibles, définitions des RPC, grants, RLS et logs récents.

### F3 — FINANCE CONNECT : authentification par clé hachée et limitation de débit
La source `finance-connect-api/index.ts` hache la clé reçue en SHA-256, recherche le hash côté serveur, vérifie l'état et les scopes, puis appelle une RPC de limitation de débit (message de limite indiqué : 60 requêtes/minute). La clé brute est retournée uniquement lors de la création et ne doit pas être journalisée.

**À vérifier côté projet :** atomicité de la RPC, fenêtre de débit, révocation immédiate, scopes minimaux, absence de journalisation des clés et tests de rejeu.

### F4 — Assistant IA FINANCE : fournisseur OpenAI
La source `addiba-finance-ai-assistant/index.ts` utilise `OPENAI_API_KEY`, vérifie le jeton Supabase via `/auth/v1/user`, limite la taille du message et de l'historique, utilise l'API Responses et `store: false`. L'origine CORS définie est le domaine GitHub Pages du compte.

Le modèle configuré `gpt-6-luna` figure dans la documentation tarifaire officielle actuelle d'OpenAI. Cela confirme que le nom du modèle est documenté, mais pas que le secret existe, que le projet dispose des droits/quotas nécessaires ni que l'appel fonctionne réellement. **À vérifier :** existence du secret sans en lire la valeur, accès/quotas du projet, limitation de débit par utilisateur, coût maximal, journaux minimisés, tests de refus pour les sessions invalides. Aucun secret ne doit être copié dans Git.

### F5 — Contrôles de sécurité financière décrits dans la documentation
La documentation décrit les garde-fous suivants : JWT obligatoire, AAL2 pour opérations administratives, clés privilégiées côté serveur, grand livre en partie double, idempotence, écritures immuables, approbation distincte, bucket KYC privé et interdiction d'activer les flux réels avant autorisations et contrats.

Ces éléments sont des exigences/documentations, pas une preuve de leur état actuel en production.

## Déploiement et qualité
- Le workflow `.github/workflows/pages.yml` valide la présence de fichiers et quelques sélecteurs/navigation via `grep`.
- Le job de déploiement est explicitement ignoré sur les événements `pull_request`.
- Le dépôt ne contient pas de `package.json`, de lockfile ni de suite de tests applicatifs visibles à la racine.
- Ces contrôles de structure ne testent pas le comportement réel des API, le ledger, les politiques RLS, l'accessibilité ou les flux de paiement.

## Blocage d'accès Supabase
La liste des projets accessibles dans la connexion actuelle ne contient que le projet ADDIBA. L'appel de lecture du projet FINANCE retourne une erreur de permission. En conséquence, les contrôles suivants restent **Bloqués** :
- inventaire actuel des tables, colonnes, clés et RLS;
- historique actuel des migrations;
- versions et `verify_jwt` des Edge Functions déployées;
- Advisors Security, Performance et Health;
- policies Storage et règles KYC;
- journaux des dernières 24 heures;
- statut du MFA/AAL2 du compte fondateur;
- tests de sauvegarde et restauration.

**Action nécessaire :** rétablir une connexion Supabase disposant d'un accès lecture seule au projet FINANCE, sans partager de mot de passe, clé API ou secret dans le chat.

## Conditions avant tout service financier réel
Aucun paiement, dépôt, retrait, transfert ou portefeuille réel ne doit être activé avant :
1. autorisations applicables par juridiction;
2. contrats et partenaires agréés;
3. KYC/KYB, AML et traitement des réclamations;
4. tests indépendants de sécurité et de charge;
5. rapprochement indépendant et reprise après incident;
6. preuves de conformité, revue et approbation formelles.

## Limites
Aucun audit actuel de la base FINANCE n'a été possible faute d'accès. Aucun test d'intrusion, test complet du grand livre, test de restauration, test WCAG ou appel de paiement réel n'a été effectué. Aucune conformité ou autorisation financière n'est revendiquée.
