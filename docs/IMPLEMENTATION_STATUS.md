# État d'avancement — ADDIBA FINANCE

## Réalisé et déployé
- Projet Supabase dédié : `rmowhbhemspyrgyonwag`.
- Schémas séparés identité, finance, paiements, conformité et audit.
- 23 tables métier et d'administration de base avec RLS activée au dernier inventaire; les nouvelles tables de conformité, approbation et rapprochement ont également RLS activée et accès client révoqué.
- Grand livre en partie double et protections d'immuabilité.
- Inscription, connexion, déconnexion, récupération de mot de passe et ADDIBA ID.
- Edge Function `finance-api` version 12, JWT obligatoire.
- Portefeuilles personnels et marchands : demandes atomiques, statut soumis à vérification et approbation.
- Transferts : contrôles propriétaire, état portefeuille, devise, solde, idempotence et audit; aucune écriture débit/crédit exécutée.
- KYC/KYB : demandes, inscriptions d'entreprises, anti-doublons et statuts contrôlés côté serveur.
- Documents KYC/KYB : bucket Storage privé, liens d'envoi signés, formats PDF/JPEG/PNG, limite 8 Mo, confirmation et liens de lecture temporaires pour administrateurs habilités.
- Revue administrative avec MFA TOTP/AAL2.
- Double approbation distincte et identique pour dossiers KYC/KYB, documents et demandes de portefeuille.
- Journalisation des premières et secondes décisions.
- Espace utilisateur et console administrative mis à jour.
- Tables préparatoires pour rapprochement, alertes de risque, adaptateurs de prestataires et clients FINANCE CONNECT.

## Contrôles observés
- Edge Function `finance-api` : ACTIVE, version 12, vérification JWT activée.
- Supabase Security/Performance/Health Advisor : contrôles terminés, aucun avertissement au dernier passage.
- Bucket `addiba-kyc-private` : privé, 8 Mo, PDF/JPEG/PNG.
- Aucun administrateur actif au dernier contrôle; aucun compte n'a été promu automatiquement.
- Les fonctions de double approbation sont réservées au rôle serveur; les décisions API exigent AAL2 et rôle métier.
- Devises actives : 0; portefeuilles : 0 au dernier état mesuré.
- Aucun paiement ou transfert d'argent réel exécuté.

## Points restant obligatoires avant production
- Ajouter et tester la validation de contenu des fichiers (antivirus, détection de type réelle), chiffrement et règles de conservation/suppression conformes.
- Tester les flux de MFA et double approbation avec deux vrais comptes administrateurs distincts.
- Définir l'identité des administrateurs et leur attribuer les rôles par une procédure indépendante et vérifiable.
- Ajouter des tests automatisés, tests de pénétration et audit indépendant.
- Finaliser le rapprochement avec fichiers/relevés réels de prestataires, gestion des exceptions et procédures de clôture.
- Définir et valider les règles antifraude avec conformité; les tables d'alertes sont des fondations, pas un moteur antifraude certifié.
- FINANCE CONNECT : portail développeur, gestion des clés, scopes, quotas, révocation, journalisation, documentation et environnement d'essai restent à finaliser.
- Aucun connecteur Mobile Money ou bancaire n'est contractualisé ou actif. Il faut les contrats, identifiants et tests/certifications des prestataires.
- Préparer les autorisations et la conformité applicables au Burkina Faso, UEMOA/CEDEAO/AES et marchés visés, avec des professionnels compétents.
- Préparer l'application mobile, la supervision et la continuité d'activité.

## Traçabilité de base de données
Les changements récents ont été appliqués au projet Supabase par SQL direct. Ils doivent être retranscrits dans une migration SQL versionnée avant de pouvoir reconstruire le projet de manière reproductible. Ne pas prétendre qu'une migration versionnée a déjà été créée.

## Règle de mise en service
Aucune devise n'est activée et aucun flux de fonds réels n'est disponible tant que les autorisations, partenaires agréés, contrats, procédures opérationnelles et audits ne sont pas validés.
