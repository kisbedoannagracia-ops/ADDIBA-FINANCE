# FINANCE CONNECT — Guide d'intégration (phase lecture seule)

## État du service
- Edge Function : `finance-connect-api` version 3.
- Authentification : clé API Bearer créée depuis l'espace entreprise.
- Les clés sont enregistrées sous forme de SHA-256, jamais en clair.
- Une clé nouvellement créée reste `pending_review`. Deux administrateurs distincts, authentifiés AAL2, doivent approuver la même décision pour l'activer.
- Le propriétaire de l'entreprise ne peut pas approuver sa propre clé.
- Révocation immédiate depuis le portail.
- Limite actuelle : 60 appels par client sur une fenêtre glissante de 60 secondes, appliquée transactionnellement.

## Pré-requis
1. L'entreprise doit avoir le statut `verified`.
2. Le compte qui crée ou révoque une clé doit être propriétaire de l'entreprise.
3. La gestion des clés exige AAL2 (MFA TOTP).
4. Après création, la clé complète n'est affichée qu'une fois. La copier immédiatement dans un gestionnaire de secrets.

## Base URL
`https://rmowhbhemspyrgyonwag.supabase.co/functions/v1/finance-connect-api`

## Routes actuellement disponibles
### Lire les devises actives
`GET /v1/currencies`

Scope requis : `read:currencies`.

### Lire le statut de l'entreprise rattachée à la clé
`GET /v1/business/status`

Scope requis : `read:business_status`.

## Exemple d'appel serveur
```bash
curl -H "Authorization: Bearer $ADDIBA_CONNECT_API_KEY" \
  "https://rmowhbhemspyrgyonwag.supabase.co/functions/v1/finance-connect-api/v1/currencies"
```

## Codes de réponse
- `200` : réponse acceptée.
- `401` : clé absente, inconnue ou révoquée.
- `403` : scope insuffisant.
- `404` : route ou entreprise inconnue.
- `429` : quota de requêtes atteint.
- `503` : contrôle de débit ou ressource indisponible.

## Sécurité
- Ne jamais inclure la clé dans le JavaScript d'un navigateur, une application mobile publique, un dépôt Git, un ticket ou des journaux.
- Les appels doivent être faits depuis un backend partenaire.
- Ne pas partager la clé par e-mail ou messagerie.
- En cas de fuite, révoquer immédiatement et créer une nouvelle clé.
- Aucun scope de paiement, encaissement, transfert, remboursement ou règlement n'est disponible.
- Aucun flux de fonds réels n'est fourni par cette API.

## Avant ouverture aux partenaires
- Restreindre CORS de `finance-api` aux origines de production confirmées.
- Mettre en place des tests automatisés de révocation, scopes, quota concurrent, séparation multi-entreprises et doubles approbations.
- Effectuer un audit indépendant et des tests d'intrusion.
- Signer les contrats avec des prestataires agréés et obtenir les validations réglementaires applicables avant tout service de paiement.
