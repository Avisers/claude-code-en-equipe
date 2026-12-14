# Étape 1 — Cadrage

Détail de l'étape 1 du workflow d'une US ([README.md](README.md)). Générique, indépendant du projet.

## But

Transformer un besoin métier en une US que l'équipe sait réaliser **sans revenir poser une question de fond au PO**.
Le cadrage ne décide pas du *comment* (c'est l'étape 2) ; il fixe le *quoi*, le *pourquoi* et *comment on saura que
c'est fini*.

| | |
|---|---|
| **Entrée** | Un besoin : demande métier, retour client, anomalie fonctionnelle, obligation réglementaire |
| **Sortie** | Une US qui satisfait la DoR, estimée, prise dans un sprint |
| **Acteurs** | PO (porte le besoin et tranche), devs (faisabilité, découpage, estimation), QA (testabilité, exemples), designer si écran |
| **Durée type** | Quelques jours à quelques semaines avant le sprint ; l'affinage se fait en avance de phase, jamais le jour du planning |

## Ce que veut dire « US Ready »

Une US est **Ready** quand l'équipe peut la réaliser **sans revenir poser une question de fond au PO** et sait,
avant de commencer, **comment elle prouvera qu'elle est finie**.

Concrètement, une US Ready garantit que :

- le **besoin** est compris : qui, quoi, pourquoi ;
- le **périmètre** est fermé : ce qui est dedans (CA, RG avec exemples) et ce qui est dehors ;
- tout ce qu'il faut est **disponible** : maquettes, textes, données de test, accès ;
- rien ne **bloque** : dépendances levées, inconnues techniques réduites par un spike ;
- elle **tient dans un sprint** et l'équipe l'a estimée.

« Ready » ne veut pas dire « tout est connu » : il peut rester des questions, à condition qu'elles soient écrites,
qu'elles aient un responsable et qu'aucune ne remette en cause le périmètre ou la taille.

« Ready » n'est pas un état que le PO déclare seul : c'est **l'équipe** qui le constate en cochant la DoR (1.4).

### Qui décide quoi

| Décision | Qui |
|---|---|
| Le besoin, sa priorité, le périmètre, la réponse à une question métier | PO |
| La faisabilité, le découpage technique, l'estimation | Devs |
| La testabilité d'un CA, les exemples manquants | QA |
| L'US est Ready | L'équipe, ensemble ; un « non » d'un dev ou de la QA suffit à la garder en affinage |
| Une dérogation à la DoR | Le PO, écrite dans le ticket, avec le risque accepté |

## 1.0 — La Definition of Ready (préalable, une fois pour toutes)

La DoR est la condition de fin de l'étape 1. Elle n'est pas réécrite à chaque US.

- **Qui l'écrit** : l'équipe entière (PO, devs, QA), pas le PO seul ni le lead seul.
- **Quand** : à la constitution de l'équipe, dans l'accord de travail ; revue en rétrospective quand une US
  « prête » a quand même bloqué en cours de sprint.
- **Où** : un endroit unique et visible (wiki d'équipe, modèle de ticket). Une case par critère.
- **Qui la coche** : l'équipe, pendant l'affinage. Le PO peut préparer, mais une US n'est « Ready » que lorsque les
  devs et la QA ont dit oui.
- **Règle** : une case non cochée bloque l'entrée en sprint, sauf dérogation explicite notée dans le ticket
  (et assumée par le PO).

### Checklist DoR proposée

**Le besoin**
- [ ] Le problème et la valeur sont écrits (« afin de… »), pas seulement la solution.
- [ ] L'utilisateur concerné est identifié (persona, rôle, canal).

**Le périmètre**
- [ ] Les critères d'acceptation (CA) sont écrits, chacun vérifiable par oui/non.
- [ ] Les règles de gestion (RG) sont numérotées, avec leurs cas limites.
- [ ] Ce qui est **hors périmètre** est écrit.
- [ ] Au moins un exemple concret par règle non triviale (valeurs d'entrée → résultat attendu).

**Les éléments fournis**
- [ ] Maquettes validées si écran (y compris états vides, erreurs, chargement, mobile).
- [ ] Textes et traductions fournis ou leur source connue.
- [ ] Données de test disponibles ou décrites (comptes, jeux de données, environnement).

**La faisabilité**
- [ ] Dépendances identifiées (autre équipe, service externe, autre US) et levées ou planifiées.
- [ ] Exigences non fonctionnelles connues si concernées : performance, sécurité, droits, accessibilité, RGPD.
- [ ] Aucune question ouverte bloquante (les questions restantes sont écrites et non bloquantes).

**La taille**
- [ ] Estimée par l'équipe.
- [ ] Tient dans un sprint ; sinon découpée.

## 1.1 — Besoin métier

Point de départ, souvent mal formulé : une solution plutôt qu'un problème (« ajouter un bouton export »).

- Remonter au problème : *qui* est gêné, *quand*, *combien ça coûte* aujourd'hui.
- Vérifier que ce n'est pas déjà couvert (fonction existante, paramétrage, autre US en cours).
- Prioriser : valeur, urgence, risque, effort pressenti. Le PO décide de l'ordre du backlog.

## 1.2 — US rédigée par le PO

Le PO écrit une **première version** ; elle sera complétée en affinage. Elle n'a pas besoin d'être parfaite, mais
chaque rubrique doit exister, même vide avec la mention « à compléter ».

### Les rubriques

| Rubrique | Contenu | Ce qui la rend bonne |
|---|---|---|
| **Titre** | Verbe + objet métier | Compréhensible dans une liste de backlog, sans ouvrir le ticket |
| **Récit** | « En tant que *rôle*, je veux *action* afin de *bénéfice* » | Le *afin de* dit un bénéfice métier, pas une solution |
| **Contexte** | Pourquoi maintenant, d'où vient la demande, ce qui se passe aujourd'hui, liens | Un nouveau venu comprend l'enjeu sans demander |
| **Critères d'acceptation** `CA1`, `CA2`… | Comportements observables, en *Étant donné / Quand / Alors* | Chacun se vérifie par oui ou non, par quelqu'un qui n'a pas écrit le code |
| **Règles de gestion** `RG1`, `RG2`… | Calculs, conditions, bornes, formats | Chacune a au moins un exemple chiffré et ses cas limites |
| **Hors périmètre** | Ce qu'on ne fait pas, même si c'est tentant | Il cite les demandes voisines qu'on a volontairement écartées |
| **Pièces** | Maquettes, documents, captures de l'existant, données de test | Les maquettes couvrent les états vides, d'erreur, de chargement et le mobile |
| **Questions ouvertes** | Ce qui n'est pas tranché, avec un responsable | Aucune n'est bloquante au moment du « Ready » |

**CA ou RG ?** Un CA décrit ce que l'utilisateur **voit** ou **obtient** ; une RG décrit **la règle** qui
produit ce résultat. Un CA peut s'appuyer sur plusieurs RG ; une RG peut servir plusieurs CA.

Une numérotation stable des CA et RG sert à tout le reste du workflow : la matrice CA/RG → tests de l'étape 2,
la traçabilité dans la MR à l'étape 4, la recette à l'étape 5. **On ne renumérote jamais** : un CA retiré garde
son numéro, barré.

### Exemple d'US Ready

> **Exporter les commandes d'une période**
>
> **Récit** — En tant que gestionnaire du service client, je veux exporter les commandes d'une période en fichier
> tableur, afin de répondre aux demandes de relevé des clients sans solliciter l'équipe technique.
>
> **Contexte** — Aujourd'hui, une vingtaine de demandes par mois passent par l'équipe technique, qui extrait les
> données à la main (délai moyen : 3 jours).
>
> **Critères d'acceptation**
> - **CA1** — Étant donné un gestionnaire connecté, quand il choisit une période d'au plus 31 jours et clique sur
>   « Exporter », alors un fichier CSV est téléchargé, avec une ligne par commande de la période.
> - **CA2** — Étant donné une période de plus de 31 jours, quand il clique sur « Exporter », alors le message
>   « La période ne peut pas dépasser 31 jours » s'affiche et aucun fichier n'est produit.
> - **CA3** — Étant donné une période sans commande, quand il clique sur « Exporter », alors le message
>   « Aucune commande sur cette période » s'affiche et aucun fichier n'est produit.
> - **CA4** — Étant donné un utilisateur qui n'est pas gestionnaire, alors le bouton « Exporter » n'apparaît pas.
>
> **Règles de gestion**
> - **RG1** — Colonnes, dans cet ordre : numéro, date de commande, client, montant TTC, statut.
> - **RG2** — Les bornes de la période sont incluses, à la journée, dans le fuseau du gestionnaire.
>   *Exemple : du 01/01 au 31/01 → 31 jours, accepté ; du 01/01 au 01/02 → 32 jours, refusé.*
> - **RG3** — Les commandes annulées sont incluses, avec le statut « Annulée ».
> - **RG4** — Montant au format français : `1 234,50` (séparateur décimal virgule, pas de symbole monétaire).
>
> **Hors périmètre** — Export PDF ou Excel natif ; envoi par email ; filtre par statut ; export planifié.
>
> **Pièces** — Maquette du bouton et des deux messages (bureau et mobile) ; fichier CSV attendu pour le jeu de
> données de recette.
>
> **Questions ouvertes** — Aucune bloquante. Libellé exact du bouton en anglais : fourni par l'équipe de
> traduction avant la fin du sprint (responsable : PO).

### La même US, pas Ready

> **Ajouter un bouton export**
>
> En tant qu'utilisateur, je veux un bouton export afin d'exporter les commandes.
>
> - CA1 — L'export fonctionne.
> - CA2 — C'est rapide.

| Défaut | Pourquoi ça bloque |
|---|---|
| Le titre et le récit décrivent une solution | Personne ne sait quel problème on résout, donc ce qui est suffisant |
| « Utilisateur » | Les droits (CA4) ne peuvent pas être décidés |
| « L'export fonctionne » | Invérifiable : quelles colonnes, quelle période, quel format ? |
| « C'est rapide » | Pas de seuil : à transformer en exigence chiffrée, ou à retirer |
| Pas de RG ni d'exemple | Le dev choisira bornes, fuseau et format, et la recette découvrira qu'ils étaient faux |
| Pas de hors périmètre | Le PDF ou l'envoi par email réapparaîtront en revue |

### Ce que l'IA peut faire ici

L'IA **assiste**, elle ne décide pas du besoin.

- Relire l'US et lister les ambiguïtés, les cas limites absents, les contradictions entre CA et maquette.
- Proposer des exemples chiffrés pour chaque RG, à faire valider par le PO.
- Confronter l'US au code existant : comportement actuel, impacts pressentis, règle déjà implémentée ailleurs.
- Proposer un découpage.

Tout ce qu'elle produit devient une **question au PO** ou une **proposition validée par lui**, jamais une décision
silencieuse inscrite dans le ticket.

## 1.3 — Affinage (PO + devs + QA)

Séance courte et régulière (par exemple 1 h par semaine), sur les US du haut du backlog.

Déroulé type pour une US :

1. Le PO présente le besoin (5 min).
2. **Questions** : chacun lit les CA et pose ses questions. Réponse immédiate ou question écrite dans le ticket
   avec un responsable.
3. **Exemples** (*example mapping*) : une règle → des exemples → des questions. Une règle sans exemple est
   suspecte ; trop de questions rouges = US pas mûre.
4. **Découpage** si trop grosse. Découper par valeur verticale, pas par couche technique :
   par parcours, par règle, par variante de donnée, par cas simple d'abord puis cas complexes, par interface.
   Chaque morceau doit rester livrable et testable seul (INVEST).
5. **Impacts pressentis** par les devs : zones touchées, risque de régression, besoin d'un spike si inconnu technique.
6. **Estimation** par l'équipe.
7. **Passage de la checklist DoR.**

## 1.4 — ⏸ DoR cochée ?

Décision **humaine et collective**, en fin d'affinage.

- **Oui** → l'US passe à l'état « Ready » (voir « Ce que veut dire US Ready ») et devient candidate au planning.
- **Non** → l'US reste en affinage, avec la raison écrite :
  - question ouverte → retour au PO, avec un responsable et une échéance ;
  - trop grosse → découpage, chaque morceau repasse la DoR ;
  - inconnu technique → spike timeboxé avant l'US ;
  - dépendance non levée → l'US attend, elle n'entre pas « en espérant ».

## 1.5 — Sprint planning

- Seules des US « Ready » entrent dans le sprint.
- L'équipe s'engage sur un objectif de sprint, pas seulement sur une liste.
- Ordre de réalisation et répartition décidés par l'équipe ; les dépendances entre US du sprint sont rendues visibles.

**Sortie de l'étape 1** : l'US Ready est dans le sprint → étape 2 (Conception), qui commence par la branche.

## Retour depuis l'étape 2 : « ambiguïté métier »

Pendant le plan technique, une question de fond peut apparaître malgré la DoR.

- La question est **écrite dans le ticket**, adressée au PO, jamais tranchée par le dev ou l'IA seuls.
- Réponse courte et sans impact de taille → le PO complète l'US (CA ou RG ajouté, numéroté), la conception reprend.
- Réponse qui change le périmètre ou la taille → l'US revient en affinage ; la partie claire peut continuer si elle
  reste livrable seule.
- En rétrospective : se demander quel critère de la DoR aurait dû l'attraper, et l'ajuster si besoin.

## Pièges fréquents

- DoR décorative : cochée par le PO seul, ou cochée le jour du planning.
- US qui décrit une solution technique au lieu d'un besoin.
- CA non vérifiables (« l'écran est ergonomique », « c'est rapide »).
- Hors périmètre implicite, découvert en revue ou en recette.
- Maquette sans les états d'erreur, vides ou de chargement.
- Découpage horizontal (« US back », « US front ») qui ne livre rien testable seul.
- Questions réglées à l'oral et jamais reportées dans le ticket.
- L'IA qui « complète » une RG par une hypothèse plausible sans la soumettre au PO.

## Indicateurs utiles

- Nombre d'US sorties du sprint ou bloquées pour une raison qui relevait de la DoR.
- Nombre de questions métier posées après le planning (retours étape 2 → 1).
- Anomalies de recette dues à un CA absent ou ambigu.

Ils servent en rétrospective à faire évoluer la DoR, pas à juger les personnes.

## Dans le kit

- `/cadrage <besoin | PROJ-123>` : l'IA relit ou rédige l'US selon le gabarit `.claude/skills/cadrage/us.md`, liste
  ambiguïtés et cas limites, propose des exemples par RG et un découpage, puis passe la DoR
  (`.claude/skills/cadrage/dor.md`) en indiquant pour chaque case ce qui la justifie ou ce qui manque.
- Elle ne coche pas la DoR à la place de l'équipe : elle prépare l'affinage. Rien n'est écrit dans le ticket sans
  accord.
