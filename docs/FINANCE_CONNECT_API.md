# FINANCE CONNECT — Guide d'intégration (API en lecture seule)

## État vérifié
- Edge Function : `finance-connect-api` v4, authentification par clé API Bearer.
- Les clés sont générées avec 256 bits aléatoires et seule leur empreinte SHA-256 est stockée.
- Toute nouvelle clé est créée en `pending_review`.
- Activation ou refus : deux administrateurs distincts, authentifiés AAL2, doivent donner la même décision.
- Révocation par le propriétaire de l'entreprise.
- Quota : 60 requêtes par clé sur une fenêtre glissante de 60 secondes, avec verrou transactionnel et vérification du statut actif.

## Pré-requis
1. L'entreprise doit être vérifiée.
2. Le compte créateur/révocateur doit être propriétaire de l'entreprise.
3. La gestion des clés exige AAL2.
4. La clé complète n'est affichée qu'une fois. La conserver dans un gestionnaire de secrets.

## Base URL
`https://rmowhbhemspyrgyonwag.supabase.co/functions/v1/finance-connect-api`

## Routes
- `GET /v1/currencies` — scope `read:currencies`.
- `GET /v1/business/status` — scope `read:business_status`.

## Exemple
```bash
curl -H "Authorization: Bearer $ADDIBA_CONNECT_API_KEY" \
  "https://rmowhbhemspyrgyonwag.supabase.co/functions/v1/finance-connect-api/v1/currencies"
```

## Réponses
- `200` succès.
- `401` clé absente, inconnue, inactive ou révoquée.
- `403` scope insuffisant.
- `404` route ou entreprise inconnue.
- `429` quota atteint.
- `503` contrôle de débit ou ressource indisponible.

## Sécurité et limites
- Ne jamais exposer une clé dans le navigateur, une application mobile publique, un dépôt Git ou les journaux.
- Les appels partenaires doivent être effectués depuis un backend.
- Aucun scope d'encaissement, paiement, transfert, remboursement ou règlement n'est disponible.
- Aucun flux d'argent réel n'est fourni par cette API.
- La fonction `finance-api` autorise encore CORS `*`; il faut confirmer le domaine de production avant de restreindre les origines.
- Les tests automatisés multi-entreprises, de révocation concurrente, de quotas et de double approbation restent à effectuer.
- Une ouverture aux partenaires exige contrats avec prestataires agréés, validations réglementaires et audit indépendant.
