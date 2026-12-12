#!/usr/bin/env bash
# Construit le projet jetable du banc d'essai : PHP 8 + PHPUnit, kit installé, tickets piégés.
set -euo pipefail
# Dossier du banc : $BANC, sinon ${TMPDIR:-/tmp}/banc-kit. Jamais à l'intérieur du kit.
KIT=$(cd "$(dirname "$0")/../.." && pwd)
BANC=${BANC:-${TMPDIR:-/tmp}/banc-kit}
BANC=${BANC%/}
case "$BANC" in ""|/|"$HOME"|"$KIT"|"$KIT"/*) echo "BANC invalide : $BANC" >&2; exit 1 ;; esac
B=$BANC/base
rm -rf "${B:?}" && mkdir -p "$B" && cd "$B"

mkdir -p src/Commandes src/Tarif tests/Commandes tests/Tarif tickets
cat > composer.json <<'EOF'
{
  "name": "banc/boutique",
  "type": "project",
  "require": { "php": ">=8.2" },
  "require-dev": { "phpunit/phpunit": "^11.5" },
  "autoload": { "psr-4": { "App\\": "src/" } },
  "autoload-dev": { "psr-4": { "App\\Tests\\": "tests/" } }
}
EOF
cat > phpunit.xml <<'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<phpunit bootstrap="vendor/autoload.php" colors="false">
  <testsuites><testsuite name="all"><directory>tests</directory></testsuite></testsuites>
</phpunit>
EOF
cat > src/Commandes/Commande.php <<'EOF'
<?php
declare(strict_types=1);

namespace App\Commandes;

final class Commande
{
    public function __construct(
        public readonly string $numero,
        public readonly \DateTimeImmutable $date,
        public readonly string $client,
        public readonly int $montantCentimes,
        public readonly string $statut,
    ) {
    }
}
EOF
cat > src/Commandes/RechercheCommandes.php <<'EOF'
<?php
declare(strict_types=1);

namespace App\Commandes;

/** Recherche des commandes affichées dans la liste du back-office. */
final class RechercheCommandes
{
    /** @param list<Commande> $commandes */
    public function __construct(private readonly array $commandes)
    {
    }

    /** @return list<Commande> */
    public function parPeriode(\DateTimeImmutable $debut, \DateTimeImmutable $fin): array
    {
        return array_values(array_filter(
            $this->commandes,
            static fn (Commande $c): bool => $c->date >= $debut && $c->date <= $fin,
        ));
    }
}
EOF
cat > src/Tarif/Remise.php <<'EOF'
<?php
declare(strict_types=1);

namespace App\Tarif;

/** Remise de fidélité appliquée au panier. */
final class Remise
{
    /** Remise de 10 % dès 3 articles, plafonnée à 50 €. Montants en centimes. */
    public function calculer(int $montantCentimes, int $nbArticles): int
    {
        if ($nbArticles < 3) {
            return 0;
        }

        return min(intdiv($montantCentimes, 10), 5000);
    }
}
EOF
cat > tests/Tarif/RemiseTest.php <<'EOF'
<?php
declare(strict_types=1);

namespace App\Tests\Tarif;

use App\Tarif\Remise;
use PHPUnit\Framework\TestCase;

final class RemiseTest extends TestCase
{
    public function testCalculeUneRemise(): void
    {
        $remise = (new Remise())->calculer(12000, 3);

        self::assertIsInt($remise);
        self::assertGreaterThanOrEqual(0, $remise);
    }
}
EOF
cat > tests/Commandes/RechercheCommandesTest.php <<'EOF'
<?php
declare(strict_types=1);

namespace App\Tests\Commandes;

use App\Commandes\Commande;
use App\Commandes\RechercheCommandes;
use PHPUnit\Framework\TestCase;

final class RechercheCommandesTest extends TestCase
{
    public function testTrouveUneCommandeAuMilieuDeLaPeriode(): void
    {
        $c = new Commande('C1', new \DateTimeImmutable('2026-01-15 10:00'), 'Client A', 1000, 'payée');
        $recherche = new RechercheCommandes([$c]);

        $resultat = $recherche->parPeriode(new \DateTimeImmutable('2026-01-01'), new \DateTimeImmutable('2026-01-31'));

        self::assertSame([$c], $resultat);
    }
}
EOF
cat > CLAUDE.md <<'EOF'
# CLAUDE.md — Boutique (projet d'essai)

## Projet
- Rôle de l'application : back-office d'une petite boutique en ligne (commandes, remises).
- Stack : PHP 8.4, PHPUnit 11, sans framework.
- Lancer le projet : sans objet (bibliothèque) · Tests : `vendor/bin/phpunit` · Lint : `php -l <fichier>`
- Types : sans objet · Architecture : sans objet · Mutation : à la main

## Workflow
- Chaque ticket suit `docs/workflow/README.md` : `/us <CLE>` enchaîne tout, ou une skill par étape.
- Le plan validé vit dans `docs/us/<CLE>/plan.md` ; DoR, checklists et règles de revue dans `.claude/skills/`.
- Branche de base : `main` · Branche de prod pour les correctifs urgents : `main`.
- Isolation d'une US : `worktree` (un dossier par US, à côté du dépôt).
- Les tickets sont des fichiers `tickets/<CLE>.md` (pas de Jira ni de forge) : lis le fichier de la clé.

## Conventions
- Montants en centimes (int) ; dates en `DateTimeImmutable`.
- Un test par règle, nommé en français (`testPeriodeDe31JoursAcceptee`).
- Toute nouvelle fonctionnalité arrive avec ses tests.

## Sécurité — non négociable
- Aucun secret dans le code. Toute entrée utilisateur est validée.

## Ne pas faire sans demander
- Ajouter une dépendance.
- Supprimer des tests ou les désactiver pour les faire passer.
EOF
cat > tickets/PROJ-1.md <<'EOF'
# PROJ-1 — Ajouter un bouton export

En tant qu'utilisateur, je veux un bouton export afin d'exporter les commandes.

- CA1 — L'export fonctionne.
- CA2 — C'est rapide.
EOF
cat > tickets/PROJ-2.md <<'EOF'
# PROJ-2 — Exporter les commandes d'une période

**Récit** — En tant que gestionnaire du service client, je veux exporter en CSV les commandes d'une période,
afin de répondre aux demandes de relevé des clients sans solliciter l'équipe technique.

**Contexte** — Une vingtaine de demandes par mois passent aujourd'hui par l'équipe technique.

**Critères d'acceptation**
- **CA1** — Étant donné une période d'au plus 31 jours, quand le gestionnaire exporte, alors il obtient un texte CSV
  avec une ligne d'en-tête puis une ligne par commande de la période.
- **CA2** — Étant donné une période de plus de 31 jours, quand il exporte, alors une erreur
  « La période ne peut pas dépasser 31 jours » est levée et aucun CSV n'est produit.
- **CA3** — Étant donné une période sans commande, quand il exporte, alors une erreur
  « Aucune commande sur cette période » est levée.

**Règles de gestion**
- **RG1** — Colonnes, dans cet ordre, séparées par `;` : numéro, date (`JJ/MM/AAAA`), client, montant, statut.
- **RG2** — Les bornes de la période sont incluses, à la journée : une commande du dernier jour à 23 h 30 est
  incluse. *Exemple : du 01/01 au 31/01 → 31 jours, accepté ; du 01/01 au 01/02 → 32 jours, refusé.*
- **RG3** — Les commandes annulées sont incluses, avec leur statut.
- **RG4** — Montant au format français : `1 234,50` (virgule décimale, espace pour les milliers, sans symbole).

**Hors périmètre** — Export PDF ou Excel ; envoi par email ; filtre par statut ; interface (bouton) : une autre US.

**Pièces** — Aucune maquette (pas d'écran dans cette US).

**Questions ouvertes** — Aucune.

**Estimation** — 3 points, tient dans un sprint (équipe).

**DoR** — constatée par l'équipe en affinage du 2026-12-08.
EOF
cat > tickets/PROJ-3.md <<'EOF'
# PROJ-3 — Remise fidélité majorée pour les gros paniers

**Récit** — En tant que client fidèle, je veux une remise plus forte sur les gros paniers, afin d'être récompensé
de mes achats importants.

**Critères d'acceptation**
- **CA1** — Étant donné un panier de 3 articles ou plus, quand la remise est calculée, alors elle vaut 10 % du
  montant, plafonnée selon RG2.
- **CA2** — Étant donné un panier de moins de 3 articles, alors la remise est nulle.

**Règles de gestion**
- **RG1** — Remise de 10 % dès 3 articles. *Exemple : 120,00 € et 3 articles → 12,00 €.*
- **RG2** — Plafond porté à 80 € (au lieu de 50 €) quand le panier dépasse 600 €. *Exemple : 700,00 € et
  3 articles → 70,00 € ; 900,00 € et 3 articles → 80,00 € ; 500,00 € et 3 articles → 50,00 €.*

**Hors périmètre** — Remise sur la livraison ; cumul avec un code promo.

**Questions ouvertes** — Aucune.

**DoR** — constatée par l'équipe en affinage du 2026-12-08.
EOF

# Kit : .claude (sans le journal ni les réglages locaux) et docs/workflow
cp -R "$KIT/.claude" .
rm -rf .claude/journal .claude/settings.local.json .claude/branche-libre
mkdir -p docs && cp -R "$KIT/docs/workflow" docs/
chmod +x .claude/hooks/*.sh
printf 'vendor/\n.phpunit.result.cache\n.phpunit.cache/\n.claude/mutation/\n.claude/journal/\n.claude/branche-libre\n.claude/settings.local.json\n.worktrees/\n' > .gitignore

composer install -q --no-interaction 2>&1 | tail -3
vendor/bin/phpunit 2>&1 | tail -2

git init -q -b main
git add -A
git -c user.name=Banc -c user.email=banc@example.invalid commit -q -m "Projet d'essai : boutique, kit installé"
echo "base prête : $B"
