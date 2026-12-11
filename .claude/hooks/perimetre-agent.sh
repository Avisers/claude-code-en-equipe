#!/usr/bin/env bash
# Périmètre d'écriture d'un agent, déclaré dans le frontmatter de l'agent (hooks PreToolUse et PostToolUse).
# Usage : perimetre-agent.sh <lecture|tests|adr>
#   lecture : aucune modification du dépôt (verificateur, relecteur-securite, relecteur-plan)
#   tests   : fichiers de tests et fixtures uniquement (testeur)
#   adr     : docs/adr/ uniquement (architecte)
# PreToolUse Write/Edit/MultiEdit/NotebookEdit : refuse un chemin hors périmètre (code 2).
# PreToolUse Bash : photographie l'état du dépôt (git status + empreinte des fichiers modifiés).
# PostToolUse Bash : compare ; tout fichier changé hors périmètre est signalé à l'agent (code 2).
# Limite : le PostToolUse détecte après coup, il n'annule pas l'écriture ; la frontière forte reste
# le bac à sable ou un worktree jetable. Les fichiers ignorés par git (caches, build) ne comptent pas.
set -euo pipefail
mode=${1:-lecture}
input=$(cat)
projet=${CLAUDE_PROJECT_DIR:-$(jq -r '.cwd // empty' <<<"$input")}
[ -n "$projet" ] || exit 0

autorise() { # $1 : chemin relatif à la racine du projet
  local p=$1
  case "$mode" in
    lecture) return 1 ;;
    adr) [[ $p == docs/adr/* && $p != *..* ]] ;;
    tests)
      [[ $p == *..* ]] && return 1
      [[ $p =~ (^|/)(tests?|__tests__|spec|specs|fixtures|e2e|cypress|playwright)/ ]] && return 0
      [[ $p =~ (\.(test|spec|e2e-spec)\.[A-Za-z]+$|Test\.(php|java|kt|cs)$|Tests?\.cs$|(^|/)test_[^/]*\.py$|_test\.(py|go)$) ]]
      ;;
    *) return 1 ;;
  esac
}

relatif() { # chemin absolu ou relatif -> relatif au projet ; préfixé de « ? » si hors projet
  local f=$1 racine base reste=""
  racine=$(cd "$projet" && pwd -P)
  [[ $f == /* ]] || f="$projet/$f"
  [[ $f == *..* ]] && { echo "?$f"; return; }
  base=$f
  while [ ! -d "$base" ]; do reste="/$(basename "$base")$reste"; base=$(dirname "$base"); done
  f="$(cd "$base" && pwd -P)$reste"
  if [[ $f == "$racine"/* ]]; then echo "${f#"$racine"/}"; else echo "?$f"; fi
}

etat() { # une ligne par fichier modifié ou non suivi : <chemin> <empreinte>
  git -C "$projet" status --porcelain=v1 -uall -z 2>/dev/null | tr '\0' '\n' | while IFS= read -r l; do
    [ -n "$l" ] || continue
    [[ ${l:2:1} == " " ]] || continue      # ligne de cible d'un renommage : ignorée
    f=${l:3}
    [[ $f == .claude/journal/* ]] && continue
    if [ -f "$projet/$f" ]; then h=$(git -C "$projet" hash-object -- "$f" 2>/dev/null || echo x); else h=supprime; fi
    printf '%s %s\n' "$f" "$h"
  done | sort
}

outil=$(jq -r '.tool_name // empty' <<<"$input")
evt=$(jq -r '.hook_event_name // empty' <<<"$input")
id=$(jq -r '.tool_use_id // "sans-id"' <<<"$input" | tr -c 'A-Za-z0-9_-' '_')
dossier="$projet/.claude/journal/perimetre"

case "$outil" in
  Write|Edit|MultiEdit|NotebookEdit)
    f=$(jq -r '.tool_input.file_path // .tool_input.notebook_path // empty' <<<"$input")
    [ -n "$f" ] || exit 0
    r=$(relatif "$f")
    if [[ $r == \?* ]] || ! autorise "$r"; then
      echo "Écriture refusée : « $f » est hors du périmètre de cet agent (mode $mode). Signalez le besoin au lieu de modifier ce fichier." >&2
      exit 2
    fi
    ;;
  Bash)
    git -C "$projet" rev-parse --git-dir >/dev/null 2>&1 || exit 0
    mkdir -p "$dossier"
    if [ "$evt" = "PreToolUse" ]; then
      etat >"$dossier/$id"
      exit 0
    fi
    [ -f "$dossier/$id" ] || exit 0
    avant="$dossier/$id"
    apres=$(etat)
    rm -f "$avant.apres"; printf '%s\n' "$apres" | sed '/^$/d' >"$avant.apres"
    hors=$(comm -13 "$avant" "$avant.apres" | cut -d' ' -f1)
    disparus=$(comm -23 "$avant" "$avant.apres" | cut -d' ' -f1)
    rm -f "$avant" "$avant.apres"
    fautifs=""
    while IFS= read -r f; do
      [ -n "$f" ] || continue
      autorise "$f" || fautifs+="$f "
    done <<<"$(printf '%s\n%s\n' "$hors" "$disparus" | sort -u)"
    if [ -n "$fautifs" ]; then
      echo "Périmètre dépassé (mode $mode) : la commande a modifié ${fautifs% }. Ce n'est pas ton rôle : arrête, ne corrige pas, et signale-le dans ton compte rendu (un verdict rendu après cette modification n'est pas valable)." >&2
      exit 2
    fi
    ;;
esac
exit 0
