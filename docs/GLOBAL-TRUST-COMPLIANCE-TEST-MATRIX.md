# ADDIBA FINANCE — Matrice d'exécution GLOBAL TRUST & COMPLIANCE

Version de travail : 21 décembre 2026. Registre de tests et de preuves, non une certification. Tous les contrôles commencent à NON TESTÉ jusqu'à preuve datée et reproductible.

## Référentiels et garde-fous
- OWASP ASVS 5.0.0 pour la sécurité applicative/API ; NIST CSF 2.0 pour gouvernance, prévention, détection, réponse et reprise ; W3C WCAG 2.2 niveau AA pour l'accessibilité.
- États : NON TESTÉ, À TESTER, ÉCHEC, CORRECTION EN COURS, RÉUSSI AVEC PREUVE, NON APPLICABLE (JUSTIFIÉ).
- Aucun argent réel encaissé, conservé ou transféré dans les tests : sandbox et données fictives uniquement.
- Aucun changement de solde, journal, clé API ou paramètre de production pour simuler un test.
- Aucun secret, mot de passe, code TOTP, PIN Mobile Money ou document KYC réel dans les preuves.
- Aucune conformité réglementaire, agrément, certification PCI DSS ou conformité ASVS complète n'est revendiquée.
- Toute modification reste en branche/PR et nécessite approbation avant fusion.

## 1. Périmètre
Portail web et ADDIBA ID ; Supabase Auth ; schémas identity, finance, payments, compliance et audit ; RLS, fonctions SQL/RPC et Edge Functions ; wallets, devises, ledger, journaux, postings et idempotence ; Finance Connect API, clés, scopes et quotas ; prestataires, webhooks et rapprochement ; KYC/KYB, documents, approbations et MFA/AAL2 ; Assistant IA ; stockage privé, logs et sauvegardes.

## 2. Matrice OWASP ASVS 5.0.0

| ID | Contrôle à exécuter | Preuve attendue | État |
|---|---|---|---|
| F-01 | Cartographier données, flux de fonds, prestataires et frontières de confiance | Diagramme de flux | NON TESTÉ |
| F-02 | Tester inscription, confirmation, connexion, récupération, déconnexion et révocation | Tests Auth positifs/négatifs | NON TESTÉ |
| F-03 | Vérifier AAL1/AAL2 et MFA sur chaque action administrative sensible | Refus AAL1 et succès AAL2 | NON TESTÉ |
| F-04 | Vérifier approbation par deux personnes distinctes et interdiction d'auto-approbation | Tests multi-admin fictifs | NON TESTÉ |
| F-05 | Tester autorisation serveur par utilisateur, rôle, entreprise, wallet, dossier et API | Matrice d'accès et 401/403 | NON TESTÉ |
| F-06 | Tester RLS sur tables métier et accès directs | Résultats SQL/API par rôle | NON TESTÉ |
| F-07 | Revoir SECURITY DEFINER, search_path, EXECUTE, grants et paramètres | Revue SQL + tests négatifs | NON TESTÉ |
| F-08 | Vérifier débits = crédits, immutabilité des journaux validés et traçabilité | Tests comptables sandbox | NON TESTÉ |
| F-09 | Tester idempotence, rejeu, concurrence et doublons | Tests simultanés | NON TESTÉ |
| F-10 | Vérifier montants, devises, précision, arrondis et limites numériques | Tests limites | NON TESTÉ |
| F-11 | Vérifier qu'aucun débit/crédit n'est possible sans autorisation et événement prestataire vérifié | Tests d'abus sandbox | NON TESTÉ |
| F-12 | Finance Connect : hash des clés, scopes, révocation, expiration et quotas | Tests clés fictives | NON TESTÉ |
| F-13 | Webhooks : signature, horodatage, anti-rejeu et idempotence | Tests signature invalide/ancienne/dupliquée | NON TESTÉ |
| F-14 | KYC/KYB : stockage privé, consentement, rétention, validation réelle du fichier | Tests d'accès et fichiers | NON TESTÉ |
| F-15 | Vérifier antivirus/analyse de contenu pour les pièces KYC | Rapport d'analyse | NON TESTÉ |
| F-16 | Scanner secrets, dépendances, historique Git, logs et erreurs | Rapports expurgés | NON TESTÉ |
| F-17 | Vérifier HTTPS, CORS, CSP, HSTS, XSS et injections | Tests HTTP/sécurité | NON TESTÉ |
| F-18 | Tester limitation de débit, anomalies et alertes de fraude | Exercice contrôlé | NON TESTÉ |
| F-19 | Tester Assistant IA : authentification, isolation des données, injection de prompt et quotas | Tests adversariaux fictifs | NON TESTÉ |
| F-20 | Tester sauvegardes, restauration, migrations et continuité | Procès-verbal isolé | NON TESTÉ |

## 3. Contrôles financiers et réglementaires

| Domaine | Vérification avant activation réelle | État |
|---|---|---|
| Autorisations | Analyse juridique par pays et agréments/autorisations requis | NON VALIDÉ |
| Partenaires | Contrats avec banques, établissements de paiement et opérateurs agréés | NON VALIDÉ |
| KYC/KYB | Procédures approuvées et contrôles identité/entreprise | NON TESTÉ |
| AML/CFT | Obligations locales, surveillance, escalade et déclarations applicables | NON VALIDÉ |
| Ledger | Règles comptables, rapprochement et clôture | NON TESTÉ |
| Fonds clients | Ségrégation/protection selon cadre juridique applicable | NON VALIDÉ |
| Réclamations | Support, contestations, remboursements et traçabilité | NON TESTÉ |
| Sécurité indépendante | Audit externe, pentest et correction des défauts critiques/élevés | NON TESTÉ |
| Continuité | RTO/RPO, sauvegardes et exercice de reprise | NON TESTÉ |

Une interface ou un endpoint fonctionnel ne constitue jamais une autorisation d'exécuter un service financier réel.

## 4. Matrice NIST CSF 2.0

| Fonction | Activités | Preuve | État |
|---|---|---|---|
| GOVERN | Gouvernance, risques, responsabilités, tiers, exigences par pays | Registre des risques approuvé | À TESTER |
| IDENTIFY | Inventaire actifs, données KYC, flux, dépendances, prestataires et menaces | Cartographie/classification | À TESTER |
| PROTECT | MFA/AAL2, moindre privilège, chiffrement, secrets, sauvegardes | Tests et configurations | À TESTER |
| DETECT | Détecter accès anormaux, abus API, anomalies ledger, webhooks et changements admin | Alertes simulées | À TESTER |
| RESPOND | Contenir, préserver preuves, évaluer impact client et obligations de notification | Exercice documenté | À TESTER |
| RECOVER | Restaurer, vérifier cohérence comptable et informer les parties | Exercice de reprise | À TESTER |

### Procédure d'incident financier
1. Déclarer l'incident, attribuer un identifiant et un responsable.
2. Déterminer s'il concerne identité, KYC, API, prestataire, ledger ou flux financier.
3. Contenir selon procédure : révoquer clé/session compromise, isoler intégration ou suspendre un traitement si nécessaire.
4. Préserver événements, horodatages et identifiants de corrélation sans modifier le ledger.
5. Identifier les utilisateurs concernés sans divulguer leurs données.
6. Évaluer les obligations de notification avec les responsables compétents.
7. Corriger, vérifier l'intégrité des écritures et rapprocher les opérations.
8. Restaurer si nécessaire, valider les contrôles et documenter le retour au service.
9. Produire un rapport post-incident et suivre les actions correctives.

Exercices sandbox : clé Finance Connect compromise, webhook rejoué, doublon de transfert, accès KYC non autorisé et indisponibilité prestataire.

## 5. Matrice WCAG 2.2 niveau AA

| Critère | Test concret | Preuve | État |
|---|---|---|---|
| 1.1.1 | Alternatives textuelles pour logos, icônes et images | DOM + lecteur d'écran | NON TESTÉ |
| 1.3.1 | Titres, tableaux de soldes, labels et relations sémantiques | Inspection DOM | NON TESTÉ |
| 1.3.4 | Portrait et paysage | Test téléphone | NON TESTÉ |
| 1.4.3 | Contraste texte normal ≥ 4,5:1 ; grand texte ≥ 3:1 | Rapport contraste | NON TESTÉ |
| 1.4.4 | Zoom 200 % sans perte | Test navigateur | NON TESTÉ |
| 1.4.10 | Redistribution à 320 CSS px sans défilement injustifié | Test responsive | NON TESTÉ |
| 1.4.11 | Contraste composants/états ≥ 3:1 lorsque requis | Mesures | NON TESTÉ |
| 1.4.12 | Espacement du texte sans chevauchement | Test navigateur | NON TESTÉ |
| 2.1.1 | Toutes les fonctions utilisables au clavier | Parcours clavier | NON TESTÉ |
| 2.1.2 | Aucun piège clavier dans menus et modales | Parcours clavier | NON TESTÉ |
| 2.4.3 | Ordre logique du focus | Parcours clavier | NON TESTÉ |
| 2.4.7 | Focus visible | Captures | NON TESTÉ |
| 2.4.11 | Focus non entièrement masqué | Test petit écran | NON TESTÉ |
| 2.5.3 | Nom accessible contient le libellé visible | Lecteur d'écran | NON TESTÉ |
| 2.5.8 | Cibles ≥ 24×24 CSS px ou exception | Mesures DOM | NON TESTÉ |
| 3.3.1 | Erreurs de formulaire identifiées en texte | Tests formulaires | NON TESTÉ |
| 3.3.2 | Labels et consignes pour montant, devise, bénéficiaire et KYC | Inspection DOM | NON TESTÉ |
| 3.3.3 | Suggestions de correction sans exposer de données sensibles | Tests | NON TESTÉ |
| 3.3.8 | Authentification accessible | Tests Auth | NON TESTÉ |
| 4.1.2 | Nom, rôle, valeur et état annoncés | NVDA/TalkBack | NON TESTÉ |
| 4.1.3 | Messages de statut annoncés | Lecteur d'écran | NON TESTÉ |

Préserver la palette existante. Toute correction de contraste doit être locale, proposée et approuvée. Les scans automatisés seuls ne suffisent pas.

## 6. Tests sandbox de sécurité et de cohérence
- L'utilisateur A ne lit ni ne modifie wallets, documents ou opérations de B.
- Le rôle consultation ne peut initier aucune opération.
- Un opérateur ne peut s'attribuer un rôle ni approuver sa propre demande.
- Une session AAL1 ne peut exécuter une action exigeant AAL2.
- Une double approbation exige deux identités distinctes.
- Un webhook invalide, ancien ou rejoué ne modifie jamais le statut.
- Une clé d'idempotence répétée ne crée pas un second effet.
- Les écritures validées restent immuables ; les corrections passent par une écriture compensatrice autorisée.
- Une devise inactive ne permet aucune opération.
- Aucun statut payé sans confirmation vérifiée du prestataire ; un timeout n'est jamais un succès.
- Les logs ne contiennent ni PIN, code MFA, clé API en clair ou document KYC.

## 7. Preuves et critères de sortie
Chaque preuve contient ID, version testée, environnement sandbox, date UTC, rôle fictif, préconditions, étapes, résultat attendu/obtenu, capture/log expurgé, statut, gravité, responsable et retest.

Avant toute activation réelle : autorisations et analyse juridique confirmées ; contrats et partenaires agréés validés ; KYC/AML validés ; tests RLS, ledger, idempotence, webhooks et rapprochement réussis ; MFA/AAL2 et double approbation testées ; WCAG 2.2 AA vérifié ; audit indépendant et continuité testés ; approbation explicite des responsables.

**État global : EN COURS. Aucun agrément, conformité réglementaire, conformité ASVS, NIST CSF ou WCAG 2.2 AA n'est revendiqué.**
