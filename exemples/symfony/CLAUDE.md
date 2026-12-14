# CLAUDE.md — application Symfony (exemple)

## Projet
- Stack : PHP 8.3, Symfony 7, Doctrine ORM, PostgreSQL. API Platform si présent.
- Lancer : `symfony serve` · Tests : `bin/phpunit` · Analyse : `vendor/bin/phpstan analyse` · Style : `vendor/bin/php-cs-fixer fix`
- Types : `vendor/bin/phpstan analyse` · Architecture : `vendor/bin/deptrac` si installé · Mutation : `vendor/bin/infection --git-diff-lines --git-diff-base=origin/main` si installé, sinon à la main
- Mode de test par défaut : `auto` (TDD recommandé si risque moyen ou élevé ou module critique ; `tdd` ou `test-après` pour l'imposer)

## Conventions
- Contrôleurs minces : la logique métier vit dans des services.
- Une entité modifiée = une migration générée par `bin/console make:migration`, relue avant commit.
- Tests fonctionnels avec `WebTestCase` pour chaque nouvelle route.

## Sécurité — non négociable
- Chaque contrôleur ou opération API Platform porte `#[IsGranted]` ou passe par un voter.
- Requêtes Doctrine via QueryBuilder et paramètres ; jamais de DQL concaténée.
- Les réponses JSON passent par des DTO ou des groupes de sérialisation explicites ; jamais l'entité brute.
- CSRF actif sur les formulaires ; `Request` jamais lue sans validation (`#[MapRequestPayload]` + contraintes).
- Secrets dans le vault Symfony (`secrets:set`, lancé par un humain) ou `.env.local`, jamais dans `.env` versionné.

## Ne pas faire sans demander
- Modifier `config/packages/security.yaml`.
- Désactiver une règle PHPStan ou un test pour passer.
- Modifier une migration déjà exécutée.
- Ajouter un bundle ou une dépendance Composer.

## Hook garde-commandes (`.claude/hooks/motifs/symfony.conf`)
- Restent à la main d'un humain : `doctrine:fixtures:load` sans `--append`, `doctrine:schema:update --force`, `doctrine:schema:drop --force`, retour arrière de migrations, toute écriture Doctrine en `prod`, `secrets:set`, déploiement.
- Affichent des secrets, donc bloquées : `secrets:list --reveal`, `debug:dotenv`, `debug:container --env-vars`, `debug:config --resolve-env`.
- Commandes maison qui détruisent des données (`app:purge-…`) : à ajouter dans `.claude/hooks/motifs/equipe.conf`.

## Hook qualité (`qualite.sh`)
- Par défaut : aucun pour PHP (seul `shellcheck` pour les scripts). Le hook tourne hors du bac à sable, il n'exécute donc aucun outil fourni par le dépôt.
- Outils du projet (`vendor/bin/php-cs-fixer`, `vendor/bin/phpstan`) : uniquement avec `export CLAUDE_QUALITE_OUTILS_PROJET=1`, sur un dépôt de confiance et en local.
- Risque de cette option : ces outils exécutent du code du dépôt (configuration, plugins) ; une branche ou une dépendance piégée s'exécuterait à chaque écriture de Claude.
