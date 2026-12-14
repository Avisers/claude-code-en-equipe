# Checklist de revue du plan

Modèle à adapter par l'équipe, revu en rétrospective. Utilisée par l'agent `relecteur-plan` (`/revue-plan`).

- [ ] Chaque CA et RG est couvert par le plan **et** par la matrice, cas limites compris.
- [ ] Rien n'est ajouté au-delà de l'US.
- [ ] Les affirmations sur l'existant sont vraies (vérifiées dans le code).
- [ ] Aucun consommateur ou appelant impacté n'est oublié.
- [ ] L'existant réutilisable n'est pas réécrit.
- [ ] L'architecture et les conventions du dépôt sont respectées.
- [ ] Les points de vigilance sont traités, pas seulement cochés.
- [ ] Les zones à figer sont complètes.
- [ ] Aucune règle métier n'a été inventée pour combler un trou de l'US.
- [ ] Le niveau de risque correspond aux critères de `.claude/skills/conception/seuils.md`.
- [ ] Un choix qui franchit le seuil de conception collective est signalé.

Chaque point : **gravité** (bloquant / à corriger / suggestion), constat, preuve, proposition.
