# ADDIBA GLOBAL TRUST & COMPLIANCE — exigences pour ADDIBA FINANCE

**Statut :** proposition documentaire — non implémentée, non auditée et non certifiée.  
**Date :** 21 décembre 2026  
**Périmètre :** ADDIBA FINANCE, ses API, ses composants d'identité, paiements, conformité, audit et intégrations.

## 1. Objectif et référentiels

Définir des exigences de sécurité et de contrôle adaptées à une plateforme financière, en complément des documents existants. Ce document ne modifie ni le code, ni les schémas, ni les interfaces, ni les paramètres Supabase.

Référentiels :
- **OWASP ASVS 5.0.0** : exigences de vérification de sécurité applicative, avec niveau à déterminer par analyse de risque.
- **NIST Cybersecurity Framework 2.0** : gouverner, identifier, protéger, détecter, répondre et rétablir.
- **WCAG 2.2** : cible de conception WCAG 2.2 AA, à vérifier avant toute déclaration d'accessibilité.

## 2. Garde-fous spécifiques à la finance

1. Ne pas activer de transfert, paiement, collecte ou mouvement réel de fonds dans le cadre de cette proposition.
2. Ne pas contourner les exigences d'autorisation, de conformité, d'identification, de prestataires agréés ou de validation réglementaire.
3. Ne jamais présenter un environnement de test comme un service financier opérationnel.
4. Ne pas modifier le ledger, les migrations, les politiques RLS, les fonctions RPC, les secrets ou les paramètres d'authentification sans analyse, tests et approbation séparés.
5. Toute opération financière future devra être traçable, autorisée, idempotente et rapprochable, avec séparation des tâches et mécanisme de gestion des incidents.
6. Les preuves d'audit et données KYC doivent être strictement protégées et accessibles uniquement aux rôles autorisés.

## 3. ADDIBA GLOBAL TRUST & COMPLIANCE

Le module central est une cible de conception, pas une fonctionnalité déjà présente. Il devra agréger les résultats de contrôles sans exposer les données personnelles, documents KYC, secrets ou détails d'exploitation sensibles.

### Registre de contrôles
Chaque contrôle doit avoir un identifiant, un référentiel, un périmètre, un niveau de risque, un propriétaire, une méthode, une fréquence, un résultat, une date, une preuve protégée et un historique de validation.

États autorisés : non évalué, conforme vérifié, écart constaté, bloqué, ou non applicable avec justification. Un contrôle non exécuté ne peut jamais être marqué conforme.

### Risques, vulnérabilités et incidents
Suivre gravité, exploitabilité, actifs affectés, impact potentiel sur les fonds et les clients, mesures compensatoires, responsable, délai de correction, validation et historique. Les incidents touchant des paiements ou des données personnelles doivent disposer d'une procédure d'escalade et de notification adaptée aux obligations applicables.

### Preuves et audit
- conserver des preuves minimisées, datées et à intégrité contrôlée ;
- limiter l'accès aux preuves KYC et aux journaux sensibles ;
- journaliser les consultations et modifications administratives ;
- séparer les preuves publiques de celles réservées aux auditeurs autorisés ;
- documenter toute exception, son approbateur et son expiration.

## 4. Contrôles techniques prioritaires

### Identité, sessions et privilèges
- authentification et récupération de compte sécurisées ;
- protection renforcée des actions administratives et financières ;
- vérification serveur des rôles, permissions et niveaux d'assurance ;
- révocation des sessions et revue périodique des accès ;
- séparation des comptes techniques, administrateurs et utilisateurs.

### RLS, API et isolation
- tests négatifs d'accès entre utilisateurs, entreprises et rôles ;
- vérification de chaque accès aux objets, transactions et documents ;
- politiques RLS cohérentes et fonctions privilégiées revues ;
- authentification, autorisation, limitation de débit et validation des entrées sur les API ;
- aucun secret dans le client, les journaux ou le dépôt.

### Ledger, paiements et rapprochement
Avant toute activation réelle, vérifier :
- écritures équilibrées en partie double et règles d'immutabilité ;
- idempotence et protection contre rejeu/doublons ;
- transitions d'état explicites et contrôlées ;
- rapprochement indépendant avec les prestataires ;
- limites, contrôles antifraude et gestion des erreurs ;
- audit des opérations et séparation entre initiation, approbation et rapprochement ;
- tests de concurrence, reprise et cohérence des soldes.

Ces exigences ne prouvent pas que ces contrôles sont déjà implémentés ou validés.

### KYC et données personnelles
- validation réelle du type de fichier et du contenu, pas seulement de l'extension ;
- analyse antivirus et stockage privé lorsque requis ;
- accès limité, chiffrement, durée de conservation et suppression contrôlée ;
- aucune exposition de documents ou métadonnées sensibles dans les rapports ;
- traçabilité des accès et des décisions de vérification.

### Résilience et supervision
- sauvegardes et tests de restauration ;
- surveillance des événements financiers et de sécurité ;
- alertes sur anomalies, erreurs répétées et accès privilégiés ;
- plan de réponse aux incidents et continuité d'activité ;
- revue des fournisseurs et dépendances.

### Accessibilité WCAG 2.2
Vérifier clavier, focus, structure sémantique, contrastes, zoom/reflow, libellés, erreurs, alternatives textuelles et compatibilité avec technologies d'assistance. Compléter les outils automatiques par des tests manuels.

## 5. Conditions préalables aux opérations réelles

Aucun mouvement réel de fonds ne doit être activé sur la base de cette documentation. Avant toute mise en service, exiger :
1. validation juridique et réglementaire dans chaque juridiction concernée ;
2. prestataires de paiement autorisés, contrats et environnements certifiés ;
3. tests indépendants de sécurité, autorisation, ledger, idempotence et rapprochement ;
4. tests de restauration, charge, concurrence et reprise ;
5. contrôles KYC/AML adaptés et procédures opérationnelles approuvées ;
6. surveillance, gestion d'incidents, support et responsabilité clairement attribués ;
7. approbation formelle de mise en production et plan de désactivation d'urgence.

## 6. Plan de travail proposé

- **Étape 0 — état des lieux :** actualiser les audits et vérifier les configurations réellement déployées.
- **Étape 1 — matrice de contrôles :** mapper ASVS 5.0.0, NIST CSF 2.0 et WCAG 2.2 aux composants finance.
- **Étape 2 — tests non destructifs :** vérifier RLS, permissions, API, journaux et configuration sans transaction réelle.
- **Étape 3 — remédiations isolées :** chaque changement dans une branche dédiée, avec tests et revue.
- **Étape 4 — module central :** concevoir ADDIBA GLOBAL TRUST & COMPLIANCE, ses rôles, son stockage de preuves et ses règles d'accès avant toute implémentation.
- **Étape 5 — validation indépendante :** faire vérifier les contrôles et ne publier que les résultats prouvés.

## 7. Critères d'acceptation de cette proposition

- aucun code, schéma, migration, secret ou paramètre n'est modifié ;
- aucun paiement ou transfert réel n'est déclenché ;
- aucun document KYC ou renseignement personnel n'est ajouté ;
- aucune conformité n'est revendiquée sans preuves ;
- toutes les modifications futures sont isolées et soumises à revue.

## 8. Sources de référence

- OWASP ASVS : https://owasp.org/www-project-application-security-verification-standard/
- NIST CSF 2.0 : https://www.nist.gov/cyberframework
- WCAG 2.2 : https://www.w3.org/TR/WCAG22/

Ce document est un cadre interne de travail. Il ne constitue ni une certification, ni une autorisation réglementaire, ni une preuve de fonctionnement financier.
