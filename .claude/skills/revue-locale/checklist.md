# Checklist de revue de code locale

Modèle à adapter par l'équipe, revu en rétrospective. Utilisée par l'agent `verificateur` (`/revue-locale`).

- [ ] Chaque CA et RG est implémenté, cas limites compris.
- [ ] Le code suit le plan ; les écarts sont déclarés dans le plan.
- [ ] Pas de bug, de faille de sécurité ni de fuite de données ; contrôle d'accès côté serveur.
- [ ] Les tests prouvent ce qu'ils annoncent : colonne « Mutation » de la matrice remplie pour chaque CA/RG
  (`fichier:ligne`, changement, test qui a rougi), tests cités existants, aucun test factice.
- [ ] Aucun test supprimé, désactivé ou affaibli ; aucune règle d'analyse contournée.
- [ ] Conventions et architecture respectées ; pas de duplication de l'existant.
- [ ] Rien hors périmètre, pas de code mort, pas de trace de débogage.
- [ ] Migrations réversibles, sans verrou long, compatibles avec l'ancienne version pendant le déploiement.
- [ ] Performance : pas de requêtes N+1, de boucle sur un volume non borné ni d'appel externe synchrone imprévu.

Chaque point : **gravité** (bloquant / à corriger / suggestion), `fichier:ligne`, scénario d'échec, proposition.
