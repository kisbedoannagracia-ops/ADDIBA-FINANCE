# Socle de sécurité — ADDIBA FINANCE

## Statut

Ce dépôt contient une fondation de conception et une interface de démonstration. Il ne traite pas de vrais fonds et ne doit recevoir aucune donnée bancaire ou personnelle réelle.

## Contrôles obligatoires avant toute production

- Authentification robuste, vérification d'adresse/identité selon le risque, MFA pour comptes sensibles.
- Autorisation côté serveur sur chaque opération; ne jamais se fier à un rôle stocké uniquement dans le navigateur.
- RLS restrictive sur chaque table exposée via Supabase; tests démontrant qu'un utilisateur ne peut lire ou modifier les données d'un autre.
- Secrets, clés privées et clés de service exclusivement côté serveur; aucune clé privilégiée dans le frontend.
- Validation stricte des entrées, limites de débit, protection contre rejeu et idempotence.
- Chiffrement en transit et au repos, rotation des secrets et accès opérateur limité.
- Journal d'audit append-only pour connexions sensibles, changements de droits, ordres et écritures comptables.
- Sauvegardes testées, plan de reprise et procédure de réponse aux incidents.
- Revue de sécurité indépendante et tests d'intrusion avant lancement réel.

## Données de démonstration

- Utiliser uniquement des données fictives.
- Afficher clairement **SIMULATION** dans toute vue montrant un portefeuille, un transfert ou un paiement.
- Ne pas collecter de pièces d'identité, numéros de carte, codes PIN Mobile Money, mots de passe bancaires ou secrets de paiement.
- Ne pas connecter de compte bancaire ou Mobile Money réel.

## Gouvernance des opérations

- Séparation des rôles créateur, approbateur, conformité, support et administrateur technique.
- Double validation pour les actions sensibles et changements de paramètres financiers.
- Aucun administrateur ne doit pouvoir réécrire silencieusement l'historique comptable.
- Les accès de support ne donnent pas accès aux fonds ni aux secrets d'authentification.

## Incident

Prévoir un canal de signalement, la conservation des journaux, la révocation des sessions/jetons, la rotation des secrets compromis, l'analyse de l'impact et une communication contrôlée.

## Condition de passage en réel

Aucun paiement réel, encaissement, transfert, conservation de fonds ou promesse de disponibilité ne sera activé avant validation juridique/réglementaire dans les pays concernés, autorisations nécessaires, contrats signés, partenaires agréés, contrôles de sécurité et rapprochement opérationnel.
