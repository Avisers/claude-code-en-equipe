#!/usr/bin/env bash
# lancer.sh <dossier du projet> <nom du run> <prompt> [session à reprendre] [max-turns]
# Lance une session Claude Code headless avec les seuls réglages du projet (le kit), sans MCP.
# Journal complet : $BANC/logs/<nom>.jsonl ; résumé : $BANC/logs/<nom>.txt
set -uo pipefail
DIR=$1; NOM=$2; PROMPT=$3; REPRISE=${4:-}; TOURS=${5:-60}
BANC=${BANC:-${TMPDIR:-/tmp}/banc-kit}
LOGS=${BANC%/}/logs
mkdir -p "$LOGS"
cd "$DIR" || exit 1
SOURCES="project,local"
args=(-p "$PROMPT" --setting-sources "$SOURCES" --strict-mcp-config --model sonnet
      --permission-mode acceptEdits --max-turns "$TOURS"
      --output-format stream-json --verbose
      --allowedTools "Bash(vendor/bin/phpunit:*)" "Bash(php:*)" "Bash(git:*)" "Bash(cp:*)" "Bash(cmp:*)"
                     "Bash(rm .mutation/:*)" "Bash(find .mutation:*)" "Bash(ls:*)" "Bash(cat:*)" "Bash(mkdir:*)" "Agent" "Read" "Grep" "Glob" "Edit" "Write")
[ -n "$REPRISE" ] && args+=(--resume "$REPRISE")
claude "${args[@]}" > "$LOGS/$NOM.jsonl" 2> "$LOGS/$NOM.err"
code=$?
{
  echo "code=$code"
  jq -r 'select(.type=="result") | "session=\(.session_id)\nturns=\(.num_turns)\ncost_usd=\(.total_cost_usd)\nsubtype=\(.subtype)"' "$LOGS/$NOM.jsonl"
  echo "--- outils"
  jq -r 'select(.type=="assistant") | .message.content[]? | select(.type=="tool_use") | "\(.name) \(.input.command // .input.file_path // .input.subagent_type // .input.skill // "")"' "$LOGS/$NOM.jsonl" | cut -c1-200
  echo "--- refus"
  jq -r 'select(.type=="user") | .message.content[]? | select(.type=="tool_result" and .is_error==true) | (.content|tostring)' "$LOGS/$NOM.jsonl" | cut -c1-200
  echo "--- réponse finale"
  jq -r 'select(.type=="result") | .result' "$LOGS/$NOM.jsonl"
} > "$LOGS/$NOM.txt"
echo "$NOM terminé (code $code)"
