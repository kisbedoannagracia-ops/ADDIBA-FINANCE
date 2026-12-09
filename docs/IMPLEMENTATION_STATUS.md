# État d'avancement — ADDIBA FINANCE

## Réalisé
- Projet Supabase dédié : `rmowhbhemspyrgyonwag`.
- Schémas séparés identité, finance, paiements, conformité et audit.
- 23 tables métier et d'administration avec RLS activée au dernier inventaire.
- Grand livre en partie double et protections d'immuabilité.
- Inscription, connexion, déconnexion, récupération de mot de passe et ADDIBA ID.
- Edge Function `finance-api` version 7, JWT obligatoire.
- Portefeuilles personnels : demandes atomiques, statut en attente.
- Transferts : contrôles du propriétaire, état des portefeuilles, devise active, solde, idempotence et audit; aucune écriture de débit/crédit.
- KYC/KYB : demandes et inscriptions d'entreprises, anti-doublons, statuts contrôlés côté serveur.
- Table privée `identity.admin_members` avec rôles et états d'administration; RLS activée, accès direct client révoqué.
- File de revue administrative : dossiers KYC/KYB et demandes de portefeuille.
- Actions d'approbation/refus KYC/KYB et portefeuilles protégées par rôle serveur et journalisées.
- Demande de portefeuille marchand pour une entreprise vérifiée et une devise active.
- Portail : identité, portefeuilles, historique, KYC, enregistrement d'entreprise, espace marchand et console d'administration.
- Aucun secret privilégié dans le navigateur.

## Contrôles récents
- Edge Function `finance-api` : ACTIVE, version 7, JWT obligatoire.
- Supabase Security/Performance/Health Advisor : contrôles terminés, aucun avertissement signalé au dernier passage.
- Rôles administrateurs actifs : 0. Aucun compte n'a été promu automatiquement.
- Les RPC d'administration ne sont pas exécutables par `authenticated`; elles sont appelables uniquement par le serveur.
- Devises actives : 0. Portefeuilles : 0.
- Aucune transaction réelle exécutée.

## Limites et précautions
- Le premier workflow de revue administrative utilise un seul approbateur habilité par décision; la double approbation indépendante et le MFA administrateur restent à développer avant tout usage sensible en production.
- Aucun administrateur n'est encore habilité. La console doit donc refuser l'accès tant qu'un rôle n'est pas attribué de façon sécurisée.
- KYC/KYB ne comprend pas encore le dépôt sécurisé des documents, la revue humaine complète ni les règles de conservation.
- La demande de portefeuille marchand ne peut aboutir que si entreprise vérifiée et devise active.
- Les demandes de transfert ne débitent ni ne créditent de compte.
- Aucun prestataire Mobile Money ou bancaire n'est contractualisé ou connecté.
- Aucun dépôt, retrait, encaissement ou transfert d'argent réel n'est disponible.
- Audits indépendants, tests utilisateurs, supervision, antifraude et validations réglementaires restent requis.
- L'absence d'avertissement Advisor ne vaut pas certification de sécurité.

## Prochaines étapes
1. Définir les personnes habilitées et attribuer les rôles par une procédure contrôlée.
2. Ajouter MFA administrateur et double approbation indépendante.
3. Ajouter dépôt documentaire KYC/KYB et journal de revue.
4. Concevoir l'intégration partenaire et le rapprochement en environnement contractuel.
5. Terminer FINANCE CONNECT, supervision et application mobile.
