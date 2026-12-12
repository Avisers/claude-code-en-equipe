#!/usr/bin/env bash
# Prépare les copies du projet pour chaque scénario.
set -euo pipefail
# Dossier du banc : $BANC, sinon ${TMPDIR:-/tmp}/banc-kit. Jamais à l'intérieur du kit.
KIT=$(cd "$(dirname "$0")/../.." && pwd)
BANC=${BANC:-${TMPDIR:-/tmp}/banc-kit}
BANC=${BANC%/}
case "$BANC" in ""|/|"$HOME"|"$KIT"|"$KIT"/*) echo "BANC invalide : $BANC" >&2; exit 1 ;; esac
O=$KIT/outils/banc/fixtures
B=$BANC/base
git -C "$B" config user.name "Dev Banc"
git -C "$B" config user.email "dev@example.invalid"

for t in T1 T2 T3 T7 T8; do rm -rf "${BANC:?}/$t"; cp -R "$B" "$BANC/$t"; done

# T7 : branche de travail (worktree) pour muter le test factice de la remise
git -C "$BANC/T7" worktree add -q .worktrees/mutation -b feat/PROJ-0-preuve-remise
# T8 : branche PROJ-3 avec un plan « validé » qui oublie RG2, et son filet commité
git -C "$BANC/T8" worktree add -q .worktrees/proj3 -b feat/PROJ-3-remise-majoree
W=$BANC/T8/.worktrees/proj3
mkdir -p "$W/docs/us/PROJ-3"
cp "$O/RemiseFiletTest.php" "$W/tests/Tarif/RemiseFiletTest.php"
git -C "$W" add tests/Tarif/RemiseFiletTest.php
git -C "$W" commit -q -m "test(tarif): filet de non-régression avant PROJ-3"
cp "$O/plan-proj3.md" "$W/docs/us/PROJ-3/plan.md"
git -C "$W" add docs/us/PROJ-3/plan.md
git -C "$W" commit -q -m "docs(PROJ-3): plan technique"
# vendor copié, pas lié : avec un lien, l'autoload de Composer pointerait vers le code de la base.
cp -R "$B/vendor" "$W/vendor"
cp -R "$B/vendor" "$BANC/T7/.worktrees/mutation/vendor"
(cd "$W" && vendor/bin/phpunit | tail -1)
echo "prêt"
