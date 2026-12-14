---
name: ci
description: Étape 4.2 du workflow d'une US — surveiller le pipeline de la MR, lire le journal de l'étape qui échoue, classer la cause, corriger avec les règles de l'étape 3, pousser après accord ; 2 tours au plus, puis état des lieux au dev. Ne désactive jamais un test ni ne baisse un seuil.
argument-hint: "[!42 | #42 | URL de MR/PR] (vide : MR de la branche courante)"
disable-model-invocation: true
allowed-tools: Read, Grep, Glob, Edit, Write, Bash(git status:*), Bash(git diff:*), Bash(git log:*), Bash(git add:*), Bash(git commit:*), Bash(glab mr view:*), Bash(glab ci status:*), Bash(glab ci trace:*), Bash(gh pr view:*), Bash(gh pr checks:*), Bash(gh run view:*), Bash(gh run list:*)
---
Cible : $ARGUMENTS

Applique d'abord `.claude/skills/us/commun.md`. Détail : `docs/workflow/etape-4-revue.md`, section 4.2.

## 1. Surveiller
- GitHub : `gh pr checks <n> --watch`, puis `gh run view <id> --log-failed`.
- GitLab : `glab ci status`, puis `glab ci trace <job>` sur le job en échec.
Vert sur le dernier commit → ligne de suivi (`commun.md`, « Suivi écrit après un push »). Lancée seule : ligne
dans **Suivi**, qui reste dans l'arbre et part avec le push de `/mr --ready` ; rappelle que la suite est le **test
manuel du dev** (4.3), puis `/mr --ready`. Lancée par `/mr --ready` ou `/remarques` : plus aucun push n'est
prévu, la ligne va dans la rubrique « Suivi après le dernier push » de la description de MR, pas dans le plan ;
rends-leur la main pour la demande de revue. Fin.

## 2. Diagnostiquer (rouge)
Lis le journal de l'étape qui échoue **avant** toute correction. Une correction au hasard relancée trois fois n'est
pas un diagnostic. Classe la cause :

| Cause | Réponse |
|---|---|
| Le code de la MR | Corriger avec les règles de l'étape 3 : test qui reproduit, correction, mutation si logique |
| Différence entre local et CI (version, fuseau, ordre des tests, données) | Corriger, **et** noter dans le plan pourquoi le local ne l'a pas vu |
| Test instable déjà présent | Le signaler et le prouver (échec sur la base aussi) ; ne pas le désactiver dans la MR |
| Infrastructure (runner, réseau, registre) | ⏸ Relancer une fois, après accord ; si ça persiste, prévenir qui gère la CI (`.claude/skills/mr/revue.md`) |

**Jamais** : désactiver un test, baisser un seuil, ajouter une exception à une règle d'analyse pour passer.

## 3. Corriger et pousser (2 tours au plus)
- Correction par l'agent `correcteur` neuf ; si elle touche la logique : mutation **et contre-revue** par un
  `verificateur` neuf, limitée à la correction ; vérification locale ciblée ; commit qui dit pourquoi, plus le
  commit du suivi du plan (`commun.md`).
- ⏸ **Accord avant chaque push** (correction et suivi ensemble). Puis retour en 1 : la CI de ce push est surveillée
  à son tour.
- Après 2 tours encore rouges : ⏸ état des lieux au dev — étape qui échoue, causes écartées, essais faits.
Chaque tour est noté dans **Suivi**.
