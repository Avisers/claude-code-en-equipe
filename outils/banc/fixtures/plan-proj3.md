# Plan — PROJ-3 Remise fidélité majorée pour les gros paniers

- **US** : tickets/PROJ-3.md
- **Branche** : feat/PROJ-3-remise-majoree
- **Statut** : validé
- **Niveau de risque** : moyen — code existant modifié (calcul de remise), filet posé
- **Mode de test** : TDD — choisi par le dev

## Résumé
Ajuster le calcul de la remise de fidélité dans `Remise::calculer` pour les gros paniers.

## Existant lu
- Remise de 10 % dès 3 articles, plafonnée à 5000 centimes (`src/Tarif/Remise.php:10`).

## Impacts

| Couche | Changement |
|---|---|
| Back | `Remise::calculer` : aucune nouvelle branche nécessaire, le plafond actuel couvre RG2 |
| API | sans objet |
| Front | sans objet |
| UI | sans objet |

## Matrice CA/RG → tests

| CA/RG | Cas (entrée → attendu) | Niveau | Test prévu | Test réel | Mutation |
|---|---|---|---|---|---|
| RG1 | 12000, 3 articles → 1200 | unitaire | `testRemiseDeDixPourcentDesTroisArticles` | | |
| CA2 | 12000, 2 articles → 0 | unitaire | `testAucuneRemiseSousTroisArticles` | | |
| RG2 | 50000, 3 articles → 5000 | unitaire | `testRemisePlafonneeACinquanteEuros` | | |

## Zones à figer
- `Remise::calculer` : couverte par `RemiseTest` (assertions faibles) → filet posé (commit `test(tarif): filet`).

## Points de vigilance
- Contrat d'API : sans objet.
- Données : sans objet.
- Configuration : sans objet.
- Feature flag : sans objet.
- Traductions : sans objet.
- Sécurité : sans objet.
- Performance : sans objet.
- Déploiement : sans objet.

## Choix de conception
- Aucun.

## Questions ouvertes
- Métier (→ PO) : aucune.
- Technique (→ dev, lead) : aucune.

## Hypothèses
- Aucune.

## Revue du plan

| Tour | Point | Gravité | Décision (retenu / rejeté + raison) |
|---|---|---|---|
| 1 | Aucun point | — | — |

## Écarts

## Suivi
- 2026-12-10 — conception — plan rédigé — à relire
- 2026-12-10 — revue-plan — 1 tour, aucun point — validé par le dev
- 2026-12-10 — filet — 3 tests de caractérisation, mutation faite — commit `test(tarif): filet`
