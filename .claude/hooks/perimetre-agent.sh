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
# un changement de branche ou un hook git posé par Bash est signalé comme une écriture. Les worktrees du dépôt
# (mode « worktree » d'une US) sont contrôlés comme le projet : chemins relatifs à leur racine.
# Sont aussi comparés l'index (skip-worktree, assume-unchanged) et les exclusions hors .gitignore suivi ;
# une tâche en arrière-plan est refusée et une photo « avant » disparue fait échouer le contrôle.
# Limite : le PostToolUse détecte après coup, il n'annule pas l'écriture ; la frontière forte reste
# le bac à sable ou un worktree jetable. Les fichiers ignorés par git (caches, build) ne comptent pas.
set -euo pipefail
export LC_ALL=C
mode=${1:-lecture}
# Un seul jq pour tous les champs, séparés par NUL (un chemin peut contenir une tabulation).
{ IFS= read -r -d '' cwd; IFS= read -r -d '' outil; IFS= read -r -d '' evt; IFS= read -r -d '' id
  IFS= read -r -d '' f; IFS= read -r -d '' cmd; IFS= read -r -d '' fond; } < <(jq -j '[.cwd, .tool_name,
  .hook_event_name, (.tool_use_id // "sans-id"), (.tool_input.file_path // .tool_input.notebook_path),
  .tool_input.command, .tool_input.run_in_background] | map(((. // "") | tostring) + "\u0000") | add')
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

g() { git -C "$projet" "$@" 2>/dev/null; }

# Racines du dépôt : le projet et ses worktrees (mode « worktree » d'une US, souvent hors du projet).
racines() {
  { (cd "$projet" && pwd -P)
    g worktree list --porcelain | sed -n 's/^worktree //p' | while IFS= read -r w; do
      [ -d "$w" ] && (cd "$w" && pwd -P)
    done
  } | sort -u
}

relatif() { # chemin -> relatif à la racine (projet ou worktree) qui le contient ; « ? » si hors dépôt
  local f=$1 base reste="" r choisie=""
  [[ $f == /* ]] || f="$projet/$f"
  [[ $f == *..* ]] && { echo "?$f"; return; }
  base=$f
  while [ ! -d "$base" ]; do reste="/$(basename "$base")$reste"; base=$(dirname "$base"); done
  f="$(cd "$base" && pwd -P)$reste"
  # La racine la plus longue gagne : un worktree peut être rangé dans le projet (.worktrees/).
  while IFS= read -r r; do
    [[ $f == "$r"/* && ${#r} -gt ${#choisie} ]] && choisie=$r
  done < <(racines)
  if [ -n "$choisie" ]; then echo "${f#"$choisie"/}"; else echo "?$f"; fi
}

etat() { # une ligne par fichier modifié ou non suivi, plus l'état git : <chemin><tab><racine><tab><empreinte>
  local hooks r
  {
    while IFS= read -r r; do
      # --no-renames : un renommage devient suppression + ajout, les deux chemins sont contrôlés.
      git -C "$r" status --porcelain=v1 -uall -z --no-renames 2>/dev/null | tr '\0' '\n' | while IFS= read -r l; do
        [ ${#l} -gt 3 ] || continue
        c=${l:3}
        [[ $c == .claude/journal/* ]] && continue
        if [ -f "$r/$c" ]; then h=$(git -C "$r" hash-object -- "$c" 2>/dev/null || echo x); else h=supprime; fi
        printf '%s\t%s\t%s\n' "$c" "$r" "$h"
      done
      printf 'git:HEAD\t%s\t%s\n' "$r" "$(git -C "$r" rev-parse -q --verify HEAD 2>/dev/null || echo aucun)"
      # Fichiers que git status ne montre plus : skip-worktree (S) ou assume-unchanged (minuscule).
      printf 'git:index\t%s\t%s\n' "$r" "$(git -C "$r" ls-files -v 2>/dev/null | grep -E '^([a-z]|S) ' | git hash-object --stdin)"
    done < <(racines)
    # Exclusions hors .gitignore suivi : info/exclude, core.excludesFile, ignore global.
    printf 'git:exclude\t%s\n' "$( { cat "$(g rev-parse --path-format=absolute --git-path info/exclude)"
      x=$(g config --path core.excludesFile) && cat "$x"
      cat "${XDG_CONFIG_HOME:-$HOME/.config}/git/ignore"; } 2>/dev/null | git hash-object --stdin)"
    printf 'git:refs\t%s\n' "$(g for-each-ref --format='%(refname) %(objectname)' | git hash-object --stdin)"
    printf 'git:config\t%s\n' "$(git hash-object -- "$(g rev-parse --path-format=absolute --git-path config)" 2>/dev/null || echo aucun)"
    hooks=$(g rev-parse --path-format=absolute --git-path hooks || true)
    printf 'git:hooks\t%s\n' "$( { [ -d "$hooks" ] && find "$hooks" -type f -exec git hash-object {} + ; } 2>/dev/null | git hash-object --stdin)"
  } | sort
}

# Photo « avant » hors du dépôt, dans le cache de l'utilisateur (pas /tmp, partagé) : l'agent ne la trouve
# pas dans son arbre de travail. Elle reste lisible par le même compte : c'est un filet, pas une frontière.
base="${CLAUDE_PERIMETRE_DIR:-${XDG_CACHE_HOME:-$HOME/.cache}/claude-perimetre}"
dossier="$base/$(printf '%s' "$projet" | git hash-object --stdin)"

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
    (umask 077 && mkdir -p "$dossier")
    # Ni lien, ni dossier d'un autre compte : sinon on échoue fermé.
    if [ -L "$base" ] || [ -L "$dossier" ] || [ ! -O "$base" ] || [ ! -O "$dossier" ]; then
      echo "Périmètre invérifiable : $dossier n'est pas un dossier privé de ce compte." >&2
      exit 2
    fi
    if [ "$evt" = "PreToolUse" ]; then
      # Une écriture lancée en arrière-plan arriverait après le contrôle du PostToolUse.
      if [ "$fond" = true ] || grep -Eq '(^|[^&>])&($|[^&>])|(^|[^[:alnum:]_])(nohup|disown|setsid)([^[:alnum:]_]|$)' <<<"$cmd"; then
        echo "Commande refusée : pas de tâche en arrière-plan pour cet agent (mode $mode), son effet échapperait au contrôle. Lancez-la au premier plan." >&2
        exit 2
      fi
      etat >"$dossier/$id"
      exit 0
    fi
    # Photo « avant » absente : supprimée par la commande, ou jamais prise. On échoue fermé.
    if [ ! -f "$dossier/$id" ]; then
      echo "Périmètre invérifiable (mode $mode) : l'état d'avant la commande a disparu. Arrête, et signale-le dans ton compte rendu." >&2
      exit 2
    fi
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
