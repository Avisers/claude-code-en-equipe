---
name: revue-locale
description: Étape 3.4 du workflow d'une US — revue du code en local par un agent neuf (verificateur, plus relecteur-securite si la zone est sensible), corrections par l'agent correcteur, mutation et contre-revue si la logique change, 2 tours au plus, puis décision « tout vert » du dev.
argument-hint: "[PROJ-123 | #12] (vide : clé tirée du nom de branche)"
disable-model-invocation: true
allowed-tools: Read, Grep, Glob, Edit, Bash(git status:*), Bash(git diff:*), Bash(git log:*), Bash(git add:*), Bash(git commit:*)
---
Arguments : $ARGUMENTS

Applique d'abord `.claude/skills/us/commun.md`. Détail : `docs/workflow/etape-3-realisation.md`, section 3.4.
La revue IA se fait ici, dans la session du dev, jamais en CI (aucune clé d'API sur la forge).

## 1. Entrée
Vérifications de `/verif` vertes (voir **Suivi**) ; sinon propose `/verif`. Diff : `git diff origin/<base>...HEAD`.

## 2. Revue par des agents neufs
- Agent `verificateur`, **neuf**, avec : l'US, le chemin du plan, la commande du diff et la checklist
  `.claude/skills/revue-locale/checklist.md`. Pas tes explications.
- Si le diff touche authentification, autorisations, requêtes en base, entrées utilisateur, secrets, dépendances ou
  données personnelles : agent `relecteur-securite`, **neuf**, et skill `revue-securite`.
- Points attendus : gravité (bloquant / à corriger / suggestion), `fichier:ligne`, scénario d'échec, proposition.
- **Mutations** : le `verificateur` est en lecture seule ; il contrôle la preuve écrite des mutations dans la
  matrice, il ne les rejoue pas. Si le risque du plan est **élevé**, ⏸ propose au dev de rejouer `/mutation` sur
  le diff avant « tout vert », et note le résultat dans **Suivi**.

## 3. Corrections (2 tours au plus)
1. Présente les points ; propose pour chacun retenu ou rejeté (raison écrite). ⏸ Le dev tranche.
2. Agent `correcteur`, **neuf**, avec seulement les points retenus, le plan et le diff.
3. **Logique touchée ?** → mutation sur la logique corrigée (le correcteur l'a faite : vérifie son résultat) **et
   contre-revue** par un `verificateur` neuf, limitée à la correction.
4. **Re-vérification ciblée** de ce qui a été touché (tests, lint).
5. Après 2 tours, ⏸ le dev tranche avec l'état des lieux : points restants, essais faits, positions.

Commit des corrections : `<type de la branche>(<CLE>): <point de revue>`, ligne vide, puis la correction (`docs/conventions-git.md`). Fusionner une correction dans un commit existant réécrit
l'historique : ⏸ seulement avec accord, et avant tout push.

## 4. ⏸ Tout vert ?
Décision **humaine**. Présente l'état de chaque condition, avec sa preuve :
- [ ] Filet vert, commité avant le code (ou sans objet).
- [ ] Matrice entièrement couverte, tests prouvés par mutation (preuve écrite ; rejouée si risque élevé).
- [ ] Vérifications locales vertes sur une branche à jour de sa base.
- [ ] Revue locale soldée.
- [ ] Écarts reportés dans le plan.

**Oui** → ligne dans **Suivi**, propose `/mr`. **Non** → retour au point qui échoue.
