# Exécution sécurité — ADDIBA FINANCE

**Branche isolée :** `security/asvs-wcag-execution-20261221`  
**Base :** `main` observée le 21 décembre 2026.  
**Statut :** correction préparée, non fusionnée et non publiée.

## Correction technique préparée

- Retrait du seul bloc de connexion de secours qui utilisait directement `grant_type=password` et persistait les jetons manuellement dans `localStorage`.
- Conservation du flux principal `supabase.auth.signInWithPassword` et des contrôles MFA/AAL2 déjà présents.
- Aucun changement de style, couleur, structure visuelle ou logique métier hors du bloc de secours.

## Tests de non-régression ajoutés

`node scripts/security-auth-regression.mjs` vérifie :

- absence de password grant direct dans `index.html` ;
- absence d'écriture manuelle d'une session Auth dans `localStorage` ;
- absence des anciens identifiants du mécanisme de secours ;
- présence du flux principal Supabase Auth ;
- présence des contrôles MFA.

Workflow : `.github/workflows/security-regression.yml`.

## Limites

Le test statique ne prouve pas le bon fonctionnement réel de la connexion. Restent à effectuer dans un environnement de test : connexion, MFA/TOTP, niveau AAL2, déconnexion, expiration/renouvellement de session, accès selon les rôles et parcours administratifs. Aucun test n'a été réalisé avec un compte réel dans cette étape.

## Garde-fous

Aucune modification Supabase, aucun secret lu, aucune migration, aucune opération financière, aucune fusion et aucun déploiement. La correction doit être revue et testée avant toute publication.
