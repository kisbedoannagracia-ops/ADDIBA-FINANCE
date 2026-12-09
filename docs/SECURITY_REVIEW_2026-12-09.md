# Revue technique — 9 décembre 2026

## Périmètre vérifié
Projet Supabase : `rmowhbhemspyrgyonwag`.

- Edge Function `finance-api` : version 12 signalée active lors du contrôle.
- Contrôle JWT obligatoire, selon la configuration consultée.
- Tables des schémas métier `identity`, `finance`, `payments`, `compliance` et `audit` : RLS activée.
- Les tables sans politique RLS explicite restent fermées aux rôles ordinaires. Ne pas ajouter de politiques génériques sans analyse du modèle d'autorisation.
- 18 index couvrant des clés étrangères ont été ajoutés par la migration Supabase `add_foreign_key_supporting_indexes`.
- Vérification SQL après migration : aucune clé étrangère métier inspectée ne reste sans index couvrant.
- Supabase Advisors : contrôles Security, Performance et Health terminés; aucun avertissement de niveau warning retourné lors de ce contrôle.

## Tables toujours en refus par défaut
Les tables suivantes n'ont aucune politique RLS explicite et restent donc inaccessibles via les rôles ordinaires jusqu'à la définition de règles métier adaptées :
- `compliance.documents`
- `compliance.risk_alerts`
- `identity.admin_decision_approvals`
- `identity.admin_members`
- `payments.connect_api_events`
- `payments.connect_clients`
- `payments.provider_adapter_configs`
- `payments.reconciliation_batches`
- `payments.reconciliation_items`

Ce refus par défaut est intentionnel et ne doit pas être remplacé par une politique large du type « tout utilisateur authentifié peut tout lire ».

## Conditions avant ouverture fonctionnelle
1. Définir les politiques par rôle et par propriétaire, après revue des appels Edge Function.
2. Tester l'isolation entre deux utilisateurs, deux entreprises et deux administrateurs.
3. Vérifier MFA/AAL2, révocation de session et séparation des tâches.
4. Tester les webhooks signés, anti-rejeu, idempotence et rapprochement.
5. Mettre en place les migrations SQL versionnées et vérifier qu'elles reproduisent le schéma existant.
6. Réaliser audit indépendant, tests d'intrusion, sauvegarde/restauration et plan de réponse aux incidents.
7. Obtenir les validations réglementaires et les contrats avec prestataires agréés avant toute opération sur fonds réels.

## Limites de ce contrôle
Ce rapport n'est ni une certification de sécurité, ni un audit réglementaire, ni une preuve de disponibilité des paiements réels. Aucune devise, aucun portefeuille client ni paiement réel n'a été activé par cette revue.
