# Architecture de référence — ADDIBA FINANCE

## 1. Principes directeurs
- **Séparation des produits :** ADDIBA et ADDIBA FINANCE restent deux applications distinctes. Une fédération future via ADDIBA ID ne mutualisera jamais automatiquement soldes, transactions, rôles métier ou autorisations.
- **Architecture modulaire :** identité, portefeuilles, comptabilité, paiements, conformité, rapprochement et intégrations possèdent des frontières explicites.
- **Sécurité par défaut :** refus par défaut, privilège minimal, autorisation côté serveur et journalisation des opérations sensibles.
- **Traçabilité financière :** les écritures validées sont immuables; les corrections passent par des contre-écritures.
- **Pas de mode simulation dans le produit :** l'interface ne présente pas de faux soldes ni de fausses transactions. Les services qui nécessitent une autorisation ou un partenaire restent indisponibles jusqu'à validation formelle.

## 2. Modules
1. **ADDIBA ID et authentification** — comptes, confirmation e-mail, sessions, récupération, MFA à déployer, gestion des appareils.
2. **Profils et organisations** — particuliers, commerçants, entreprises, représentants et statuts de vérification.
3. **Portefeuilles** — comptes personnels et marchands, séparés par devise; soldes calculés depuis le grand livre.
4. **Grand livre en partie double** — journaux équilibrés par devise, écritures immuables, références uniques et idempotence.
5. **Transferts et paiements** — ordres, états explicites, limites, approbations et contrôles de risque.
6. **Connecteurs partenaires** — adaptateurs isolés pour banques et Mobile Money; aucun partenaire n'est réputé acquis.
7. **Conformité et risques** — KYC/KYB, filtrage, surveillance, limites, alertes et conservation des preuves.
8. **Rapprochement et règlement** — comparaison des événements internes avec les relevés des prestataires.
9. **Notifications et support** — notifications sans divulguer de données sensibles.
10. **ADDIBA FINANCE CONNECT** — API et portail pour entreprises et partenaires contractuellement autorisés.

## 3. Flux de paiement réel cible
1. Le client soumet un ordre authentifié.
2. Le serveur contrôle identité, statut, rôle, limites, disponibilité et clé d'idempotence.
3. Les contrôles de conformité et de risque sont exécutés.
4. L'orchestrateur transmet l'ordre à un prestataire agréé et contractuellement connecté.
5. La confirmation du prestataire est authentifiée et vérifiée côté serveur.
6. Le service comptable poste atomiquement les écritures équilibrées.
7. Le rapprochement compare les données du prestataire et le journal interne.
8. En cas d'incertitude, l'opération est mise en attente de revue; le navigateur ne peut jamais déclarer un paiement réussi.

## 4. Invariants du grand livre
- Chaque transaction validée contient au moins deux écritures.
- Pour chaque devise, total débits = total crédits.
- Une transaction validée est immuable; une correction est une contre-écriture liée.
- Les montants sont stockés en unités mineures entières, jamais en nombres flottants.
- Chaque ordre externe possède une clé d'idempotence.
- Une écriture ne mélange pas les devises; les conversions sont des opérations distinctes avec taux, source et date.
- Le solde est dérivé des écritures validées et rapproché des comptes partenaires.

## 5. Environnement technique
- Interface web responsive et PWA.
- Supabase Auth et PostgreSQL.
- Schémas privés séparés : identity, finance, payments, compliance, audit.
- RLS activée sur toutes les tables métier; refus explicite par défaut pour les tables sans politique métier.
- Clé publishable uniquement dans le navigateur; clés privilégiées exclusivement côté serveur.
- Fonctions serveur pour toute action financière, journalisation, alertes, sauvegardes et reprise.

## 6. Conditions préalables à l'argent réel
Aucune réception, conservation, émission ou transmission de fonds ne doit être ouverte avant les avis juridiques, autorisations applicables, contrats signés, partenaires agréés, procédures KYC/KYB/AML, gestion des réclamations, audit indépendant et tests opérationnels. La disponibilité de tables PostgreSQL ne constitue pas une autorisation financière.

## 7. Décisions à confirmer
- Pays de lancement et forme juridique porteuse.
- Régime réglementaire applicable et autorités compétentes.
- Prestataires KYC/KYB, banques et Mobile Money agréés.
- Devises et corridors autorisés au lancement.
- Politique de conservation, résidence et chiffrement des données.
- Modèle tarifaire, limites et procédures de réclamation.
