#!/usr/bin/env bash
# Périmètre d'écriture d'un agent, déclaré dans le frontmatter de l'agent (hooks PreToolUse et PostToolUse).
# Usage : perimetre-agent.sh <lecture|tests|adr>
#   lecture : aucune modification du dépôt (verificateur, relecteur-securite, relecteur-plan)
#   tests   : fichiers de tests et fixtures uniquement (testeur)
#   adr     : docs/adr/ uniquement (architecte)
# PreToolUse Write/Edit/MultiEdit/NotebookEdit : refuse un chemin hors périmètre (code 2).
# PreToolUse Bash : photographie l'état du dépôt (git status + empreinte des fichiers modifiés).
# PostToolUse Bash : compare ; tout fichier changé hors périmètre est signalé à l'agent (code 2).
# L'état comparé inclut HEAD, les refs (branches, tags, stash), .git/config et .git/hooks : un commit,
# un changement de branche ou un hook git posé par Bash est signalé comme une écriture.
# Limite : le PostToolUse détecte après coup, il n'annule pas l'écriture ; la frontière forte reste
# le bac à sable ou un worktree jetable. Les fichiers ignorés par git (caches, build) ne comptent pas.
set -euo pipefail
export LC_ALL=C
mode=${1:-lecture}
# Un seul jq pour tous les champs, séparés par NUL (un chemin peut contenir une tabulation).
{ IFS= read -r -d '' cwd; IFS= read -r -d '' outil; IFS= read -r -d '' evt; IFS= read -r -d '' id
  IFS= read -r -d '' f; } < <(jq -j '[.cwd, .tool_name, .hook_event_name, (.tool_use_id // "sans-id"),
  (.tool_input.file_path // .tool_input.notebook_path)] | map(((. // "") | tostring) + "\u0000") | add')
projet=${CLAUDE_PROJECT_DIR:-$cwd}
[ -n "$projet" ] || exit 0
id=${id//[^A-Za-z0-9_-]/_}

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

g() { git -C "$projet" "$@" 2>/dev/null; }

etat() { # une ligne par fichier modifié ou non suivi, plus l'état git : <chemin><tab><empreinte>
  local hooks
  {
    # --no-renames : un renommage devient suppression + ajout, les deux chemins sont contrôlés.
    g status --porcelain=v1 -uall -z --no-renames | tr '\0' '\n' | while IFS= read -r l; do
      [ ${#l} -gt 3 ] || continue
      c=${l:3}
      [[ $c == .claude/journal/* ]] && continue
      if [ -f "$projet/$c" ]; then h=$(g hash-object -- "$c" || echo x); else h=supprime; fi
      printf '%s\t%s\n' "$c" "$h"
    done
    printf 'git:HEAD\t%s\n' "$(g rev-parse -q --verify HEAD || echo aucun)"
    printf 'git:refs\t%s\n' "$(g for-each-ref --format='%(refname) %(objectname)' | git hash-object --stdin)"
    printf 'git:config\t%s\n' "$(git hash-object -- "$(g rev-parse --path-format=absolute --git-path config)" 2>/dev/null || echo aucun)"
    hooks=$(g rev-parse --path-format=absolute --git-path hooks || true)
    printf 'git:hooks\t%s\n' "$( { [ -d "$hooks" ] && find "$hooks" -type f -exec git hash-object {} + ; } 2>/dev/null | git hash-object --stdin)"
  } | sort
}

dossier="$projet/.claude/journal/perimetre"

case "$outil" in
  Write|Edit|MultiEdit|NotebookEdit)
    [ -n "$f" ] || exit 0
    r=$(relatif "$f")
    [[ $f == /* ]] || f="$projet/$f"
    # Un lien symbolique en dernier composant écrirait ailleurs que le chemin contrôlé.
    if [ -L "$f" ] || [[ $r == \?* ]] || ! autorise "$r"; then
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
    hors=$(comm -13 "$avant" "$avant.apres" | cut -f1)
    disparus=$(comm -23 "$avant" "$avant.apres" | cut -f1)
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
