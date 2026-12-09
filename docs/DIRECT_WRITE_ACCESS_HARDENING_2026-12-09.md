# Correctif d'accès direct — 9 décembre 2026

## Migration appliquée
`20261209130324_close_direct_business_and_transfer_writes`

Révocations exécutées sur le projet Supabase `rmowhbhemspyrgyonwag` :
- `anon` et `authenticated` n'ont plus INSERT/UPDATE directs sur `identity.businesses`.
- `anon` et `authenticated` n'ont plus INSERT direct sur `finance.transfer_requests`.
- Les droits de `service_role` restent présents pour les opérations effectuées par `finance-api`.

## Vérification après migration
- authenticated INSERT identity.businesses = false
- authenticated UPDATE identity.businesses = false
- authenticated INSERT finance.transfer_requests = false
- service_role INSERT identity.businesses = true
- service_role INSERT finance.transfer_requests = true

Les propriétaires conservent SELECT sous leurs politiques RLS existantes. Le formulaire d'inscription et les demandes de transfert doivent passer par l'API serveur qui authentifie l'utilisateur et valide les champs.

## Limites
Ce correctif ferme les écritures directes, mais ne remplace pas les tests d'intégration HTTP sur les parcours d'inscription entreprise et de demande de transfert. Ces tests nécessitent des comptes de test dédiés et un environnement isolé; aucun compte ou argent de test n'a été créé dans la production.
