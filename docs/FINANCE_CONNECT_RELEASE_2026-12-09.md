# Livraison préparatoire FINANCE CONNECT et demandes de transfert

Cette branche part de `main` et reporte les ajouts d'interface sans remplacer les évolutions récentes déjà présentes sur `main`.

## Inclus
- Synchronisation des sources actuellement déployées : `finance-api` v15 (JWT requis) et `finance-connect-api` v4 (clé API Bearer hachée en SHA-256).
- Formulaire de demande de transfert par identifiant ADDIBA, avec idempotence conservée pendant une tentative répétée. Le serveur vérifie l'identité du bénéficiaire et un portefeuille actif dans la devise.
- Portail FINANCE CONNECT : création de clés avec MFA AAL2, affichage unique, liste et révocation; les clés restent `pending_review`.
- File d'approbation avec deux administrateurs distincts, MFA AAL2 et décisions concordantes.
- API partenaire en lecture seule : catalogue des devises et statut de l'entreprise.
- Limite de débit atomique de 60 requêtes / 60 secondes, avec vérification du statut actif au moment de comptabiliser la requête.
- Cinq migrations Connect récentes ajoutées à `supabase/migrations`.

## Contrôles effectués
- Projet Supabase actif.
- Fonctions déployées : finance-api v15 / finance-connect-api v4.
- Index de fenêtre de débit présent en base.
- Fonction SQL de débit vérifiée : verrou transactionnel et refus des clés non actives.
- Advisors Supabase : 9 observations de niveau INFO concernant des tables RLS sans politiques (elles restent fermées par défaut); aucun élément Health; les index inutilisés restent à analyser après trafic réel.

## Limites et éléments bloquants avant production
- Supabase recense 19 migrations appliquées, mais seules les cinq migrations Connect récentes sont incluses ici. Les migrations historiques antérieures ne sont pas encore récupérées sous forme de scripts SQL exacts; ne pas prétendre que le dépôt peut reconstruire toute la base.
- Aucun administrateur actif, aucune devise active, aucun portefeuille et aucun compte prestataire actif n'ont été constatés dans l'audit antérieur. La double approbation ne peut donc pas être exercée de bout en bout pour le moment.
- Tests d'intégration multi-comptes, tests de révocation concurrente, tests automatisés et audit indépendant restent à faire.
- CORS de finance-api autorise encore toutes les origines; il faut choisir les origines de production et le restreindre avant ouverture publique.
- Aucun prestataire Mobile Money / bancaire ni contrat/licence réglementaire n'est configuré ou vérifié. Aucun encaissement, débit ou crédit réel n'est exposé.

Cette PR est volontairement en brouillon et ne doit pas être fusionnée avant revue des différences, tests et approbation technique.