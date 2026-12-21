# Plan opérationnel de validation — ADDIBA GLOBAL TRUST & COMPLIANCE

Date de référence : 2026-12-21

## Statut
Document de mise en œuvre et de preuve. Il ne constitue pas une déclaration de conformité. Chaque contrôle reste « non vérifié » tant qu'une preuve reproductible n'a pas été conservée.

## 1. OWASP ASVS 5.0.0 — contrôles techniques

Pour chaque route, endpoint, RPC, fonction Edge, table, vue et stockage, tenir une fiche comprenant : identifiant ASVS exact, actif concerné, menace, précondition, procédure, résultat, preuve expurgée, date, version testée, gravité et correctif.

Contrôles prioritaires :
- Authentification : inscription, connexion, récupération, révocation de session, expiration, réauthentification et MFA/AAL2 lorsqu'exigé.
- Autorisation : contrôle côté serveur sur chaque action ; rôles et permissions minimales ; protection contre IDOR/BOLA ; aucune confiance accordée aux métadonnées utilisateur modifiables.
- Isolation : tests croisés entre deux utilisateurs et deux entreprises synthétiques ; lecture, création, modification et suppression interdites hors périmètre.
- API/RPC/Edge Functions : validation stricte des entrées, limites de taille, contrôle d'accès, quotas, erreurs sans fuite d'information, CORS approprié, journalisation et protection contre rejeu si pertinent.
- Données et fichiers : RLS, droits SQL, vues, fonctions SECURITY DEFINER, validation réelle du type de fichier, limites de taille, quarantaine et analyse antimalware avant consultation.
- Secrets et chaîne logicielle : aucun secret dans le client, rotation documentée, dépendances verrouillées et analyse des vulnérabilités.
- Audit : événements de sécurité horodatés, identité de l'acteur, résultat, corrélation et protection contre altération ; aucune donnée sensible inutile dans les journaux.

Les tests d'autorisation et d'isolation doivent utiliser exclusivement une base jetable et des identités/données synthétiques. Ne jamais tester en écrivant dans la base de production.

## 2. NIST CSF 2.0 — procédures opérationnelles

### Govern
Désigner le responsable de chaque risque, définir les seuils de gravité, les personnes à prévenir, les fournisseurs critiques et les règles d'escalade. Maintenir un registre des risques et des exceptions acceptées.

### Identify
Tenir l'inventaire des applications, dépôts, environnements, données, comptes privilégiés, API, prestataires et dépendances. Classer les données et identifier les services essentiels.

### Protect
Appliquer le moindre privilège, la séparation des environnements, la gestion des secrets, les sauvegardes chiffrées, la revue des changements, la formation et les contrôles de sécurité avant livraison.

### Detect
Centraliser les journaux utiles, surveiller les échecs d'authentification, changements de privilèges, accès anormaux, erreurs API, alertes de dépendances et événements de stockage. Définir des seuils et une procédure de triage.

### Respond — procédure en cas d'incident
1. Déclarer l'incident, ouvrir un dossier horodaté et attribuer un identifiant.
2. Qualifier impact, périmètre, données concernées, gravité et risque pour les utilisateurs.
3. Préserver les preuves et journaux ; limiter l'accès au dossier.
4. Contenir : désactiver uniquement le composant ou identifiant compromis, révoquer les sessions/jetons concernés et appliquer les mesures de protection appropriées.
5. Éradiquer la cause, corriger et faire vérifier la correction par une personne distincte si possible.
6. Informer les responsables, prestataires et personnes concernées selon les obligations applicables ; ne pas retarder une notification obligatoire.
7. Documenter chronologie, décisions, preuves, communications et leçons apprises.

### Recover
Restaurer depuis une sauvegarde vérifiée dans un environnement contrôlé ; valider intégrité, accès et fonctionnement avant remise en service. Mesurer RTO/RPO, consigner les écarts et réaliser un retour d'expérience.

Exercices requis : simulation de compromission de compte, indisponibilité du service et restauration de sauvegarde. Enregistrer scénario, participants, résultats, temps réel, échecs et actions correctives.

## 3. WCAG 2.2 niveau AA — vérifications d'accessibilité

Automatiser axe-core sur chaque route principale dans un navigateur de test et conserver le rapport. Un scan automatisé ne remplace pas les vérifications manuelles.

Vérifications manuelles obligatoires :
- parcours complet au clavier, ordre de tabulation, focus visible et absence de piège clavier ;
- titres, régions, listes, tableaux et noms accessibles cohérents ;
- labels associés, instructions, erreurs annoncées et préservation des saisies ;
- contraste du texte et des composants, sans transmettre l'information par la couleur seule ;
- zoom et réorganisation à 200 %/400 % sans perte de contenu ni défilement bidimensionnel injustifié ;
- cibles tactiles conformes au critère 2.5.8, avec exceptions documentées ;
- lecteur d'écran mobile (TalkBack) et lecteur d'écran desktop sur les parcours essentiels ;
- authentification accessible, alternatives aux gestes complexes et prévention des erreurs.

Les défauts sont enregistrés avec route, critère WCAG, étapes de reproduction, capture expurgée, sévérité et correction. Toute correction visuelle doit préserver la charte existante lorsque possible.

## 4. Preuves et statuts

Statuts autorisés : NON VÉRIFIÉ, RÉUSSI, ÉCHOUÉ, NON APPLICABLE (avec justification). « En cours » peut être utilisé pour une correction, jamais comme preuve de réussite.

Une preuve doit préciser date, environnement, version/commit, outil et version, scénario, résultat, limites et responsable. Expurger identifiants personnels, jetons, secrets et données financières.

## 5. Garde-fous de livraison

- Développer sur branche isolée et ouvrir une PR ; ne pas écraser le travail existant.
- Vérifier le diff et les contrôles CI avant toute revue.
- Ne pas fusionner ou déployer sans validation explicite.
- Ne pas modifier les données, paramètres ou secrets de production pendant les audits.
- Pour ADDIBA FINANCE, aucune opération monétaire réelle avant autorisations réglementaires, partenaires agréés, contrôles KYC/AML et validation indépendante.
- Ne jamais déclarer une conformité globale sur la base d'un seul scan, d'une matrice ou d'un workflow vert.

## 6. Blocages connus au démarrage
- Les tests pgTAP de référence existent mais ne sont pas encore exécutés.
- L'environnement de branche Supabase FINANCE est indisponible sur le plan actuel (branching réservé au plan Pro ou supérieur).
- Le projet Supabase ADDIBA attendu doit être accessible par la connexion autorisée avant les tests de base de données.
- Les tests TalkBack et clavier nécessitent une vérification manuelle sur les interfaces rendues.
