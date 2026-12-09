# Contrat de l'API ADDIBA FINANCE

Base URL : `https://rmowhbhemspyrgyonwag.supabase.co/functions/v1/finance-api`

Toutes les actions exigent un JWT Supabase utilisateur valide. Les actions privilégiées utilisent les RPC côté serveur; aucune clé privilégiée n'est exposée au navigateur.

## Actions utilisateur
| Action | Entrée | Résultat |
|---|---|---|
| `me` | aucune | Profil et ADDIBA ID |
| `currencies` | aucune | Devises actives uniquement |
| `wallets` | aucune | Portefeuilles personnels et soldes |
| `open_wallet` | `currency_code` | Demande personnelle en attente |
| `transfer_history` | aucune | 50 dernières demandes initiées |
| `request_transfer` | source, destination, montant mineur, devise, clé idempotence | Demande contrôlée, sans débit/crédit |
| `verification_status` | aucune | Dossiers KYC et entreprises |
| `request_kyc` | aucune | Demande KYC |
| `register_business` | dénomination, code pays, numéro facultatif | Enregistrement et dossier KYB |
| `request_merchant_wallet` | entreprise, devise | Demande de portefeuille marchand si entreprise vérifiée et devise active |

## Actions administrateur
| Action | Entrée | Rôle autorisé |
|---|---|---|
| `admin_review_queue` | aucune | super_admin, compliance_admin, finance_admin, support_readonly |
| `admin_review_verification` | dossier, décision | super_admin, compliance_admin |
| `admin_review_wallet` | demande, décision | super_admin, finance_admin |

Les rôles sont contrôlés dans la base via `identity.admin_members`. Aucun utilisateur n'est administrateur par défaut. Les fonctions d'administration sont inaccessibles directement au rôle `authenticated`.

## Garde-fous
- Les demandes KYC/KYB ne valent pas validation.
- Les statuts sont modifiés côté serveur et les décisions sont journalisées.
- Les devises inactives sont refusées.
- Les demandes de portefeuille ne créent pas un droit immédiat d'utiliser les services.
- Une demande de transfert ne crée aucun débit/crédit.
- La console d'administration actuelle utilise un approbateur par décision; MFA et double approbation indépendante ne sont pas encore implémentés.
- Les services de fonds réels exigent autorisations applicables, prestataires agréés, contrats, conformité et audits indépendants.
