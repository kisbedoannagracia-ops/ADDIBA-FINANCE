# Feuille de route ADDIBA FINANCE

## Lot 1 — Fondations et identité (en cours)
- Dépôt GitHub privé distinct.
- Projet Supabase distinct.
- Schémas métier identity, finance, payments, compliance et audit.
- Grand livre à partie double et contrôles d'intégrité.
- ADDIBA ID généré côté serveur à la création d'un compte.
- Portail web responsive avec inscription, connexion, déconnexion et récupération de mot de passe.

## Lot 2 — Sécurité et comptes
- Vérifier les parcours Auth et les e-mails sur appareils réels.
- Définir et tester les politiques RLS par rôle et par ressource.
- Ajouter MFA, gestion des sessions et alertes de sécurité.
- Terminer les profils particuliers et entreprises, KYC/KYB et rôles.
- Créer le processus d'ouverture de portefeuille avec approbation.

## Lot 3 — Services financiers internes
- API serveur d'ouverture et de gestion de portefeuilles.
- Calcul de soldes à partir du grand livre.
- Transferts internes soumis aux contrôles, limites, idempotence et validation.
- Remboursements, litiges, frais et rapprochement.
- Tests comptables automatisés et audit indépendant.

## Lot 4 — Conformité et partenariats
- Déterminer la structure juridique et les pays de lancement.
- Obtenir les avis et autorisations réglementaires applicables.
- Sélectionner et contractualiser avec des partenaires agréés.
- Intégrer leurs API, webhooks signés, règlements et rapprochements.
- Mettre en place conformité, réclamations, lutte contre la fraude et reporting.

## Lot 5 — Pilote autorisé
- Tests en environnement de certification des prestataires.
- Audit indépendant, tests de charge, sécurité et continuité.
- Pilote limité avec plafonds et surveillance renforcée, uniquement après autorisations.
- Contrôle quotidien du rapprochement et traitement des incidents.

## Lot 6 — Extension
- UEMOA, CEDEAO, AES selon les cadres applicables, puis autres marchés.
- Multidevise, nouveaux connecteurs et ADDIBA FINANCE CONNECT.
- Applications mobiles et services entreprises.

Les lots peuvent être conçus en parallèle, mais les dépendances de sécurité, conformité et autorisation doivent être validées avant l'ouverture des opérations réelles.
