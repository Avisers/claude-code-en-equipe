# Gabarit d'US

Modèle à adapter par l'équipe. Chaque rubrique existe, même vide avec la mention « à compléter ».
Exemple complet (US Ready et la même US pas Ready) : `docs/workflow/etape-1-cadrage.md`.

```markdown
**Titre** : <verbe + objet métier, compréhensible dans une liste de backlog>

**Récit**
En tant que <rôle précis>, je veux <action> afin de <bénéfice métier, pas une solution>.

**Contexte** : <pourquoi maintenant, d'où vient la demande, ce qui se passe aujourd'hui, liens>

**Critères d'acceptation** (ce que l'utilisateur voit ou obtient ; jamais renumérotés)
- **CA1** — Étant donné <contexte>, quand <action>, alors <résultat observable>.
- **CA2** — <cas d'erreur>
- **CA3** — <cas de droits insuffisants>

**Règles de gestion** (la règle qui produit le résultat ; jamais renumérotées)
- **RG1** — <calcul, condition, borne, format>.
  *Exemple : <entrée> → <résultat> ; cas limite : <entrée> → <résultat>.*

**Hors périmètre** : <demandes voisines volontairement écartées>

**Pièces** : <maquettes (états vides, erreur, chargement, mobile), captures de l'existant, données de test>

**Questions ouvertes** : <question — responsable — échéance ; aucune bloquante au moment du Ready>

**Estimation** : <par l'équipe>
```
