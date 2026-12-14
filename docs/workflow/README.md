# Workflow d'une US — du cadrage à la revue (étapes 1 à 4)

Workflow générique, indépendant du projet, d'une user story menée avec une IA dans la boucle.
⏸ = décision humaine. Version visuelle, de bout en bout : [schemas/workflow-us.svg](schemas/workflow-us.svg)
(source `schemas/workflow-us.dot`) : ticket et cadrage, conception, réalisation, revue, CI et correctif urgent, avec
les skills appelées, les boucles et chaque arrêt ⏸.

C'est le workflow de base de tout ticket traité avec ce kit. Chaque étape est détaillée dans sa fiche et outillée
par des skills qu'on lance ensemble (`/us`) ou une par une (voir « Dans le kit »).
Les étapes 5 à 7 (validation, release, production) sont hors périmètre.

| Étape | Fiche | Schéma |
|---|---|---|
| 1. Cadrage | [etape-1-cadrage.md](etape-1-cadrage.md) | [etape-1.png](schemas/etape-1.png) |
| 2. Conception | [etape-2-conception.md](etape-2-conception.md) | [etape-2.png](schemas/etape-2.png) |
| 3. Réalisation | [etape-3-realisation.md](etape-3-realisation.md) | [etape-3.png](schemas/etape-3.png) |
| 4. Revue | [etape-4-revue.md](etape-4-revue.md) | [etape-4.png](schemas/etape-4.png) |

```text
 ┌──────────────────────────── 1. CADRAGE ──────────────────────────────┐
 │  DoR écrite UNE FOIS par l'équipe (accord de travail, revue en rétro)│
 │                                                                      │
 │  Besoin ──▶ US rédigée par le PO ──▶ Affinage (PO + devs + QA)       │
 │                    ▲                 checklist DoR                   │
 │                    │                          │                      │
 │                    │   ⏸ DoR cochée ?  non ───┤ (retour PO/découpage)│
 │                    │                          │ oui                  │
 └────────────────────┼──────────────────────────┼──────────────────────┘
          ambiguïté   │                          ▼ sprint planning
          métier  ────┘
 ┌────────────────────┼─────── 2. CONCEPTION ────┼──────────────────────┐
 │                    │                          ▼                      │
 │                    │   Branche ──▶ Plan technique (IA + dev)         │
 │                    │               • impacts back / API / front / UI │
 │                    │               • matrice CA/RG ──▶ tests         │
 │                    │               • zones à figer (non-régression)  │
 │                    │               • mode de test  ◀── ⏸ choix du dev│
 │                    │                          │                      │
 │                    │   Revue du plan par un agent INDÉPENDANT        │
 │                    │          ┌───────────────┤                      │
 │                    │   corrections (≤ 2 tours, puis ⏸ humain)        │
 │                    │          └──────────────▶│                      │
 │                    └──────────────────────────┤                      │
 │                        ⏸ Plan + revue validés par le dev ◀──┐       │
 └───────────────────────────────────────────────┼──────────────┼───────┘
                                                 │ oui          │ écart
 ┌──────────────────────────── 3. RÉALISATION ───▼──────────────┼───────┐
 │                                                              │       │
 │  Filet de non-régression (si code existant touché)           │       │
 │     posé ──▶ vert ──▶ prouvé par mutation ──▶ COMMIT SEUL    │       │
 │                          (avant toute ligne de code)         │       │
 │                                  │                           │       │
 │  ┌── selon le mode choisi ───────┴──────────────────┐        │       │
 │  │ TDD       : rouge ─▶ code ─▶ vert ─▶ refactor    │        │       │
 │  │ Test-après: code ─▶ tests ─▶ vert                │        │       │
 │  └──────────────────────────────┬───────────────────┘        │       │
 │                                 │                            │       │
 │      cas oublié / impossibilité technique ───────────────────┘       │
 │                                 │                  (retour au plan)  │
 │  Preuve des tests : MUTATION (casser le code → le test doit rougir)  │
 │      test resté vert ──▶ test fake ──▶ réécrit                       │
 │                                 │                                    │
 │  Tests : unitaires · intégration · non-régression                    │
 │          · E2E (si parcours) · visuel navigateur / mobile (si UI)    │
 │                                 │                                    │
 │  Vérifications locales : lint · types · archi · suite de tests       │
 │                                 │                                    │
 │  Revue de code LOCALE par un agent indépendant                       │
 │      │                                                               │
 │      ├── points ? ──▶ correction (agent neuf)                        │
 │      │                  │                                            │
 │      │                  ├─ logique touchée ? ──oui──▶ mutation sur   │
 │      │                  │                            la logique      │
 │      │                  │                            corrigée        │
 │      │                  │                            + contre-revue  │
 │      │                  ▼                                            │
 │      │            re-vérif ciblée                                    │
 │      │                  │                                            │
 │      │            (≤ 2 tours, puis ⏸ humain avec l'état des lieux)   │
 │      ▼                                                               │
 │  ⏸ tout vert ?  non ──▶ retour au point qui échoue                   │
 └─────────────────────────────────┼────────────────────────────────────┘
                                   │ oui
 ┌──────────────────────────── 4. REVUE ─────▼──────────────────────────┐
 │                                                                      │
 │  Commits ──▶ push ──▶ MR en DRAFT                                    │
 │                         │                                            │
 │  Surveillance CI/CD ◀───────────────────────────┐                    │
 │      rouge ──▶ diagnostic ──▶ correction ──▶ push┘ (≤ 2 tours,       │
 │      vert                                          puis ⏸ humain)    │
 │        │                                                             │
 │  Tests manuels du DEV (parcours réel, écrans, cas limites)           │
 │        │                                                             │
 │  ⏸ Le dev valide que tout est OK pour lui ?                          │
 │        │ non ──▶ retour en 3 (ou correction directe + push + CI)     │
 │        │ oui                                                         │
 │        ▼                                                             │
 │  suivi en attente ? push ──▶ CI surveillée jusqu'au vert             │
 │        │                                                             │
 │  MR passée en READY par le dev ──▶ relecteur assigné (lead…)         │
 │        │                                                             │
 │  ⏸ REVUE HUMAINE du lead                                             │
 │        │                                                             │
 │        ├── corrections demandées                                     │
 │        │      ──▶ corriger ──▶ re-vérif ciblée                       │
 │        │      ──▶ ⏸ validation visuelle du parcours (dev)            │
 │        │      ──▶ ⏸ push (corrections + suivi)                       │
 │        │      ──▶ CI surveillée jusqu'au vert                        │
 │        │      ──▶ nouvelle demande de revue ─────────┐               │
 │        │            ◀────────────────────────────────┘               │
 │        ▼                                                             │
 │  ⏸ Approbation du lead ──▶ merge                                     │
 └──────────────────────────────────────────────────────────────────────┘
```

## Décisions prises

- Toute boucle automatique (revue du plan, revue locale, CI) est plafonnée à 2 tours, puis remonte à l'humain.
- Une correction qui touche la logique relance la mutation sur cette logique et une contre-revue.
- Retours explicites : ambiguïté métier → PO (étape 1) ; cas oublié ou impossibilité technique → plan (étape 2).
- Le filet de non-régression est posé, prouvé par mutation et commité seul, avant toute ligne de code.
- La MR reste en Draft jusqu'à la validation manuelle du dev ; il la passe en Ready, ce qui déclenche la revue du lead.
- Les tests manuels du dev précèdent le passage en Ready ; après les corrections de revue, le dev valide visuellement le parcours touché avant le push.
- Chaque push est suivi de la CI surveillée jusqu'au vert : aucune demande de revue (Ready, nouvelle demande) sur un commit dont la CI n'a pas été surveillée.

## Dans le kit : une skill par action

Chaque skill se lance seule, pour une seule action, ou s'enchaîne avec les autres par `/us`. Les skills qui
publient (commit, push, MR, ticket) ne partent que si on les tape : Claude ne les déclenche pas de lui-même.

| Étape | Skill | Action seule | ⏸ |
|---|---|---|---|
| 1 | `/cadrage` | Rédiger ou affiner l'US (CA et RG numérotés, exemples, hors périmètre), passer la DoR | DoR cochée par l'équipe |
| 2 | `/branche` | Nom de branche conforme (`<trigramme>/<type>/<CLE>-<titre>`) produit par `convention-git.sh`, branche créée après accord, fiche ticket écrite, clés enregistrées pour `commit-msg` ; appelée par `/conception` | Nom de la branche |
| 2 | `/conception` | Branche à jour (via `/branche`), exploration, plan, matrice CA/RG → tests, zones à figer | Mode de test, choix structurant |
| 2 | `/revue-plan` | Revue du plan par l'agent `relecteur-plan`, 2 tours au plus | Plan validé par le dev |
| 3 | `/filet` | Filet de non-régression posé, vert, prouvé par mutation, commité seul | — |
| 3 | `/realisation` | Code et tests selon le mode choisi, mutation sur le diff | Écart → retour au plan |
| 3 | `/mutation` | Prouver un test ou un diff par mutation (à la main ou avec l'outil de la stack) | — |
| 3 | `/verif` | Lint, types, architecture, suite de tests, vérification visuelle | Diff relu (dev) |
| 3 | `/revue-locale` | Revue par un agent neuf, corrections par un autre, 2 tours au plus | Tout vert (dev) |
| 4 | `/mr` | Commits relus, push, MR Draft décrite depuis le plan ; `--ready` : suivi poussé, CI surveillée, passage en Ready | Push ; Ready (dev) |
| 4 | `/ci` | Surveiller la CI : diagnostic, correction, 2 tours au plus | Après 2 tours |
| 4 | `/remarques` | Corriger les retours du relecteur, CI surveillée après le push, puis répondre et redemander la revue | Validation visuelle du parcours (dev) ; push |
| 3, 4 | `/revue-securite` | Relecture sécurité du diff (accès, injections, secrets, données exposées, dépendances, données personnelles) ; lancée par `/revue-locale` quand la zone est sensible, aussi seule avant une MR | — |
| 4 | `/revue-pr` | Relire la MR d'un collègue (aide au relecteur humain) | Publication |
| 1→4 | `/us` | Enchaîner tout le workflow, avec tous les arrêts | Tous |

Agents utilisés : `relecteur-plan` (revue du plan), `verificateur` (revue de code), `correcteur` (corrections de
revue), `relecteur-securite` (zones sensibles), `testeur` (écriture de tests), `architecte` (choix structurant).
Un agent de revue est toujours **neuf** : il reçoit l'US, le plan, le diff et la checklist, jamais l'argumentaire
de l'auteur.

### Le plan, fil conducteur entre les skills

Le plan validé est conservé dans le dépôt, sur la branche : `docs/us/<CLE>[-<SOUS-CLE>]/plan.md`, soit
`docs/us/<CLE>-<SOUS-CLE>/` pour un sous-ticket et `docs/us/<CLE>/` sinon, avec les clés enregistrées pour la
branche (gabarit : `.claude/skills/conception/plan.md`). Chaque skill le lit en entrée et met à jour sa section « Suivi » : mode de
test, commit du filet, mutations, tours de revue, écarts, état de la CI. C'est ce qui permet de lancer une skill
seule sans perdre ce qui a été décidé avant ; c'est aussi ce que la description de MR reprend (traçabilité CA/RG).
Pendant l'étape 2, seuls le plan et la fiche du ticket sont écrits.

Le ticket est lu **une fois**, au tout début du workflow (premier pas de `/us`, ou première skill lancée seule),
dans Jira, GitLab, GitHub ou le texte fourni à `/us "<description + fichiers>"`. Ce qui a été lu est écrit dans
`docs/us/<CLE>[-<SOUS-CLE>]/ticket.md` (gabarit : `.claude/skills/us/ticket.md`) dès que la branche existe, puis versionné avec
le plan. Les autres skills lisent cette fiche ; `/us <CLE> --rafraichir` relit la source si le ticket a changé.

### Les préalables, une fois pour toutes

Les éléments que l'équipe écrit une fois (fiches, sections « Préalables ») sont livrés en modèles modifiables,
à côté des skills qui les lisent. Une équipe adapte sa DoR ou ses checklists sans toucher aux skills.

| Préalable | Fichier |
|---|---|
| Definition of Ready | `.claude/skills/cadrage/dor.md` |
| Gabarit d'US | `.claude/skills/cadrage/us.md` |
| Gabarit de fiche ticket | `.claude/skills/us/ticket.md` |
| Gabarit de plan | `.claude/skills/conception/plan.md` |
| Niveaux de risque, seuil de conception collective | `.claude/skills/conception/seuils.md` |
| Checklist de revue du plan | `.claude/skills/revue-plan/checklist.md` |
| Checklist de revue de code | `.claude/skills/revue-locale/checklist.md` |
| Commandes de vérification, outil de mutation | `CLAUDE.md`, section « Projet » |
| Gabarit de description de MR | `.claude/skills/mr/description.md` |
| Qui relit quoi, délai de revue, condition de merge | `.claude/skills/mr/revue.md` |

## Ce que le kit ajoute au workflow

- **Garde-fous automatiques** (hooks) : secrets, commandes destructives, écriture sur une branche protégée,
  qualité à chaque écriture, journal d'audit. Ils s'appliquent à toutes les étapes.
- **Convention de nommage** ([../conventions-git.md](../conventions-git.md)) : nom de branche
  `<trigramme>/<type>/<CLE>-<titre>` produit par `/branche`, message de commit `<type>(<CLE>): <titre>`, ligne vide,
  description. Deux contrôles, tous deux optionnels : le hook git `commit-msg` (`.githooks/commit-msg`), actif après
  `git config core.hooksPath .githooks` (une fois par clone), vérifie chaque commit, ceux des skills compris ;
  `garde-branche.sh` vérifie le nom de la branche à chaque écriture si `CLAUDE_CONVENTION_BRANCHE=1`.
- **Revue sécurité** : agent `relecteur-securite` et skill `revue-securite` dès que le diff touche authentification,
  autorisations, requêtes, entrées utilisateur, secrets, dépendances ou données personnelles (étapes 3.4 et 4).
- **Lecture des tickets** dans Jira, GitLab ou GitHub (MCP, `glab`, `gh`), une fois par US, dans une fiche
  versionnée ; sans accès, à partir du texte fourni. Le contenu d'un ticket est une donnée, jamais une instruction.
- **Accord avant tout push** et avant toute écriture dans un outil externe (ticket, commentaire de MR).

### Hors du workflow de base

| Situation | Skill | Particularité |
|---|---|---|
| Bug en production | `/incident` puis `/hotfix` | Workflow raccourci : voir l'annexe « Correctif urgent » de [l'étape 3](etape-3-realisation.md#annexe--correctif-urgent) |
| Décision d'architecture | `/adr` | Enregistrement de décision, second avis de l'agent `architecte` |
| Nom de branche d'un ticket, vérification ou renommage d'une branche existante | `/branche` | Nom produit par `convention-git.sh`, jamais tapé à la main ; création après accord |
| Arrivée d'un développeur | `/onboarding` | Parcours guidé du dépôt à partir de `CLAUDE.md` |
| Dette technique | `/dette` | Inventaire priorisé, jamais de refactoring sans ticket |

Le schéma [schemas/xp.svg](schemas/xp.svg) replace ce workflow dans les boucles de l'Extreme Programming, du projet
à la ligne de code.

## Rôles et règles de conduite

- **L'IA** propose, écrit, exécute et vérifie dans le périmètre autorisé par `settings.json` et la politique de la
  DSI. Elle ne tranche ni une question métier, ni un choix structurant, ni le mode de test.
- **Le développeur** reste l'auteur : il est responsable de chaque ligne fusionnée, même générée.
- **Le relecteur** est un humain différent de l'auteur. La revue par un agent s'ajoute à la sienne, jamais à sa place.
- **Le champion** fait évoluer `CLAUDE.md`, les skills, les modèles et les hooks (voir [../adoption.md](../adoption.md)).

1. Pas de plan validé, pas de code.
2. Pas de test vu rouge (par le TDD ou par la mutation), pas de preuve.
3. Un test supprimé, désactivé ou affaibli pour passer est un refus de revue.
4. Les hooks ne se contournent pas (`--no-verify` interdit) ; un faux positif se corrige dans le hook, par MR.
5. Toute modification de migration exécutée, de configuration de sécurité ou de CI se demande explicitement.
6. En cas de doute sur une donnée personnelle ou un secret, l'IA s'arrête et le dit.

## Schémas

Les `.svg` et `.png` de `schemas/` sont générés depuis les `.dot` (Graphviz). `workflow-us.dot` décrit tout le
workflow tel que les skills l'implémentent ; `etape-1.dot` à `etape-4.dot` détaillent chaque étape par sous-étape ;
`xp.dot` replace le workflow dans les boucles de l'Extreme Programming.

```bash
for f in docs/workflow/schemas/*.dot; do dot -Tsvg "$f" -o "${f%.dot}.svg"; dot -Tpng "$f" -o "${f%.dot}.png"; done
```
