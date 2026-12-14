---
name: revue-plan
description: Étape 2.4 du workflow d'une US — faire relire le plan docs/us/<CLE>[-<SOUS-CLE>]/plan.md par l'agent relecteur-plan, neuf et indépendant, corriger en 2 tours au plus, puis faire valider le plan par le dev et le commiter seul.
argument-hint: "<PROJ-123 | #12> (vide : clé tirée du nom de branche)"
disable-model-invocation: true
allowed-tools: Read, Grep, Glob, Edit, Bash(git status:*), Bash(git diff:*), Bash(git log:*), Bash(git add:*), Bash(git commit:*)
---
Arguments : $ARGUMENTS

Applique d'abord `.claude/skills/us/commun.md`. Détail : `docs/workflow/etape-2-conception.md`, section 2.4.

## 1. Préparer
- Lis le plan ; s'il manque, propose `/conception`. Lis l'US (CA, RG) dans la fiche `docs/us/<CLE>[-<SOUS-CLE>]/ticket.md`.
- Profondeur selon le niveau de risque du plan : faible → revue légère (couverture CA/RG, affirmations sur
  l'existant) ; moyen ou élevé → checklist complète.

## 2. Revue indépendante
Lance l'agent `relecteur-plan`, **neuf**, avec seulement : le chemin de la fiche ticket (l'US), le chemin du plan, la checklist
`.claude/skills/revue-plan/checklist.md`. Ne lui transmets ni ton raisonnement ni tes conclusions, et dis-lui de
lire le plan sans ses rubriques « Revue du plan » et « Suivi ».

## 3. Corrections (2 tours au plus)
- Présente les points par gravité. Pour chacun, propose : retenu (correction du plan) ou rejeté (raison écrite).
- Corrige le plan pour les points retenus ; note chaque point et sa décision dans la rubrique **Revue du plan**.
- Le plan corrigé est relu : second tour avec un `relecteur-plan` **neuf**, sauf si aucun point n'a été retenu.
  **Corrige d'abord, relance ensuite** : toutes les corrections retenues sont écrites dans le fichier avant le
  second tour ; relis le plan et vérifie que chaque point retenu y figure avant de lancer l'agent, qui ne relit que
  le fichier (le plan n'est pas encore suivi par git : `git diff` ne montre rien). Pas de commit entre les deux
  tours : le plan est commité une fois validé.
- Après 2 tours, s'il reste un désaccord : ⏸ le dev tranche, avec l'état des lieux (points restants, positions).
- Une question métier qui surgit part au PO (rubrique « Questions ouvertes »), jamais tranchée ici.

## 4. ⏸ Validation du dev
Montre le plan et les points de revue. Avant qu'il valide, rappelle-lui les trois questions :
- Est-ce que je sais expliquer ce plan sans l'IA ?
- Quel est le risque principal, et qu'est-ce qui le couvre ?
- Quelle hypothèse non vérifiée ferait tomber le plan ?

Si le risque est **élevé**, l'avis du lead est requis avant la validation : demande-le.

Issues : **oui** → statut `validé`, commit du plan et de sa fiche ticket, sans code
(`docs(<CLE>): plan technique`), ligne dans **Suivi**, puis propose `/filet` (code existant touché) ou
`/realisation`. **Non** → retour au plan avec les remarques. **Question métier** → PO. **Trop gros** →
découpage proposé, l'US revient en affinage.
