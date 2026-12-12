---
name: realisation
description: Étape 3.2 du workflow d'une US — écrire le code et les tests selon le plan validé et le mode de test choisi (TDD ou test-après), chaque ligne de la matrice CA/RG couverte par un test vu rouge et prouvé par mutation ; tout écart renvoie au plan.
argument-hint: "<PROJ-123 | #12> [partie de l'US] (vide : clé tirée du nom de branche)"
disable-model-invocation: true
allowed-tools: Read, Grep, Glob, Edit, Write, Bash(git status:*), Bash(git diff:*), Bash(git log:*), Bash(git add:*), Bash(git commit:*), Bash(git fetch:*), Bash(mkdir -p .mutation:*), Bash(git check-ignore:*), Bash(rm .mutation/:*), Bash(find .mutation:*), Bash(cp:*), Bash(cmp:*)
---
Arguments : $ARGUMENTS

Applique d'abord `.claude/skills/us/commun.md`. Détail : `docs/workflow/etape-3-realisation.md`, section 3.2.

La réalisation suit le plan ; elle ne le réécrit pas en silence.

## 1. Entrée
- Plan `validé` requis : matrice, zones à figer, mode de test.
- Zones à figer non vides : le filet doit être commité (voir **Suivi**). Sinon, propose `/filet` et arrête-toi. ⏸

## 2. Coder selon le mode du plan
**TDD**, ligne par ligne de la matrice :
1. **Rouge** : le test échoue **pour la bonne raison** (l'assertion, pas une erreur de compilation ou de montage) ;
   montre la sortie.
2. **Vert** : le code minimal qui le fait passer.
3. **Refactor** : simplifier, tests verts.

**Test-après**, morceau cohérent par morceau :
1. Le code du morceau.
2. Ses tests écrits **depuis la matrice et l'US, pas depuis le code** : un test recopié sur le code confirme aussi
   ses erreurs.
3. Vert.

Dans les deux cas :
- Petits pas, chacun vert et relisible ; commits atomiques qui disent **pourquoi**.
- Motifs du code voisin, rien au-delà du plan ; un refactoring sans lien part dans un ticket (`/dette`).
- Aucune dépendance ajoutée sans accord.
- Un comportement figé par le filet qui change volontairement : mets à jour le test en citant le CA/RG.
- Resynchronise régulièrement avec la base (`git fetch`, puis demande avant tout rebase ou merge).

## 3. Arrêts
- **Cas oublié ou impossibilité technique** → arrête le code sur ce point, note-le dans **Écarts**, propose
  `/conception <CLE> --ecart`. ⏸
- **Question métier** → PO ; jamais une hypothèse codée. ⏸
- **Zone à figer découverte en route** → son filet d'abord (`/filet`).

## 4. Prouver
Applique `.claude/skills/mutation/SKILL.md` sur le diff : en TDD, le rouge initial ne dispense pas de la mutation
sur la logique ajoutée ensuite (refactoring, cas limites). Remplis les colonnes « Test réel » et « Mutation » de la
matrice ; « Mutation » est une preuve lisible sans toi : `fichier:ligne`, changement littéral, test qui a rougi,
jamais un identifiant de mutant seul (le `verificateur` le rejette).

Tests attendus selon le plan : unitaires (toujours), intégration (base, API, service, message), non-régression
(code existant), E2E (parcours), visuel navigateur / mobile (UI, états d'erreur, vides et de chargement). Les
captures sont produites par l'IA et **validées par le dev**. Un test instable est un défaut, pas un test à relancer.

## 5. Sortie
Toute ligne de la matrice a son test réel ou sa vérification manuelle faite. Ligne dans **Suivi**, puis propose
`/verif`.
