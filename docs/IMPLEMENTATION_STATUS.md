# État d'avancement — ADDIBA FINANCE

Dernière vérification opérationnelle : 9 décembre 2026.

## Réalisé et déployé

- Dépôt GitHub privé distinct : `kisbedoannagracia-ops/ADDIBA-FINANCE`.
- Projet Supabase dédié : `rmowhbhemspyrgyonwag`, région `eu-central-1`, état `ACTIVE_HEALTHY`, PostgreSQL 17.
- Schémas métier séparés : identité, finance, paiements, conformité et audit.
- 31 tables métier contrôlées; RLS activée sur les 31 tables.
- 9 tables sensibles sans politique RLS explicite restent en refus par défaut pour les rôles clients ordinaires.
- Grand livre en partie double et protections d'immuabilité.
- Authentification et identité ADDIBA préparées côté application.
- Edge Function `finance-api` : ACTIVE, version 16, vérification JWT obligatoire.
- Edge Function `finance-connect-api` : ACTIVE, version 4, authentification par clé API.
- Les sources `supabase/functions/finance-api/index.ts` et `supabase/functions/finance-connect-api/index.ts` ont été récupérées depuis Supabase et comparées au code déployé : correspondance exacte (27 455 et 3 519 caractères respectivement) au 9 décembre 2026.
- Portefeuilles personnels et marchands : demandes atomiques, statut soumis à vérification et approbation.
- Transferts : contrôles propriétaire, état du portefeuille, devise, solde, idempotence et audit; aucune écriture débit/crédit exécutée.
- KYC/KYB : demandes, inscriptions d'entreprises, anti-doublons et statuts contrôlés côté serveur.
- Documents KYC/KYB : bucket Storage privé, liens d'envoi signés, PDF/JPEG/PNG, limite 8 Mo et accès temporaire contrôlé.
- Revue administrative avec exigence AAL2 côté serveur et mécanisme de double approbation. Le parcours TOTP du portail est préparé; aucun facteur TOTP fondateur n'est encore vérifié.
- Tables préparatoires pour rapprochement, alertes de risque, adaptateurs de prestataires et clients FINANCE CONNECT.
- Durcissement des écritures directes client sur les entreprises et demandes de transfert.
- 21 migrations enregistrées dans l'historique Supabase au moment de la vérification.
- Contrôles Supabase Security, Performance et Health terminés; un avertissement de sécurité subsiste : la protection contre les mots de passe compromis est désactivée sur le plan actuel. Le journal Auth contient toutefois des avis de dépréciation GoTrue concernant `GOTRUE_JWT_DEFAULT_GROUP_NAME` et `GOTRUE_JWT_ADMIN_GROUP_NAME`; à traiter avec le fournisseur/paramétrage du projet.

## État opérationnel mesuré le 9 décembre 2026

- Comptes Supabase Auth : 1.
- Administrateurs actifs : 1.
- Profil fondateur : en attente (`pending`); ne pas considérer l'identité comme entièrement validée.
- Devises actives : 0.
- Portefeuilles actifs : 0.
- Comptes prestataires actifs : 0.
- Entreprises enregistrées : 0.
- Aucun paiement ou transfert d'argent réel exécuté.
- Aucun flux Mobile Money ou bancaire réel activé.

Ces compteurs décrivent l'état de la base au moment de la vérification; ils ne signifient pas que les fonctions correspondantes sont déjà ouvertes à la clientèle.

## Points restant obligatoires avant production

- Terminer l'enrôlement TOTP du compte fondateur et vérifier l'obtention d'une session AAL2. Le compte Auth et le rôle administrateur actif existent; le profil d'identité reste `pending` et doit suivre son processus de validation.
- Tester les parcours Auth, e-mails, récupération de compte, MFA et double approbation avec deux comptes administrateurs distincts.
- Ajouter et tester la validation réelle du contenu des fichiers (antivirus et détection de type), le chiffrement et les règles de conservation/suppression conformes.
- Ajouter des tests automatisés, tests de pénétration et audit indépendant.
- Finaliser le rapprochement avec fichiers/relevés réels de prestataires, la gestion des exceptions et les procédures de clôture.
- Définir et valider les règles antifraude avec les responsables conformité; les tables d'alertes sont des fondations, pas un moteur antifraude certifié.
- FINANCE CONNECT : portail développeur, gestion des clés, scopes, quotas, révocation, journalisation, documentation et environnement d'intégration restent à finaliser.
- Aucun connecteur Mobile Money ou bancaire n'est contractualisé ou actif. Les contrats, identifiants et tests/certifications des prestataires agréés sont nécessaires.
- Déterminer la structure juridique, obtenir les avis et autorisations réglementaires applicables au Burkina Faso, dans l'UEMOA/CEDEAO/AES et dans chaque marché visé.
- Préparer l'application mobile, la supervision et la continuité d'activité.
- La fonction `finance-api` autorise actuellement l'origine HTTPS exacte `https://kisbedoannagracia-ops.github.io`; réviser cette liste si le site public change de domaine.
- Le contrôle de saisie local du mot de passe à 10 caractères a été retiré des formulaires d'inscription des dépôts public et privé. Le minimum configuré côté Supabase Auth reste à vérifier dans les paramètres Auth du projet; les exigences du serveur s'appliquent toujours.
- Préparer l'hébergement : le dépôt GitHub reste privé; aucun hébergement Hostinger n'a été acheté ni déployé à ce stade.

## Traçabilité de base de données

Les changements récents ont été appliqués au projet Supabase par SQL direct. Les 21 migrations listées dans l'historique du projet ne constituent pas encore une garantie que le dépôt GitHub contient tous les fichiers SQL historiques correspondants. Les migrations manquantes doivent être récupérées depuis leur source exacte ou remplacées par une base de référence validée; ne pas reconstruire leur contenu à partir de leurs seuls noms.

## Règle de mise en service

Aucune devise n'est activée et aucun flux de fonds réels ne doit être ouvert tant que les autorisations, partenaires agréés, contrats, procédures opérationnelles, tests et audits requis ne sont pas validés.

## Vérification des journaux

Le contrôle des journaux récents (fenêtre par défaut des dernières 24 heures) a relevé des réponses HTTP 200 sur les points de santé Supabase et des avis de dépréciation Auth. Les journaux examinés ne démontrent pas encore des appels fonctionnels de bout en bout aux deux Edge Functions; ces parcours doivent être testés avec un compte authentifié et des scénarios dédiés.
