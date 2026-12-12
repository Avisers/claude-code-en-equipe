#!/usr/bin/env bash
# Convention de nommage des branches et des messages de commit (voir docs/conventions-git.md).
#   convention-git.sh slug "<titre du ticket>"                     → titre normalisé (50 caractères au plus)
#   convention-git.sh nom <trigramme> <type> <codes> "<titre>"     → nom de branche conforme
#   convention-git.sh branche <nom>                                → code 0 si conforme, 1 sinon (raison sur stderr)
#   convention-git.sh message <fichier> [branche]                  → idem pour un message de commit
# Branche : <trigramme>/<type>/<CLE>[-<SOUS-CLE>]-<titre>, ex. abc/feature/PROJ-123-PROJ-124-export-csv
# Commit  : <type>(<CLE>[-<SOUS-CLE>]): <titre>, ligne vide, puis la description.
# Types   : CLAUDE_TYPES_BRANCHE (séparés par des espaces), sinon la liste ci-dessous.
set -euo pipefail

TYPES=${CLAUDE_TYPES_BRANCHE:-feature bugfix hotfix refactor chore docs test}
TYPES_RE="(${TYPES// /|})"
CLE_RE='([A-Z][A-Z0-9]+-[0-9]+|[0-9]+)'
CODES_RE="${CLE_RE}(-${CLE_RE})?"
SLUG_RE='[a-z0-9]+(-[a-z0-9]+)*'
SLUG_MAX=50
TITRE_MAX=72

erreur() { echo "$1" >&2; exit 1; }

slug() {
  local s
  # Accents retirés par décomposition Unicode (perl, présent sur macOS et Linux) ; iconv varie selon le
  # système (macOS écrit « é » en « 'e » et échoue sur certains caractères). Tout autre non-ASCII devient « - ».
  s=$(printf '%s' "$1" | perl -CS -Mutf8 -MUnicode::Normalize -pe '$_ = NFD($_); s/\pM//g; s/[œŒ]/oe/g; s/[æÆ]/ae/g; s/ß/ss/g')
  s=$(printf '%s' "$s" | LC_ALL=C tr '[:upper:]' '[:lower:]' | LC_ALL=C sed -E 's/[^a-z0-9]+/-/g; s/^-+//; s/-+$//')
  if [ "${#s}" -gt "$SLUG_MAX" ]; then
    s=${s:0:$SLUG_MAX}
    case $s in *-*) s=${s%-*} ;; esac
    s=${s%-}
  fi
  printf '%s\n' "$s"
}

verifier_branche() {
  local b=$1 reste titre
  [[ $b =~ ^[a-z]{3}/ ]] || erreur "Branche « $b » : elle doit commencer par le trigramme du dev en minuscules (abc/…)."
  [[ $b =~ ^[a-z]{3}/${TYPES_RE}/ ]] || erreur "Branche « $b » : type absent ou inconnu ; types admis : $TYPES."
  [[ $b =~ ^[a-z]{3}/${TYPES_RE}/${CODES_RE}-${SLUG_RE}$ ]] \
    || erreur "Branche « $b » : attendu <trigramme>/<type>/<CLE>[-<SOUS-CLE>]-<titre>, titre en minuscules ASCII, sans espace ni « -- » (ex. abc/feature/PROJ-123-export-csv)."
  reste=${b#*/}; reste=${reste#*/}
  titre=$(sed -E "s/^${CODES_RE}-//" <<<"$reste")
  [ "${#titre}" -le "$SLUG_MAX" ] || erreur "Branche « $b » : titre de ${#titre} caractères, $SLUG_MAX au plus."
}

# Codes de ticket d'un nom de branche conforme (un par ligne), rien sinon.
codes_branche() {
  local reste
  (verifier_branche "$1") 2>/dev/null || return 0
  reste=${1#*/}; reste=${reste#*/}
  [[ $reste =~ ^${CODES_RE}- ]] || return 0
  grep -oE "^${CODES_RE}" <<<"$reste" | grep -oE "$CLE_RE"
}

verifier_message() {
  local fichier=$1 branche=${2:-} lignes titre codes c
  lignes=$(grep -v '^#' "$fichier" || true)
  titre=$(head -n 1 <<<"$lignes")
  case $titre in "Merge "*|"Revert \""*|"fixup! "*|"squash! "*|"amend! "*) return 0 ;; esac
  [[ $titre =~ ^${TYPES_RE}\(${CODES_RE}\):\ [^\ ] ]] \
    || erreur "Commit « $titre » : attendu <type>(<CLE>): <titre> ; types admis : $TYPES (ex. feature(PROJ-123): ajouter l'export CSV)."
  [ "${#titre}" -le "$TITRE_MAX" ] || erreur "Commit : titre de ${#titre} caractères, $TITRE_MAX au plus."
  [[ $titre != *. ]] || erreur "Commit : pas de point final au titre."
  [ -z "$(sed -n 2p <<<"$lignes")" ] || erreur "Commit : la deuxième ligne doit être vide (titre, ligne vide, description)."
  [ -n "$(sed -n '3,$p' <<<"$lignes" | tr -d '[:space:]')" ] || erreur "Commit : description absente ; décrivez ce qui est fait après une ligne vide."
  [ -n "$branche" ] || return 0
  codes=$(codes_branche "$branche")
  [ -n "$codes" ] || return 0
  c=$(grep -oE "$CLE_RE" <<<"${titre#*(}" | head -n 1)
  grep -qxF -- "$c" <<<"$codes" || erreur "Commit : ticket « $c » absent de la branche « $branche » ($(tr '\n' ' ' <<<"$codes"))."
}

case ${1:-} in
  slug) slug "${2:?titre attendu}" ;;
  nom)
    [ $# -eq 5 ] || erreur "Usage : $0 nom <trigramme> <type> <codes> \"<titre>\""
    n="$(tr '[:upper:]' '[:lower:]' <<<"$2")/$3/$4-$(slug "$5")"
    verifier_branche "$n"
    printf '%s\n' "$n" ;;
  branche) verifier_branche "${2:?nom de branche attendu}" ;;
  message) verifier_message "${2:?fichier attendu}" "${3:-}" ;;
  *) erreur "Usage : $0 slug|nom|branche|message …" ;;
esac
