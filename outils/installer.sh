#!/usr/bin/env bash
# Installe le kit claude-code-en-equipe dans le projet courant (à lancer depuis sa racine).
# Usage : installer.sh [VERSION] [STACK]
#   VERSION : tag, branche ou SHA (défaut : v2.2.1)
#   STACK   : dossier de exemples/ dont prendre CLAUDE.md (défaut : CLAUDE.md générique)
set -euo pipefail

VERSION="${1:-v2.2.1}"
STACK="${2:-}"
DEPOT="https://github.com/Avisers/claude-code-en-equipe"

git rev-parse --show-toplevel >/dev/null 2>&1 || { echo "Lancez ce script à la racine d'un dépôt git." >&2; exit 1; }

command -v jq >/dev/null || echo "⚠ jq absent : les hooks du kit en ont besoin (brew install jq / apt install jq)." >&2
BRANCHE=$(git branch --show-current)
case "$BRANCHE" in main|master)
  echo "⚠ Branche $BRANCHE : la garde du kit y bloquera l'écriture par Claude. Installez plutôt sur une branche (git switch -c chore/installer-kit-claude)." >&2 ;;
esac
ANCIEN_HOOKS=$(git config core.hooksPath || true)
if [ -n "$ANCIEN_HOOKS" ] && [ "$ANCIEN_HOOKS" != .githooks ]; then
  echo "⚠ core.hooksPath valait « $ANCIEN_HOOKS » (Husky ?) : il passera à .githooks. Pour revenir : git config core.hooksPath $ANCIEN_HOOKS" >&2
fi

KIT=$(mktemp -d)
trap 'rm -rf "$KIT"' EXIT

if ! git clone -q --depth 1 --branch "$VERSION" "$DEPOT" "$KIT" 2>/dev/null; then
  git clone -q "$DEPOT" "$KIT" && git -C "$KIT" checkout -q "$VERSION"   # SHA
fi

MODELE="$KIT/CLAUDE.md"
if [ -n "$STACK" ]; then
  MODELE="$KIT/exemples/$STACK/CLAUDE.md"
  [ -f "$MODELE" ] || { echo "Stack inconnue : $STACK (choix : $(cd "$KIT/exemples" && echo */ | tr -d /))" >&2; exit 1; }
fi

if [ -d .claude ]; then
  SAUVEGARDE=".claude.sauvegarde-$(date +%Y%m%d-%H%M%S)"
  cp -r .claude "$SAUVEGARDE"
  echo "• .claude/ existant sauvegardé dans $SAUVEGARDE/ "
fi
cp -r "$KIT/.claude" .

# settings.json existant : montrer les différences, puis fusionner, garder ou remplacer.
ANCIEN="${SAUVEGARDE:-}/settings.json"
if [ -n "${SAUVEGARDE:-}" ] && [ -f "$ANCIEN" ] && ! cmp -s "$ANCIEN" .claude/settings.json; then
  echo "• .claude/settings.json : votre version diffère de celle du kit :"
  diff -u "$ANCIEN" .claude/settings.json | sed 's/^/    /' || true
  CHOIX=f
  if [ -t 1 ] && { : </dev/tty; } 2>/dev/null; then
    printf "  [f]usionner (défaut), [g]arder le vôtre, [r]emplacer par celui du kit ? " >/dev/tty
    read -r CHOIX </dev/tty || CHOIX=f
  else
    echo "  (non interactif : fusion par défaut)"
  fi
  case "${CHOIX:-f}" in
    g*|G*) cp "$ANCIEN" .claude/settings.json; echo "  → votre settings.json est gardé (hooks du kit absents)" ;;
    r*|R*) echo "  → settings.json du kit (le vôtre reste dans $SAUVEGARDE/)" ;;
    *)
      if command -v jq >/dev/null; then
        jq -s '.[0] as $k | .[1] as $v | ($k * $v)
          | .permissions = (($k.permissions // {}) * ($v.permissions // {}))
          | reduce ("allow","deny","ask") as $c (.; if (($k.permissions[$c] // null) != null or ($v.permissions[$c] // null) != null)
              then .permissions[$c] = (($k.permissions[$c] // []) + ($v.permissions[$c] // []) | unique) else . end)
          | .hooks = reduce ((($k.hooks // {}) + ($v.hooks // {})) | keys[]) as $e ({};
              .[$e] = (($k.hooks[$e] // []) + ($v.hooks[$e] // []) | unique))' \
          .claude/settings.json "$ANCIEN" > .claude/settings.fusion.json \
          && mv .claude/settings.fusion.json .claude/settings.json \
          && echo "  → fusionné : vos réglages + hooks et permissions du kit"
      else
        echo "  → jq absent : settings.json du kit gardé, fusionnez à la main depuis $SAUVEGARDE/" >&2
      fi ;;
  esac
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
[ -s .gitignore ] && [ -n "$(tail -c1 .gitignore)" ] && echo >> .gitignore
for ligne in .claude/journal/ .mutation/ .worktrees/ .claude/branche-libre .claude/settings.local.json ".claude.sauvegarde-*/"; do
  grep -qxF "$ligne" .gitignore || echo "$ligne" >> .gitignore
done

echo "Kit $VERSION installé. Reste : remplir CLAUDE.md (commandes, mode de test) et adapter .claude/hooks/qualite.sh."
