# Étape 2 — Conception

Détail de l'étape 2 du workflow d'une US ([README.md](README.md)). Générique, indépendant du projet.

## But

Transformer une US Ready en un plan technique que le dev **comprend, assume et peut défendre**, avant d'écrire la
moindre ligne de code. La conception fixe le *comment* et *comment on le prouvera* ; elle ne redéfinit pas le *quoi*
(c'est l'étape 1).

| | |
|---|---|
| **Entrée** | Une US Ready, prise dans le sprint, avec ses CA et RG numérotés |
| **Sortie** | Un plan technique relu et validé par le dev, sur une branche à jour |
| **Acteurs** | Dev (décide et assume), IA (explore et propose), agent relecteur indépendant, PO sur question métier, lead ou pairs sur choix structurant |
| **Durée type** | De quelques dizaines de minutes à une journée ; au-delà, l'US est trop grosse ou cache un spike |

## Les sous-étapes

| Sous-étape | Question à laquelle elle répond | Sortie | ⏸ |
|---|---|---|---|
| **2.1 Préparer** | Que fait le code aujourd'hui, et où intervenir ? | Branche à jour, existant cité | — |
| **2.2 Concevoir** | Qu'est-ce qu'on change, et avec quel risque ? | Plan technique | Choix structurant (lead) |
| **2.3 Définir la preuve** | Comment saura-t-on que c'est fini et que rien n'est cassé ? | Matrice, filets, mode de test | Mode de test (dev) |
| **2.4 Relire et valider** | Le plan tient-il face à un regard neuf ? | Plan validé | Validation (dev) |

Chaque sous-étape peut renvoyer à la précédente ; une question métier, à n'importe quel moment, part au PO
(étape 1). Schéma : [schemas/etape-2.png](schemas/etape-2.png).

## 2.0 — Préalables (une fois pour toutes)

Comme la DoR, ces éléments ne sont pas réécrits à chaque US.

- **Conventions du dépôt** écrites et lisibles par l'IA : architecture, couches, nommage, règles de test.
- **Gabarit de plan** : les rubriques de 2.2, toujours dans le même ordre.
- **Checklist de revue du plan** (2.4), revue en rétrospective.
- **Seuil de conception collective** : ce qu'un dev ne décide pas seul (nouveau composant transverse, nouveau
  service externe, changement de modèle de données lourd, rupture de contrat).

## 2.1 — Préparer : branche et exploration du code

| | |
|---|---|
| **Entrée** | US Ready |
| **Sortie** | Une branche à jour ; l'existant décrit et cité (`fichier:ligne`) : comportement actuel, code réutilisable, motif voisin |
| **Qui** | IA (explore), dev (lit et confirme) |

### Branche

- Créée depuis la branche de base **à jour** ; son nom suit la convention
  `<trigramme>/<type>/<CLE>[-<SOUS-CLE>]-<titre>` ([../conventions-git.md](../conventions-git.md)) et porte donc la
  clé de l'US. `/conception` le construit avec `/branche`, jamais à la main.
- À sa création, `/branche` y écrit la fiche du ticket, `docs/us/<CLE>[-<SOUS-CLE>]/ticket.md` : le ticket lu une fois au début
  du workflow (clé, sous-clé, type, CA/RG, liens, fichiers fournis), que les étapes suivantes lisent au lieu de
  rappeler Jira, GitLab ou GitHub. Elle enregistre aussi les clés du ticket pour le hook `commit-msg`.
- Si une autre US en cours touche la même zone : le voir maintenant, et décider de l'ordre ou d'une base commune.
- Si la branche existe déjà (reprise) : la resynchroniser avec la base avant de planifier, sinon le plan décrit un
  code qui n'existe plus.

### Explorer le code avant de proposer

- Retrouver le comportement actuel et le citer (`fichier:ligne`), pas le supposer.
- Chercher l'existant réutilisable : règle, composant, service déjà écrit ailleurs.
- Repérer le motif suivi par le code voisin ; s'en écarter se justifie.
- Une anomalie se reproduit, ou sa cause se démontre, avant d'être planifiée.

À la fin de cette sous-étape, le dev doit pouvoir dire en deux phrases ce que fait le code aujourd'hui et où il
faudra intervenir. Sinon, l'exploration n'est pas finie.

## 2.2 — Concevoir : le plan technique

| | |
|---|---|
| **Entrée** | L'existant décrit en 2.1 |
| **Sortie** | Le plan : résumé, impacts, points de vigilance, risque, questions, hypothèses ; choix de conception tranchés |
| **Qui** | IA (propose, variantes chiffrées), dev (tranche), lead ou équipe si choix structurant, PO si question métier |

Le plan se construit à deux à partir de l'exploration. **Aucun fichier du dépôt n'est modifié** pendant toute
l'étape 2, hormis le plan lui-même (`docs/us/<CLE>[-<SOUS-CLE>]/plan.md`).

### Contenu du plan

1. **Résumé** : ce qu'on fait, en quelques lignes lisibles sans ouvrir le code.
2. **Impacts** back / API / front / UI : fichiers et composants créés, modifiés, supprimés.
3. **Matrice CA/RG → tests**, **zones à figer** et **mode de test** : définis en 2.3.
4. **Points de vigilance**, chacun traité ou écarté en une ligne :

   | Sujet | Question à se poser |
   |---|---|
   | Contrat d'API | Un champ, une route, un code d'erreur change-t-il ? Qui le consomme ? Compatible avec l'ancien ? |
   | Données | Migration nécessaire ? Sur quelles données existantes ? Réversible ? Durée sur le volume réel ? |
   | Configuration | Nouvelle variable, secret, paramétrage ? Qui le pose sur chaque environnement ? |
   | Feature flag | Livraison masquée nécessaire ? Quand le flag sera-t-il retiré ? |
   | Traductions | Nouveaux textes ? Dans quelles langues, fournis par qui ? |
   | Sécurité | Droits, données personnelles, entrée utilisateur, journalisation ? |
   | Performance | Boucle de requêtes, volume, appel externe synchrone ? |
   | Déploiement | Ordre imposé entre back, front, migration, configuration ? |

5. **Niveau de risque** : faible / moyen / élevé, avec la raison. Il guide la profondeur de la revue du plan, des
   tests et de la revue humaine. Le plus haut critère rencontré l'emporte :

   | Niveau | Critères (un seul suffit) | Conséquence |
   |---|---|---|
   | **Faible** | Code neuf et isolé ; texte, style ou affichage sans logique ; aucun contrat ni donnée touchés | Revue du plan légère ; revue humaine à survoler |
   | **Moyen** | Code existant modifié avec un filet ; nouvelle route ou nouveau champ compatible ; règle de gestion avec calcul | Revue du plan complète ; filet obligatoire ; revue humaine à lire |
   | **Élevé** | Argent, droits ou données personnelles ; migration de données existantes ; rupture de contrat ; zone sans tests ; service externe | Revue du plan complète + avis du lead avant validation ; mutation systématique ; revue humaine ligne à ligne |

6. **Questions ouvertes**, séparées en *métier* (→ PO) et *technique* (→ dev, lead).
7. **Hypothèses** : tout ce qui n'a pas été vérifié est écrit comme tel.

### Choix de conception

Quand plusieurs voies existent : l'IA en présente deux ou trois, avec leur coût, et en recommande une. Le dev
tranche. Un choix structurant (seuil de 2.0) remonte au lead ou à l'équipe, et sa raison est écrite.

La plus simple qui couvre les CA et RG l'emporte : rien n'est conçu pour un besoin que l'US n'exprime pas.

## 2.3 — Définir la preuve : matrice, zones à figer, mode de test

| | |
|---|---|
| **Entrée** | Le plan de 2.2 |
| **Sortie** | La matrice CA/RG → tests sans ligne vide, la liste des filets à poser, le mode de test choisi |
| **Qui** | IA (propose), dev (choisit le mode de test), QA si disponible (relit la matrice) |

On décide ici **comment on saura que c'est fini et que rien n'est cassé**, avant d'écrire le code.

### Matrice CA/RG → tests

| CA/RG | Cas (entrée → attendu) | Niveau | Test prévu |
|---|---|---|---|
| RG1 | cas nominal | unitaire | nom du test |
| RG1 | cas limite | unitaire | nom du test |
| CA2 | parcours complet | intégration / E2E | nom du test |
| CA3 | rendu mobile | visuel manuel | étapes à suivre |

- **Aucune ligne CA/RG vide.** Ce qui ne se teste pas automatiquement a sa vérification manuelle écrite.
- Choisir le niveau le plus bas qui prouve réellement la règle.
- La matrice sert à l'étape 3 (écrire les tests), à l'étape 4 (traçabilité dans la MR) et à la recette.

### Zones à figer (non-régression)

Pour chaque zone existante touchée : les tests qui la couvrent déjà, et ce qui manque. Le manque devient le
**filet** posé, prouvé et commité seul au début de l'étape 3.

### ⏸ Mode de test : choix du dev

| Mode | Recommandé quand |
|---|---|
| **TDD** | Règles de gestion précises avec exemples, correction d'anomalie, calcul, logique à cas limites |
| **Test-après** | Intégration visuelle, câblage, exploration d'une API ou d'une bibliothèque mal connue |

Le mode par défaut se fixe à l'installation dans `CLAUDE.md` (« Mode de test par défaut ») : `tdd` ou `test-après`
s'applique à toute l'US sans question, le dev pouvant en changer une partie à la validation du plan ; `auto`
(valeur par défaut) recommande TDD pour un risque moyen ou élevé ou un module critique (paiement, droits,
données, calcul). En `auto`, l'IA recommande, le dev choisit et nomme le mode ; un « ok » n'est pas un choix. Le mode peut différer d'une
partie à l'autre de l'US. Les deux modes gardent la même exigence de preuve par mutation.

## Exemple de plan rempli

Pour l'US « Exporter les commandes d'une période » de l'étape 1. Les chemins sont fictifs.

> **Résumé** — Nouvelle route d'export qui renvoie un CSV des commandes d'une période ; bouton « Exporter » et deux
> messages sur l'écran de liste des commandes, visibles du seul rôle gestionnaire.
>
> **Existant lu** — La liste des commandes filtre déjà par période (`commandes/RechercheCommandes:42`), sans limite
> de durée, dans le fuseau du serveur. Un export CSV existe pour les clients (`clients/ExportClients:18`) : son
> écriture CSV est réutilisée.
>
> **Impacts**
>
> | Couche | Changement |
> |---|---|
> | Back | Requête `ExporterCommandes(debut, fin, fuseau)` ; contrôle des 31 jours ; formatage des colonnes (RG1, RG4) |
> | API | `GET /commandes/export?debut=&fin=` → `200 text/csv`, `422` si > 31 jours, `204` si vide ; rôle gestionnaire, `403` sinon |
> | Front | Bouton « Exporter » sur la liste, masqué hors rôle ; messages CA2 et CA3 ; téléchargement du fichier |
> | UI | Bouton et messages selon la maquette, bureau et mobile |
>
> **Matrice CA/RG → tests**
>
> | CA/RG | Cas (entrée → attendu) | Niveau | Test prévu |
> |---|---|---|---|
> | RG2 | 01/01 → 31/01 → accepté | unitaire | `periode de 31 jours acceptee` |
> | RG2 | 01/01 → 01/02 → refusé | unitaire | `periode de 32 jours refusee` |
> | RG2 | commande à 23 h 30 le 31/01, fuseau Paris → incluse | unitaire | `borne de fin incluse dans le fuseau du gestionnaire` |
> | RG1, RG4 | 2 commandes → en-tête + 2 lignes, `1 234,50` | unitaire | `colonnes et format des montants` |
> | RG3 | commande annulée → ligne « Annulée » | unitaire | `commande annulee incluse` |
> | CA1 | période valide → 200, CSV | intégration | `export d'une periode valide` |
> | CA2 | 32 jours → 422 ; message affiché | intégration + composant | `periode trop longue refusee` |
> | CA3 | aucune commande → 204 ; message affiché | intégration + composant | `periode sans commande` |
> | CA4 | rôle client → 403 ; bouton absent | intégration + composant | `export reserve au gestionnaire` |
> | UI | bureau et mobile conformes à la maquette | visuel manuel | captures validées par le dev |
>
> **Zones à figer** — La recherche par période de la liste (`RechercheCommandes`) : couverte par 3 tests, sans cas
> sur les bornes → filet à poser sur les bornes avant d'extraire la logique commune. L'export des clients : couvert,
> rien à ajouter.
>
> **Mode de test** — TDD pour le back (RG1 à RG4) ; test-après pour le bouton et les messages.
>
> **Points de vigilance** — Contrat : nouvelle route, aucun consommateur existant. Données : aucune migration.
> Configuration, feature flag : sans objet. Traductions : 3 textes, libellés anglais attendus (question ouverte de
> l'US). Sécurité : rôle vérifié côté back, pas seulement le bouton masqué. Performance : 31 jours ≈ 3 000 lignes au
> plus, export synchrone acceptable. Déploiement : back avant front.
>
> **Niveau de risque** — Moyen : code existant modifié (recherche par période), contrôle de droits.
>
> **Questions ouvertes** — Technique : extraire la logique de période dans un service commun, ou la dupliquer ?
> Recommandation : extraire, le filet couvre la recherche existante. Métier : aucune.
>
> **Hypothèses** — Le volume de 3 000 lignes vient des statistiques de production du mois le plus chargé : à
> confirmer par le PO.

## 2.4 — Relire et valider

| | |
|---|---|
| **Entrée** | Plan, matrice, zones à figer, mode de test |
| **Sortie** | Plan relu, corrigé et validé par le dev ; ou retour à l'étape 1 |
| **Qui** | Agent relecteur neuf (relit), agent ou IA (corrige), dev (tranche et valide) |

### Revue du plan par un agent indépendant

Une erreur de plan coûte une ligne à corriger ici, une MR à refaire plus tard.

#### Indépendance réelle

- Agent **neuf**, qui n'a ni écrit le plan ni lu la conversation qui l'a produit.
- Il reçoit l'US, le plan, le dépôt et la checklist. **Pas** l'argumentaire ni les conclusions de l'auteur.
- Il vérifie dans le code ce que le plan affirme.
- Il ne modifie rien : il rend des points.

#### Checklist de revue du plan

- [ ] Chaque CA et RG est couvert par le plan **et** par la matrice, cas limites compris.
- [ ] Rien n'est ajouté au-delà de l'US.
- [ ] Les affirmations sur l'existant sont vraies (vérifiées dans le code).
- [ ] Aucun consommateur ou appelant impacté n'est oublié.
- [ ] L'existant réutilisable n'est pas réécrit.
- [ ] L'architecture et les conventions du dépôt sont respectées.
- [ ] Les points de vigilance sont traités, pas seulement cochés.
- [ ] Les zones à figer sont complètes.
- [ ] Aucune règle métier n'a été inventée pour combler un trou de l'US.

#### Format des points

Chaque point : **gravité** (bloquant / à corriger / suggestion), constat, preuve, proposition. Exemple, sur une
première version du plan ci-dessus qui avait oublié le fuseau :

> **Bloquant** — RG2 : le plan calcule les bornes dans le fuseau du serveur.
> *Preuve* : `RechercheCommandes:42` reçoit des dates sans fuseau, et le plan réutilise ce calcul.
> *Proposition* : passer le fuseau du gestionnaire à la requête et ajouter le cas « 23 h 30 le 31/01 » à la matrice.

#### Corrections

- Le plan est corrigé, puis relu : le second tour ne part qu'une fois toutes les corrections retenues écrites dans
  le plan. Un point rejeté l'est avec une raison écrite.
- **2 tours au plus.** S'il reste un désaccord, ⏸ le dev tranche, avec l'état des lieux : points restants, positions
  des deux côtés.

### ⏸ Plan et revue validés par le dev

Décision **humaine**. Le dev lit le plan et les points de la revue.

Avant de dire oui, il doit pouvoir répondre :

- Est-ce que je sais expliquer ce plan sans l'IA ?
- Quel est le risque principal, et qu'est-ce qui le couvre ?
- Quelle hypothèse non vérifiée ferait tomber le plan ?

Issues :

- **Oui** → étape 3 (Réalisation). Le plan validé est conservé sur la branche, dans `docs/us/<CLE>[-<SOUS-CLE>]/plan.md`, avec sa fiche ticket, et commité sans code.
- **Non** → retour au plan avec les remarques.
- **Question métier** → retour au PO (étape 1).
- **Trop gros** → proposition de découpage ; l'US revient en affinage.

## Retour depuis l'étape 3 : « écart »

Un cas oublié ou une impossibilité technique apparaît pendant la réalisation.

- Le code s'arrête sur ce point ; **le plan est mis à jour** (impacts, matrice, filet) avant de reprendre.
- Écart local (un cas, un fichier de plus) → le dev valide la mise à jour.
- Écart qui change l'approche, le risque ou le contrat → nouvelle revue indépendante, puis ⏸ validation.
- Écart qui touche le *quoi* → PO (étape 1).
- Zone à figer découverte en route → son filet est posé avant de la modifier.

## Ce que l'IA fait et ne fait pas ici

| Elle fait | Elle ne fait pas |
|---|---|
| Explorer le code, citer ses sources | Modifier un fichier du dépôt |
| Proposer le plan, des variantes, une recommandation | Trancher un choix structurant ou le mode de test |
| Lister hypothèses et questions | Inventer une règle métier |
| Relire le plan, en agent séparé | Relire son propre plan et se déclarer indépendante |

## Pièges fréquents

- Plan qui paraphrase l'US sans dire ce qui change dans le code.
- Existant supposé et jamais lu.
- Matrice remplie après coup à partir des tests écrits.
- Revue complaisante : l'agent a reçu les conclusions de l'auteur et les confirme.
- Plan validé sans être lu, parce qu'il est long et bien présenté.
- Sur-conception : abstractions, options et gardes pour des cas que rien ne demande.
- Écart découvert en codant et contourné en silence, sans retour au plan.

## Indicateurs utiles

- Retours étape 3 → 2, et leur cause.
- Points de la revue humaine (étape 4) qui relevaient de la conception.
- Régressions sur des zones que le plan n'avait pas identifiées.

Ils servent en rétrospective à faire évoluer le gabarit et la checklist, pas à juger les personnes.

## Dans le kit

- `/conception <CLE>` : 2.1 à 2.3. Crée ou resynchronise la branche, explore et cite l'existant, rédige
  `docs/us/<CLE>[-<SOUS-CLE>]/plan.md` d'après le gabarit `.claude/skills/conception/plan.md`, applique les niveaux de risque et
  le seuil de conception collective de `.claude/skills/conception/seuils.md`. ⏸ sur le mode de test et sur tout
  choix structurant.
- `/revue-plan <CLE>` : 2.4. Revue par l'agent `relecteur-plan`, neuf, avec la checklist
  `.claude/skills/revue-plan/checklist.md` ; 2 tours au plus ; ⏸ validation du dev, puis commit du plan et de sa fiche ticket, sans code.
- Un écart découvert à l'étape 3 relance `/conception <CLE> --ecart` : mise à jour du plan, puis `/revue-plan` si
  l'approche, le risque ou le contrat change.
