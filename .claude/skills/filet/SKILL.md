---
name: filet
description: Étape 3.1 du workflow d'une US — poser le filet de non-régression sur les zones à figer du plan, avant toute ligne de code de l'US - tests de caractérisation du comportement actuel, verts, prouvés par mutation, commités seuls.
argument-hint: "<PROJ-123 | #12> (vide : clé tirée du nom de branche)"
disable-model-invocation: true
allowed-tools: Read, Grep, Glob, Edit, Write, Bash(git status:*), Bash(git diff:*), Bash(git log:*), Bash(git add:*), Bash(git commit:*), Bash(mkdir -p .mutation:*), Bash(git check-ignore:*), Bash(rm .mutation/:*), Bash(find .mutation:*), Bash(cp:*), Bash(cmp:*)
---
Arguments : $ARGUMENTS

Applique d'abord `.claude/skills/us/commun.md`. Détail : `docs/workflow/etape-3-realisation.md`, section 3.1.

Obligatoire dès que du code existant est touché ; sans objet pour du code entièrement neuf (dis-le et propose
`/realisation`).

## 1. Entrée
- Plan `validé` requis. Lis ses **zones à figer**.
- `git status` : aucun changement de code de l'US en cours. Si du code de l'US est déjà écrit, arrête-toi : un
  filet posé après le code fige le nouveau comportement, pas l'ancien. ⏸

## 2. Poser
Des tests qui décrivent le comportement **actuel**, même discutable, sur chaque manque listé. Nommage et niveau
selon les conventions de test de `CLAUDE.md` ; l'agent `testeur` peut les écrire.

Une bizarrerie découverte est **signalée, pas corrigée** : si elle doit changer, c'est une décision (plan, ou PO si
elle est métier) → signale-la ; elle sera notée dans **Écarts** après le commit du filet.

## 3. Vert
Lance-les sur le code non modifié : tous verts. Un rouge ici veut dire que le test décrit mal l'existant : corrige
le test, pas le code.

## 4. Prouvé par mutation
Applique `.claude/skills/mutation/SKILL.md` sur le code couvert par chaque test du filet : chacun doit rougir sur au
moins une mutation. Un test resté vert est réécrit puis remuté. Vérifie que l'arbre ne contient plus que les tests.

## 5. Commité seul
N'indexe que les fichiers de test (`git add <tests>`) : `git diff --cached --stat` ne doit montrer qu'eux. Commit
`test(<CLE>): filet de non-régression sur <zone>` avec une description (`docs/conventions-git.md`), sans code de l'US ni plan. Ensuite seulement, note le commit,
les mutations et les bizarreries dans le plan (**Suivi**, **Écarts**), commité à part selon `commun.md`. Propose
`/realisation <CLE>`.

Plus tard, un comportement que l'US change volontairement fera rougir le filet : le test est alors mis à jour **avec
le CA/RG qui le justifie**, cité dans le commit.
