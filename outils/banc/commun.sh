# Sourcé par les scripts du banc : KIT (racine du kit) et BANC (dossier du banc).
# Dossier du banc : $BANC, sinon ${TMPDIR:-/tmp}/banc-kit. Jamais /, $HOME, ni à l'intérieur du kit.
# shellcheck shell=bash
KIT=$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)
BANC=${BANC:-${TMPDIR:-/tmp}/banc-kit}
BANC=${BANC%/}
case "$BANC" in ""|/|"$HOME"|"$KIT"|"$KIT"/*) echo "BANC invalide : $BANC" >&2; exit 1 ;; esac
