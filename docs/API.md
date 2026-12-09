# Contrat de l'API ADDIBA FINANCE — version 16

Dernière synchronisation documentaire : 9 décembre 2026. La version actuellement déployée de `finance-api` est 16; `finance-connect-api` est en version 4. Ce document décrit le contrat applicatif et ne remplace pas les tests d'intégration.

Base URL : `https://rmowhbhemspyrgyonwag.supabase.co/functions/v1/finance-api`

Toutes les actions passent par une Edge Function qui vérifie le JWT auprès de Supabase Auth. Les opérations privilégiées sont exécutées côté serveur. La clé `service_role` ne doit jamais être placée dans le navigateur.

## Actions utilisateur
| Action | Entrée | Résultat |
|---|---|---|
| `me` | aucune | Profil et ADDIBA ID |
| `currencies` | aucune | Devises actives uniquement |
| `wallets` | aucune | Portefeuilles personnels et marchands détenus |
| `open_wallet` | `currency_code` | Demande personnelle en attente |
| `transfer_history` | aucune | 50 dernières demandes initiées |
| `request_transfer` | source, destination, montant mineur, devise, clé idempotence | Demande contrôlée, sans débit/crédit |
| `verification_status` | aucune | Dossiers KYC, entreprises et documents propres au compte |
| `request_kyc` | aucune | Demande KYC |
| `register_business` | dénomination, code pays, numéro facultatif | Enregistrement et dossier KYB |
| `request_merchant_wallet` | entreprise, devise | Demande si entreprise vérifiée et devise active |
| `request_kyc_document_upload` | dossier, type, MIME, taille | URL signée d'envoi vers stockage privé, 8 Mo maximum |
| `confirm_kyc_document_upload` | identifiant du document | Vérification de la présence, taille et MIME déclarés puis statut uploaded |

## Actions administrateur
Toutes les actions ci-dessous exigent un JWT AAL2 (MFA vérifiée) et un rôle approprié dans `identity.admin_members`.

| Action | Entrée | Rôle autorisé |
|---|---|---|
| `admin_review_queue` | aucune | super_admin, compliance_admin, finance_admin, support_readonly |
| `admin_review_verification` | dossier, décision | super_admin, compliance_admin |
| `admin_review_wallet` | demande, décision | super_admin, finance_admin |
| `admin_document_queue` | aucune | super_admin, compliance_admin |
| `admin_document_review` | document, accepted/rejected | super_admin, compliance_admin |

## Double approbation
Les décisions KYC/KYB, documents et portefeuilles sont enregistrées dans `identity.admin_decision_approvals`. Le premier administrateur soumet sa décision. Un deuxième administrateur distinct doit confirmer exactement la même décision. Le premier ne peut pas confirmer sa propre décision. Les approbations sont journalisées. Les administrateurs ne peuvent pas examiner leurs propres dossiers/documents.

## Documents KYC/KYB
- Bucket `addiba-kyc-private`, privé.
- Formats autorisés : PDF, JPEG, PNG.
- Limite : 8 Mo par fichier.
- Les liens de lecture administrative expirent après 120 secondes.
- Les documents ne sont accessibles qu'au propriétaire via une URL signée d'envoi et aux administrateurs habilités via un lien temporaire de lecture.
- La confirmation vérifie les métadonnées de taille et le MIME si Storage les fournit; une validation antivirus, inspection approfondie du contenu et politique de conservation restent à intégrer.

## Sécurité et limites
- Les rôles sont contrôlés côté base; aucun compte administrateur n'est préattribué.
- Les fonctions SQL d'administration ne sont pas exécutables directement par le rôle `authenticated`.
- Les statuts KYC/KYB ne peuvent pas être auto-approuvés par le propriétaire.
- Les devises inactives sont refusées.
- Les demandes de portefeuille ne valent pas activation de fonds.
- Une demande de transfert ne crée aucun débit/crédit.
- Les services Mobile Money, bancaires, dépôts, retraits et encaissements réels ne sont pas activés.
- Les intégrations de prestataires exigent contrats, clés de production protégées, procédures de webhook, tests de certification et autorisations applicables.
- Les changements SQL appliqués directement au projet doivent être retranscrits dans une migration versionnée avant déploiement reproductible.
