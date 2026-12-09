# Contrat de l'API ADDIBA FINANCE

Base URL : `https://rmowhbhemspyrgyonwag.supabase.co/functions/v1/finance-api`

Toutes les actions exigent un JWT Supabase utilisateur valide. Les opérations privilégiées sont effectuées côté serveur avec la clé de service, jamais dans le navigateur.

## Actions
| Action | Entrée | Résultat |
|---|---|---|
| `me` | aucune | Profil et ADDIBA ID |
| `currencies` | aucune | Devises actives uniquement |
| `wallets` | aucune | Portefeuilles personnels et soldes |
| `open_wallet` | `currency_code` | Demande d'ouverture en attente |
| `transfer_history` | aucune | 50 dernières demandes de transfert |
| `request_transfer` | source, destination, `amount_minor`, devise, clé idempotence | Demande après contrôles, sans débit/crédit |
| `verification_status` | aucune | Dossiers KYC et entreprises du compte |
| `request_kyc` | aucune | Création d'une demande KYC |
| `register_business` | `legal_name`, `country_code`, `registration_number` facultatif | Enregistrement entreprise et dossier KYB |

## Contrôles
- Le JWT détermine l'utilisateur; l'identifiant utilisateur transmis à la base est toujours issu de la session validée côté serveur.
- Les fonctions SQL KYC/KYB sont réservées au rôle serveur.
- Les statuts de vérification ne peuvent pas être changés par le propriétaire de l'entreprise.
- Les index uniques partiels bloquent les doublons de dossiers KYC/KYB ouverts.
- Les devises inactives sont refusées.
- Les montants financiers sont des entiers en unités mineures, jamais des nombres flottants.
- Les demandes de portefeuille et de transfert ne sont pas des comptes actifs ni des transferts exécutés.
- Aucune écriture de débit/crédit n'est postée par la demande de transfert.
- Les clés privilégiées ne sont jamais incluses dans le code client.

## Codes de réponse usuels
- `200` consultation réussie.
- `201` demande enregistrée.
- `202` demande de transfert reçue, sans exécution.
- `400` paramètres invalides.
- `401` authentification absente ou invalide.
- `403` accès non autorisé.
- `409` demande déjà en cours ou refusée par un contrôle métier.
- `500` erreur serveur inattendue.

## Limites
KYC/KYB nécessite encore un parcours sécurisé de collecte documentaire, une revue humaine et une décision habilitée. Les fonds réels exigent les autorisations applicables, des partenaires agréés, des contrats, la conformité opérationnelle et des audits indépendants.
