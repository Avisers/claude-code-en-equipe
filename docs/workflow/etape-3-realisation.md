# Étape 3 — Réalisation

Détail de l'étape 3 du workflow d'une US ([README.md](README.md)). Générique, indépendant du projet.

## But

Transformer un plan validé en un code **dont le comportement est prouvé**, vérifié et relu en local, avant de le
montrer à qui que ce soit. La réalisation suit le plan ; elle ne le réécrit pas en silence.

| | |
|---|---|
| **Entrée** | Un plan technique validé (matrice CA/RG → tests, zones à figer, mode de test) sur une branche à jour |
| **Sortie** | Un code complet, des tests prouvés, des vérifications locales vertes, une revue locale soldée |
| **Acteurs** | Dev (pilote et assume), IA (écrit le code et les tests), agent relecteur indépendant, agent correcteur |
| **Durée type** | De quelques heures à quelques jours ; l'essentiel du sprint |

## Les sous-étapes

| Sous-étape | Question à laquelle elle répond | Sortie | ⏸ |
|---|---|---|---|
| **3.1 Poser le filet** | Saura-t-on si on casse l'existant ? | Filet commité seul | — |
| **3.2 Coder et prouver** | Le code fait-il ce que dit l'US, et les tests le prouvent-ils ? | Code + tests vus rouges | Écart → retour au plan |
| **3.3 Vérifier** | Tout passe-t-il, et le dev assume-t-il chaque ligne ? | Vérifications vertes, diff relu | — |
| **3.4 Faire relire et corriger** | Un regard neuf trouve-t-il un défaut ? | Revue soldée | Tout vert (dev) |

Schéma : [schemas/etape-3.png](schemas/etape-3.png).

## 3.0 — Préalables (une fois pour toutes)

- **Commandes de vérification** réunies en un seul endroit : lint, types, architecture, tests.
- **Environnement local** capable de jouer la suite et de lancer l'application.
- **Conventions de test** écrites : niveaux, nommage, doublures autorisées, jeux de données.
- **Checklist de revue de code** (3.4), revue en rétrospective.

## 3.1 — Poser le filet de non-régression

| | |
|---|---|
| **Entrée** | Zones à figer du plan |
| **Sortie** | Un commit qui ne contient que le filet, vert et prouvé par mutation |
| **Qui** | IA (écrit et mute), dev (vérifie que le filet décrit bien l'existant) |

Obligatoire dès que du code existant est touché ; sans objet pour du code entièrement neuf.

1. **Posé** : des tests qui décrivent le comportement **actuel**, même discutable, sur les zones à figer du plan.
2. **Vert** sur le code non modifié.
3. **Prouvé par mutation** : casser volontairement le code visé, le filet doit rougir ; remettre le code.
4. **Commité seul**, avant toute ligne de code de l'US.

Une bizarrerie découverte en posant le filet est signalée, pas corrigée au passage : si elle doit changer, c'est
une décision (plan, ou PO si elle est métier).

Un comportement que l'US change volontairement fera rougir le filet : le test est alors mis à jour **avec le CA/RG
qui le justifie**.

## 3.2 — Coder et prouver

| | |
|---|---|
| **Entrée** | Filet commité, matrice, mode de test |
| **Sortie** | Le code de l'US ; chaque ligne de la matrice couverte par un test vu rouge |
| **Qui** | IA (code, tests, mutation), dev (pilote, tranche les écarts) |

### Écrire le code, selon le mode choisi

#### TDD

1. **Rouge** : un test d'une ligne de la matrice, qui échoue **pour la bonne raison** (l'assertion, pas une erreur
   de compilation ou de montage).
2. **Vert** : le code minimal qui le fait passer.
3. **Refactor** : simplifier, tests verts.

#### Test-après

1. Écrire le code d'un morceau cohérent.
2. Écrire ses tests **depuis la matrice et l'US**, pas depuis le code : un test recopié sur le code confirme aussi
   ses erreurs.
3. Vert.

#### Dans les deux cas

- Avancer par petits pas, chacun vert et relisible.
- Suivre les motifs du code voisin ; rien au-delà du plan.
- Le refactoring sans lien avec l'US part dans un autre ticket.
- Un cas oublié ou une impossibilité technique → **retour au plan** (étape 2, « écart »).
- Une question métier → PO, jamais une hypothèse codée.
- Resynchroniser avec la branche de base régulièrement, et au plus tard avant les vérifications locales.

### Preuve des tests par mutation

Un test vert ne prouve rien tant qu'on ne l'a pas vu rougir.

- Pour chaque règle de l'US : casser le code qui la porte (inverser une condition, décaler une borne, supprimer un
  appel, renvoyer une valeur fixe), lancer le test, **il doit rougir**.
- **Test resté vert** → test factice → réécrit, puis remuté.
- Mutation **ciblée sur le diff**, pas sur tout le dépôt.
- Le code est restauré après chaque mutation ; vérifier le diff avant de continuer.
- En TDD, le rouge initial ne dispense pas de la mutation sur la logique ajoutée ensuite (refactoring, cas limites).

Signes d'un test factice : il teste la doublure, il n'affirme rien de précis (« pas d'erreur », « non nul »), il
appelle une méthode interne au lieu de reproduire l'action réelle, il reconstruit le calcul qu'il prétend vérifier.

### Les tests

| Type | Quand | Ce qu'il prouve |
|---|---|---|
| Unitaires | toujours | les règles et leurs cas limites |
| Intégration | base, API, service, message | les pièces s'emboîtent réellement |
| Non-régression | code existant touché | le reste n'a pas bougé |
| E2E | parcours utilisateur | le chemin complet fonctionne |
| Visuel navigateur / mobile | UI | l'écran est conforme à la maquette, états d'erreur, vides et de chargement compris |

- Toute ligne de la matrice a son test ou sa vérification manuelle faite.
- Les **captures** d'écran sont validées par un humain : l'IA les produit, elle ne juge pas seule la conformité.
- Un test instable est un défaut à traiter, pas à relancer jusqu'au vert.

## 3.3 — Vérifier

| | |
|---|---|
| **Entrée** | Code et tests de 3.2 |
| **Sortie** | Vérifications vertes sur une branche à jour ; diff relu par le dev |
| **Qui** | IA (lance et diagnostique), dev (relit le diff) |

### Vérifications locales

Lint · types · règles d'architecture · suite de tests · et selon le diff : traductions, client d'API généré,
migration rejouée sur une base réaliste.

**Règle sur le rouge** : on ne désactive pas, on n'ignore pas, on n'affaiblit pas un test ou une règle pour passer.
Chaque rouge est tranché : bug du code, ou test devenu faux — et alors quel CA/RG le justifie. Un rouge déjà
présent sur la base est signalé, pas absorbé en silence.

### Relecture du diff par le dev

Avant la revue de l'agent, le dev lit son diff en entier.

- Aucun fichier parasite, secret, trace de débogage ou code mort.
- Il sait expliquer chaque changement ; ce qu'il ne comprend pas ne part pas.

## 3.4 — Faire relire et corriger

| | |
|---|---|
| **Entrée** | Diff vérifié et relu |
| **Sortie** | Revue soldée, ⏸ « tout vert » prononcé par le dev |
| **Qui** | Agent relecteur neuf, agent correcteur neuf, dev (tranche) |

### Revue de code locale par un agent indépendant

Agent neuf, qui n'a pas écrit le code : il reçoit l'US, le plan et le diff, pas les explications de l'auteur.
Il ne modifie rien.

**Limite** : en lecture seule (hook `perimetre-agent.sh`), l'agent ne rejoue pas les mutations. Il contrôle leur
preuve écrite dans la matrice (`fichier:ligne`, changement, test qui a rougi) et rejette une ligne vide, vague ou
invraisemblable. Sur un risque **élevé**, le dev rejoue `/mutation` sur le diff avant « tout vert ».

#### Checklist

- [ ] Chaque CA et RG est implémenté, cas limites compris.
- [ ] Le code suit le plan ; les écarts sont déclarés.
- [ ] Pas de bug, de faille de sécurité ni de fuite de données.
- [ ] Les tests prouvent ce qu'ils annoncent : preuve écrite de chaque mutation dans la matrice.
- [ ] Conventions et architecture respectées ; pas de duplication de l'existant.
- [ ] Rien hors périmètre, pas de code mort.

Chaque point : **gravité** (bloquant / à corriger / suggestion), `fichier:ligne`, scénario d'échec, proposition.

### Corrections

1. **Agent neuf** pour corriger, avec les points retenus. Un point rejeté l'est avec une raison écrite.
2. **Logique touchée ?** → mutation sur la logique corrigée **+ contre-revue** de la correction.
3. **Re-vérification ciblée** de ce qui a été touché.
4. **2 tours au plus**, puis ⏸ le dev tranche avec l'état des lieux : points restants, essais faits, positions.

### ⏸ Tout vert ?

Décision **humaine**. Conditions :

- [ ] Filet vert, commité avant le code.
- [ ] Matrice entièrement couverte, tests prouvés par mutation.
- [ ] Vérifications locales vertes sur une branche à jour de sa base.
- [ ] Revue locale soldée.
- [ ] Écarts reportés dans le plan.

**Oui** → étape 4 (Revue). **Non** → retour au point qui échoue.

## Exemple : l'export des commandes

Suite du plan de l'étape 2 (US « Exporter les commandes d'une période »).

**3.1 — Filet.** La recherche par période de la liste n'a aucun test sur ses bornes. Trois tests de caractérisation
sont posés sur le code actuel : commande le premier jour incluse, commande le dernier jour incluse, commande le
lendemain exclue. Verts. Mutation : `<=` remplacé par `<` sur la borne de fin → le deuxième test rougit. Code
restauré. Commit : « filet : bornes de la recherche de commandes par période ».

**3.2 — Coder et prouver.** Back en TDD :

| Pas | Test | Rouge pour la bonne raison ? | Code |
|---|---|---|---|
| 1 | `periode de 32 jours refusee` | Oui : aucune exception levée | Contrôle de la durée |
| 2 | `periode de 31 jours acceptee` | Non, déjà vert → test conservé, borne vérifiée par mutation | — |
| 3 | `borne de fin incluse dans le fuseau du gestionnaire` | Oui : commande de 23 h 30 absente | Fuseau passé à la requête |
| 4 | `colonnes et format des montants` | Oui : `1234.5` au lieu de `1 234,50` | Formatage RG4 |

Mutation sur le diff : suppression du contrôle de rôle → `export reserve au gestionnaire` rougit ; montant non
formaté → test 4 rougit ; statut « Annulée » remplacé par le statut brut → `commande annulee incluse` **reste
vert**. Le test ne vérifiait que le nombre de lignes : réécrit pour affirmer le libellé, remuté, il rougit.

Front en test-après : bouton et messages, puis tests de composant qui cliquent réellement sur le bouton.

**Écart découvert** : l'écriture CSV des clients échappe mal les points-virgules dans les noms. Non demandé par
l'US → signalé dans un ticket, pas corrigé. Mais un nom de client avec `;` casserait l'export des commandes (RG1)
→ retour au plan : cas ajouté à la matrice, validé par le dev, test écrit, correction faite dans la fonction
commune, filet de l'export des clients complété avant.

**3.3 — Vérifier.** Lint, types, architecture, suite : verts. Relecture du dev : un `console.log` oublié dans le
composant, retiré.

**3.4 — Relire et corriger.** L'agent relecteur relève :

> **À corriger** — `ExportCommandes:57` : le nom du fichier téléchargé n'a pas de date ; deux exports successifs
> s'écrasent dans le dossier de l'utilisateur. *Proposition* : `commandes-AAAA-MM-JJ-AAAA-MM-JJ.csv`.
>
> **Suggestion** — extraire le contrôle des 31 jours dans une constante nommée.

Le dev retient les deux. Un agent neuf corrige ; le nom de fichier n'est pas de la logique métier : pas de
mutation, re-vérification ciblée. Le dev prononce « tout vert ».

## Retour depuis l'étape 4

- Échec de CI ou remarque du lead : correction avec les mêmes règles (test, mutation si logique, vérification
  ciblée).
- Anomalie trouvée en test manuel : d'abord un test qui la reproduit, ensuite la correction.

## Ce que l'IA fait et ne fait pas ici

| Elle fait | Elle ne fait pas |
|---|---|
| Écrire code et tests selon le plan | S'écarter du plan sans le dire |
| Muter, vérifier, diagnostiquer | Affaiblir un test pour obtenir du vert |
| Signaler écarts et bizarreries | Corriger au passage ce que l'US ne demande pas |
| Relire et corriger, en agents séparés | Annoncer « tout vert » sans avoir lancé les commandes |

## Pièges fréquents

- Filet posé après le code : il fige le nouveau comportement, pas l'ancien.
- Tests écrits pour la couverture, jamais vus rouges.
- Assertion assouplie ou test supprimé « parce qu'il gênait ».
- Diff gonflé par des refactorings d'opportunité, impossible à relire.
- Correction de revue non retestée, qui introduit le bug suivant.
- Boucle automatique qui tourne sans fin au lieu de remonter à l'humain.
- Synchronisation avec la base repoussée à la fin, conflits et surprises compris.

## Indicateurs utiles

- Tests restés verts à la mutation.
- Échecs de CI qui auraient dû être vus en local.
- Régressions sur des zones sans filet.
- Boucles ayant atteint le plafond des 2 tours.

Ils servent en rétrospective à ajuster les conventions et les checklists, pas à juger les personnes.

## Dans le kit

- `/filet <CLE>` : 3.1, d'après les zones à figer du plan ; commit `test(<CLE>): filet de non-régression sur <zone>` seul (`docs/conventions-git.md`).
- `/realisation <CLE>` : 3.2, selon le mode de test noté dans le plan ; s'arrête sur tout écart.
- `/mutation [fichier | diff]` : la preuve par mutation, utilisable seule. À la main par défaut ; avec l'outil de la
  stack s'il est déjà installé (Infection, Stryker, PIT, mutmut, Stryker.NET), limité au diff.
- `/verif` : 3.3, avec les commandes de `CLAUDE.md` et la vérification visuelle si l'écran change.
- `/revue-locale <CLE>` : 3.4, agent `verificateur` neuf avec la checklist `.claude/skills/revue-locale/checklist.md`,
  plus `relecteur-securite` si la zone est sensible ; corrections par l'agent `correcteur`, neuf ; 2 tours au plus ;
  ⏸ « tout vert » du dev.

## Annexe — Correctif urgent

Un bug de production ne peut pas attendre un affinage ni un sprint. Le workflow est raccourci, **pas la preuve**.
Skills : `/incident` (diagnostic depuis Sentry) puis `/hotfix`.

| Étape | Workflow de base | Correctif urgent |
|---|---|---|
| 1. Cadrage | US Ready, DoR | Le symptôme, l'impact et le comportement attendu, écrits dans le ticket ; pas de DoR |
| 2. Conception | Plan complet, revue indépendante | Plan court (cause démontrée, correctif minimal, zones touchées) dans `docs/us/<CLE>[-<SOUS-CLE>]/plan.md` ; revue du plan facultative, obligatoire si le risque est élevé ; ⏸ validation du dev |
| 3.1 Filet | Si code existant touché | **Obligatoire** : un filet sur le voisinage si la zone n'a pas de tests, commité seul, puis un test qui reproduit le bug (rouge sur la version de prod) |
| 3.2 Coder | Selon le mode choisi | Toujours en TDD : le test du bug d'abord ; le plus petit diff qui le fait passer |
| Mutation | Sur le diff | **Obligatoire** sur la ligne corrigée |
| 3.3 – 3.4 | Vérifications, revue locale | Identiques, 1 tour de revue au plus avant ⏸ du dev |
| 4. Revue | MR Draft, tests manuels, revue du lead | MR vers la branche de prod ; revue humaine obligatoire, même accélérée ; puis report (backport) sur les branches maintenues |

Le refactoring, l'amélioration et la cause profonde partent dans un ticket qui, lui, suit le workflow de base.
Le post-mortem se fait avec `/incident`.
