# Architecture de référence — ADDIBA FINANCE

## 1. Principes directeurs

- **Séparation des produits :** ADDIBA et ADDIBA FINANCE restent deux applications distinctes. ADDIBA ID pourra fournir une identité de connexion commune, sans mutualiser les soldes, les transactions, les rôles métier ni les autorisations.
- **Architecture modulaire :** chaque domaine possède des interfaces explicites et peut évoluer indépendamment.
- **Sécurité par défaut :** refus par défaut, privilège minimal, validation côté serveur et journalisation des opérations sensibles.
- **Traçabilité financière :** aucune écriture comptable n'est supprimée ou modifiée silencieusement.
- **Progressivité réglementaire :** le prototype reste en simulation tant que les autorisations, contrats et partenaires requis ne sont pas validés.

## 2. Modules fonctionnels

1. **Identité et accès (ADDIBA ID)** — authentification, sessions, MFA à prévoir, gestion des appareils et fédération d'identité.
2. **Profils et organisations** — particuliers, commerçants, entreprises, représentants et rôles.
3. **Portefeuilles** — comptes par utilisateur/organisation et par devise. Les soldes affichés sont calculés à partir du grand livre, pas modifiés directement.
4. **Grand livre (Double-Entry Ledger)** — journal immuable, écritures équilibrées par devise, références uniques et idempotence.
5. **Paiements et transferts** — orchestration d'ordres, états explicites, limites et contrôles de risque.
6. **Connecteurs partenaires** — adaptateurs isolés pour banques et Mobile Money; aucun partenaire n'est considéré comme acquis.
7. **Conformité et risques** — KYC/KYB, filtrage, surveillance, limites, traitement des alertes et conservation des preuves selon les règles applicables.
8. **Rapprochement et règlement** — comparaison des événements internes avec les relevés partenaires.
9. **Notifications et support** — notifications sans divulguer de données sensibles.
10. **ADDIBA FINANCE CONNECT** — API et portail d'intégration pour partenaires approuvés.

## 3. Flux de paiement cible

1. Le client soumet un ordre authentifié.
2. Le serveur vérifie rôle, statut, limites, disponibilité et idempotency key.
3. Les contrôles de conformité et de risque sont exécutés.
4. L'orchestrateur demande l'exécution au connecteur partenaire autorisé.
5. À confirmation vérifiée, le service comptable poste une transaction équilibrée.
6. Le rapprochement compare ensuite les données du partenaire et le journal interne.
7. En cas d'incertitude, l'ordre passe en revue manuelle; il n'est jamais déclaré réussi sur la seule base du navigateur.

## 4. Grand livre — invariants obligatoires

- Chaque transaction postée contient au moins deux lignes.
- Pour chaque devise, la somme des débits égale la somme des crédits.
- Une transaction postée est immuable; une correction se fait par contre-écriture liée.
- Les montants sont stockés en unités mineures entières (ex. centimes), jamais en nombres flottants.
- Chaque ordre externe porte une clé d'idempotence unique.
- Une écriture ne mélange jamais des devises; les conversions sont représentées par des opérations distinctes et un taux documenté.
- Le solde est dérivé des écritures validées et contrôlé par rapprochement.

## 5. Déploiement cible

- Interface web/PWA.
- API serveur authentifiée.
- Services métier isolés par domaine.
- PostgreSQL avec contraintes, transactions SQL et politiques RLS si Supabase est retenu.
- Gestion des secrets côté serveur uniquement.
- Journaux d'audit, métriques, alertes, sauvegardes et procédure de reprise.

## 6. Décisions encore ouvertes

- Choix définitif du projet/base Supabase et stratégie de séparation des données.
- Pays de lancement, périmètre réglementaire et forme juridique.
- Prestataires KYC/KYB et partenaires bancaires/Mobile Money agréés.
- Politique de conservation, résidence et chiffrement des données.
- Modèle de frais, devises initiales, limites et procédures de réclamation.

Aucune migration de base de données ni connexion à un prestataire réel n'est activée dans cette première fondation.
