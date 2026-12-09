# État d'avancement — ADDIBA FINANCE

## Réalisé et vérifié
- Projet Supabase dédié : `rmowhbhemspyrgyonwag`.
- 23 relations métier (tables et vues) dans les schémas `identity`, `finance`, `payments`, `compliance` et `audit`.
- RLS activée sur toutes les tables métier de base vérifiées.
- Grand livre à partie double, garde-fous d'immuabilité des journaux validés et des écritures.
- Déclencheur Auth de création du profil et de l'identifiant ADDIBA.
- Portail responsive : inscription, connexion, déconnexion, réinitialisation du mot de passe.
- Fonction Edge `finance-api`, version 3, JWT obligatoire.
- API : profil/ADDIBA ID, devises, portefeuilles, demande d'ouverture et soumission d'une demande de transfert.
- Demande d'ouverture atomique : création du portefeuille en attente, compte comptable associé et demande d'ouverture dans une transaction SQL.
- Les écritures financières directes depuis le rôle `authenticated` ne sont pas autorisées.
- Le portail est connecté à l'API pour afficher le profil et les portefeuilles et soumettre une demande d'ouverture.
- Aucun secret service_role dans le navigateur.

## Vérifications du dernier contrôle
- Fonction Edge : ACTIVE, version 3, vérification JWT activée.
- Tables métier de base : toutes ont RLS activée.
- Security/performance/health advisor : aucun avertissement de sévérité warning lors du dernier contrôle.
- Comptes utilisateurs, portefeuilles et transferts : aucune donnée réelle présente au moment du contrôle.
- Devises configurées : XOF, EUR, GBP, GHS, NGN, USD; toutes désactivées. Aucune devise n'a été activée par défaut.

## En attente / non activé
- Test réel du parcours inscription/e-mail sur un appareil utilisateur.
- Revue des autorisations RLS par un auditeur indépendant.
- MFA, KYC/KYB et vérification documentaire.
- Processus d'approbation administrative des portefeuilles.
- Tests complets de calcul de solde et de consultation des historiques.
- Exécution des transferts internes avec contrôle de fonds disponibles, écritures atomiques, plafonds et approbations.
- Connecteurs bancaires et Mobile Money, webhooks et rapprochements.
- Espace commerçant, API FINANCE CONNECT et application mobile.
- Supervision, gestion des incidents, audit indépendant et validation réglementaire.

## Limites de production
- Une demande de portefeuille est une demande en attente, pas un compte actif.
- Les devises restent désactivées; aucun portefeuille n'est activé automatiquement.
- Une demande de transfert ne débite ni ne crédite de compte.
- Aucun encaissement, retrait, transfert réel ou stockage de fonds n'est disponible.
- L'absence d'avertissement dans Advisor ne constitue pas une certification de sécurité.
- L'argent réel ne peut être traité qu'après les validations réglementaires applicables, les contrats avec des prestataires agréés, la conformité opérationnelle et les audits requis.
