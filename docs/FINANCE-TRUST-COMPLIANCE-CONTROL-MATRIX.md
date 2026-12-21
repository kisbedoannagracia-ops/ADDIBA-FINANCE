# ADDIBA FINANCE — matrice opérationnelle de contrôles TRUST & COMPLIANCE

**Référentiels obligatoires de travail :** OWASP ASVS 5.0.0, NIST CSF 2.0, WCAG 2.2 niveau AA.  
**État initial :** matrice créée ; seuls les constats explicitement documentés dans le rapport de base du 21 décembre 2026 sont vérifiés. Tous les autres contrôles restent non évalués.  
**Périmètre :** identité, portefeuille, ledger, transferts, paiements, API CONNECT, KYC/AML, rapprochement, audit et interfaces.

## Règles de preuve et de statut

Statuts : **NON ÉVALUÉ**, **RÉUSSI (preuve)**, **ÉCHEC**, **BLOQUÉ**, **NON APPLICABLE (justification approuvée)**. Toute preuve doit être datée, expurgée, attribuée et protégée. Une alerte de scanner ne démontre pas à elle seule une exposition exploitable.

## Matrice de contrôle

| ID | Référence | Domaine | Vérification attendue | Preuve minimale |
|---|---|---|---|---|
| FIN-SEC-01 | ASVS 5.0.0 | Authentification | Connexion, récupération, vérification d'identité, résistance aux tentatives | Tests synthétiques |
| FIN-SEC-02 | ASVS 5.0.0 | Sessions/AAL | Expiration, révocation, élévation d'assurance et MFA des actions sensibles | Tests de session et d'autorisation |
| FIN-SEC-03 | ASVS 5.0.0 | Autorisations | Contrôle serveur par rôle, ressource, entreprise et action | Tests négatifs |
| FIN-SEC-04 | ASVS 5.0.0 | RLS/isolation | Deux utilisateurs/deux entreprises ; refus d'accès croisé aux wallets, documents et opérations | Tests RLS inter-tenant |
| FIN-SEC-05 | ASVS 5.0.0 | API/CONNECT | Authentification par clé, scopes, rotation/révocation, débit, validation et anti-rejeu | Tests API et webhooks |
| FIN-SEC-06 | ASVS 5.0.0 | Secrets | Secrets côté serveur uniquement, rotation et absence dans logs/dépôt/client | Scan + revue |
| FIN-SEC-07 | ASVS 5.0.0 | Fichiers/KYC | Vérification du contenu réel, taille, type MIME, stockage privé, analyse malveillante et contrôle d'accès | Tests de fichiers synthétiques |
| FIN-SEC-08 | ASVS 5.0.0 | Ledger | Partie double, invariants, immutabilité, atomicité et concurrence | Tests transactionnels sandbox |
| FIN-SEC-09 | ASVS 5.0.0 | Idempotence | Déduplication, rejeu, transitions d'état et reprise après échec | Tests de rejeu sandbox |
| FIN-SEC-10 | ASVS 5.0.0 | Approbations | Séparation initiation/approbation, double contrôle et journal d'audit | Tests de rôles synthétiques |
| FIN-NIST-GOV | NIST CSF 2.0 | GOVERN | Responsabilités, risques, prestataires, juridictions et exceptions | Registre approuvé |
| FIN-NIST-ID | NIST CSF 2.0 | IDENTIFY | Inventaire des actifs, flux financiers, données, API et dépendances | Inventaire versionné |
| FIN-NIST-PR | NIST CSF 2.0 | PROTECT | Accès, protection des données, sauvegardes, sécurité des fournisseurs | Tests/configurations |
| FIN-NIST-DE | NIST CSF 2.0 | DETECT | Alertes sur accès privilégiés, anomalies, erreurs et événements financiers | Scénarios d'alerte |
| FIN-NIST-RS | NIST CSF 2.0 | RESPOND | Confinement, suspension contrôlée, investigation, communication et preuves | Exercice d'incident |
| FIN-NIST-RC | NIST CSF 2.0 | RECOVER | Restauration, rapprochement après reprise, continuité et retour d'expérience | Test de restauration |
| FIN-A11Y-01 | WCAG 2.2 AA | Perceptible | Contraste, alternatives, structure, reflow et informations non transmises par la couleur seule | Scan + revue |
| FIN-A11Y-02 | WCAG 2.2 AA | Opérable | Clavier, focus, cibles tactiles, délais et navigation mobile | Tests clavier/téléphone |
| FIN-A11Y-03 | WCAG 2.2 AA | Compréhensible | Libellés, instructions, erreurs, confirmation des opérations sensibles | Tests formulaires/parcours |
| FIN-A11Y-04 | WCAG 2.2 AA | Robuste | Sémantique et compatibilité avec lecteurs d'écran | Tests assistifs |

## Constats techniques déjà observés — FINANCE

Au contrôle en lecture seule du 21 décembre 2026 : 31 tables dans les cinq schémas attendus, RLS activée sur 31/31 ; 22 tables ont une policy et 9 n'en ont pas. Pour ces neuf tables, aucun privilège direct SELECT/INSERT/UPDATE/DELETE n'a été observé pour anon/authenticated. Cela ne couvre pas les chemins indirects via RPC, Edge Functions ou service_role. L'avertissement de protection contre les mots de passe compromis désactivée reste ouvert. 47 index sont signalés inutilisés : aucune suppression automatique ne doit être faite sans analyse. Voir `docs/FINANCE-LIVE-READONLY-BASELINE-2026-12-21.md`.

## Ordre d'exécution

1. Réconcilier et récupérer l'historique complet des migrations et la configuration locale.
2. Reconstituer les cinq schémas dans un environnement jetable, jamais sur production.
3. Exécuter pgTAP catalogue puis tests négatifs multi-utilisateurs/multi-entreprises.
4. Auditer RPC, fonctions Edge, clés API, scopes, limitation de débit, signatures et anti-rejeu des webhooks.
5. Tester ledger, idempotence, approbations, concurrence et rapprochement avec données fictives.
6. Vérifier les flux KYC avec fichiers synthétiques, sans documents réels.
7. Tester WCAG 2.2 AA automatiquement et manuellement sur mobile, clavier et lecteur d'écran.
8. Exercer NIST détection/réponse/récupération, dont restauration et rapprochement post-reprise.
9. Corriger dans des branches isolées ; toute fusion et tout déploiement restent soumis à approbation explicite.

## Garde-fous financiers et opérationnels

- Ne pas déclencher de transfert, paiement, collecte ou mouvement réel de fonds.
- Ne pas changer les politiques RLS, les fonctions Edge, les secrets, Auth ou le ledger sans analyse et validation distinctes.
- Ne pas créer de policy générique sur les tables internes simplement pour supprimer un avertissement.
- Ne pas activer les opérations réelles sans validations réglementaires, prestataires autorisés, contrôles KYC/AML, tests indépendants et autorisation formelle.
- Ne modifier aucune interface, couleur ou parcours dans le cadre de cette matrice.
- Cette matrice ne constitue ni une certification ni une autorisation réglementaire.
