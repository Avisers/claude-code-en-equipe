#!/usr/bin/env bash
# PreToolUse (Write|Edit|MultiEdit|NotebookEdit) : refuse de modifier des fichiers sur une branche protégée.
# La branche lue est celle du dossier qui reçoit l'écriture : un worktree du projet sur feat/x est
# accepté même si le projet est sur main, et l'inverse est refusé. Un fichier hors dépôt git, ou dans
# un autre dépôt que celui du projet, n'est pas concerné.
# Branches protégées : CLAUDE_BRANCHES_PROTEGEES (séparées par des espaces), « main master » par défaut.
# Levée locale : créer le fichier .claude/branche-libre (à ne pas versionner), à la racine du projet
# ou du worktree visé.
set -euo pipefail
input=$(cat)
projet=${CLAUDE_PROJECT_DIR:-$(jq -r '.cwd // empty' <<<"$input")}
[ -n "$projet" ] || exit 0

# Dossier réel (liens résolus) du dépôt commun à un dossier et à tous ses worktrees.
depot_commun() {
  local c
  c=$(git -C "$1" rev-parse --git-common-dir 2>/dev/null) || return 0
  [[ $c == /* ]] || c="$1/$c"
  (cd "$c" 2>/dev/null && pwd -P) || true
}

cible=$projet
f=$(jq -r '.tool_input.file_path // .tool_input.notebook_path // empty' <<<"$input")
if [ -n "$f" ]; then
  [[ $f == /* ]] || f="$projet/$f"
  cible=$(dirname -- "$f")
  while [ ! -d "$cible" ]; do cible=$(dirname -- "$cible"); done
fi

commun_projet=$(depot_commun "$projet")
commun_cible=$(depot_commun "$cible")
[ -n "$commun_projet" ] && [ -n "$commun_cible" ] || exit 0
[ "$commun_projet" = "$commun_cible" ] || exit 0

racine=$(git -C "$cible" rev-parse --show-toplevel 2>/dev/null || echo "$projet")
[ -e "$projet/.claude/branche-libre" ] && exit 0
[ -e "$racine/.claude/branche-libre" ] && exit 0
branche=$(git -C "$cible" branch --show-current 2>/dev/null || true)
[ -n "$branche" ] || exit 0
for b in ${CLAUDE_BRANCHES_PROTEGEES:-main master}; do
  if [ "$branche" = "$b" ]; then
    echo "Modification refusée : « ${f:-$cible} » est sur la branche protégée « $branche » ($racine). Créez une branche de travail (git switch -c feat/…) ou un worktree, ou créez .claude/branche-libre pour lever la garde localement." >&2
    exit 2
  fi
done
exit 0
