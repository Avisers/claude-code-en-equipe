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
| Codes | Clé du ticket (`PROJ-123`, ou numéro d'issue `12`), puis celle du sous-ticket s'il y en a un. |
| Titre | Titre du ticket normalisé : minuscules, sans accent, sans espace, mots séparés par un seul `-`, 50 caractères au plus (coupé sur un mot). |

Le nom se construit, il ne se tape pas :

```bash
.claude/hooks/convention-git.sh nom abc feature PROJ-123 "Export CSV des réservations"
# abc/feature/PROJ-123-export-csv-des-reservations
```

## Message de commit

```text
<type>(<CLE>[-<SOUS-CLE>]): <titre à l'impératif, 72 caractères au plus, sans point final>

<description de ce qui est fait, et pourquoi>
```

- Le type suit la même liste que les branches : `feature(PROJ-123): …`, `test(PROJ-123): filet de non-régression sur
  la facturation`, `docs(PROJ-123): suivi du plan`.
- La description est obligatoire, séparée du titre par une ligne vide.
- Sur une branche conforme, le ticket du commit doit être l'un de ceux de la branche.
- Les messages `Merge …`, `Revert "…"`, `fixup! …`, `squash! …` et `amend! …` ne sont pas contrôlés.

## Contrôles

| Contrôle | Quand | Activation |
|---|---|---|
| Hook git `commit-msg` (`.githooks/commit-msg`) | À chaque commit, par Claude ou à la main | Une fois par clone : `git config core.hooksPath .githooks` |
| `garde-branche.sh` | Avant toute écriture de Claude dans le dépôt | `CLAUDE_CONVENTION_BRANCHE=1` dans le bloc `env` de `.claude/settings.json` |

Le contrôle de branche reste désactivé par défaut pour ne pas bloquer un dépôt dont les branches existantes ne
suivent pas encore la convention. On ne contourne jamais un refus (`--no-verify`) : on renomme la branche
(`git branch -m <nom>`) ou on réécrit le message.
