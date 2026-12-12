---
name: branche
description: Construit le nom de branche d'un ticket selon la convention de l'équipe (<trigramme>/<type>/<CLE>[-<SOUS-CLE>]-<titre>), à partir du titre du ticket, puis crée la branche après accord. À utiliser avant de commencer un ticket, ou pour vérifier ou renommer une branche existante.
argument-hint: "<PROJ-123 | #12 | URL> [type] [sous-ticket]"
allowed-tools: Read, Bash(.claude/hooks/convention-git.sh:*), Bash(git status:*), Bash(git branch:*), Bash(git fetch:*), Bash(git switch:*), Bash(git config user.name), Bash(glab issue view:*), Bash(gh issue view:*)
---
Arguments : $ARGUMENTS

Règles : `docs/conventions-git.md`. Le nom est toujours produit par `.claude/hooks/convention-git.sh`, jamais tapé
à la main.

1. **Ticket** : clé, titre, type (anomalie → `bugfix`, évolution → `feature`, urgence en prod → `hotfix`…) et
   sous-ticket, lus comme dans `.claude/skills/us/commun.md` (« Lire le ticket »). Un argument explicite prime.
2. **Trigramme** : `CLAUDE_TRIGRAMME`, sinon `git config user.trigramme`, sinon demande-le (3 lettres) et propose
   `git config user.trigramme <abc>` pour la suite.
3. **Nom** : `.claude/hooks/convention-git.sh nom <trigramme> <type> <CLE>[-<SOUS-CLE>] "<titre du ticket>"`.
   Montre le nom et la règle appliquée. ⏸
4. Après accord : branche depuis la branche de base à jour (`git fetch`, puis `git switch -c <nom> origin/<base>`),
   ou depuis la prod pour un `hotfix`, en branche ou en worktree selon `CLAUDE.md` (`commun.md`, « Isolation »).
5. Branche courante non conforme (`convention-git.sh branche <nom>` échoue) : propose `git branch -m <nouveau nom>`,
   et préviens qu'une branche déjà poussée doit aussi être renommée sur le dépôt distant (action manuelle). ⏸
