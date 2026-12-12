#!/usr/bin/env bash
# PreToolUse (Write|Edit|MultiEdit|NotebookEdit) : refuse de modifier des fichiers sur une branche protégée.
# La branche lue est celle du dossier qui reçoit l'écriture : un worktree du projet sur feat/x est
# accepté même si le projet est sur main, et l'inverse est refusé. Un fichier hors dépôt git, ou dans
# un autre dépôt que celui du projet, n'est pas concerné.
# Branches protégées : CLAUDE_BRANCHES_PROTEGEES (séparées par des espaces), « main master » par défaut.
# Levée locale : un humain crée le fichier .claude/branche-libre (à ne pas versionner) à la racine du
# dépôt ou du worktree visé ; elle ne vaut que pour ce dossier. Claude ne peut pas l'écrire lui-même
# (ici pour Write/Edit, dans garde-commandes.sh pour Bash).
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
  # Un lien symbolique en dernier composant écrit dans sa cible : c'est elle dont on lit la branche.
  chemins=("$f"); n=0
  while [ -L "$f" ] && [ $n -lt 40 ]; do
    l=$(readlink -- "$f"); n=$((n + 1))
    if [[ $l == /* ]]; then f=$l; else f=$(dirname -- "$f")/$l; fi
    chemins+=("$f")
  done
  # Le nom comme fichier ou comme dossier (.claude/branche-libre/x créerait le dossier), lien compris.
  shopt -s nocasematch # macOS : .Claude/Branche-Libre est le même fichier
  for c in "${chemins[@]}"; do
    if [[ /$c/ == */branche-libre/* ]]; then
      echo "Modification refusée : seul un humain crée .claude/branche-libre pour lever la garde de branche." >&2
      exit 2
    fi
  done
  shopt -u nocasematch
  cible=$(dirname -- "$f")
  while [ ! -d "$cible" ]; do cible=$(dirname -- "$cible"); done
fi

commun_projet=$(depot_commun "$projet")
commun_cible=$(depot_commun "$cible")
[ -n "$commun_projet" ] && [ -n "$commun_cible" ] || exit 0
[ "$commun_projet" = "$commun_cible" ] || exit 0

racine=$(git -C "$cible" rev-parse --show-toplevel 2>/dev/null) || exit 0
[ -f "$racine/.claude/branche-libre" ] && [ ! -L "$racine/.claude/branche-libre" ] && exit 0
branche=$(git -C "$cible" branch --show-current 2>/dev/null || true)
[ -n "$branche" ] || exit 0
for b in ${CLAUDE_BRANCHES_PROTEGEES:-main master}; do
  if [ "$branche" = "$b" ]; then
    echo "Modification refusée : « ${f:-$cible} » est sur la branche protégée « $branche » ($racine). Créez une branche de travail (git switch -c <trigramme>/<type>/<CLE>-<titre>, docs/conventions-git.md) ou un worktree, ou créez .claude/branche-libre pour lever la garde localement." >&2
    exit 2
  fi
done
# Convention de nommage (docs/conventions-git.md), si CLAUDE_CONVENTION_BRANCHE=1.
if [ "${CLAUDE_CONVENTION_BRANCHE:-0}" = 1 ]; then
  if ! raison=$("$(dirname -- "$0")/convention-git.sh" branche "$branche" 2>&1); then
    echo "Modification refusée : $raison Renommez-la (git branch -m <nom>) ; nom proposé par .claude/hooks/convention-git.sh nom <trigramme> <type> <CLE> \"<titre du ticket>\"." >&2
    exit 2
  fi
fi
exit 0
