# Changelog

Format inspiré de [Keep a Changelog](https://keepachangelog.com/fr/1.1.0/),
versionnement [SemVer](https://semver.org/lang/fr/).

## [Non publié]

### Ajouté

- Workflow d'une US en 4 étapes (cadrage, conception, réalisation, revue) dans `docs/workflow/` : fiches, schémas, annexe « Correctif urgent ».
- Skills, une par action, lançables seules ou enchaînées par `/us` : `/cadrage`, `/conception`, `/revue-plan`, `/filet`, `/realisation`, `/mutation`, `/verif`, `/revue-locale`, `/mr`, `/ci`, `/remarques`, `/revue-pr` ; hors workflow : `/hotfix`, `/incident`, `/adr`, `/onboarding`, `/dette`.
- Plan persistant `docs/us/<CLE>/plan.md`, fil conducteur entre les skills.
- Modèles d'équipe modifiables : DoR, gabarits d'US, de plan et de MR, niveaux de risque, checklists de revue, règles de revue.
- Preuve des tests par mutation (à la main, ou Infection, StrykerJS, PIT, mutmut, Stryker.NET si installés) ; boucles automatiques plafonnées à 2 tours.
- Sous-agents `relecteur-plan` et `correcteur`.
- Hook `perimetre-agent.sh`, déclaré dans le frontmatter des agents : `verificateur`, `relecteur-securite` et `relecteur-plan` ne peuvent modifier le dépôt, `testeur` n'écrit que des tests et fixtures, `architecte` que dans `docs/adr/` ; une écriture par Bash hors périmètre est détectée et signalée.
- Profil de gouvernance strict `entreprise/managed-settings.strict.json` (hooks et règles de la DSI uniquement).
- Installation par tag (`--branch "$VERSION"`), branche ou SHA.

### Modifié

- **Rupture** : les commandes de `.claude/commands/` deviennent des skills ; `/ticket` est remplacé par `/us`, `/pr` par `/mr`.
- `docs/workflow.md` remplacé par `docs/workflow/` ; README, adoption, gouvernance et `entreprise/README.md` alignés.
- Templates de PR et de MR : traçabilité CA/RG → tests, niveau de risque, déploiement, vérifications manuelles.
- Modèle et exemples `CLAUDE.md` : commandes de types, d'architecture et de mutation ; section « Workflow ».
- Plus aucun outil MCP pré-autorisé par une skill ; revue IA en local avant push par `/revue-locale`.

## [2.0.0] - 2026-11-21

### Ajouté

- Commandes : `/cadrage`, `/pr`, `/hotfix`, `/incident`, `/adr`, `/onboarding`, `/dette` (en plus de `/ticket` et `/revue-pr`).
- Sous-agents : `relecteur-securite`, `testeur`, `architecte`, `verificateur`.
- Hooks : `garde-commandes.sh`, `garde-branche.sh`, `journal.sh` ; tests `hooks.bats`.
- `garde-commandes.sh` : commandes bloquées par stack dans `.claude/hooks/motifs/*.conf` (Symfony et Angular en détail, bases de données, infrastructure, forge ; bases de départ Java, .NET, Python). Les recherches et les messages de commit qui citent une commande ne sont plus bloqués. Hook nettement plus rapide sur les commandes longues (locale C, plus de sous-shell par mot).
- Déploiement entreprise : `managed-settings.json`, `mcp.json.exemple`, exemples Bedrock, Vertex AI et OpenTelemetry.
- Documentation : `docs/workflow.md`, `docs/adoption.md`, `docs/gouvernance.md`.
- CI : workflow `release` ; revue IA en local avant push (`/pr`), sans clé en CI, `.gitlab-ci.yml`, templates de PR et de MR.
- Exemples `CLAUDE.md` : Java Spring, .NET, Python FastAPI.
- `CONTRIBUTING.md` et `SECURITY.md`.

### Modifié

- README refait : schéma du workflow, installation projet et DSI, démarrage en 10 minutes.
- `/ticket` couvre Jira et issues GitLab et suit le cycle plan, tests d'abord, vérification, MR.
- Exemples Symfony et Angular complétés (commandes de vérification, interdits).

## [1.0.0] - 2026-10-14

### Ajouté

- Modèle `CLAUDE.md`, hooks `garde-secrets.sh` et `qualite.sh`, commandes `/ticket` et `/revue-pr`.
- Skill `revue-securite`, CI `verif`, exemples Symfony et Angular.
