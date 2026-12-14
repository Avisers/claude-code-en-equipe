---
name: conception
description: Étape 2 du workflow d'une US (2.1 à 2.3) — branche à jour, exploration du code citée, plan technique dans docs/us/<CLE>[-<SOUS-CLE>]/plan.md, matrice CA/RG → tests, zones à figer, niveau de risque, choix du mode de test. Avec --ecart, met à jour le plan après un écart découvert en réalisation.
argument-hint: "<PROJ-123 | #12 | URL> [--ecart]"
allowed-tools: Read, Grep, Glob, Write, Edit, Bash(git status:*), Bash(git diff:*), Bash(git log:*), Bash(git fetch:*), Bash(git switch:*), Bash(git checkout -b:*), Bash(git worktree add:*), Bash(git worktree list:*), Bash(git grep:*), Bash(git add:*), Bash(git commit:*), Bash(.claude/hooks/convention-git.sh:*), Bash(git config user.trigramme:*), Bash(glab issue view:*), Bash(gh issue view:*)
---
Arguments : $ARGUMENTS

Applique d'abord `.claude/skills/us/commun.md`. Détail de l'étape : `docs/workflow/etape-2-conception.md`.

La conception fixe le *comment* et *comment on le prouvera* ; elle ne redéfinit pas le *quoi*. **Le seul fichier
écrit pendant cette étape est le plan** (`docs/us/<CLE>[-<SOUS-CLE>]/plan.md`), avec la fiche ticket que `/branche` écrit à la
création de la branche. Aucune ligne de code.

## Mode `--ecart`
Si l'argument contient `--ecart` : lis le plan et sa section **Écarts**, puis mets à jour impacts, matrice et
zones à figer. Écart local (un cas, un fichier de plus) → ⏸ validation du dev, puis commit du plan seul, fiche
ticket comprise si elle a changé (`docs(<CLE>): plan mis à jour après écart`, `commun.md`). Écart qui change
l'approche, le risque ou le contrat → statut `à relire` et `/revue-plan`. Écart qui touche le *quoi* → question au PO. Fin.

## 0. Entrée
Lis la fiche `docs/us/<CLE>[-<SOUS-CLE>]/ticket.md` ; sans fiche, ce qui a été lu au début du workflow, ou la source si
`/conception` ouvre le travail (`commun.md`, « Lire le ticket »). Vérifie qu'il a des CA et RG numérotés et des
exemples ; sinon arrête-toi et propose `/cadrage`. ⏸

## 2.1 Préparer
- **Branche** `<trigramme>/<type>/<CLE>[-<SOUS-CLE>]-<titre>`, construite par `/branche` (`docs/conventions-git.md`), créée depuis la branche de base **à
  jour** (`git fetch`), en branche ou en worktree selon `CLAUDE.md` (`commun.md`, « Isolation »). Si elle existe
  déjà : resynchronise-la avec la base avant de planifier.
- Signale toute autre branche en cours qui touche la même zone (`git log --all`, MR ouvertes).
- **Explore avant de proposer** : comportement actuel cité en `fichier:ligne`, existant réutilisable, motif suivi
  par le code voisin. Une anomalie se reproduit ou sa cause se démontre avant d'être planifiée.
- Fin de 2.1 : résume en deux phrases ce que fait le code aujourd'hui et où intervenir. Sinon, continue d'explorer.

## 2.2 Concevoir
Rédige `docs/us/<CLE>[-<SOUS-CLE>]/plan.md` d'après `.claude/skills/conception/plan.md` (la matrice et les zones à figer se
remplissent en 2.3) :
résumé, existant lu, impacts back / API / front / UI, points de vigilance (chacun traité ou écarté en une ligne),
niveau de risque selon `.claude/skills/conception/seuils.md`, questions ouvertes (métier → PO, technique → dev ou
lead), hypothèses non vérifiées écrites comme telles.

**Choix de conception** : si plusieurs voies existent, présente-en deux ou trois avec leur coût et recommande-en
une ; le dev tranche. Un choix qui franchit le seuil de conception collective (`seuils.md`) remonte au lead ou à
l'équipe ; le choix et sa raison sont écrits dans la rubrique « Choix de conception » (`/adr` s'il dure). ⏸
La plus simple qui couvre les CA et RG l'emporte : rien pour un besoin que l'US n'exprime pas.

## 2.3 Définir la preuve
- **Matrice CA/RG → tests** : une ligne par cas (entrée → attendu), niveau le plus bas qui prouve réellement la
  règle, nom du test prévu. **Aucune ligne CA/RG vide** : ce qui ne se teste pas automatiquement a sa vérification
  manuelle écrite.
- **Zones à figer** : pour chaque zone existante touchée, les tests qui la couvrent et ce qui manque. Le manque
  devient le filet de `/filet`.
- **Mode de test** : lis « Mode de test par défaut » dans `CLAUDE.md` (absent ou vide = `auto`).
  - `tdd` ou `test-après` : applique ce mode à toute l'US et écris « mode par défaut du projet » dans le plan ; le
    dev peut en changer une partie à la validation du plan. Pas de question supplémentaire.
  - `auto` : recommande par partie de l'US : TDD pour un risque moyen ou élevé (`seuils.md`), un module critique
    (paiement, droits, données, calcul), une règle précise, une anomalie ou des cas limites ; test-après pour
    l'intégration visuelle, le câblage ou l'exploration d'une API. ⏸ **Le dev choisit** et nomme le
    mode de chaque partie. Une réponse qui n'en nomme aucun (« ok », « continue », « comme tu veux ») n'est pas un
  choix : repose la question une fois, avec les deux options par partie. Si le dev délègue explicitement
  (« choisis pour moi »), applique ta recommandation et écris « recommandation de l'IA, choix délégué par le dev ».
  Note le choix et sa formulation dans le plan, jamais « choisi par le dev » s'il ne l'a pas nommé.

## Sortie
Statut du plan : `à relire`. Ligne dans **Suivi**. Propose `/revue-plan <CLE>` ; ne commite pas encore : le plan
est commité seul après sa validation.
