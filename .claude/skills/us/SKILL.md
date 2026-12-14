---
name: us
description: Traiter une US de bout en bout selon le workflow de l'équipe (docs/workflow/) — cadrage, conception, revue du plan, filet, réalisation, vérification, revue locale, MR, CI — en enchaînant les skills d'étape avec tous leurs arrêts humains. Reprend là où le plan docs/us/<CLE>[-<SOUS-CLE>]/plan.md s'est arrêté.
argument-hint: "<PROJ-123 | URL Jira/GitLab/GitHub | #12 | \"description complète de l'US + chemins des fichiers\"> [--rafraichir]"
disable-model-invocation: true
allowed-tools: Read, Grep, Glob, Edit, Write, Bash(git status:*), Bash(git diff:*), Bash(git log:*), Bash(git branch:*), Bash(git fetch:*), Bash(git switch:*), Bash(git checkout -b:*), Bash(git worktree add:*), Bash(git worktree list:*), Bash(git grep:*), Bash(git remote:*), Bash(git add:*), Bash(git commit:*), Bash(.claude/hooks/convention-git.sh:*), Bash(git config user.trigramme:*), Bash(mkdir -p .mutation:*), Bash(git check-ignore:*), Bash(rm .mutation/:*), Bash(find .mutation:*), Bash(cp:*), Bash(cmp:*), Bash(glab issue view:*), Bash(gh issue view:*), Bash(glab mr view:*), Bash(gh pr view:*), Bash(glab ci status:*), Bash(glab ci trace:*), Bash(gh pr checks:*), Bash(gh run view:*), Bash(gh run list:*)
---
US : $ARGUMENTS

Applique d'abord `.claude/skills/us/commun.md`. Workflow : `docs/workflow/README.md`.

Tu es le chef d'orchestre : à chaque étape, **lis et applique le `SKILL.md` de la skill correspondante**
(`.claude/skills/<skill>/SKILL.md`) comme si elle avait été lancée seule, avec ses arrêts. Tu n'en sautes aucun ;
les ⏸ restent des arrêts même quand tout semble évident.

## 1. Où en est l'US ?
- Clé de l'US ; branche existante ? plan `docs/us/<CLE>[-<SOUS-CLE>]/plan.md` ? statut et section **Suivi** ?
- **Ticket**, lu ici une fois pour tout le workflow (`commun.md`, « Lire le ticket ») : fiche
  `docs/us/<CLE>[-<SOUS-CLE>]/ticket.md` présente → lis-la ; sinon lis la source (outil ou texte fourni avec ses fichiers).
  Avec `--rafraichir`, relis la source et mets la fiche à jour. Les skills suivantes lisent ce que tu as lu.
- Annonce le point de reprise en une ligne, puis enchaîne à partir de là.

## 2. Enchaînement

| # | Skill | Condition pour passer à la suivante |
|---|---|---|
| 1 | `cadrage` | Seulement si l'US n'a pas de CA/RG numérotés ou n'est pas Ready ; ⏸ DoR constatée par l'équipe |
| 2 | `conception` | Plan rédigé, mode de test choisi par le dev |
| 3 | `revue-plan` | ⏸ Plan validé par le dev, commité seul |
| 4 | `filet` | Commit du filet seul, ou « sans objet » (code entièrement neuf) |
| 5 | `realisation` | Matrice couverte, mutation faite ; un écart renvoie en 2 (`--ecart`) |
| 6 | `verif` | Vérifications vertes, ⏸ diff relu par le dev |
| 7 | `revue-locale` | ⏸ « Tout vert » prononcé par le dev |
| 8 | `mr` | ⏸ Accord pour le push ; MR Draft ouverte |
| 9 | `ci` | CI surveillée jusqu'au vert |
| 10 | — | Tests manuels du dev, puis `/mr --ready` lancé **par lui** (push du suivi, CI surveillée, Ready) |

Les retours en arrière sont ceux du workflow : question métier → PO (étape 1) ; cas oublié ou impossibilité
technique → plan (étape 2) ; anomalie en test manuel → étape 3 (un test qui la reproduit d'abord).

## 3. Restitution finale
Tableau CA/RG → test réel → mutation → statut (✅ / ❌ / à vérifier à la main), lien de la MR, ce qui reste au dev
(tests manuels, passage en Ready, réponse aux remarques avec `/remarques`).
