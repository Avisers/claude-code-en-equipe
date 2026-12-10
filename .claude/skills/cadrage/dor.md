# Definition of Ready

Modèle à adapter par l'équipe : écrite par toute l'équipe (PO, devs, QA), revue en rétrospective quand une US
« prête » a quand même bloqué en cours de sprint. Une case non cochée bloque l'entrée en sprint, sauf dérogation
écrite par le PO dans le ticket, avec le risque accepté. Détail : `docs/workflow/etape-1-cadrage.md`.

## Le besoin
- [ ] Le problème et la valeur sont écrits (« afin de… »), pas seulement la solution.
- [ ] L'utilisateur concerné est identifié (persona, rôle, canal).

## Le périmètre
- [ ] Les critères d'acceptation (CA) sont écrits, chacun vérifiable par oui/non.
- [ ] Les règles de gestion (RG) sont numérotées, avec leurs cas limites.
- [ ] Ce qui est **hors périmètre** est écrit.
- [ ] Au moins un exemple concret par règle non triviale (valeurs d'entrée → résultat attendu).

## Les éléments fournis
- [ ] Maquettes validées si écran (y compris états vides, erreurs, chargement, mobile).
- [ ] Textes et traductions fournis ou leur source connue.
- [ ] Données de test disponibles ou décrites (comptes, jeux de données, environnement).

## La faisabilité
- [ ] Dépendances identifiées (autre équipe, service externe, autre US) et levées ou planifiées.
- [ ] Exigences non fonctionnelles connues si concernées : performance, sécurité, droits, accessibilité, RGPD.
- [ ] Aucune question ouverte bloquante (les questions restantes sont écrites et non bloquantes).

## La taille
- [ ] Estimée par l'équipe.
- [ ] Tient dans un sprint ; sinon découpée.
