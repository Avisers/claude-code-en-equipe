---
name: cadrage
description: Étape 1 du workflow d'une US — rédiger ou affiner une user story (CA et RG numérotés avec exemples, hors périmètre, questions ouvertes), proposer un découpage et préparer le passage de la Definition of Ready. À utiliser pour un besoin flou ou un ticket à reprendre avant le sprint.
argument-hint: "<besoin en quelques phrases, ou PROJ-123 à reprendre>"
disable-model-invocation: true
allowed-tools: Read, Grep, Glob, Bash(git log:*), Bash(glab issue view:*), Bash(gh issue view:*)
---
Besoin : $ARGUMENTS

Applique d'abord `.claude/skills/us/commun.md`. Détail de l'étape : `docs/workflow/etape-1-cadrage.md`.

Tu **assistes** le cadrage : tu ne décides pas du besoin, et tu ne modifies aucun fichier du dépôt. Tout ce que tu
produis devient une **question au PO** ou une **proposition à valider**, jamais une règle inscrite en silence.

## 1. Comprendre
- Lis le ticket s'il existe (fiche `docs/us/<CLE>[-<SOUS-CLE>]/ticket.md`, sinon la source : `commun.md`, « Lire le ticket »),
  sinon pars du texte fourni. Tu n'écris pas la fiche : `/branche` la crée à partir de l'US publiée.
- Remonte au problème : qui est gêné, quand, ce que ça coûte aujourd'hui. Si le besoin est formulé comme une
  solution (« ajouter un bouton »), dis-le.
- Confronte au code et à `docs/adr/` : comportement actuel, règle déjà implémentée ailleurs, fonction existante
  qui couvre déjà le besoin.

## 2. Rédiger ou relire l'US
Selon le gabarit `.claude/skills/cadrage/us.md`, toutes les rubriques présentes, même « à compléter ».
- CA en *Étant donné / Quand / Alors*, chacun vérifiable par oui ou non, dont au moins un cas d'erreur, et un cas de
  droits si l'US touche à des droits.
- RG numérotées, chacune avec au moins un exemple chiffré et ses cas limites.
- Sur une US existante : **on ne renumérote jamais** ; un CA retiré garde son numéro, barré.

## 3. Ce qui manque
Liste, en questions précises adressées au PO avec la rubrique concernée :
- ambiguïtés, cas limites absents, contradictions entre CA et maquette ;
- exemples que tu proposes pour chaque RG, **marqués « à valider par le PO »**.

Au plus cinq questions à la fois, les plus bloquantes d'abord. ⏸ Attends les réponses.

## 4. Découpage
Si l'US ne tient pas dans un sprint : propose un découpage **vertical** (par parcours, par règle, par variante de
donnée, cas simple d'abord, par interface), chaque morceau livrable et testable seul. Jamais « US back » /
« US front ».

## 5. Préparer la DoR
Passe la checklist `.claude/skills/cadrage/dor.md` : pour chaque case, ce qui la justifie dans l'US ou ce qui manque.
Tu **ne coches pas** à la place de l'équipe : « Ready » est constaté par le PO, les devs et la QA en affinage. Une
dérogation est écrite par le PO dans le ticket, avec le risque accepté.

## 6. Publier ⏸
Montre l'US finale. Crée ou mets à jour le ticket (MCP `atlassian`, `glab issue create`, `gh issue create`)
**seulement après accord explicite**, en demandant le projet, le type et les libellés. Sans accord, rends le texte
à copier.
