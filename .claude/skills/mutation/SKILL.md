---
name: mutation
description: Prouver qu'un test détecte vraiment une erreur, en cassant volontairement le code qu'il couvre (mutation) puis en le restaurant. À utiliser pour vérifier un test qui passe, un filet de non-régression, le diff d'une US ou une correction de revue ; un test resté vert est factice et se réécrit.
argument-hint: "[fichier ou test | diff (défaut : diff de la branche contre sa base)]"
allowed-tools: Read, Grep, Glob, Edit, Bash(git status:*), Bash(git diff:*), Bash(git log:*), Bash(mkdir -p .mutation:*), Bash(git check-ignore:*), Bash(cp:*), Bash(cmp:*), Bash(rm .mutation/:*), Bash(find .mutation:*)
---
Cible : $ARGUMENTS

Détail : `docs/workflow/etape-3-realisation.md`, « Preuve des tests par mutation ».
Un test vert ne prouve rien tant qu'on ne l'a pas vu rougir.

## 1. Choisir quoi muter
- Cible vide → `git diff origin/<base>...HEAD` (`<base>` : `.claude/skills/us/commun.md`) plus les changements non
  commités : la logique ajoutée ou modifiée.
- Mutation **ciblée sur le diff**, jamais sur tout le dépôt. Si un plan existe (`docs/us/<CLE>[-<SOUS-CLE>]/plan.md`), une
  mutation au moins par RG et par zone à figer ; sur un risque **élevé**, chaque branche de la logique touchée.
- Pour chaque mutation, note avant de la faire : fichier, ligne, mutation, test censé rougir.

## 2. Mutation à la main (par défaut)
**Avant la première mutation** : `find .mutation -type f`. Un fichier présent est la copie d'une mutation
interrompue (session coupée) : `.mutation/<chemin>` est l'original de `<chemin>`. Restaure-le (`cp`, puis `cmp`),
supprime la copie et signale-le au dev avant toute autre chose.

Pour chaque mutation, une à la fois :
1. Sauvegarde le fichier dans `.mutation/`, à la racine du projet et ignoré par git, en gardant son chemin :
   `mkdir -p .mutation/<dossier du fichier>`, puis `cp <chemin> .mutation/<chemin>`. Ni `mktemp` (hors du projet)
   ni `.claude/` (protégé par Claude Code) : les deux demandent une autorisation à chaque mutation. Si
   `git check-ignore -q .mutation/` (barre finale comprise) échoue, signale-le au dev : la copie ne doit pas être
   commitée.
2. Mute **une** chose : inverser une condition, décaler une borne (`<=` → `<`), supprimer un appel, renvoyer une
   valeur fixe, retirer un contrôle de droit.
3. Lance **seulement** les tests concernés (commande de `CLAUDE.md`). Le hook de qualité peut signaler le mutant :
   c'est attendu, ne « corrige » rien.
4. Restaure : `cp .mutation/<chemin> <chemin>`, vérifie `cmp .mutation/<chemin> <chemin>` (aucune sortie) et
   `git diff --stat` identique à l'état d'avant, puis supprime la copie (`rm .mutation/<chemin>`). **Aucun mutant ne
   reste dans l'arbre**, et une copie restante signale toujours une mutation interrompue.

## 3. Avec l'outil de la stack (si déjà installé)
L'outil complète la mutation à la main, sur le diff seulement. **Ne l'installe pas** : une dépendance s'ajoute
sur accord de l'équipe (voir `CLAUDE.md`, commande « Mutation »).

| Stack | Outil | Commande limitée au diff (à adapter) |
|---|---|---|
| PHP / Symfony | Infection | `vendor/bin/infection --git-diff-lines --git-diff-base=origin/<base> --threads=max` |
| Angular / TypeScript | StrykerJS | `npx stryker run --mutate "<fichiers du diff>"` (si `@stryker-mutator/core` est dans les dépendances) |
| Java | PIT | `mvn org.pitest:pitest-maven:mutationCoverage -DtargetClasses=<classes du diff>` (Gradle : `targetClasses` de la tâche `pitest`) |
| Python | mutmut | `mutmut run` avec les chemins du diff dans la configuration, puis `mutmut results` |
| .NET | Stryker.NET | `dotnet stryker --since:origin/<base>` |

Un mutant survivant de l'outil se traite comme un test resté vert (« 4. Interpréter »).

## 4. Interpréter
- **Le test rougit** pour la bonne raison (l'assertion, pas une erreur de compilation) → prouvé.
- **Le test reste vert** → test factice : il teste la doublure, n'affirme rien de précis (« pas d'erreur »,
  « non nul »), appelle une méthode interne au lieu de l'action réelle, ou reconstruit le calcul qu'il vérifie.
  → réécris-le depuis la matrice et l'US, pas depuis le code, puis remute.

## 5. Restitution
Tableau : fichier:ligne, mutation, test attendu, résultat (rouge / vert → réécrit / survivant outil). Si un plan
existe, remplis la colonne « Mutation » de la matrice et ajoute une ligne dans **Suivi**. Termine par `git status`
pour montrer que l'arbre est revenu à son état d'avant.
