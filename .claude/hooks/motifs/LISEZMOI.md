# Motifs de `garde-commandes.sh`

Chaque fichier `*.conf` de ce dossier liste des commandes que Claude ne lance pas seul :
destruction de données, publication, déploiement, affichage de secrets. Le hook les charge
tous, par ordre alphabétique. Une règle d'une stack que vous n'utilisez pas ne se déclenche
jamais : supprimer son fichier est possible, pas nécessaire.

| Fichier | Contenu | État |
|---|---|---|
| `symfony.conf` | Doctrine, coffre de secrets, `debug:*` bavards, Deployer | Détaillé : stack de référence du kit |
| `angular.conf` | `ng deploy`, `ng update` forcé, registre npm | Détaillé : stack de référence du kit |
| `bases-de-donnees.conf` | SQL destructeur, `dropdb`, Redis, MongoDB | Toutes stacks |
| `infra.conf` | Docker, Terraform, Kubernetes, Helm, cloud | Toutes stacks |
| `forge.conf` | Fusion, approbation, secrets GitHub et GitLab | Toutes stacks |
| `java.conf`, `dotnet.conf`, `python.conf`, `autres.conf` | Commandes destructrices les plus connues | Base de départ, à compléter par une équipe qui pratique la stack |

## Format

Une règle par ligne ; les lignes vides et celles qui commencent par `#` sont ignorées.

```text
motif ## message [## sauf=EXPRESSION] [## avec=EXPRESSION]
```

| Champ | Rôle |
|---|---|
| `motif` | Expression régulière étendue (ERE), cherchée dans chaque commande, casse ignorée |
| `message` | Renvoyé à Claude quand la règle bloque : dites quoi faire à la place |
| `sauf=` | La règle ne bloque pas si cette expression apparaît dans la même commande (`--dry-run`, `--append`) |
| `avec=` | La règle ne bloque que si cette expression apparaît dans la commande ou dans celles qui la précèdent sur la ligne (`export APP_ENV=prod; …`, `kubectl config use-context prod && …`) |

Le texte comparé est la commande **sans guillemets, avec une seule espace entre les mots**,
préfixes retirés (`sudo`, `env`, `VAR=valeur`, `xargs`). Écrivez donc les mots séparés par une
espace, et bornez-les par `(^| )` et `( |$)` :

```text
(^| )npm publish( |$) ## publication sur le registre : elle passe par le pipeline de release. ## sauf= --dry-run( |$)
doctrine:fixtures:load( |$) ## purge la base avant de charger. Ajoutez --append. ## sauf= --append( |$)
(^| )kubectl (.* )?delete( |$) ## kubectl delete en production. ## avec=(^|[^a-z0-9])prod([^a-z0-9]|$)
```

Restez en ERE POSIX : pas de `\b`, `\s`, `\d` ni `\w`, qui ne passent pas partout (bash 3.2 de macOS).

## Ce qui n'est pas analysé

Citer une commande n'est pas l'exécuter. Le hook ignore :

- les recherches et filtres qui ne savent rien lancer : `rg`, `grep`, `jq`, `yq` ;
- les messages : `git commit`, `git log`, `git tag`, `gh pr create`, `glab mr create`, commentaires ;
- une commande suivie de `--help` ;
- un `echo` ou un `printf` que rien n'exécute ;
- le corps d'un heredoc lu par `cat`, `tee` ou une commande de message (`git commit -F -`).

Ce qui part vers un programme reste analysé : `psql <<SQL`, `cat <<EOF | mysql`,
`echo "DROP TABLE x" | psql`, et les `$( )` d'un heredoc sans guillemets.

## Ajouter ou assouplir des règles

Créez `equipe.conf` avec vos commandes maison, puis ajoutez le cas dans `tests/hooks.bats` :

```text
app:purge-clients ## purge des clients : réservée à un humain. ## sauf= --dry-run( |$)
```

Les règles Doctrine bloquent aussi `--env=test`, parce qu'un `.env.test` mal réglé pointe
parfois sur la base de développement. Pour laisser Claude préparer une base de test jetable,
ajoutez `## sauf= (--env[= ]|-e ?)test( |$)` aux règles concernées de `symfony.conf`.

Une règle illisible (séparateur absent, expression invalide) **bloque toutes les commandes**
et nomme le fichier et la ligne : une règle cassée qui laisse tout passer ne se verrait pas.
`CLAUDE_GARDE_MOTIFS=/autre/dossier` remplace ce dossier (tests, politique déployée par la DSI).

## Limites

- Un script du projet n'est pas ouvert : `make deploy`, `composer run purge`, `npm run deploy` passent.
- Le contexte Kubernetes courant n'est pas lu : `helm uninstall api` passe si « prod » n'apparaît pas.
- Seules les abréviations Doctrine sont reconnues (`d:d:d`, `doc:mig:mig`) ; les autres commandes
  de la console doivent être écrites en entier pour être reconnues.
- Une commande collée à un délimiteur n'est pas reconnue : `sed 's/^/dropdb /e'`, `make console c="d:d:d"`.
- La substitution de processus n'est pas suivie : `tee <<SQL >(psql)` passe.
- Faux positifs connus : un texte envoyé par `curl -d` qui contient un motif SQL est bloqué ; de même
  un `sed` ou un `awk` qui cite un motif (`sed -i "s/drop table/…/"`, `echo "drop table" | sed …`),
  parce que ces deux outils savent lancer un programme. Pour modifier un tel fichier, Claude passe
  par son outil d'édition.
- Comme tout le hook, c'est un filet contre l'erreur, pas une frontière : voir `docs/gouvernance.md`.
