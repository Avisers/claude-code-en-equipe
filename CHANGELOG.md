# Changelog

Format inspiré de [Keep a Changelog](https://keepachangelog.com/fr/1.1.0/),
versionnement [SemVer](https://semver.org/lang/fr/).

## [Non publié]

### Corrigé

- Prompt d'installation pour agent : étape 0 (créer une branche si l'on est sur main, la garde y bloque l'écriture) ; l'étape 4 teste un message avec description, que le hook exige.
- `installer.sh` : stack validée avant toute copie, sauvegarde de `.claude/` horodatée, `settings.json` existant : différences affichées puis question (fusionner par défaut, garder, remplacer ; fusion sans question hors terminal), avertissements (jq absent, branche main, `core.hooksPath` existant), `.gitignore` sans retour à la ligne final, version par défaut v2.2.1.

### Ajouté

- Installation en une commande (`outils/installer.sh`) et prompt prêt à coller dans un agent de code ; `.worktrees/` ajouté au `.gitignore`. Le README cible le futur tag `v2.2.0`.
- Fiche ticket `docs/us/<CLE>[-<SOUS-CLE>]/ticket.md` (gabarit `.claude/skills/us/ticket.md`) : le ticket est lu **une fois**, au début du workflow (`/us`, `/branche` ou la première skill lancée seule), puis toutes les skills lisent la fiche ; `/us <CLE> --rafraichir` relit la source. Seul `/revue-pr`, côté relecteur, relit le ticket à la source et le compare à la fiche. Agent `relecteur-plan` : la fiche est la source de l'US.
- Accès API aux tickets (MCP Jira, `glab`, `gh`) facultatif : sans accès, `/us "<description + fichiers>"` ; la fiche recopie le texte et liste les fichiers fournis.
- `convention-git.sh tickets <branche> <CLE> [<SOUS-CLE>]` enregistre les clés lues dans `branch.<branche>.tickets` (écrit par `/branche`), utilisées par le hook `commit-msg` ; sans argument, affiche les clés admises.
- « Mode de test par défaut » dans `CLAUDE.md` (`auto`, `tdd`, `test-après`), fixé à l'installation : `tdd` ou `test-après` s'applique sans question ; `auto` (défaut) recommande TDD pour un risque moyen ou élevé ou un module critique, et le dev tranche.
- Rubrique « Suivi après le dernier push » dans le gabarit de description et les templates de MR/PR.

### Modifié

- Clé et sous-clé de ticket libres (`PROJ-123`, numéro d'issue `12`) ; dossier d'une US : `docs/us/<CLE>-<SOUS-CLE>/` pour un sous-ticket, `docs/us/<CLE>/` sinon, `<CLE>` étant la première clé enregistrée pour la branche.
- Ordre de la revue : demande de revue → corrections → re-vérification → ⏸ validation visuelle du parcours → ⏸ un seul push (corrections et suivi) → CI surveillée → nouvelle demande de revue. `/mr --ready` : push du suivi en attente, CI surveillée, ⏸ Ready ; sans suivi en attente, ni push ni CI à attendre ; un petit défaut corrigé repasse par les tests manuels si l'écran change, ⏸ push, `/ci`.
- Lignes de suivi écrites après le dernier push : elles partent avec le prochain push prévu, sinon vont dans la description de MR plutôt que dans le plan, pour garder l'arbre propre.
- Branches créées avec `--no-track` depuis `origin/<base>` (branche ou worktree).
- Gabarits de MR/PR et de description alignés (lecture conseillée selon `seuils.md`, nouvelle rubrique de suivi) ; schémas du workflow (`docs/workflow/schemas/`) redessinés selon cet ordre, avec la fiche ticket : `workflow-us` couvre désormais tout le workflow de bout en bout (ticket, cadrage, conception, réalisation, revue, CI, correctif urgent), skills appelées et arrêts ⏸ compris.

## [2.1.0] - 2026-12-14

### Ajouté

- Installation en une commande (`outils/installer.sh`) et prompt prêt à coller dans un agent de code ; `.worktrees/` ajouté au `.gitignore`. Le README cible le futur tag `v2.2.0`.
- Convention de branche et de commit (`docs/conventions-git.md`) : `<trigramme>/<type>/<CLE>[-<SOUS-CLE>]-<titre>` et `<type>(<CLE>): <titre>` suivi d'une description ; script `convention-git.sh`, skill `/branche`, hook git `commit-msg` (`.githooks/`), contrôle du nom dans `garde-branche.sh` (`CLAUDE_CONVENTION_BRANCHE=1`) ; skills alignées.
- Workflow d'une US en 4 étapes (cadrage, conception, réalisation, revue) dans `docs/workflow/` : fiches, schémas, annexe « Correctif urgent ».
- Skills, une par action, lançables seules ou enchaînées par `/us` : `/cadrage`, `/conception`, `/revue-plan`, `/filet`, `/realisation`, `/mutation`, `/verif`, `/revue-locale`, `/mr`, `/ci`, `/remarques`, `/revue-pr` ; hors workflow : `/hotfix`, `/incident`, `/adr`, `/onboarding`, `/dette`.
- Plan persistant `docs/us/<CLE>/plan.md`, fil conducteur entre les skills.
- Modèles d'équipe modifiables : DoR, gabarits d'US, de plan et de MR, niveaux de risque, checklists de revue, règles de revue.
- Preuve des tests par mutation (à la main, ou Infection, StrykerJS, PIT, mutmut, Stryker.NET si installés) ; boucles automatiques plafonnées à 2 tours.
- Sous-agents `relecteur-plan` et `correcteur`.
- Hook `perimetre-agent.sh`, déclaré dans le frontmatter des agents : `verificateur`, `relecteur-securite` et `relecteur-plan` ne peuvent modifier le dépôt, `testeur` n'écrit que des tests et fixtures, `architecte` que dans `docs/adr/` ; une écriture par Bash hors périmètre est détectée et signalée.
- Profil de gouvernance strict `entreprise/managed-settings.strict.json` (hooks et règles de la DSI uniquement).
- Installation par tag (`--branch "$VERSION"`), branche ou SHA.
- Banc d'essai `outils/banc/` : projet PHP jetable, tickets piégés, 14 scénarios à rejouer en `claude -p` après chaque changement du kit.

### Modifié

- **Rupture** : les commandes de `.claude/commands/` deviennent des skills ; `/ticket` est remplacé par `/us`, `/pr` par `/mr`.
- `docs/workflow.md` remplacé par `docs/workflow/` ; README, adoption, gouvernance et `entreprise/README.md` alignés.
- Templates de PR et de MR : traçabilité CA/RG → tests, niveau de risque, déploiement, vérifications manuelles.
- Modèle et exemples `CLAUDE.md` : commandes de types, d'architecture et de mutation ; section « Workflow ».
- Plus aucun outil MCP pré-autorisé par une skill ; revue IA en local avant push par `/revue-locale`.
- Ligne « Isolation d'une US » du modèle `CLAUDE.md` : branche (`git switch -c`) ou worktree, lue par `/conception` et `/hotfix`.

### Corrigé

Défauts relevés par un banc d'essai du workflow (14 scénarios sur un projet Symfony jetable) :

- `garde-commandes.sh` : un heredoc contenant `/**` (PHPDoc), `**gras**` Markdown ou `?*` n'est plus pris pour une levée de la garde de branche ; les accolades (`branche-{libre,}`, `.cl{a,x}ude/{b,y}ranche-libre`), qui la contournaient, sont développées comme le ferait le shell, sans rien exécuter et dans un budget borné, et bloquées si elles produisent le nom ; citations `$'…'`, `\` et variables sont normalisées avant le contrôle.
- `garde-branche.sh` : la branche lue est celle du dossier qui reçoit l'écriture ; un worktree de travail est accepté quand le projet est sur `main`, un worktree sur `main` est refusé.
- `perimetre-agent.sh` : renommage, lien symbolique et changement d'état git (commit, branche, config, hooks) détectés ; worktrees du dépôt contrôlés ; index (skip-worktree) et exclusions hors `.gitignore` comparés ; tâche en arrière-plan refusée ; photo « avant » rangée hors du dépôt, et disparue = échec.
- `/mutation` : sauvegarde dans `.mutation/` (racine du projet, ignoré par git) au lieu de `mktemp`, qui demandait une autorisation à chaque mutation.
- `/conception` : un « ok » ne vaut plus choix du mode de test ; le dev nomme le mode, ou délègue explicitement.
- `/revue-plan` : le second tour ne part qu'une fois les corrections écrites dans le plan.
- Suivi du plan : un seul commit par push, au lieu d'un par skill.
- `verificateur` et `/revue-locale` : preuve écrite de chaque mutation exigée dans la matrice ; sur un risque élevé, le dev rejoue `/mutation`.

Failles relevées par la revue de la branche :

- `garde-commandes.sh` : `rm -rf` sur la racine du projet ou tout son contenu (`./*`, `.//*`, `<projet>/`, `[a-z]*`, `*/*`, chemin en majuscules ou par un lien) bloqué, comme un `rm -rf` sans cible lisible (`{*,}`, `` `pwd`/* ``) ; `src/*`, `build*`, `*.log` restent permis.
- `journal.sh` : valeurs secrètes entre guillemets (`PASSWORD="…"`, `{"token":"…"}`, JSON échappé, `-u user:"…"`), noms à chiffre (`TOKEN_1=`) et `--token valeur` masqués, plus seulement les valeurs nues.
- `garde-secrets.sh` : un Grep sur un dossier qui lirait un fichier sensible non suivi et non ignoré par git (`.env.local`), dans un dossier ignoré nommé en `path` ou dans un dépôt imbriqué, est refusé, sauf si le `glob` l'écarte (`**/` compris).

## [2.0.0] - 2026-11-21

### Ajouté

- Installation en une commande (`outils/installer.sh`) et prompt prêt à coller dans un agent de code ; `.worktrees/` ajouté au `.gitignore`. Le README cible le futur tag `v2.2.0`.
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

- Installation en une commande (`outils/installer.sh`) et prompt prêt à coller dans un agent de code ; `.worktrees/` ajouté au `.gitignore`. Le README cible le futur tag `v2.2.0`.
- Modèle `CLAUDE.md`, hooks `garde-secrets.sh` et `qualite.sh`, commandes `/ticket` et `/revue-pr`.
- Skill `revue-securite`, CI `verif`, exemples Symfony et Angular.
