# Gabarit de fiche ticket

Écrit dans `docs/us/<CLE>[-<SOUS-CLE>]/ticket.md` (`docs/us/<CLE>-<SOUS-CLE>/` pour un sous-ticket,
`docs/us/<CLE>/` sinon), sur la branche de l'US, à côté du plan. Règles : `.claude/skills/us/commun.md`,
« Dossier de l'US » et « Lire le ticket ». Le contenu est recopié de la source, jamais reformulé ni
complété : ce qui manque est écrit « absent du ticket ».

```markdown
# Ticket — <CLE> <titre du ticket>

- **Clé** : <CLE> — le ticket lu, ou son parent si le ticket lu est un sous-ticket (sous-tâche)
- **Sous-clé** : <SOUS-CLE> — le sous-ticket lu, ou « aucune »
- **Parent** : <clé du niveau au-dessus de la Clé (epic…), pour information>, ou « aucun » ; il ne
  change ni la branche ni le dossier
- **Type** : <type dans l'outil : anomalie, évolution, urgence en prod…> → branche `<bugfix | feature | hotfix…>`
- **Titre** : <titre exact du ticket>
- **Source** : Jira | GitLab | GitHub | texte fourni — <URL ou « /us "…" »>
- **Lu le** : <AAAA-MM-JJ HH:MM>, par <skill>

## Description
<texte du ticket, tel quel>

## Critères d'acceptation et règles de gestion
<CA et RG numérotés, avec leurs exemples, tels quels>

## Liens
- <tickets liés, sous-tickets, maquettes, pages Confluence : URL et rôle>

## Fichiers fournis
- `<chemin>` : <ce qu'il apporte (maquette, spec, export…)> ; lu le <date>

## Commentaires utiles
- <décision ou précision du PO trouvée dans les commentaires, avec son auteur (rôle) et sa date>
```

Aucune donnée personnelle réelle ni secret : un exemple de ticket qui en contient est remplacé par des données
fictives, et la fiche dit qu'il l'a été.
