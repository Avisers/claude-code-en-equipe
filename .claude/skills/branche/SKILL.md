---
name: branche
description: Construit le nom de branche d'un ticket selon la convention de l'équipe (<trigramme>/<type>/<CLE>[-<SOUS-CLE>]-<titre>), à partir du titre du ticket, puis crée la branche après accord. À utiliser avant de commencer un ticket, ou pour vérifier ou renommer une branche existante.
argument-hint: "<PROJ-123 | #12 | URL> [type] [sous-ticket]"
allowed-tools: Read, Write, Bash(.claude/hooks/convention-git.sh:*), Bash(git status:*), Bash(git branch:*), Bash(git fetch:*), Bash(git switch:*), Bash(git worktree add:*), Bash(git config user.trigramme:*), Bash(glab issue view:*), Bash(gh issue view:*)
---
Arguments : $ARGUMENTS

Règles : `docs/conventions-git.md`. Le nom est toujours produit par `.claude/hooks/convention-git.sh`, jamais tapé
à la main.

1. **Ticket** : clé, sous-clé (avec son parent), titre et type (anomalie → `bugfix`, évolution → `feature`,
   urgence en prod → `hotfix`…), lus dans la fiche `docs/us/<CLE>[-<SOUS-CLE>]/ticket.md`. Sans fiche, dans ce qui a été lu au
   début du workflow ; si `/branche` ouvre le travail, lis la source (`.claude/skills/us/commun.md`, « Lire le
   ticket »). Un sous-ticket donne `<CLE>` = son parent et `<SOUS-CLE>` = lui ; la sous-clé est celle du ticket,
   quelle que soit sa forme (`PROJ-124`, `13`). Un argument explicite prime.
2. **Trigramme** : `CLAUDE_TRIGRAMME`, sinon `git config user.trigramme`, sinon demande-le (3 lettres) et propose
   `git config user.trigramme <abc>` pour la suite.
3. **Nom** : `.claude/hooks/convention-git.sh nom <trigramme> <type> <CLE>[-<SOUS-CLE>] "<titre du ticket>"`.
   Montre le nom et la règle appliquée. ⏸
4. Après accord : branche depuis la branche de base à jour (`git fetch`, puis `git switch --no-track -c <nom> origin/<base>`),
   ou depuis la prod pour un `hotfix`, en branche ou en worktree selon `CLAUDE.md` (`commun.md`, « Isolation »).
   Puis, sur la nouvelle branche :
   - enregistre les clés pour le hook `commit-msg` :
     `.claude/hooks/convention-git.sh tickets <nom> <CLE> [<SOUS-CLE>]` (elle écrit `branch.<nom>.tickets` et
     refuse une clé invalide ou un nom qui ne commence pas par elles) ;
   - écris la fiche `docs/us/<CLE>[-<SOUS-CLE>]/ticket.md` (dossier : `commun.md`, « Dossier de l'US », les
     mêmes clés que ci-dessus) d'après `.claude/skills/us/ticket.md` si elle n'existe pas (dans le worktree
     s'il y en a un). Elle sera commitée avec le plan validé.
5. Branche courante non conforme (`convention-git.sh branche <nom>` échoue) : propose `git branch -m <nouveau nom>`,
   et préviens qu'une branche déjà poussée doit aussi être renommée sur le dépôt distant (action manuelle). ⏸
6. Branche existante sans fiche ticket, ou créée sans `/branche` : propose d'écrire la fiche et d'enregistrer les
   clés comme en 4 ; `convention-git.sh tickets <nom>` montre les clés admises aujourd'hui. ⏸
