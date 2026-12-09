# Socle de sécurité — ADDIBA FINANCE

## Statut
Le projet dispose d'un premier schéma PostgreSQL et d'un portail d'accès. L'inscription et la connexion ne constituent pas une autorisation d'utiliser des services financiers. Aucun argent réel ne doit être encaissé, conservé ou transféré tant que les conditions réglementaires, contractuelles et techniques ne sont pas réunies.

## Contrôles déjà posés
- Supabase Auth pour l'inscription, la connexion, la déconnexion et la récupération du mot de passe.
- Clé publishable uniquement côté navigateur; aucune clé service_role dans le frontend.
- Sources des Edge Functions récupérées depuis Supabase et comparées exactement aux versions déployées le 9 décembre 2026; aucun secret statique n'a été ajouté au dépôt.
- Schémas métier séparés : identity, finance, payments, compliance et audit.
- RLS activée sur les tables métier.
- Refus explicite côté base pour les tables sans politique d'accès métier.
- Identifiant ADDIBA généré côté base lors de la création du compte Auth.
- Écritures comptables équilibrées, immutabilité après validation et journal d'audit append-only.
- Clés d'idempotence pour limiter les traitements en double.

## Contrôles obligatoires avant production
- Politiques RLS précises pour chaque nouveau cas d'usage; tests inter-comptes systématiques.
- Tests de bout en bout de l'inscription, confirmation e-mail, récupération et révocation de session.
- MFA TOTP proposée dans le portail; le statut AAL/facteur vérifié est maintenant contrôlé après connexion. L'enrôlement du compte fondateur reste à effectuer par le titulaire; les endpoints sensibles exigent toujours AAL2 côté serveur.
- Vérification d'identité et d'entreprise selon le droit applicable.
- Autorisation côté serveur sur chaque opération; ne jamais se fier à un rôle du navigateur ou à user_metadata.
- Secrets privés exclusivement côté serveur; rotation et contrôle des accès.
- Validation des signatures des webhooks, protection contre rejeu et idempotence.
- Limites de débit, détection de fraude, alertes et traitement des incidents.
- Sauvegardes testées, plan de reprise, supervision et tests de charge.
- La fonction `finance-api` autorise actuellement l'origine HTTPS `https://kisbedoannagracia-ops.github.io` (origine du site GitHub Pages public); cette règle doit être revue si le domaine public change.
- Ajouter antivirus/analyse de contenu réelle pour les pièces KYC : la validation actuelle du type MIME et de la taille ne constitue pas une analyse antivirus.
- Revue indépendante et tests d'intrusion avant toute mise en service financière.

## Données sensibles
Ne jamais demander à un client de communiquer dans le chat ou dans un formulaire non agréé ses codes PIN Mobile Money, mots de passe bancaires, numéros complets de carte ou secrets d'authentification. Les références de paiement doivent être tokenisées auprès de prestataires compétents.

## Gouvernance
Séparer les rôles fondateur, approbateur, conformité, support et administrateur technique. Les changements de limites, paramètres financiers et droits sensibles exigent une approbation traçable. Le support ne doit jamais pouvoir modifier les soldes ou réécrire l'historique.

## Condition d'activation des services financiers
Avant toute opération réelle : validation juridique/réglementaire pour chaque pays, autorisations nécessaires, contrats signés, partenaires agréés, procédures de conformité, rapprochement, support client, audit et tests de sécurité. Aucun écran ne doit laisser croire qu'un paiement a été effectué sans confirmation vérifiée du prestataire.


## MFA TOTP — parcours du portail

- Après ouverture de session, le portail interroge le niveau d'assurance Supabase (AAL) et la liste des facteurs TOTP.
- Si un facteur vérifié existe mais que la session est encore AAL1, l'interface indique qu'une vérification TOTP est nécessaire.
- L'utilisateur lance le défi TOTP et valide le code à six chiffres dans le portail; seul Supabase délivre alors une session AAL2.
- Si aucun facteur vérifié n'existe, l'utilisateur peut lancer l'enrôlement, scanner le QR code avec son application d'authentification, puis vérifier le premier code.
- Le QR code et le secret TOTP sont des données strictement confidentielles : ils ne doivent jamais être copiés dans un ticket, un chat ou un dépôt.
- La vérification MFA de l'interface ne remplace pas les contrôles AAL2 côté serveur des endpoints administratifs.
- État vérifié le 9 décembre 2026 : aucun facteur TOTP vérifié n'est encore associé au compte fondateur. La mise en place est donc préparée, mais pas achevée.
