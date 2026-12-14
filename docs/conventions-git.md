# Conventions git : branches et commits

Une seule source de vérité : `.claude/hooks/convention-git.sh`, utilisé par la skill `/branche`, par le hook
`garde-branche.sh` et par le hook git `commit-msg`. Ce document en décrit les règles.

## Nom de branche

```text
<trigramme>/<type>/<CLE>[-<SOUS-CLE>]-<titre-du-ticket>
abc/feature/PROJ-123-export-csv-des-reservations
abc/bugfix/PROJ-123-PROJ-124-prix-ttc-faux
```

| Partie | Règle |
|---|---|
| Trigramme | Celui du dev, 3 lettres minuscules. |
| Type | Liste fermée : `feature`, `bugfix`, `hotfix`, `refactor`, `chore`, `docs`, `test`. Une autre liste se règle par `CLAUDE_TYPES_BRANCHE` (séparée par des espaces). |
| Codes | Clé du ticket, puis celle du sous-ticket s'il y en a un. Chacune est libre : clé Jira (`PROJ-123`) ou numéro d'issue GitHub/GitLab (`12`), d'où `PROJ-123-PROJ-124` ou `12-13`. |
| Titre | Titre du ticket normalisé : minuscules, sans accent, sans espace, mots séparés par un seul `-`, 50 caractères au plus (coupé sur un mot). |

Le nom se construit, il ne se tape pas :

```bash
.claude/hooks/convention-git.sh nom abc feature PROJ-123 "Export CSV des réservations"
# abc/feature/PROJ-123-export-csv-des-reservations
```

La forme du nom ne dit pas ce qu'est un sous-ticket : dans `12-2024-rapport-annuel`, `2024` peut être un sous-ticket
ou le début du titre. C'est le ticket, lu par API, qui le dit. À la création, `/branche` enregistre donc les clés
lues dans le ticket dans la config git locale, avec
`.claude/hooks/convention-git.sh tickets <branche> <CLE> [<SOUS-CLE>]` (qui écrit `branch.<branche>.tickets`) ;
le hook `commit-msg` prend alors cette liste telle quelle. Sans cette config (branche créée à la main ou avant
cette règle), les clés sont déduites du nom, et un nombre en tête du titre y est lu comme une sous-clé.
`convention-git.sh tickets <branche>` affiche les clés admises.

## Message de commit

```text
<type>(<CLE>[-<SOUS-CLE>]): <titre à l'impératif, 72 caractères au plus, sans point final>

<description de ce qui est fait, et pourquoi>
```

- Le type suit la même liste que les branches : `feature(PROJ-123): …`, `test(PROJ-123): filet de non-régression sur
  la facturation`, `docs(PROJ-123): suivi du plan`.
- La description est obligatoire, séparée du titre par une ligne vide.
- Le ticket du commit doit être l'un de ceux de la branche : ceux de `branch.<branche>.tickets`, sinon ceux de son
  nom s'il est conforme.
- Les messages `Merge …`, `Revert "…"`, `fixup! …`, `squash! …` et `amend! …` ne sont pas contrôlés.

## Contrôles

| Contrôle | Quand | Activation |
|---|---|---|
| Hook git `commit-msg` (`.githooks/commit-msg`) | À chaque commit, par Claude ou à la main | Une fois par clone : `git config core.hooksPath .githooks` |
| `garde-branche.sh` | Avant toute écriture de Claude dans le dépôt | `CLAUDE_CONVENTION_BRANCHE=1` dans le bloc `env` de `.claude/settings.json` |

Le contrôle de branche reste désactivé par défaut pour ne pas bloquer un dépôt dont les branches existantes ne
suivent pas encore la convention. On ne contourne jamais un refus (`--no-verify`) : on renomme la branche
(`git branch -m <nom>`) ou on réécrit le message.
