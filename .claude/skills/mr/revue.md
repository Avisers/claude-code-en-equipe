# Règles de revue de l'équipe

Modèle à remplir par l'équipe (préalables de l'étape 4, `docs/workflow/etape-4-revue.md`). Lu par `/mr --ready`
pour proposer le relecteur, et par `/ci` pour savoir qui prévenir.

## Qui relit quoi

| Zone ou niveau de risque | Relecteur |
|---|---|
| Par défaut | <lead ou pair> |
| Risque élevé (argent, droits, données personnelles, migration, rupture de contrat) | <lead, ligne à ligne> |
| <zone : facturation, authentification…> | <relecteur obligatoire> |

Le relecteur est un humain différent de l'auteur. La revue par un agent s'ajoute à la sienne, jamais à sa place.

## Délai de revue
<par exemple : une MR Ready reçoit une première lecture dans la journée>

## Condition de merge
- CI verte sur le dernier commit.
- <nombre> approbation(s), dont celle du relecteur obligatoire de la zone.
- Discussions résolues **par le relecteur**, pas par l'auteur.
- Branche à jour de sa cible.

## CI
- Ce qu'elle lance et sa durée : <…>
- Qui la répare quand elle casse pour une raison extérieure (runner, réseau, registre) : <…>
