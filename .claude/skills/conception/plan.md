# Gabarit de plan technique

Copié par `/conception` dans `docs/us/<CLE>[-<SOUS-CLE>]/plan.md`, sur la branche de l'US. Rubriques toujours dans cet ordre.
Exemple rempli : `docs/workflow/etape-2-conception.md`, « Exemple de plan rempli ».

```markdown
# Plan — <CLE> <titre de l'US>

- **US** : <lien du ticket>
- **Branche** : <trigramme>/<type>/<CLE>[-<SOUS-CLE>]-<titre>
- **Statut** : brouillon | à relire | validé
- **Niveau de risque** : faible | moyen | élevé — <raison>
- **Mode de test** : TDD | test-après | mixte (<partie> : <mode>) — choisi par <dev>

## Résumé
<ce qu'on fait, lisible sans ouvrir le code>

## Existant lu
- <comportement actuel> (`fichier:ligne`)
- <code réutilisé> (`fichier:ligne`)

## Impacts

| Couche | Changement |
|---|---|
| Back | |
| API | |
| Front | |
| UI | |

## Matrice CA/RG → tests

| CA/RG | Cas (entrée → attendu) | Niveau | Test prévu | Test réel | Mutation |
|---|---|---|---|---|---|
| RG1 | cas nominal | unitaire | | | |

Les colonnes « Test réel » et « Mutation » sont remplies à l'étape 3 ; la MR les reprend. « Mutation » : la preuve
écrite, `fichier:ligne`, changement, test qui a rougi (forme : `<Fichier>:<ligne>` `<=` → `<`, `<nom du test>` rouge).

## Zones à figer
- <zone> : couverte par <tests> ; manque <cas> → filet.

## Points de vigilance
- Contrat d'API : <traité / sans objet, en une ligne>
- Données : 
- Configuration : 
- Feature flag : 
- Traductions : 
- Sécurité : 
- Performance : 
- Déploiement : 

## Choix de conception
- <choix> : <options écartées et raison> — tranché par <dev | lead | équipe>

## Questions ouvertes
- Métier (→ PO) : 
- Technique (→ dev, lead) : 

## Hypothèses
- <non vérifié, écrit comme tel>

## Revue du plan

| Tour | Point | Gravité | Décision (retenu / rejeté + raison) |
|---|---|---|---|

## Écarts
- <date> — <écart découvert en réalisation> — <décision>

## Suivi
- <date> — <skill> — <ce qui a été fait> — <résultat>
```
