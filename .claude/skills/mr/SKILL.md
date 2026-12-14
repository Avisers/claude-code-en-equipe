---
name: mr
description: Étape 4.1 et passage en Ready du workflow d'une US — relire l'historique, rédiger la description de MR depuis le plan (traçabilité CA/RG → tests), pousser après accord et ouvrir une merge request GitLab ou une pull request GitHub en Draft ; avec --ready, passer la MR en Ready après les tests manuels du dev.
argument-hint: "[PROJ-123] [--ready] [branche cible, défaut : branche de base]"
disable-model-invocation: true
allowed-tools: Read, Grep, Glob, Edit, Bash(git status:*), Bash(git diff:*), Bash(git log:*), Bash(git add:*), Bash(git commit:*), Bash(git remote:*), Bash(git branch:*), Bash(git fetch:*), Bash(glab mr view:*), Bash(gh pr view:*), Bash(glab ci status:*), Bash(glab ci trace:*), Bash(gh pr checks:*), Bash(gh run view:*)
---
Arguments : $ARGUMENTS

Applique d'abord `.claude/skills/us/commun.md`. Détail : `docs/workflow/etape-4-revue.md`, sections 4.1 et 4.3.
`/mr` ne fait que publier : pas de revue de code ici (c'est `/revue-locale`), pas de correction (c'est `/ci` ou
`/remarques`).

## Mode `--ready` (4.3)
1. Retrouve la MR de la branche (`glab mr view` / `gh pr view`). Vérifie : CI verte sur le dernier commit poussé.
2. ⏸ Demande au dev s'il a fait ses tests manuels : **chaque CA** parcouru comme un utilisateur (erreurs, vide,
   droits, mobile, rechargement, retour arrière, double clic) et les écrans voisins. Sans ce « oui », on n'avance pas :
   une MR Ready est l'engagement du dev qu'elle est finie. Si non : anomalie → étape 3 (`/realisation`, un test qui
   la reproduit d'abord) ; petit défaut (texte, alignement) → correction directe, tests manuels refaits par le dev
   si l'écran change, ⏸ push après accord (correction et suivi en attente ensemble, `commun.md`), `/ci` jusqu'au
   vert, puis retour en 1.
3. Mets à jour la rubrique « Vérifié à la main » de la description avec ce qu'il a testé.
4. Suivi en attente dans l'arbre (`git status` du plan et de la fiche) ?
   - **Oui** : ligne dans **Suivi**, commit du suivi, `docs(<CLE>): suivi du plan` (`commun.md`), puis 5 et 6.
   - **Non** : aucun commit, pas de push ni de CI à attendre ; la ligne de `--ready` va dans la rubrique
     « Suivi après le dernier push » de la description (`commun.md`). Passe directement en 7.
5. ⏸ Accord pour le push : `git push`.
6. **CI surveillée** jusqu'au vert sur ce commit, avec les règles de `/ci` (`gh pr checks <n> --watch`,
   `glab ci status`) ; rouge → journal (`gh run view <id> --log-failed`, `glab ci trace <job>`), diagnostic et
   correction comme `/ci`, puis retour en 2 si un parcours a changé.
   Aucun passage en Ready sur un commit dont la CI n'a pas été surveillée.
7. ⏸ Sur demande explicite du dev, et avec son accord pour l'assignation : `glab mr update <id> --ready` ou
   `gh pr ready <id>`, puis le relecteur proposé selon `.claude/skills/mr/revue.md`. Plus aucun push n'est prévu :
   les lignes de suivi écrites après le push (CI verte, passage en Ready) ne vont pas dans le plan mais dans la
   rubrique « Suivi après le dernier push » de la description, mise à jour sous le même accord (`commun.md`). Fin.

## 1. Préparer
- Forge, clé, branche cible (argument, sinon la branche de base de `commun.md`). Branche différente de la cible ;
  arbre propre, hormis le plan `docs/us/<CLE>[-<SOUS-CLE>]/plan.md` et sa fiche ticket, alors commités à part (`docs(<CLE>): suivi du plan`).
- Conditions de sortie de l'étape 3 : « tout vert » prononcé par le dev dans **Suivi**. Sinon, dis ce qui manque et
  propose `/revue-locale`. ⏸
- Branche à jour de sa cible (`git fetch`) ; sinon ⏸ propose la resynchronisation.

## 2. Relire les commits
`git log origin/<cible>..HEAD` : le filet d'abord, seul ; des commits qui se lisent dans l'ordre et disent **pourquoi** ;
fichiers générés (client d'API, traductions) dans un commit à part. Un commit « wip », « fix », « encore » : propose
une réécriture de l'historique **avant** le push ; ⏸ rien n'est réécrit sans accord, et jamais après une revue
commencée.

## 3. Rédiger la description
D'après `.claude/skills/mr/description.md`, à partir de la fiche ticket (besoin, lien), du plan, du diff et des
commits. La traçabilité reprend la
matrice avec le **nom réel** de chaque test. N'invente aucun résultat : ce qui n'a pas été lancé est écrit
« non lancé ». Aucun secret ni donnée personnelle, captures comprises (compte de test, floutage).

## 4. ⏸ Publier
Montre le titre, la description et la liste des commits, puis **attends l'accord** pour, en une fois :
- `git push -u origin <branche>` ;
- GitLab : `glab mr create --draft --yes --target-branch <cible> --title "<titre>" --description "<texte>"` ;
  GitHub : `gh pr create --draft --base <cible> --title "<titre>" --body "<texte>"` ;
- le ticket passé à l'état « en revue » avec le lien de la MR, si l'outil le permet.

Toujours en Draft. Rends l'URL, ajoute une ligne dans **Suivi** et propose `/ci` : la CI de ce push est
surveillée jusqu'au vert (`commun.md`).

## Garde-fous
Jamais de push forcé, de fusion, d'approbation ni de passage en Ready sans `--ready`.
