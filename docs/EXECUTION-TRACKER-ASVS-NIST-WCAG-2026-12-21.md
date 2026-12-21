# Registre d'exécution — sécurité, risques et accessibilité

**Référentiels cibles :**
- OWASP ASVS 5.0.0 (version stable publiée le 30 mai 2025).
- NIST Cybersecurity Framework 2.0.
- WCAG 2.2 niveau AA.

**Statut global : EN COURS — aucune déclaration de conformité.**

## Gouvernance et preuve (NIST CSF 2.0)

| Fonction | Application attendue dans ADDIBA GLOBAL TRUST & COMPLIANCE | Preuve à conserver |
|---|---|---|
| Govern | Rôles, politiques, tolérance au risque, fournisseurs et décisions de sécurité | Décisions datées, propriétaires, approbations |
| Identify | Inventaire des applications, données, flux, actifs, dépendances et risques | Inventaire, cartographie, registre des risques |
| Protect | Authentification, MFA, permissions, chiffrement, sauvegardes, formation | Tests, configurations vérifiées, preuves de contrôle |
| Detect | Journaux, alertes, détection d'abus, surveillance des API et fonctions IA | Journaux expurgés, alertes et résultats |
| Respond | Qualification, confinement, notification et gestion des incidents | Tickets, chronologie, décisions et exercices |
| Recover | Restauration, continuité, reprise et leçons apprises | Tests de sauvegarde/restauration, rapports d'exercice |

Les six fonctions sont continues et complémentaires ; elles s'appliquent aussi aux environnements cloud, mobiles et IA.

## Vérification technique (OWASP ASVS 5.0.0)

Les exigences applicables doivent être extraites du catalogue officiel versionné et rattachées à chaque fonctionnalité : identité/authentification, sessions, autorisations, validation des entrées, cryptographie, protection des données, communications, logique métier, fichiers, API, configuration et journalisation.

Chaque ligne de contrôle doit porter : identifiant ASVS exact, composant, niveau retenu et justification, méthode de test, résultat, preuve, date, responsable, écart et correction. Les contrôles non testés restent NON VÉRIFIÉS.

## Accessibilité (WCAG 2.2 AA)

Le contrôle automatisé axe est ajouté dans le workflow accessibility-wcag22.yml pour la page d'accueil publiée. Il couvre les règles WCAG 2.0/2.1/2.2 A et AA prises en charge par axe. Il ne couvre pas à lui seul toutes les exigences ni tous les états authentifiés.

Revue manuelle encore nécessaire : parcours clavier complet, ordre et visibilité du focus, zoom/reflow, contraste dans les états, messages d'erreur, formulaires, taille des cibles, authentification, lecteur d'écran/TalkBack et parcours mobile.

## État d'exécution au 21 décembre 2026

- [ ] Inventaire complet des écrans, rôles, endpoints, RPC, Edge Functions et flux de données.
- [ ] Matrice ASVS exhaustive avec identifiants exacts et justification des niveaux.
- [ ] Tests dynamiques authentification/session/MFA/autorisation et isolation multi-comptes.
- [ ] Vérification des API, limites de débit, téléversements, secrets et journaux.
- [ ] Tests RLS, RPC et privilèges dans un environnement isolé.
- [ ] Tests WCAG automatisés sur toutes les pages et états.
- [ ] Revue WCAG manuelle avec clavier et TalkBack.
- [ ] Exercices NIST de réponse et de reprise.
- [ ] Retests et preuves attachées à chaque correction.

## Règles de preuve et de livraison

- Un contrôle statique réussi ne prouve pas la sécurité runtime.
- Un scan axe réussi ne prouve pas la conformité WCAG 2.2 AA complète.
- Une matrice ou un document ne prouve pas l'implémentation.
- Aucun secret ne doit être copié dans les preuves ou tickets.
- Aucun changement de production Supabase, migration, activation de paiement réel, fusion ou déploiement sans revue et validation explicites.
- Préserver le travail de Jules, l'interface, les couleurs et les parcours qui ne nécessitent pas de correction démontrée.

## Premières preuves exécutées — 21 décembre 2026

- Test de non-régression auth sur la branche isolée : RÉUSSI. Il vérifie l'absence du password grant direct et de l'écriture manuelle de jetons dans index.html, et la présence du flux Supabase Auth et MFA.
- Scan axe-core 4.14.1 de la page d'accueil : ÉCHEC, 7 occurrences de contraste insuffisant. Rapport archivé dans l'artefact CI. Issue #60.
- La branche isolée retire uniquement le bloc de secours REST/password-grant ; aucune fusion ni publication.
- Les tests runtime de connexion, MFA/AAL2, expiration de session et rôles restent NON VÉRIFIÉS.
- Aucune correction de couleur ou d'interface n'a été appliquée.
