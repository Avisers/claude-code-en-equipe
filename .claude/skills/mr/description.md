# Gabarit de description de MR

Modèle à adapter par l'équipe. Écrit pour un relecteur **qui n'ouvrira peut-être pas le diff**.
Le même gabarit est dans `.github/PULL_REQUEST_TEMPLATE.md` et `.gitlab/merge_request_templates/Default.md`.

```markdown
## Besoin
<deux lignes> — <CLE> (lien du ticket) — plan : `docs/us/<CLE>[-<SOUS-CLE>]/plan.md`

## Ce qui change
- Pour l'utilisateur : <comportement>
- Techniquement : <couches, composants>

## Traçabilité CA/RG → tests

| CA/RG | Cas | Test (nom réel) | Mutation |
|---|---|---|---|

## Captures
<avant / après pour tout écran, validées par le dev ; sinon « sans objet »>

## Niveau de risque
<faible | moyen | élevé> — <ce qui le couvre> — lecture conseillée : <à survoler | à lire | ligne à ligne> (`.claude/skills/conception/seuils.md`) — « lis d'abord <fichier> »

## Déploiement
<migration (réversible ?), configuration, ordre back / front, feature flag ; plan de retour arrière>

## Hors périmètre
<ce qui a été vu sans être fait, avec les tickets ouverts>

## Vérifié à la main
- Fait : <parcours, écrans, cas limites>
- Non vérifié : <ce qui ne l'a pas été, et pourquoi>

## Suivi après le dernier push
<lignes de suivi écrites quand plus aucun push n'est prévu (CI verte, passage en Ready, revue redemandée) :
date, skill, fait, résultat — `.claude/skills/us/commun.md` ; sinon « aucune »>

## Code généré par IA
- Part estimée : <aucune / faible / moitié / majorité>
- [ ] Relu ligne par ligne par le dev
- [ ] Revue locale soldée (agents neufs), revue sécurité si zone sensible
```
