# ADDIBA FINANCE — constats techniques GLOBAL TRUST & COMPLIANCE

**Date de collecte : 21 décembre 2026 (UTC).**  
**Périmètre :** dépôt GitHub et projet Supabase FINANCE inspectés en lecture seule. Les observations backend ci-dessous proviennent d'une connexion Supabase rétablie et d'inventaires directs. Elles décrivent l'état observé pendant cette collecte, pas une certification permanente.

## Résumé exécutif

- Projet Supabase FINANCE accessible et à l'état **ACTIVE_HEALTHY** pendant la collecte; PostgreSQL 17.12.
- 23 migrations sont enregistrées dans le projet. Le dépôt ne contient toujours pas les scripts SQL correspondants : la reproductibilité complète du schéma depuis Git reste non démontrée.
- Trois Edge Functions sont actives : `finance-api`, `finance-connect-api` et `addiba-finance-ai-assistant`.
- 31 tables métier inspectées dans les schémas `identity`, `finance`, `payments`, `compliance` et `audit`; 9 tables n'ont pas de policy RLS explicite, mais les privilèges directs `anon` et `authenticated` vérifiés ne leur accordent ni lecture ni écriture. Elles ne doivent donc pas être décrites comme publiquement accessibles.
- Les fonctions sensibles imposent des contrôles serveur et les fonctions `SECURITY DEFINER` examinées utilisent un `search_path` vide et ne sont pas exécutables par `anon` ou `authenticated`.
- **Blocage opérationnel majeur :** aucun facteur MFA vérifié, aucune session AAL2 observée et un seul administrateur actif. Les parcours exigeant AAL2 et une deuxième approbation par un administrateur distinct ne peuvent donc pas être menés à terme dans l'état observé.
- Aucune donnée opérationnelle de portefeuille, grand livre, paiement, fournisseur, client Connect ou dossier de vérification n'a été recensée dans les tables métier inspectées. Les six devises configurées (XOF, EUR, USD, GBP, GHS, NGN) sont inactives.
- Aucun flux financier réel n'a été exécuté. Aucun test E2E, pentest, test complet WCAG ou exercice de restauration n'a été effectué.
- Aucun changement de code applicatif, de schéma, de donnée, de secret ou de configuration Supabase n'a été réalisé pendant l'audit.

## 1. Périmètre et méthode

Contrôles effectués en lecture seule :
- métadonnées du projet, version PostgreSQL et état de santé;
- inventaire des tables, politiques RLS et privilèges directs;
- inventaire des migrations et fonctions Edge;
- inspection des définitions de fonctions sensibles, vues et déclencheurs;
- état des données métier, comptes administrateurs, facteurs MFA et sessions AAL2;
- configuration du bucket de documents KYC;
- résultats disponibles des Security, Performance et Health Advisors.

Les secrets n'ont pas été lus. Les valeurs de clés, jetons, données personnelles et contenus de documents ne sont pas reproduits dans ce rapport.

## 2. Résultats backend vérifiés

### F1 — Migrations et reproductibilité du schéma : à corriger

Le projet enregistre **23 migrations**, mais le dépôt ne contient pas les scripts SQL de migration correspondants. La documentation antérieure faisait état de 21 migrations au 9 décembre 2026; ce nombre est désormais historique et remplacé par le relevé direct de 23 entrées lors de cette collecte.

**Risque :** une restauration ou une reconstruction du schéma ne peut pas être considérée comme reproductible à partir du seul dépôt actuel.

**Actions recommandées :**
1. récupérer les scripts SQL exacts depuis la source de développement ou les sauvegardes autorisées;
2. comparer les scripts, l'historique des migrations et le schéma réel;
3. documenter les écarts et l'ordre d'application;
4. tester une restauration dans un environnement isolé;
5. ne jamais reconstruire les migrations à partir de leurs seuls noms et ne jamais réinitialiser la base active pour résoudre cet écart.

### F2 — RLS, privilèges et séparation des accès : protections observées, revue ciblée requise

L'inventaire a recensé 73 tables au total et 31 tables métier dans les schémas `identity`, `finance`, `payments`, `compliance` et `audit`. Neuf tables métier n'ont pas de policy RLS explicite :
- `compliance.documents`
- `compliance.risk_alerts`
- `identity.admin_decision_approvals`
- `identity.admin_members`
- `payments.connect_api_events`
- `payments.connect_clients`
- `payments.provider_adapter_configs`
- `payments.reconciliation_batches`
- `payments.reconciliation_items`

Les privilèges PostgreSQL ont été contrôlés pour ces neuf tables : ni `anon` ni `authenticated` ne disposent de privilèges directs SELECT, INSERT, UPDATE ou DELETE. L'absence de policy ne signifie donc pas, à elle seule, que ces tables sont exposées aux clients. Il faut néanmoins documenter explicitement les chemins d'accès prévus, les privilèges du rôle de service et les contrôles des fonctions serveur.

Les 31 tables métier protégées par RLS ont des policies recensées. Les fonctions `SECURITY DEFINER` examinées utilisent `search_path = ''`; aucun droit EXECUTE n'a été observé pour `anon` ou `authenticated`, les droits étant réservés au rôle de service. La vue `finance.wallet_balances` utilise `security_invoker=true`.

**Actions recommandées :** conserver une matrice table/rôle/policy/grant, tester les accès avec des comptes distincts (anonyme, utilisateur A, utilisateur B, administrateur et service), puis ajouter des policies uniquement si un parcours client légitime le nécessite. Ne pas ouvrir les neuf tables par commodité.

### F3 — Authentification et opérations administratives : blocage AAL2 / double approbation

Les fonctions administratives sensibles contrôlent le niveau AAL2. L'inventaire a toutefois observé :
- zéro facteur MFA vérifié;
- zéro session AAL2 parmi les 54 sessions recensées;
- un seul administrateur actif, avec rôle super_admin.

Le système de double approbation exige qu'un second administrateur distinct confirme la même décision pour des opérations sensibles (notamment KYC/documents, wallet et API Connect). Les contrôles de distinction entre approbateurs sont présents, mais un seul administrateur actif rend ce processus impossible à compléter actuellement.

**Actions recommandées :**
1. mettre en place et vérifier un facteur MFA pour les comptes administratifs;
2. établir une procédure sûre de récupération et de révocation MFA;
3. intégrer un second administrateur autorisé et vérifié, distinct du premier;
4. tester les refus en cas d'AAL insuffisant, d'approbateur identique, de décision différente ou de compte révoqué;
5. conserver les preuves d'approbation dans le journal d'audit.

Ne pas contourner AAL2 ni la double approbation pour débloquer l'exploitation.

### F4 — Fonctions Edge et authentification

Trois fonctions Edge sont actives au moment du relevé :

| Fonction | Vérification JWT | Observation |
|---|---:|---|
| `finance-api` | obligatoire | Valide le jeton avec Supabase Auth; les actions administratives contrôlent AAL2. |
| `finance-connect-api` | non obligatoire au niveau passerelle | Conçue pour authentifier les clients par clé API hachée, vérifier statut/scopes et appliquer une limite annoncée de 60 requêtes/minute par clé. |
| `addiba-finance-ai-assistant` | obligatoire | Valide le jeton utilisateur et appelle l'API OpenAI selon le code déployé. |

Le paramètre `verify_jwt=false` de FINANCE CONNECT ne constitue pas à lui seul une anomalie : la fonction met en œuvre une authentification applicative par clé API. Il faut cependant tester la révocation, les scopes minimaux, la limitation de débit atomique, la résistance au rejeu et l'absence de journalisation de la clé brute.

Pour `finance-api`, vérifier en tests que chaque route sensible valide l'identité, le rôle, le niveau AAL et les paramètres avant tout appel privilégié.

### F5 — Assistant IA FINANCE : secret non vérifié, fonctionnement réel non confirmé

Le code de `addiba-finance-ai-assistant` attend le secret `OPENAI_API_KEY`, vérifie le jeton utilisateur, utilise l'API Responses et demande `store: false`. La présence et la validité du secret n'ont pas été vérifiées, car les valeurs des secrets ne doivent pas être lues. Les journaux disponibles n'ont pas permis de confirmer des appels applicatifs récents réussis.

**Conclusion :** l'intégration OpenAI est présente dans le code, mais son fonctionnement en production, les quotas et les coûts effectifs ne sont pas confirmés.

**Actions recommandées :** vérifier uniquement la présence du secret dans le gestionnaire de secrets (sans afficher sa valeur), effectuer un test contrôlé avec un compte autorisé, ajouter limites de débit et de coût par utilisateur, minimiser les journaux et tester les refus d'accès. Ne jamais copier la clé dans Git, les tickets ou le chat.

### F6 — Portefeuilles, grand livre et paiements : garde-fous de code, aucune activité opérationnelle constatée

Les tables métier inspectées ne contiennent aucun portefeuille, compte comptable, journal, posting, ordre de paiement, compte prestataire, client Connect, dossier de vérification ou document opérationnel.

Les déclencheurs examinés protègent l'immutabilité des événements d'audit et les écritures comptables après validation. La fonction de transfert interne vérifie notamment l'idempotence, le propriétaire du portefeuille expéditeur, l'état des portefeuilles, la devise, le compte comptable et le solde disponible. Elle enregistre une demande et un événement d'audit; l'inspection effectuée ne permet pas de la présenter comme un débit/crédit comptable réel.

Point fonctionnel à valider : le contrôle de propriété exige `owner_user_id = p_user_id`; vérifier dans un environnement de test si les portefeuilles d'entreprise ou marchands sont pris en charge par le modèle prévu.

Les six devises configurées (XOF, EUR, USD, GBP, GHS, NGN) sont toutes inactives. Aucun flux financier réel ne doit être activé sur la seule base de la présence de ces structures.

### F7 — Documents KYC et stockage privé

Le bucket `addiba-kyc-private` est privé, avec une limite de 8 MiB et des types déclarés PDF, JPEG et PNG. Aucune policy `storage.objects` n'a été trouvée lors du relevé. L'accès direct client est donc bloqué par défaut dans la configuration observée; la fonction Edge utilisant le rôle de service crée des URL d'envoi signées temporaires après contrôle de propriété.

**Actions recommandées :** valider le contenu réel du fichier côté serveur (signature/magic bytes), et pas seulement le MIME déclaré; ajouter une analyse antivirus, des limites de fréquence, une durée courte des URL signées, une journalisation sans contenu sensible et des tests d'accès inter-comptes. Une URL signée doit rester confidentielle et être limitée à l'opération attendue.

### F8 — Conseillers Supabase et performance

- Health Advisor : aucun finding retourné lors de cette collecte.
- Performance Advisor : 47 index signalés comme inutilisés. Les tables métier étant vides, ne supprimer aucun index sans analyse des requêtes, des contraintes, des charges attendues et des fenêtres d'observation.
- Security Advisor : la protection contre les mots de passe compromis a été signalée désactivée dans les observations antérieures. Son état exact doit être revérifié dans le tableau de bord avant de traiter ce point comme un finding confirmé à la date du présent rapport.

## 3. Tests et éléments non vérifiés

Les points suivants ne sont pas validés et ne doivent pas être présentés comme conformes :
- tests E2E multi-comptes et tests d'autorisation négatifs;
- pentest indépendant et tests de charge;
- test complet du grand livre en partie double et de tous les cas de transfert;
- tests de révocation des clés API et de limitation de débit sous concurrence;
- test antivirus et validation de fichiers KYC malformés;
- test de sauvegarde, restauration et reprise après incident;
- audit WCAG 2.2 AA complet avec tests automatisés et manuels;
- vérification indépendante OWASP ASVS 5.0.0 et NIST CSF 2.0;
- appels réels récents réussis des trois fonctions Edge;
- présence/validité du secret OpenAI et fonctionnement réel de l'assistant;
- autorisations réglementaires, contrats et agréments nécessaires aux services financiers.

## 4. Conditions impératives avant toute activité financière réelle

Aucun dépôt, retrait, paiement, transfert, portefeuille ou service financier réel ne doit être activé avant :
1. analyse juridique et autorisations applicables dans chaque juridiction;
2. contrats signés avec des partenaires/prestataires dûment agréés;
3. procédures KYC/KYB, AML/CFT, sanctions et traitement des réclamations;
4. MFA/AAL2 opérationnel et double approbation avec deux administrateurs distincts;
5. tests indépendants de sécurité, de charge, d'intégrité comptable et de restauration;
6. rapprochement indépendant et procédure de gestion des incidents;
7. preuves vérifiables, revue de conformité et approbation formelle.

## 5. Plan de remédiation priorisé

| Priorité | Action | Preuve attendue |
|---|---|---|
| P0 | MFA/AAL2 et second administrateur distinct | Tests d'authentification et de double approbation réussis |
| P0 | Reconstituer et réconcilier les 23 migrations | Scripts versionnés, diff documenté et restauration isolée |
| P0 | Interdire toute activation de flux financiers réels avant autorisations | Décision formelle et contrôles de mise en production |
| P1 | Tests RLS/grants multi-comptes, y compris les neuf tables sans policy | Matrice d'accès et résultats de tests négatifs |
| P1 | Tester FINANCE CONNECT (scopes, révocation, débit, rejeu) | Rapport de tests reproductibles |
| P1 | Vérifier le secret OpenAI sans en lire la valeur et tester l'assistant | Test contrôlé, preuve d'appel et limites de coût |
| P1 | Renforcer validation et analyse antivirus des documents KYC | Cas de test de fichiers valides et malveillants |
| P2 | Examiner les 47 index inutilisés et optimiser sans suppression aveugle | Analyse de charge et décision documentée |
| P2 | Tests WCAG 2.2 AA, OWASP ASVS 5.0.0 et NIST CSF 2.0 | Rapports, preuves et registre des écarts |

## 6. Limites et conclusion

Cet audit est une photographie technique en lecture seule au 21 décembre 2026. Il ne constitue ni une certification de sécurité, ni une autorisation réglementaire, ni une preuve de conformité complète. Les constats positifs décrivent uniquement les contrôles effectivement inspectés; les tests non exécutés restent explicitement non vérifiés.

Aucun code applicatif, schéma, donnée, secret, configuration Supabase ou déploiement n'a été modifié pendant la collecte. Le rapport principal a été intégré à main par la PR #42 (fusion confirmée le 21 décembre 2026 à 15:20 UTC). Le présent addendum est proposé séparément dans une nouvelle branche et une PR en brouillon; il ne doit pas être fusionné sans revue et approbation explicites.

## 7. Addendum de vérification — 21 décembre 2026, après la collecte initiale

### F9 — Résultat actuel des Security / Performance / Health Advisors

Une nouvelle lecture des contrôles Supabase FINANCE a retourné un état de couverture complet pour les catégories sécurité, performance et santé. Les observations détaillées sont :
- **Sécurité :** l'option Supabase Auth de protection contre les mots de passe compromis est actuellement signalée désactivée (warning). Action prioritaire : l'activer dans le tableau de bord après vérification de l'impact sur les règles de mot de passe et les parcours d'inscription; effectuer ensuite des tests de connexion et d'inscription. Aucune modification de paramètre n'a été faite.
- **RLS :** neuf tables avec RLS activée mais sans policy explicite sont encore signalées en INFO. Les vérifications précédentes des privilèges directs anon et authenticated restent déterminantes : ne pas ouvrir ces tables automatiquement. Documenter les accès service-role et tester les chemins autorisés.
- **Performance :** 47 index sont toujours signalés inutilisés. Aucun index n'a été supprimé; les tables métier peu ou pas alimentées rendent une suppression prématurée risquée.
- **Santé :** les contrôles Health ont retourné un état complet sans finding dans la collecte consultée. Cela ne remplace pas un test de restauration ou de disponibilité applicative.

### F10 — Relecture statique de l'Edge Function IA FINANCE v7

La fonction addiba-finance-ai-assistant est active en version 7 et exige un JWT au niveau de la passerelle. La relecture du code déployé confirme :
- vérification de la session utilisateur auprès de Supabase Auth avant l'appel au modèle;
- restriction CORS à l'origine GitHub Pages canonique https://kisbedoannagracia-ops.github.io;
- méthode POST uniquement pour les requêtes métier, message utilisateur limité à 3 000 caractères et historique limité aux six derniers éléments admissibles (2 000 caractères chacun);
- appel à l'API OpenAI Responses, avec store: false, outil web_search et au plus trois appels d'outil;
- aucune lecture du solde, du portefeuille ou de l'historique financier personnel par cette fonction dans le code relu; le message et l'historique conversationnel fournis par le client sont transmis au service IA;
- gestion générique des erreurs OpenAI sans exposer le contenu technique de l'erreur au client.

**Écarts à traiter avant ouverture plus large :**
1. Aucun mécanisme explicite de limitation de débit ou de budget par utilisateur n'a été repéré dans le code de cette fonction. Vérifier si une protection équivalente existe au niveau passerelle/plateforme; sinon, ajouter des limites serveur mesurées et testées dans une PR isolée.
2. La configuration attend OPENAI_API_KEY, mais la présence/validité du secret et la réussite d'un appel réel ne sont toujours pas confirmées. Vérifier uniquement la présence du secret sans jamais lire ni afficher sa valeur, puis faire un test contrôlé.
3. Vérifier la disponibilité du modèle configuré et le comportement réel de l'API par un appel de test autorisé; une valeur de modèle dans le code ne prouve pas à elle seule que le service fonctionne.
4. Ajouter des tests de charge, de taille maximale du corps HTTP, de refus d'origine non autorisée, de quota et de gestion des erreurs.
5. Vérifier que la politique de conservation et l'information utilisateur couvrent l'envoi du contenu conversationnel au prestataire IA, même si store: false est demandé.

Cette relecture est statique : aucun secret n'a été lu, aucun appel facturé au fournisseur IA n'a été lancé et aucune donnée utilisateur n'a été transmise pendant cet audit.

### F11 — Statut GitHub du rapport principal

La PR #42 a été retrouvée dans l'historique GitHub avec l'état fusionnée le 21 décembre 2026 à 15:20 UTC. Le rapport principal est donc déjà présent dans main; toute mention antérieure indiquant que la PR #42 était encore ouverte ou en brouillon est devenue obsolète après cette fusion. Le présent addendum sert à corriger cette chronologie et à intégrer les observations complémentaires ci-dessus.

### Actions non exécutées

Aucun paramètre Auth n'a été modifié, aucune policy RLS n'a été créée, aucun index n'a été supprimé, aucun secret n'a été lu ou changé, aucune fonction Edge n'a été redéployée, aucun test externe payant n'a été lancé et aucun flux financier réel n'a été activé.


## 7. Addendum — écart entre le code IA versionné et la fonction déployée

**Collecte complémentaire : 21 décembre 2026, 15:34 UTC.** Comparaison en lecture seule entre le fichier versionné dans `main` et le contenu renvoyé par Supabase pour la fonction active `addiba-finance-ai-assistant` (version 7, `verify_jwt=true`).

### F9 — Dérive entre source Git et fonction active

Le fichier `supabase/functions/addiba-finance-ai-assistant/index.ts` présent dans `main` ne correspond pas au code retourné pour la fonction Supabase active :
- le code versionné utilise le modèle `gpt-6-luna`, sans outil de recherche web, avec 900 tokens de sortie;
- la fonction déployée v7 utilise `gpt-6.3-astra`, active `web_search`, limite les appels d'outil à 3 et prévoit 1 800 tokens de sortie;
- le texte d'instructions de la fonction déployée comporte des capacités généralistes supplémentaires qui ne figurent pas dans le fichier versionné;
- les deux versions utilisent `store: false` et limitent l'historique transmis à six messages.

**Risque :** un audit du seul dépôt ne décrit pas fidèlement le comportement réellement exécuté. Une future publication à partir de `main` pourrait remplacer la version active par un comportement différent.

**Action requise :** récupérer et comparer tous les fichiers et dépendances exacts de la fonction déployée, identifier la source de vérité, puis synchroniser le dépôt par une PR dédiée après revue. Ne pas redéployer la fonction ni écraser le code déployé avant validation.

### F10 — Limitation de débit et contrôle de coût de l'assistant

La lecture statique de la fonction déployée v7 montre une validation JWT, une limite de longueur du message et une réduction de l'historique. Elle ne montre pas de mécanisme explicite de limitation de débit par utilisateur, de budget journalier/mensuel, ni de coupe-circuit de dépenses dans le code inspecté.

**Risque :** un compte authentifié abusé ou automatisé peut entraîner une consommation API non maîtrisée, même si l'accès exige un JWT.

**Action requise :** concevoir une limitation atomique côté serveur par utilisateur et par période, des plafonds de coût/usage, une protection contre les requêtes concurrentes, des délais d'attente et des alertes. Les valeurs de quotas doivent être choisies avec la propriétaire avant mise en œuvre. Ne jamais compter sur une limite côté navigateur.

### F11 — Séparateurs de lignes dans la réponse IA

Dans le code versionné et dans le code déployé inspectés, les réponses sont assemblées avec la chaîne littérale `"\\\\n"` (deux caractères d'échappement dans le source), plutôt qu'avec un saut de ligne réel `"\\n"`. Selon le rendu client, les séparateurs peuvent apparaître comme les caractères `\\n` dans la réponse au lieu de créer des lignes.

**Action requise :** confirmer le rendu dans l'interface réelle, puis corriger dans une PR ciblée si le défaut est reproduit. Aucun changement de code n'a été appliqué pendant cet audit.

### Limites de cette comparaison

La comparaison porte sur le fichier `index.ts` retourné par GitHub et celui retourné par l'API de gestion Supabase. Elle ne prouve ni la présence ni la validité du secret `OPENAI_API_KEY`, ni la réussite d'un appel OpenAI, ni la validité opérationnelle du nom de modèle. Aucun secret n'a été lu et aucun appel facturable n'a été lancé.
