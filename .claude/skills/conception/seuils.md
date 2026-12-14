# Niveaux de risque et seuil de conception collective

Modèle à adapter par l'équipe, revu en rétrospective. Détail : `docs/workflow/etape-2-conception.md`.

## Niveau de risque

Le plus haut critère rencontré l'emporte. Il guide la profondeur de la revue du plan, des tests et de la revue
humaine.

| Niveau | Critères (un seul suffit) | Conséquence |
|---|---|---|
| **Faible** | Code neuf et isolé ; texte, style ou affichage sans logique ; aucun contrat ni donnée touchés | Revue du plan légère ; revue humaine à survoler |
| **Moyen** | Code existant modifié avec un filet ; nouvelle route ou nouveau champ compatible ; règle de gestion avec calcul | Revue du plan complète ; filet obligatoire ; revue humaine à lire |
| **Élevé** | Argent, droits ou données personnelles ; migration de données existantes ; rupture de contrat ; zone sans tests ; service externe | Revue du plan complète + avis du lead avant validation ; mutation systématique ; revue humaine ligne à ligne |

## Seuil de conception collective

Ce qu'un dev ne décide pas seul : le choix remonte au lead ou à l'équipe, et sa raison est écrite (ADR si elle
engage au-delà de l'US).

- Nouveau composant ou service transverse, réutilisé au-delà de l'US.
- Nouveau service externe ou nouvelle dépendance.
- Changement lourd du modèle de données (table, relation, migration de données existantes).
- Rupture d'un contrat d'API publique ou consommé par une autre équipe.
- <ajouts propres à l'équipe>
