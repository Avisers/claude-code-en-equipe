---
name: mr
description: Étape 4.1 et passage en Ready du workflow d'une US — relire l'historique, rédiger la description de MR depuis le plan (traçabilité CA/RG → tests), pousser après accord et ouvrir une merge request GitLab ou une pull request GitHub en Draft ; avec --ready, passer la MR en Ready après les tests manuels du dev.
argument-hint: "[PROJ-123] [--ready] [branche cible, défaut : branche de base]"
disable-model-invocation: true
allowed-tools: Read, Grep, Glob, Bash(git status:*), Bash(git diff:*), Bash(git log:*), Bash(git remote:*), Bash(git branch:*), Bash(git fetch:*), Bash(glab mr view:*), Bash(gh pr view:*)
---
Arguments : $ARGUMENTS

Applique d'abord `.claude/skills/us/commun.md`. Détail : `docs/workflow/etape-4-revue.md`, sections 4.1 et 4.3.
`/mr` ne fait que publier : pas de revue de code ici (c'est `/revue-locale`), pas de correction (c'est `/ci` ou
`/remarques`).

## Mode `--ready` (4.3)
1. Retrouve la MR de la branche (`glab mr view` / `gh pr view`). Vérifie : CI verte sur le dernier commit.
2. ⏸ Demande au dev s'il a fait ses tests manuels : **chaque CA** parcouru comme un utilisateur (erreurs, vide,
   droits, mobile, rechargement, retour arrière, double clic) et les écrans voisins. Sans ce « oui », on n'avance pas :
   une MR Ready est l'engagement du dev qu'elle est finie. Si non : anomalie → étape 3 (`/realisation`, un test qui
   la reproduit d'abord) ; petit défaut (texte, alignement) → correction directe, push après accord, `/ci`.
3. Mets à jour la rubrique « Vérifié à la main » de la description avec ce qu'il a testé.
4. ⏸ Sur demande explicite du dev, et avec son accord pour l'assignation : `glab mr update <id> --ready` ou
   `gh pr ready <id>`, puis le relecteur proposé selon `.claude/skills/mr/revue.md`. Ligne dans **Suivi**. Fin.

## 1. Préparer
- Forge, clé, branche cible (argument, sinon la branche de base de `commun.md`). Branche différente de la cible ;
  arbre propre, hormis le plan `docs/us/<CLE>/plan.md`, alors commité à part (`docs(<CLE>): suivi du plan`).
- Conditions de sortie de l'étape 3 : « tout vert » prononcé par le dev dans **Suivi**. Sinon, dis ce qui manque et
  propose `/revue-locale`. ⏸
- Branche à jour de sa cible (`git fetch`) ; sinon ⏸ propose la resynchronisation.

## 2. Relire les commits
`git log <cible>..HEAD` : le filet d'abord, seul ; des commits qui se lisent dans l'ordre et disent **pourquoi** ;
fichiers générés (client d'API, traductions) dans un commit à part. Un commit « wip », « fix », « encore » : propose
une réécriture de l'historique **avant** le push ; ⏸ rien n'est réécrit sans accord, et jamais après une revue
commencée.

## 3. Rédiger la description
D'après `.claude/skills/mr/description.md`, à partir du plan, du diff et des commits. La traçabilité reprend la
matrice avec le **nom réel** de chaque test. N'invente aucun résultat : ce qui n'a pas été lancé est écrit
« non lancé ». Aucun secret ni donnée personnelle, captures comprises (compte de test, floutage).

## 4. ⏸ Publier
Montre le titre, la description et la liste des commits, puis **attends l'accord** pour, en une fois :
- `git push -u origin <branche>` ;
- GitLab : `glab mr create --draft --yes --target-branch <cible> --title "<titre>" --description "<texte>"` ;
  GitHub : `gh pr create --draft --base <cible> --title "<titre>" --body "<texte>"` ;
- le ticket passé à l'état « en revue » avec le lien de la MR, si l'outil le permet.

Toujours en Draft. Rends l'URL, ajoute une ligne dans **Suivi** et propose `/ci`.

## Garde-fous
Jamais de push forcé, de fusion, d'approbation ni de passage en Ready sans `--ready`.
