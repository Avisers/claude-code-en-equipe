#!/usr/bin/env bash
# Installe le kit claude-code-en-equipe dans le projet courant (à lancer depuis sa racine).
# Usage : installer.sh [VERSION] [STACK]
#   VERSION : tag, branche ou SHA (défaut : v2.1.0)
#   STACK   : dossier de exemples/ dont prendre CLAUDE.md (défaut : CLAUDE.md générique)
set -euo pipefail

VERSION="${1:-v2.1.0}"
STACK="${2:-}"
DEPOT="https://github.com/Avisers/claude-code-en-equipe"

git rev-parse --show-toplevel >/dev/null 2>&1 || { echo "Lancez ce script à la racine d'un dépôt git." >&2; exit 1; }

KIT=$(mktemp -d)
trap 'rm -rf "$KIT"' EXIT

if ! git clone -q --depth 1 --branch "$VERSION" "$DEPOT" "$KIT" 2>/dev/null; then
  git clone -q "$DEPOT" "$KIT" && git -C "$KIT" checkout -q "$VERSION"   # SHA
fi

if [ -d .claude ]; then
  rm -rf .claude.sauvegarde && cp -r .claude .claude.sauvegarde
  echo "• .claude/ existant sauvegardé dans .claude.sauvegarde/"
fi
cp -r "$KIT/.claude" .

MODELE="$KIT/CLAUDE.md"
if [ -n "$STACK" ]; then
  MODELE="$KIT/exemples/$STACK/CLAUDE.md"
  [ -f "$MODELE" ] || { echo "Stack inconnue : $STACK (voir exemples/)" >&2; exit 1; }
fi
if [ -e CLAUDE.md ]; then echo "• CLAUDE.md existant conservé"; else cp "$MODELE" CLAUDE.md; fi

mkdir -p docs tests
cp -r "$KIT/docs/workflow" docs/
cp "$KIT/docs/conventions-git.md" docs/
cp -r "$KIT/.githooks" .
cp -r "$KIT/tests/." tests/
chmod +x .claude/hooks/*.sh .githooks/commit-msg
git config core.hooksPath .githooks

touch .gitignore
for ligne in .claude/journal/ .mutation/ .worktrees/ .claude/branche-libre .claude/settings.local.json; do
  grep -qxF "$ligne" .gitignore || echo "$ligne" >> .gitignore
done

echo "Kit $VERSION installé. Reste : remplir CLAUDE.md (commandes, mode de test) et adapter .claude/hooks/qualite.sh."
