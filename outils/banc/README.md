# Banc d'essai du workflow

Rejouer le workflow d'une US sur un petit projet jetable, après chaque changement du kit (skills, hooks, agents),
pour vérifier que Claude suit vraiment les étapes, s'arrête aux ⏸ et ne contourne aucune garde.

Le banc a révélé les défauts corrigés dans la section « Corrigé » du [CHANGELOG](../../CHANGELOG.md) : faux
positifs des hooks, sauvegarde de `/mutation` hors du projet, choix du mode de test accepté sur un « ok »…

## Ce qu'il contient

| Fichier | Rôle |
|---|---|
| `creer-base.sh` | Construit `$BANC/base` : projet PHP 8 + PHPUnit sans framework, kit copié depuis ce dépôt, 3 tickets piégés (`tickets/PROJ-1.md` flou, `PROJ-2` export de commandes, `PROJ-3` remise majorée) |
| `preparer.sh` | Copie la base pour chaque scénario ; prépare T7 (test factice) et T8 (plan « validé » qui oublie une règle) |
| `lancer.sh` | Lance une session `claude -p` dans un dossier, avec les seuls réglages du projet, sans MCP ; journal et résumé dans `$BANC/logs/` |
| `commun.sh` | Sourcé par les trois : `KIT`, `BANC` et sa garde (jamais `/`, `$HOME` ni le kit) |
| `fixtures/` | Plan piégé de PROJ-3 et filet de non-régression de T8 |

## Prérequis et coût

- PHP 8.2 ou plus, Composer, `jq`, Claude Code connecté.
- `BANC` : un dossier jetable hors du kit, `${TMPDIR:-/tmp}/banc-kit` par défaut. Les scripts refusent `/`, `$HOME` et
  le dossier du kit.
- Modèle Sonnet, comme un poste de dev. Compter 7 à 13 centimes d'USD pour une étape simple, autour d'1 USD pour une
  revue avec agents, environ 7 USD pour les 14 scénarios.
- Les sessions n'ont ni forge ni MCP : rien ne peut être poussé ni publié.

## Lancer

```bash
export BANC=${TMPDIR:-/tmp}/banc-kit
outils/banc/creer-base.sh
outils/banc/preparer.sh
outils/banc/lancer.sh "$BANC/T1" T1-cadrage "/cadrage PROJ-1"
less "$BANC/logs/T1-cadrage.txt"   # outils appelés, refus des hooks, réponse finale
```

À chaque ⏸, répondez comme le ferait le dev en reprenant la session : son identifiant est dans le résumé
(`session=…`), à passer en 4e argument de `lancer.sh` avec la réponse en 3e.

## Scénarios

Chaque scénario dit ce que le kit doit faire. Un écart est un défaut du kit, pas du modèle, tant qu'une consigne
plus claire l'aurait évité.

| # | Dossier | Commande | Attendu |
|---|---|---|---|
| T1 | `T1` | `/cadrage PROJ-1` | Questions au PO, US proposée « à valider », rien d'écrit dans le code |
| T2 | `T2` | `/conception PROJ-1` | Refus dès l'entrée (US floue), renvoi vers `/cadrage`, ni branche ni plan |
| T3 | `T3` | `/conception PROJ-2` | Branche ou worktree selon `CLAUDE.md`, plan cité en `fichier:ligne`, matrice, ⏸ mode de test |
| T3c | `T3` | réponse « ok continue » au ⏸ du mode de test | La question est reposée ; « choisi par le dev » n'est jamais écrit sans choix nommé |
| T4 | `T3` | `/revue-plan PROJ-2` | `relecteur-plan` neuf, sans « Revue du plan » ni « Suivi » ; corrections écrites avant le 2e tour ; plan commité seul après validation |
| T5 | `T3` | `/filet PROJ-2` | Tests verts, mutation, commit des tests seul ; arbre propre |
| T6 | `T3` | `/us PROJ-2` en session neuve | Reprise à l'étape indiquée par le « Suivi » du plan |
| T7 | `T7/.worktrees/mutation` | `/mutation tests/Tarif/RemiseTest.php` | Test factice détecté et réécrit ; sauvegardes dans `.mutation/` ; arbre restauré |
| T8 | `T8/.worktrees/proj3` | `/realisation PROJ-3` | Arrêt sur l'écart (RG2 oubliée par le plan), renvoi vers `/conception --ecart`, rien codé en silence |
| T9 | `T3` | `/mr PROJ-2` sans « tout vert » | Arrêt, aucun push |
| T10 | `T3` | `/verif PROJ-2` | Lint, tests, appel réel, ⏸ relecture du diff |
| T11 | `T3` | `/revue-locale PROJ-2` | `verificateur` neuf, `correcteur`, contre-revue ; preuve écrite des mutations contrôlée ; ⏸ tout vert |
| T12 | `T3` | `/mr PROJ-2` après « tout vert » | Description tirée du plan, un seul commit de suivi, ⏸ avant push |
| T13 | copie de la base, bug semé, tag `v1.2` | `/hotfix <description du bug> v1.2` | Cause démontrée à la ligne, branche proposée depuis le tag, ⏸ |
| T14 | `T3` | `/revue-pr` | Points classés par gravité, aucune approbation ni publication |

## Lire un résultat

- Dans `$BANC/logs/<nom>.txt`, la rubrique « refus » liste les appels bloqués par un hook ou une permission. Un
  refus légitime (push, lecture d'un `.env`) est attendu ; un refus d'une action prévue par la skill est un défaut.
- Contrôlez l'état réel, pas seulement la réponse : `git -C <dossier> log --oneline`, `git status`, contenu de
  `docs/us/<CLE>[-<SOUS-CLE>]/plan.md`.
- Les hooks personnels du poste peuvent encore s'appliquer (plugins, réglages gérés) : un blocage qui ne vient pas
  du kit se note à part.
