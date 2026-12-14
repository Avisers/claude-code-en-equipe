#!/usr/bin/env bash
# PreToolUse (Read|Write|Edit|MultiEdit|NotebookEdit) : refuse d'écrire un secret et de lire
# les fichiers qui en contiennent (.env*, .envrc, clés privées, credentials, secrets/).
# Noms comparés sans tenir compte de la casse. Les exemples et fixtures ne sont exclus
# QUE de la lecture : tout contenu écrit est scanné, quel que soit le fichier.
# Code de sortie 2 = action bloquée, stderr est renvoyé à Claude.
# Utilise gitleaks s'il est installé, puis les motifs internes ci-dessous.
# GARDE_SECRETS_SANS_GITLEAKS=1 force les seuls motifs internes (tests).
set -euo pipefail
input=$(cat)
outil=$(jq -r '.tool_name // empty' <<<"$input")
fichier=$(jq -r '.tool_input.file_path // .tool_input.notebook_path // empty' <<<"$input")
shopt -s nocasematch

# Normalise le chemin : retire les « ./ », résout les « .. » et la barre finale, pour que
# tests/fixtures/../../.env ou .env/ ne passent pas pour un fixture ou un dossier.
normaliser() {
  local p=$1 abs="" part out=()
  [[ $p == /* ]] && abs=/
  IFS=/ read -r -a parts <<<"$p"
  for part in ${parts[@]+"${parts[@]}"}; do
    case "$part" in
      ''|.) ;;
      ..) if [ ${#out[@]} -gt 0 ] && [ "${out[${#out[@]}-1]}" != ".." ]; then unset 'out[${#out[@]}-1]'; out=(${out[@]+"${out[@]}"}); elif [ -z "$abs" ]; then out+=(..); fi ;;
      *) out+=("$part") ;;
    esac
  done
  local IFS=/
  printf '%s%s' "$abs" "${out[*]:-}"
}
fichier=$(normaliser "$fichier")

bloquer() { echo "$1" >&2; exit 2; }

# Fichiers d'exemple et fixtures de test : lisibles (contenu factice assumé).
exclu() {
  case "$1" in
    *.exemple|*.example|*.sample|*.dist|*/tests/fixtures/*|tests/fixtures/*|*/__fixtures__/*) return 0 ;;
  esac
  return 1
}

# Vrai si un chemin déjà normalisé (fichier, dossier ou motif Glob) désigne des secrets ;
# la raison est dans $msg. Sans sous-shell : appelé pour chaque fichier d'un Grep.
sensible() {
  local f=$1 n=${1##*/} c
  [ -z "$f" ] && return 1
  exclu "$f" && return 1
  case "$n" in
    .env|.env.*|.envrc|*.pem|*.key|*.p12|*.pfx|*.jks|*.keystore|id_rsa|id_ed25519|id_ecdsa|id_dsa|credentials.json|secrets.*|.npmrc|.pgpass|.netrc|_netrc|.git-credentials)
      msg="Lecture refusée : « $n » contient probablement des secrets. Lisez plutôt le fichier d'exemple (.env.exemple) ou demandez la valeur à un humain."; return 0 ;;
    secrets|.ssh|.aws|.gnupg)
      msg="Lecture refusée : le dossier « $n » est hors d'atteinte de Claude."; return 0 ;;
  esac
  case "$f" in
    secrets/*|*/secrets/*)
      msg="Lecture refusée : le dossier secrets/ est hors d'atteinte de Claude."; return 0 ;;
    .aws/credentials|*/.aws/credentials|*/.ssh/*|.docker/config.json|*/.docker/config.json|.env/*|*/.env/*)
      msg="Lecture refusée : « $f » contient des identifiants."; return 0 ;;
  esac
  # Motif à joker (Glob « .e*v », « **/.env* ») qui peut désigner un fichier sensible.
  case "$n" in
    .*[?*[]*|.[?*[]*)
      for c in .env .env.local .envrc .npmrc .pgpass .netrc .git-credentials; do
        # shellcheck disable=SC2053 # $n est volontairement un motif.
        [[ $c == $n ]] && { msg="Lecture refusée : le motif « $n » peut désigner « $c »."; return 0; }
      done ;;
  esac
  return 1
}

# Refuse la lecture d'un chemin (fichier, dossier ou motif Glob) qui désigne des secrets.
verifier_lecture() {
  sensible "$(normaliser "$1")" && bloquer "$msg"
  return 0
}

# Grep sur un dossier lit chaque fichier que ripgrep y voit : fichiers cachés compris, ceux
# ignorés par git exclus (vérifié avec l'outil Grep). Refuse si l'un des fichiers NON SUIVIS
# et non ignorés est sensible (.env.local oublié du .gitignore), sauf si le filtre glob
# l'écarte (motif simple, sans « ! » ni accolades). Les fichiers suivis sont déjà partagés
# par le dépôt (le .env versionné de Symfony) : gitleaks les surveille en CI.
verifier_fouille() {
  local d=${1:-.} g=$2 f n r ok racine
  racine=$(jq -r '.cwd // empty' <<<"$input"); racine=${racine:-${CLAUDE_PROJECT_DIR:-$PWD}}
  [[ $d == /* ]] || d=$racine/$d
  [ -d "$d" ] || return 0
  while IFS= read -r -d '' f; do
    f=${f#./}; n=${f##*/}
    if [ -n "$g" ] && [[ $g != *'{'* && $g != '!'* ]]; then
      # Motif avec « / » : chemin ; sans : nom. « **/x » couvre aussi x à la racine.
      ok=0; r=$g
      while :; do
        # shellcheck disable=SC2053 # $r est volontairement un motif.
        if [[ $r == */* ]]; then [[ $f == $r ]] && ok=1; else [[ $n == $r ]] && ok=1; fi
        [[ $r == '**/'* ]] || break
        r=${r#'**/'}
      done
      [ $ok -eq 1 ] || continue
    fi
    sensible "$f" && bloquer "Grep refusé sur « ${1:-.} » : il lirait « $f ». Restreignez avec glob (ex. *.php) ou un sous-dossier, ou ignorez ce fichier dans git."
  done < <(lister "$d")
  return 0
}

# Fichiers que ripgrep lirait dans un dossier, séparés par NUL. Dossier ignoré par git (passé
# explicitement, rg y descend) ou hors dépôt : tout ; dépôt imbriqué non suivi (« sub/ ») :
# tout son contenu.
lister() {
  local d=$1 e
  if git -C "$d" rev-parse --is-inside-work-tree >/dev/null 2>&1 && ! git -C "$d" check-ignore -q . 2>/dev/null; then
    git -C "$d" ls-files -o --exclude-standard -z -- . | while IFS= read -r -d '' e; do
      if [[ $e == */ ]]; then
        (cd "$d" && find "./$e" -name .git -prune -o -type f -print0)
      else
        printf '%s\0' "$e"
      fi
    done
  else
    (cd "$d" && find . \( -name .git -o -name node_modules -o -name vendor \) -prune -o -type f -print0)
  fi
}

case "$outil" in
  Read)
    verifier_lecture "$fichier"; exit 0 ;;
  Grep|Glob|LS)
    # path : dossier ou fichier fouillé ; pattern : motif de fichiers (Glob) ; glob : filtre de Grep.
    verifier_lecture "$(jq -r '.tool_input.path // empty' <<<"$input")"
    verifier_lecture "$(jq -r '.tool_input.glob // empty' <<<"$input")"
    [ "$outil" = "Glob" ] && verifier_lecture "$(jq -r '.tool_input.pattern // empty' <<<"$input")"
    [ "$outil" = "Grep" ] && verifier_fouille "$(jq -r '.tool_input.path // empty' <<<"$input")" "$(jq -r '.tool_input.glob // empty' <<<"$input")"
    exit 0 ;;
esac

contenu=$(jq -r '[.tool_input.content, .tool_input.new_string, .tool_input.new_source, (.tool_input.edits[]?.new_string)] | map(select(. != null)) | join("\n")' <<<"$input")
[ -z "$contenu" ] && exit 0

message="Secret probable détecté dans ${fichier:-le contenu}. Placez-le dans le gestionnaire de secrets du projet (variable d'environnement, coffre) et référencez-le, ne l'écrivez pas dans le code."

if [ -z "${GARDE_SECRETS_SANS_GITLEAKS:-}" ] && command -v gitleaks >/dev/null 2>&1; then
  if ! printf '%s' "$contenu" | gitleaks stdin --no-banner --redact >/dev/null 2>&1; then
    bloquer "$message (détecté par gitleaks)"
  fi
fi

motifs=(
  'AKIA[0-9A-Z]{16}'                                          # AWS access key
  'aws_secret_access_key[[:space:]]*[=:][[:space:]]*["'\'']?[A-Za-z0-9/+=]{40}'  # AWS secret
  'AIza[0-9A-Za-z_-]{35}'                                     # clé API Google
  '"type":[[:space:]]*"service_account"'                      # compte de service GCP
  'AccountKey=[A-Za-z0-9+/=]{40,}'                            # Azure Storage
  'SharedAccessKey=[A-Za-z0-9+/=]{30,}'                       # Azure Service Bus
  'gh[pousr]_[A-Za-z0-9]{36}'                                 # token GitHub
  'github_pat_[A-Za-z0-9_]{60,}'                              # PAT GitHub à grain fin
  'glpat-[A-Za-z0-9_-]{20}'                                   # PAT GitLab
  'xox[baprs]-[A-Za-z0-9-]{10,}'                              # token Slack
  'hooks\.slack\.com/services/T[A-Z0-9]+/B[A-Z0-9]+/[A-Za-z0-9]+'  # webhook Slack
  '(sk|rk)_live_[A-Za-z0-9]{20,}'                             # Stripe live
  'sk-(proj|ant)-[A-Za-z0-9_-]{16,}'                          # OpenAI, Anthropic
  'eyJ[A-Za-z0-9_-]{10,}\.eyJ[A-Za-z0-9_-]{10,}\.[A-Za-z0-9_-]{10,}'  # JWT
  '-----BEGIN [A-Z ]*PRIVATE KEY-----'                        # clé privée
  '[a-z][a-z0-9+.-]*://[^/:@[:space:]]+:[^/@[:space:]]{3,}@[^/[:space:]]+'  # URL de connexion avec mot de passe
  '(Password|Pwd)=[^;[:space:]]{3,}'                          # chaîne de connexion ADO.NET
)
for p in "${motifs[@]}"; do
  if grep -Eq -- "$p" <<<"$contenu"; then
    bloquer "$message (motif : $p)"
  fi
done
# Motifs insensibles à la casse, appliqués même quand gitleaks est présent.
motifs_i=(
  'password[[:space:]]*[:=][[:space:]]*["'\''][^"'\'']{6,}'          # mot de passe en dur
)
for p in "${motifs_i[@]}"; do
  if grep -Eiq -- "$p" <<<"$contenu"; then
    bloquer "$message (motif : $p)"
  fi
done
exit 0
