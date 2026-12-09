# État d'avancement — ADDIBA FINANCE

## Réalisé et vérifié
- Projet Supabase dédié : `rmowhbhemspyrgyonwag`.
- Schémas séparés pour identité, finance, paiements, conformité et audit.
- 22 tables métier de base avec RLS activée (23 relations au total, vues comprises).
- Grand livre en partie double et règles d'immutabilité des écritures validées.
- Création du profil et de l'identifiant ADDIBA à l'inscription Auth.
- Portail responsive : inscription, connexion, déconnexion et récupération du mot de passe.
- Fonction Edge `finance-api`, version 6, JWT obligatoire.
- API : profil/ADDIBA ID, devises actives, portefeuilles et soldes, demandes de portefeuille, historique et demande de transfert, état KYC/KYB, demande KYC et inscription d'entreprise.
- Demande de portefeuille atomique avec compte comptable associé, soumise à approbation.
- Demande de transfert avec contrôle du propriétaire, état des portefeuilles, devise active, comptes, solde disponible, idempotence et audit. Elle ne poste aucun débit/crédit.
- Demandes KYC et KYB créées dans des transactions SQL atomiques et journalisées.
- Index uniques partiels empêchant plusieurs demandes ouvertes de même type pour le même utilisateur/entreprise.
- Fonctions KYC/KYB non exécutables par `authenticated` ou `anon`; exécution réservée à `service_role` via l'API authentifiée.
- Espace personnel : affichage de l'identité, des portefeuilles, de l'historique, dépôt d'une demande KYC et demande d'enregistrement d'entreprise.
- Les statuts de vérification restent sous contrôle serveur; les utilisateurs ne peuvent pas s'auto-déclarer vérifiés.
- Aucun secret privilégié dans le navigateur.

## Contrôles récents
- Edge Function `finance-api` : ACTIVE, version 6, vérification JWT activée.
- Contrôles Supabase Security/Performance/Health : terminés, aucun avertissement signalé au dernier passage.
- 2 index uniques de conformité présents.
- Fonctions KYC/KYB exécutables uniquement par `service_role`, pas par `authenticated`.
- 0 devise active et 0 portefeuille au dernier contrôle.
- Aucun portefeuille, transfert ou paiement réel créé pendant ces changements.

## Limites importantes
- Une demande KYC/KYB n'est pas une vérification d'identité achevée; l'examen documentaire et la décision d'un agent habilité restent à construire.
- Les demandes de portefeuille nécessitent un workflow d'approbation administrative avec séparation des tâches.
- Les demandes de transfert ne débitent ni ne créditent les comptes; aucun moteur d'exécution comptable n'est activé.
- Aucun connecteur Mobile Money ou bancaire n'est contractualisé ou intégré.
- Aucun dépôt, retrait, encaissement ou transfert d'argent réel n'est disponible.
- MFA, antifraude, limites approuvées, rapprochement, supervision, audits indépendants et tests utilisateurs restent requis.
- L'absence d'avertissement Advisor ne vaut pas certification de sécurité.
- Le traitement de fonds réels exige les autorisations applicables, des partenaires agréés, des contrats, la conformité opérationnelle et des audits indépendants.

## Prochaines étapes
1. Tester le parcours d'inscription et les demandes avec un vrai compte utilisateur.
2. Construire une console d'administration séparée avec MFA et double approbation.
3. Construire les processus documentaires KYC/KYB et les règles de conservation.
4. Construire les outils commerçants et FINANCE CONNECT.
5. Concevoir les adaptateurs de prestataires en environnement partenaire, sans clés ni transactions réelles avant contrat.
6. Préparer rapprochement, supervision, tests indépendants et application mobile.
