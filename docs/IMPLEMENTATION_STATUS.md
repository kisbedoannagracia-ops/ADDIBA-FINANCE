# État d'avancement — ADDIBA FINANCE

## Réalisé et vérifié
- Projet Supabase dédié : `rmowhbhemspyrgyonwag`.
- Schémas séparés pour identité, finance, paiements, conformité et audit.
- 22 tables métier de base vérifiées avec RLS activée (23 relations au total, vues comprises).
- Grand livre en partie double et règles d'immutabilité des écritures validées.
- Création du profil et de l'identifiant ADDIBA à l'inscription Auth.
- Portail responsive : inscription, connexion, déconnexion, récupération du mot de passe.
- Fonction Edge `finance-api`, version 5, JWT obligatoire.
- Fonction SQL `request_internal_transfer` réservée à `service_role`; le rôle `authenticated` ne peut pas l'appeler directement.
- API : profil/ADDIBA ID, liste des devises actives, portefeuilles et soldes, demande d'ouverture, historique des demandes de transfert et création d'une demande de transfert.
- Demande d'ouverture atomique avec portefeuille en attente et compte comptable associé.
- Demande de transfert vérifiant propriétaire, état des portefeuilles, devise active, comptes comptables et solde disponible; clé d'idempotence et journal d'audit.
- L'API refuse les devises non activées.
- Le portail n'autorise pas l'ouverture d'un portefeuille tant qu'aucune devise n'est activée et affiche l'historique des demandes.
- Aucun secret privilégié dans le navigateur.

## Contrôles récents
- Edge Function `finance-api` : ACTIVE, version 5, vérification JWT activée.
- Contrôles Supabase Security/Performance/Health : terminés, aucun avertissement signalé au dernier passage.
- Vérification SQL : 22 tables avec RLS, 0 devise active, 0 portefeuille, 0 demande de transfert; RPC de transfert non exécutable par `authenticated` et exécutable par `service_role`.
- Devises configurées : XOF, EUR, GBP, GHS, NGN, USD; toutes désactivées au dernier contrôle.
- Aucun portefeuille, transfert ou paiement réel créé lors de ces modifications.

## Limites importantes
- La demande de transfert n'exécute pas de débit/crédit : elle crée seulement une demande en attente.
- Aucun traitement des écritures comptables de transfert n'est encore activé.
- Les demandes de portefeuille nécessitent encore un circuit d'approbation administrative.
- Les parcours doivent être testés avec des comptes utilisateurs réels avant ouverture publique.
- MFA, KYC/KYB, contrôles antifraude, limites et revue indépendante restent à finaliser.
- Aucun connecteur Mobile Money ou bancaire n'est encore contractualisé ou intégré.
- Aucun dépôt, retrait, encaissement ou transfert d'argent réel n'est disponible.
- L'absence d'avertissement Advisor ne vaut pas certification de sécurité.
- Le traitement de fonds réels exige les autorisations applicables, des partenaires agréés, des contrats, la conformité opérationnelle et des audits indépendants.

## Prochaines étapes
1. Tester inscription, confirmation e-mail, connexion et récupération de compte.
2. Ajouter un workflow d'approbation à double contrôle pour les portefeuilles.
3. Ajouter les contrôles de conformité, plafonds et surveillance.
4. Construire l'espace marchand et le portail FINANCE CONNECT.
5. Préparer les intégrations partenaires et les procédures de rapprochement.
6. Développer l'application mobile et les tests de sécurité.
