# Claude Code en équipe

Un kit pour qu'une équipe de développeurs utilise Claude Code **de la même façon**,
sans perdre la maîtrise du code ni la sécurité : contexte de projet partagé,
un workflow d'US commun du cadrage au merge, une skill par étape, agents spécialisés, garde-fous
automatiques, politique déployable par la DSI et vérification en CI.

> **English summary.** A starter kit to adopt Claude Code as a team, from ticket to
> merge request: a shared `CLAUDE.md` template, a 4-step user story workflow (scoping,
> design, build, review) with one skill per step (`/us`, `/cadrage`, `/conception`, `/filet`,
> `/mutation`, `/revue-locale`, `/mr`, `/ci`…), specialised subagents, hooks
> (secret scanning, quality, destructive command guard, branch guard, audit log),
> a security review skill, enterprise managed settings (MDM), MCP templates (Jira,
> Confluence, GitLab, GitHub, Sentry, SonarQube), Bedrock/Vertex/OTel samples and
> GitHub/GitLab CI. Examples for Symfony, Angular, Java Spring, .NET and FastAPI.
> Docs are in French. MIT licensed.

## Pourquoi

Quand chaque développeur utilise l'IA à sa manière, la revue de code découvre des
fichiers que personne n'a vraiment écrits, et les failles classiques reviennent :
contrôle d'accès fait seulement dans l'interface, secrets dans le code, requêtes
construites à la main. Ce kit versionne les règles dans le dépôt, pour que l'outil
les applique à tout le monde.

## Le workflow

Chaque ticket suit le même workflow en quatre étapes, avec l'IA dans la boucle et des arrêts humains (⏸).
On l'enchaîne avec `/us PROJ-123` (sans accès aux tickets : `/us "<description de l'US + fichiers>"`), ou on lance
une seule action avec la skill de l'étape.

[![Workflow d'une US de bout en bout](docs/workflow/schemas/workflow-us-vertical.png)](docs/workflow/schemas/workflow-us-vertical.svg)

En résumé :

```text
 1. CADRAGE      /cadrage       US avec CA et RG numérotés, exemples ──► ⏸ DoR cochée par l'équipe
        │
 2. CONCEPTION   /conception    branche, plan docs/us/<CLE>[-<SOUS-CLE>]/plan.md, matrice CA/RG → tests ──► ⏸ mode de test
                 /revue-plan    revue par un agent neuf (2 tours max) ──► ⏸ plan validé
        │
 3. RÉALISATION  /filet         non-régression : vert, prouvé par mutation, commité seul
                 /realisation   TDD ou test-après ; /mutation sur le diff ; écart ──► retour au plan
                 /verif         lint, types, architecture, tests, navigateur ──► ⏸ diff relu
                 /revue-locale  agent neuf + sécurité, corrections par un autre (2 tours max) ──► ⏸ tout vert
        │
 4. REVUE        /mr            ⏸ push, MR en Draft décrite depuis le plan
                 /ci            diagnostic, correction (2 tours max)
                 tests manuels du dev ──► /mr --ready ──► ⏸ revue humaine (/remarques) ──► ⏸ merge

 hooks à chaque étape : secrets, qualité, commandes dangereuses, branche protégée, journal
 incident ? /incident (Sentry) ──► /hotfix (workflow raccourci, preuve intacte)
```

Le détail, les fiches de chaque étape et les schémas sont dans [docs/workflow/](docs/workflow/README.md).

## Contenu

| Chemin | Rôle |
|---|---|
| `CLAUDE.md` | Modèle commenté : décrire le projet, ses conventions et ses interdits |
| `.claude/settings.json` | Permissions partagées et branchement des hooks |
| `.claude/skills/` | Une skill par action du workflow (`/us`, `/cadrage`, `/conception`, `/revue-plan`, `/filet`, `/realisation`, `/mutation`, `/verif`, `/revue-locale`, `/mr`, `/ci`, `/remarques`, `/revue-pr`), hors workflow (`/branche`, `/hotfix`, `/incident`, `/adr`, `/onboarding`, `/dette`) et `revue-securite` ; modèles d'équipe à côté (DoR, gabarits, checklists) |
| `.claude/agents/` | Sous-agents : `relecteur-plan`, `verificateur`, `correcteur`, `relecteur-securite`, `testeur`, `architecte` |
| `.claude/hooks/` | `garde-secrets.sh`, `qualite.sh`, `garde-commandes.sh`, `garde-branche.sh`, `journal.sh`, `perimetre-agent.sh` (périmètre d'écriture des agents), `convention-git.sh` (noms de branche et messages de commit, `docs/conventions-git.md`) ; tests dans `tests/hooks.bats` |
| `.githooks/commit-msg` | Hook git : refuse un message de commit hors convention ; actif après `git config core.hooksPath .githooks` |
| `.claude/hooks/motifs/` | Commandes bloquées par stack : Symfony, Angular, bases de données, infrastructure, forge, Java, .NET, Python |
| `entreprise/managed-settings.json` | Politique imposée par la DSI, profil équipe : hooks et règles du dépôt actifs (déploiement MDM) |
| `entreprise/managed-settings.strict.json` | Profil strict : seuls les hooks et règles de la DSI s'appliquent |
| `entreprise/mcp.json.exemple` | Serveurs MCP : Jira, Confluence, GitLab, GitHub, Sentry, SonarQube |
| `entreprise/*.env.exemple` | Bedrock, Vertex AI, OpenTelemetry |
| `docs/gouvernance.md` | Gouvernance : données, droits, audit, conformité |
| `.github/workflows/` | CI GitHub : `verif`, `release` |
| `.gitlab-ci.yml` | CI GitLab équivalente |
| `.github/` | Templates de PR et de MR |
| `docs/workflow/` | Workflow d'une US : vue d'ensemble, fiche de chaque étape, schémas (`.dot`, `.svg`, `.png`) |
| `docs/adoption.md` | Déploiement par vagues |
| `exemples/` | `CLAUDE.md` remplis : Symfony, Angular, Java Spring, .NET, FastAPI |
| `outils/banc/` | Banc d'essai : rejouer le workflow sur un projet jetable après chaque changement du kit |

## Installation

### Dans un projet

Depuis la racine de votre projet (dépôt git) :

```bash
bash <(curl -fsSL https://raw.githubusercontent.com/Avisers/claude-code-en-equipe/v2.2.1/outils/installer.sh) v2.2.1 symfony
```

Arguments : la version (tag, branche ou SHA) puis, en option, la stack dont prendre `CLAUDE.md`
(`symfony`, `angular`, `dotnet`, `java-spring`, `python-fastapi`). Le script
([outils/installer.sh](outils/installer.sh)) sauvegarde un `.claude/` existant, garde votre `CLAUDE.md`,
active le hook git et complète `.gitignore` sans doublon : on peut le relancer. Lisez-le avant de l'exécuter.

Ou, à coller dans votre agent de code (Claude Code ou autre) ouvert à la racine du projet :

```text
Installe le kit claude-code-en-equipe dans ce projet, version v2.2.1.
0. Si la branche courante est main ou master, crée d'abord la branche chore/installer-kit-claude
   (la garde du kit interdit à l'agent d'écrire sur main).
1. Télécharge https://raw.githubusercontent.com/Avisers/claude-code-en-equipe/v2.2.1/outils/installer.sh
   dans un fichier temporaire, lis-le et résume-moi ce qu'il fait avant de l'exécuter.
2. Détecte la stack du projet (symfony, angular, dotnet, java-spring, python-fastapi, sinon aucune)
   et lance : bash <fichier> v2.2.1 <stack>
3. Si CLAUDE.md vient d'être créé, remplis ses champs <...> à partir du code (commandes de lancement,
   tests, lint, branche de base) ; demande-moi ce que tu ne peux pas déduire.
4. Vérifie : git config core.hooksPath vaut .githooks, .claude/skills/us existe,
   et .githooks/commit-msg accepte un fichier contenant « feature(ABC-1): titre », une ligne vide puis une description,
   mais refuse « test ».
5. Ne commite rien : montre-moi git status et le résumé de l'installation.
```

<details>
<summary>Installation manuelle (ce que fait le script)</summary>

```bash
# depuis la racine de votre projet
VERSION=v2.2.1   # un tag publié ; pour tester une branche ou un SHA, voir ci-dessous
KIT=$(mktemp -d)
git clone --depth 1 --branch "$VERSION" https://github.com/Avisers/claude-code-en-equipe "$KIT"
[ -d .claude ] && cp -r .claude .claude.sauvegarde   # si un .claude/ existe déjà
cp -r "$KIT/.claude" .
cp -n "$KIT/CLAUDE.md" .   # ou un fichier de exemples/<stack>/CLAUDE.md
mkdir -p docs && cp -r "$KIT/docs/workflow" docs/   # le workflow, lu par les skills
cp "$KIT/docs/conventions-git.md" docs/              # noms de branche et de commit, lus par les skills
cp -r "$KIT/.githooks" .                             # hook git commit-msg
mkdir -p tests && cp -r "$KIT/tests/." tests/
chmod +x .claude/hooks/*.sh .githooks/commit-msg
git config core.hooksPath .githooks                  # active le hook commit-msg (une fois par clone)
printf '.claude/journal/\n.mutation/\n.worktrees/\n.claude/branche-libre\n.claude/settings.local.json\n' >> .gitignore
rm -rf "$KIT"
```

</details>

Puis, dans `CLAUDE.md`, fixez le **mode de test par défaut** : `tdd`, `test-après` ou `auto` (valeur par
défaut : l'IA recommande TDD pour un risque moyen ou élevé ou un module critique, le dev tranche à chaque US).

Le tag fige la version : deux installations du même tag donnent les mêmes fichiers, quelle que soit la
branche par défaut. Pour essayer une branche ou un SHA, passez-le en premier argument du script.

Puis remplissez `CLAUDE.md` (dont les commandes de types, d'architecture et de mutation) et adaptez les commandes
de `qualite.sh` à votre outillage. Les modèles d'équipe (DoR, checklists, règles de revue) sont dans
`.claude/skills/*/` : adaptez-les en équipe, ils sont lus par les skills.
Les hooks demandent `bash` et `jq`. Pour tester les hooks : `bats tests/hooks.bats`.

**Convention de nommage (branches et commits).** Le hook git `commit-msg` ne vérifie les messages
(`<type>(<CLE>): <titre>`, ligne vide, description) qu'après `git config core.hooksPath .githooks` : chaque
développeur le lance **une fois par clone**. Le contrôle du nom de branche par `garde-branche.sh` reste désactivé
tant que `CLAUDE_CONVENTION_BRANCHE=1` n'est pas posé dans le bloc `env` de `.claude/settings.json`.
Règles : [docs/conventions-git.md](docs/conventions-git.md).

**Hook `qualite.sh` : ce qui tourne par défaut.** Un hook s'exécute hors du bac à sable, avec vos droits.
Par défaut, `qualite.sh` ne lance donc que des outils du `PATH` dont la configuration est déclarative :
`shellcheck`, `gofmt`, `ruff`. Les outils fournis ou pilotés par le dépôt (`vendor/bin/php-cs-fixer`,
`phpstan`, `node_modules/.bin/eslint`, `.venv/bin/ruff`, `mvn`, `./gradlew`, `dotnet format`) ne tournent
qu'avec `export CLAUDE_QUALITE_OUTILS_PROJET=1`. **Risque** : ils exécutent du code du dépôt
(`.php-cs-fixer.php`, `eslint.config.js`, plugins Maven/Gradle, MSBuild) ; une branche ou une dépendance
piégée s'exécute alors hors bac à sable à chaque écriture de Claude. Activez-la seulement sur un dépôt
de confiance, dans votre environnement local, jamais en CI sur des branches tierces.

**Hook `garde-commandes.sh` : motifs par stack.** Les commandes que Claude ne lance pas seul
(destruction de données, publication, déploiement, affichage de secrets) sont listées dans
`.claude/hooks/motifs/*.conf`, une règle par ligne. Symfony et Angular sont traités en détail
(`doctrine:fixtures:load` sans `--append`, `doctrine:schema:update --force`, `secrets:list --reveal`,
`ng deploy`, `npm publish`…) ; bases de données, infrastructure et forge valent pour toutes les stacks ;
Java, .NET et Python sont des bases de départ. Ajoutez vos commandes maison dans un fichier
`equipe.conf` : le format est décrit dans [`.claude/hooks/motifs/LISEZMOI.md`](.claude/hooks/motifs/LISEZMOI.md).

> **Branches protégées.** `garde-branche.sh` refuse toute écriture de Claude sur
> `main` et `master` : on travaille sur une branche de ticket. La liste se règle
> avec la variable `CLAUDE_BRANCHES_PROTEGEES` (ex. `"main master develop"`).
> Pour lever la garde sur votre poste seulement, c'est à l'humain de lancer
> `touch .claude/branche-libre` (fichier ignoré par git) à la racine du dépôt ou du
> worktree concerné : la levée ne vaut que pour ce dossier.

### Accès aux tickets (facultatif, recommandé)

Le workflow lit le ticket **une fois**, au début, et l'écrit dans `docs/us/<CLE>[-<SOUS-CLE>]/ticket.md` : les skills suivantes
lisent cette fiche. Donnez à Claude un accès en lecture à votre gestionnaire, sur chaque poste :

| Gestionnaire | Installation | Contrôle |
|---|---|---|
| Jira | `cp entreprise/mcp.json.exemple .mcp.json`, gardez le serveur `atlassian`, posez `JIRA_URL` et `JIRA_PERSONAL_TOKEN` en variables d'environnement | `claude mcp list` : `atlassian` connecté |
| GitLab | `glab auth login` (ou le serveur `gitlab` de `.mcp.json`, OAuth, avec `GITLAB_URL`) | `glab auth status` |
| GitHub | `gh auth login` | `gh auth status` |

Retirez de `.mcp.json` les serveurs inutiles ; les jetons restent en variables d'environnement, jamais dans un
fichier versionné. Cette étape se saute : sans accès, collez le ticket en texte au début du workflow,
`/us "<description complète de l'US, CA/RG, type, clé, chemins des maquettes ou specs>"`. Ce texte et les fichiers
cités deviennent la fiche ; sans clé dans le texte, Claude la demande (elle sert au nom de branche et aux commits).

### Déploiement par la DSI

Copiez `entreprise/managed-settings.json` à l'emplacement géré de la machine
(macOS : `/Library/Application Support/ClaudeCode/managed-settings.json`,
Linux : `/etc/claude-code/managed-settings.json`) via votre MDM ou outil de gestion
de parc. Cette politique prime sur les réglages utilisateur et projet. Pour
l'accès aux modèles via votre cloud, partez de `entreprise/bedrock.env.exemple` ou
`entreprise/vertex.env.exemple` ; pour la télémétrie, `entreprise/otel.env.exemple`.
Voir [docs/gouvernance.md](docs/gouvernance.md).

## Démarrage en 10 minutes

1. **(2 min)** Copiez `.claude/`, `.githooks/`, `CLAUDE.md`, `docs/workflow/` et `docs/conventions-git.md` dans le dépôt, `chmod +x` sur les hooks, puis `git config core.hooksPath .githooks`.
2. **(3 min)** Remplissez `CLAUDE.md` : stack, commandes, sécurité, interdits (partez d'un exemple de `exemples/`).
3. **(1 min)** Facultatif, recommandé : accès aux tickets (Jira, GitLab ou GitHub, voir « Accès aux tickets »). Sans accès, passez le ticket en texte : `/us "<description + fichiers>"`.
4. **(3 min)** Lancez `claude`, puis `/us PROJ-123` sur un petit ticket réel (ou `/conception PROJ-123` pour une seule étape).
5. **(1 min)** Relisez le diff, ouvrez la MR avec `/mr`, testez à la main, passez-la en Ready, laissez un collègue relire.

## Principes

1. **Le contexte est versionné.** `CLAUDE.md` est relu en revue comme du code.
2. **Les garde-fous sont automatiques.** Une règle que l'outil peut contourner n'en est pas une.
3. **Rien n'est fusionné sans relecture humaine.** Le kit aide à relire, il ne relit pas à votre place.
4. **La sécurité se vérifie côté serveur.** Un contrôle dans l'interface n'est pas un contrôle d'accès.
5. **Les tests sont prouvés.** Un test qu'on n'a jamais vu rougir (TDD ou mutation) ne prouve rien.
6. **Tout est traçable.** Le journal d'audit et la CI permettent de savoir qui a fait quoi.

## Compatibilité

| Besoin | Jira + GitLab | GitHub (issues + PR) |
|---|---|---|
| Source des tickets | MCP Jira / issues GitLab | issues GitHub |
| Ouverture de la revue | merge request | pull request |
| CI | `.gitlab-ci.yml` | `.github/workflows/` |
| Doc / supervision | Confluence, Sentry, SonarQube via MCP | idem |
| Modèles | API Anthropic, Bedrock, Vertex AI | idem |

## Formation

Ce kit est la version publique de ce qu'installe la
[formation Claude Code pour équipes de dev](https://avisers.com/formation-claude-code/)
d'Avisers, sur le code de l'équipe.

## Contribuer et sécurité

Voir [CONTRIBUTING.md](CONTRIBUTING.md), [SECURITY.md](SECURITY.md) et
[CHANGELOG.md](CHANGELOG.md).

## Licence

MIT — voir [LICENSE](LICENSE).
