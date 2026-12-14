---
name: hotfix
description: Corriger en urgence un bug de production selon le workflow raccourci (annexe « Correctif urgent » de l'étape 3) — branche depuis la prod, plan court, test qui reproduit, correctif minimal en TDD, mutation obligatoire, revue, MR vers la prod, backport
disable-model-invocation: true
argument-hint: "<PROJ-123 ou description du bug> [tag ou branche de prod]"
allowed-tools: Read, Grep, Glob, Edit, Write, Bash(git status:*), Bash(git diff:*), Bash(git log:*), Bash(git tag:*), Bash(git fetch:*), Bash(git describe:*), Bash(git switch:*), Bash(git add:*), Bash(git commit:*), Bash(git checkout -b:*), Bash(git worktree add:*), Bash(git worktree list:*)
---
Bug : $ARGUMENTS

Applique d'abord `.claude/skills/us/commun.md`. Détail : `docs/workflow/etape-3-realisation.md`, annexe
« Correctif urgent ». Le workflow est raccourci, **pas la preuve**.

Un hotfix est le **plus petit changement sûr** qui rétablit le service. Le refactoring, l'amélioration et la
cause profonde partent dans un ticket qui suit le workflow de base (`/us`).

## 1. Situer la production
- Identifie ce qui tourne en prod : dernier tag (`git describe --tags --abbrev=0`)
  ou branche de prod du projet (`CLAUDE.md`). Demande si c'est ambigu.
- Lis le ticket (`commun.md`, « Lire le ticket » : fiche `docs/us/<CLE>[-<SOUS-CLE>]/ticket.md`, sinon la source) ou l'issue
  Sentry (MCP `sentry`) : symptôme, impact, version touchée. La fiche est écrite à la création de la branche.

## 2. Branche ⏸
Propose `<trigramme>/hotfix/<CLE>-<titre>`, construite par `/branche` (`docs/conventions-git.md`), créée **depuis le tag ou la branche de prod**, pas
depuis `main`, en branche ou en worktree selon `CLAUDE.md` (`commun.md`, « Isolation ») : le worktree évite de
quitter un travail en cours. Crée-la après mon accord.

## 3. Plan court ⏸
Dans `docs/us/<CLE>[-<SOUS-CLE>]/plan.md` (gabarit `.claude/skills/conception/plan.md`, rubriques réduites) : symptôme, impact
et comportement attendu ; **cause démontrée** (`fichier:ligne`) ; correctif minimal ; zones touchées ; niveau de
risque. Revue du plan facultative, **obligatoire si le risque est élevé** (`/revue-plan`). Attends ma validation : statut `validé`, plan commité avec sa fiche ticket, sans code (`docs(<CLE>): plan du correctif`).

## 4. Figer, puis reproduire
- Si la zone n'a pas de tests : d'abord un filet sur le voisinage (`.claude/skills/filet/SKILL.md`), vert, prouvé
  par mutation, commité seul.
- Ensuite un test qui reproduit le bug et **échoue sur la version de prod**, pour la bonne raison. Si la
  reproduction est impossible, arrête-toi et explique ce qui manque.

## 5. Correctif minimal, en TDD
Le diff le plus court qui fait passer le test. Aucune dépendance ajoutée ou mise à jour, aucune migration non
réversible, aucun changement de configuration de sécurité sans accord.

## 6. Prouver et vérifier
- Mutation **obligatoire** sur la ligne corrigée (`.claude/skills/mutation/SKILL.md`).
- Lint, tests complets, vérification manuelle du scénario du bug (`.claude/skills/verif/SKILL.md`).

## 7. Revue locale ⏸
Comme `/revue-locale`, **un tour au plus** : agent `verificateur` neuf (réfuter que le correctif règle le bug sans
régression) ; agent `relecteur-securite` si le code touche à la sécurité ou aux données. Puis mon « tout vert ».

## 8. MR vers la prod ⏸
Commit `hotfix(<CLE>): <résumé>`, ligne vide, puis ce qui est corrigé et pourquoi (`docs/conventions-git.md`), puis `/mr <CLE> <branche de prod>`. Rappelle qu'une **revue
humaine** est requise avant fusion, même accélérée. Rien n'est poussé sans mon accord.

## 9. Backport ⏸
Liste les branches qui doivent recevoir le correctif (`main`, `develop`, versions maintenues) et propose la méthode
(`git cherry-pick -x <sha>` ou MR dédiée). Signale les conflits prévisibles. Propose `/incident` pour le
post-mortem.

## Garde-fous
Aucun déploiement, push, tag ou fusion sans accord explicite. Aucune donnée personnelle de production recopiée
dans le test : données fictives.
