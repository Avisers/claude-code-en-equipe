---
name: verif
description: Étape 3.3 du workflow d'une US — vérifications locales (lint, types, architecture, suite de tests, et selon le diff traductions, client d'API, migration), vérification visuelle si l'écran change, puis relecture du diff par le dev. Ne désactive ni n'affaiblit jamais un test pour passer.
argument-hint: "[PROJ-123 | #12] (vide : clé tirée du nom de branche)"
allowed-tools: Read, Grep, Glob, Edit, Bash(git status:*), Bash(git diff:*), Bash(git log:*), Bash(git fetch:*)
---
Arguments : $ARGUMENTS

Applique d'abord `.claude/skills/us/commun.md`. Détail : `docs/workflow/etape-3-realisation.md`, section 3.3.

## 1. Branche à jour
`git fetch`, puis compare à la base. Si la branche est en retard, ⏸ propose la resynchronisation avant de vérifier.

## 2. Vérifications locales
Avec les commandes de `CLAUDE.md`, dans cet ordre, en collant la sortie utile de chaque échec :
lint · types · règles d'architecture · suite de tests complète · et selon le diff : traductions, client d'API
généré, migration rejouée sur une base **jetable** réaliste (jamais une base partagée).
Une commande absente de `CLAUDE.md` : dis-le, ne l'invente pas.

**Règle sur le rouge** : on ne désactive pas, on n'ignore pas, on n'affaiblit pas un test ou une règle pour passer.
Chaque rouge est tranché : bug du code, ou test devenu faux — et alors quel CA/RG le justifie. Un rouge déjà
présent sur la base est signalé (preuve : il échoue aussi sur la base), pas absorbé en silence.

## 3. Vérification réelle
- Changement visible (page, composant, écran) : application lancée, **vérification dans le navigateur**, bureau et
  mobile, états d'erreur, vides et de chargement ; captures pour le dev, console sans erreur.
- Endpoint : une requête réelle et sa réponse.
- Un test vert ne remplace pas cette vérification.

## 4. ⏸ Relecture du diff par le dev
Présente `git diff origin/<base>...HEAD --stat` puis signale toi-même : fichier parasite, secret, trace de débogage, code
mort, changement hors plan. Demande au dev de lire le diff en entier : ce qu'il ne sait pas expliquer ne part pas.

## 5. Sortie
Tableau : vérification → commande → résultat. Ligne dans **Suivi** du plan s'il existe. Tout vert → propose
`/revue-locale`.
