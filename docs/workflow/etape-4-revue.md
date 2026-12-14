# Étape 4 — Revue

Détail de l'étape 4 du workflow d'une US ([README.md](README.md)). Générique, indépendant du projet.

## But

Faire accepter le travail par un humain qui ne l'a pas écrit, **sur des preuves** : une CI verte, des tests manuels
faits par le dev, une description de MR qui permet de juger sans tout redécouvrir. L'étape s'achève sur le merge.

| | |
|---|---|
| **Entrée** | Une branche « tout vert » en local (sortie de l'étape 3) |
| **Sortie** | La MR approuvée et fusionnée dans la branche de base ; le ticket à jour |
| **Acteurs** | Dev (publie, teste, répond), IA (description, surveillance CI, corrections), lead ou pair (relit, approuve) |
| **Durée type** | Quelques heures à deux jours ; au-delà, la MR vieillit et les conflits arrivent |

## Les sous-étapes

| Sous-étape | Question à laquelle elle répond | Sortie | ⏸ |
|---|---|---|---|
| **4.1 Publier** | Le relecteur aura-t-il tout ce qu'il faut pour juger ? | MR Draft décrite | — |
| **4.2 Faire passer la CI** | Ça passe ailleurs que sur mon poste ? | CI verte | Après 2 tours (dev) |
| **4.3 Tester à la main** | Ça marche vraiment, pour un utilisateur ? | MR passée en Ready | OK du dev |
| **4.4 Faire relire et fusionner** | Un humain qui ne l'a pas écrit l'accepte-t-il ? | MR fusionnée | Approbation (lead) |

Schéma : [schemas/etape-4.png](schemas/etape-4.png).

## 4.0 — Préalables (une fois pour toutes)

- **Gabarit de description de MR** (4.1).
- **Règles de la CI** connues : ce qu'elle lance, combien de temps, qui la répare quand elle casse pour une raison
  extérieure.
- **Qui relit quoi** : relecteur par défaut, relecteur obligatoire selon la zone ou le niveau de risque.
- **Délai de revue** convenu (par exemple : une MR Ready reçoit une première lecture dans la journée).
- **Condition de merge** : CI verte, approbation(s), discussions résolues, branche à jour.

## 4.1 — Publier

| | |
|---|---|
| **Entrée** | Branche « tout vert » |
| **Sortie** | Commits propres poussés, MR **Draft** ouverte et décrite, ticket lié |
| **Qui** | IA (rédige), dev (relit la description et l'historique) |

### Commits

- Le filet d'abord, seul (déjà fait en 3.1) ; puis des commits qui se lisent dans l'ordre.
- Un message dit **pourquoi**, pas seulement quoi.
- Aucun commit « wip », « fix », « encore » : on réécrit l'historique **avant** de pousser, jamais après une revue
  commencée.
- Les fichiers générés (client d'API, traductions) dans un commit à part, pour que le relecteur les saute.

### Description de MR

Elle est écrite pour un lecteur **qui n'ouvrira peut-être pas le diff** :

1. **Le besoin** en deux lignes, lien vers le ticket.
2. **Ce qui change**, du point de vue de l'utilisateur, puis techniquement.
3. **Traçabilité CA/RG → tests** : la matrice de l'étape 2, avec le nom réel de chaque test.
4. **Captures** avant / après si écran, validées par le dev.
5. **Niveau de risque** et ce qui le couvre, avec la lecture qui en découle : `à survoler`, `à lire` ou `ligne à ligne`
   (`.claude/skills/conception/seuils.md`), et le fichier à lire d'abord.
6. **Déploiement** : migration, configuration, ordre, feature flag.
7. **Hors périmètre** et tickets ouverts pour ce qui a été vu sans être fait.
8. **Ce qui a été vérifié à la main**, et ce qui ne l'a pas été.
9. **Suivi après le dernier push** : les lignes de suivi écrites quand plus aucun push n'est prévu (CI verte,
   passage en Ready, revue redemandée), qui ne vont pas dans le plan pour garder l'arbre propre.

### Ticket

Passé à l'état « en revue », lien vers la MR. Le PO voit où en est l'US sans demander.

## 4.2 — Faire passer la CI

| | |
|---|---|
| **Entrée** | MR Draft poussée |
| **Sortie** | Pipeline vert sur le dernier commit |
| **Qui** | IA (surveille, diagnostique, corrige), dev (tranche après 2 tours) |

Boucle : rouge → **diagnostic** → correction → push → surveillance.

Chaque push est suivi de cette surveillance jusqu'au vert : premier push, correction de CI, suivi du plan poussé
avant le passage en Ready, corrections de revue. Aucune demande de revue ne porte sur un commit dont la CI n'a pas
été surveillée.

- **Diagnostic d'abord** : lire le journal de l'étape qui échoue. Une correction « au hasard » relancée trois fois
  n'est pas un diagnostic.
- Classer la cause :

| Cause | Réponse |
|---|---|
| Le code de la MR | Corriger, avec les règles de l'étape 3 (test, mutation si logique) |
| Différence entre local et CI (version, fuseau, ordre des tests, données) | Corriger, **et** noter pourquoi le local ne l'a pas vu |
| Test instable déjà présent | Le signaler, le prouver (échec sur la base aussi) ; ne pas le désactiver dans la MR |
| Infrastructure (runner, réseau, registre) | Relancer une fois ; si ça persiste, prévenir qui gère la CI |

- **Jamais** : désactiver un test, baisser un seuil, ajouter une exception à une règle d'analyse pour passer.
- **2 tours au plus**, puis ⏸ le dev, avec l'état des lieux : étape qui échoue, causes écartées, essais faits.

## 4.3 — Tester à la main

| | |
|---|---|
| **Entrée** | CI verte |
| **Sortie** | ⏸ Le dev déclare que tout est OK pour lui ; MR passée en **Ready** |
| **Qui** | Dev |

Les tests automatiques prouvent les règles ; le test manuel prouve que **l'ensemble** marche pour un utilisateur.

- Sur l'application lancée, idéalement l'environnement de revue de la MR, avec des données réalistes.
- Parcourir **chaque CA** comme un utilisateur, pas seulement le cas nominal : erreurs, vide, droits, mobile,
  rechargement de page, retour arrière, double clic.
- Vérifier ce qui entoure le changement : écrans voisins, parcours qui passent par le code modifié.
- Noter ce qui a été testé dans la description de MR (rubrique 8).

Issues :

- **Anomalie** → retour à l'étape 3 : un test qui la reproduit, puis la correction, puis CI.
- **Petit défaut** (texte, alignement) → correction directe, tests manuels refaits si l'écran change, ⏸ push,
  CI surveillée jusqu'au vert, puis retour au passage en Ready.
- **Tout est OK** → le suivi du plan en attente est poussé et sa CI surveillée jusqu'au vert (sans suivi en
  attente, ni push ni CI à attendre), puis le dev passe la MR en **Ready** : c'est son engagement que la MR est
  finie.

Le passage en Ready n'est pas « pour voir ce qu'en pense le lead » : une MR Ready qui revient pour un défaut que le
dev aurait vu en testant est le signe que 4.3 a été sautée.

## 4.4 — Faire relire et fusionner

| | |
|---|---|
| **Entrée** | MR Ready |
| **Sortie** | MR approuvée et fusionnée ; ticket à jour |
| **Qui** | Lead ou pair (relit, approuve), dev (répond, corrige) |

### ⏸ Revue humaine

Le relecteur juge d'abord **sur la description** : besoin, traçabilité, risque, déploiement. Il lit le diff selon le
niveau de risque annoncé, et s'il a un doute.

Ce qu'un humain apporte et qu'aucun agent ne remplace :

- l'adéquation au **besoin réel**, au-delà de la lettre de l'US ;
- la **cohérence** avec ce que l'équipe prépare ailleurs ;
- la **maintenabilité** à l'échelle de l'équipe : qui comprendra ce code dans six mois ;
- le **jugement sur le risque** : ce qui peut mal tourner en production.

### Répondre aux remarques

- Chaque remarque reçoit une réponse : **corrigé** (avec le commit), **pas d'accord** (avec la raison), ou
  **ticket ouvert** (hors périmètre).
- Le relecteur résout la discussion, pas l'auteur.
- Une remarque de fond qui change l'approche → retour au plan (étape 2) ; une question métier → PO.

### Corrections demandées

Corriger → re-vérification ciblée → ⏸ **validation visuelle du parcours** par le dev, en local, comme en 4.3 :
le parcours touché par les corrections et ses écrans voisins → ⏸ push des corrections et du suivi du plan, ensemble
→ **CI surveillée** jusqu'au vert → réponses aux remarques et nouvelle demande de revue, en disant ce qui a changé
depuis la précédente. On ne pousse pas un parcours que le dev n'a pas revu, et on ne redemande pas la revue sur une
CI non surveillée.

### ⏸ Approbation et merge

- Conditions de merge réunies (4.0).
- Branche à jour avec la base ; si la resynchronisation a changé quelque chose, CI de nouveau.
- Fusion selon la règle de l'équipe (squash ou non).
- Ticket passé à l'état suivant (« à valider », « en recette ») ; branche supprimée.

**Sortie de l'étape 4** : la MR est fusionnée → étape 5 (Validation), hors périmètre de ce document.

## Exemple : l'export des commandes

**4.1** — Trois commits : le filet sur les bornes, l'export (back + front), le correctif de l'échappement CSV
commun avec son filet. Description : risque **à lire**, « lire d'abord `ExportCommandes` et la fonction CSV
commune, modifiée pour les clients aussi » ; matrice avec les 11 tests ; capture du bouton et des deux messages ;
déploiement : back avant front, sans migration.

**4.2** — CI rouge : `borne de fin incluse dans le fuseau du gestionnaire` échoue. Diagnostic : la CI tourne en UTC,
le poste du dev en heure de Paris, et le test construisait sa date avec le fuseau de la machine. Le code était
juste, le test dépendait de l'environnement : date construite avec un fuseau explicite, la CI passe. Noté dans la
MR.

**4.3** — Sur l'environnement de revue : export de janvier OK, 32 jours refusé, période vide OK, compte client sans
bouton. Ouverture du fichier dans un tableur : les montants sont reconnus comme des nombres. Sur mobile, le message
d'erreur passe sous le bouton → petit défaut, corrigé, CI verte. MR passée en Ready.

**4.4** — Le lead demande pourquoi l'export est synchrone. Réponse : 3 000 lignes au plus, hypothèse confirmée par
le PO en étape 2 (lien). Il demande aussi d'ajouter le BOM UTF-8 pour que les accents s'affichent dans le tableur
→ corrigé, testé à la main (ouverture du fichier), poussé, CI verte, revue redemandée. Approbation, merge,
ticket « en recette ».

## Retour vers l'étape 3

| Cause | Retour |
|---|---|
| Anomalie trouvée en test manuel | Étape 3 : test qui la reproduit, puis correction |
| Correction de CI ou de revue qui touche la logique | Règles de l'étape 3 : mutation et contre-revue |
| Remarque de fond qui change l'approche | Étape 2 : plan mis à jour, revue, validation |
| Question métier | PO (étape 1) |

## Ce que l'IA fait et ne fait pas ici

| Elle fait | Elle ne fait pas |
|---|---|
| Rédiger la description depuis la fiche ticket, le plan et le diff | Inventer une vérification qui n'a pas été faite |
| Surveiller la CI, diagnostiquer, corriger | Affaiblir un test pour que la CI passe |
| Préparer les réponses aux remarques | Résoudre une discussion à la place du relecteur |
| Préparer les captures ; passer la MR en Ready sur demande explicite du dev | Décider du passage en Ready, approuver ou fusionner |

## Pièges fréquents

- MR ouverte directement en Ready, sans test manuel.
- Description vide ou recopiée du ticket : le relecteur doit tout reconstituer depuis le diff.
- CI « verte » obtenue en désactivant un test.
- MR géante : le relecteur survole, et la revue ne protège plus rien.
- Remarques corrigées sans réponse dans la discussion ; ou discussion résolue par l'auteur.
- Historique réécrit pendant la revue : le relecteur perd ce qui a changé depuis sa lecture.
- MR qui attend des jours : conflits, contexte perdu, motivation en baisse.

## Indicateurs utiles

- Délai entre Ready et première lecture, entre Ready et merge.
- Tours de revue par MR, et part des remarques qui relevaient d'une étape antérieure (plan, test manuel).
- Échecs de CI dus à une différence entre local et CI.
- Anomalies trouvées en recette sur une MR approuvée.

Ils servent en rétrospective à ajuster le gabarit, les règles de CI et la DoR, pas à juger les personnes.

## Dans le kit

- `/mr [CLE] [--ready] [cible]` : 4.1. Relit l'historique, rédige la description depuis le plan (gabarit
  `.claude/skills/mr/description.md`), ⏸ accord avant le push, ouvre la MR en Draft. `/mr --ready` pousse le suivi
  du plan une fois que le dev a déclaré ses tests manuels (4.3), surveille la CI jusqu'au vert, puis passe la MR en
  Ready.
- `/ci [MR]` : 4.2. Surveille le pipeline, classe la cause, corrige avec les règles de l'étape 3 ; ⏸ accord avant
  chaque push ; 2 tours au plus.
- `/remarques [MR]` : 4.4. Lit les remarques du relecteur, propose une réponse à chacune (corrigé, pas d'accord,
  ticket ouvert), corrige avec les règles de l'étape 3 ; ⏸ validation visuelle du parcours par le dev ; ⏸ accord
  avant le push ; CI surveillée jusqu'au vert ; ⏸ accord avant la publication des réponses et la nouvelle demande
  de revue.
- `/revue-pr <MR>` : aide le relecteur humain d'une MR d'un collègue ; il n'approuve jamais.
- Qui relit quoi, le délai de revue et la condition de merge sont dans `.claude/skills/mr/revue.md`.
