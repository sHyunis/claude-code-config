#!/bin/bash
# UserPromptSubmit hook: /specify 또는 /execute 입력 시 워크플로우 상태 초기화
# .dev/state.local.json에 세션 상태를 기록

set -euo pipefail

USER_PROMPT="${CLAUDE_USER_PROMPT:-}"

if [[ -z "$USER_PROMPT" ]]; then
  exit 0
fi

PROJECT_DIR="${CLAUDE_PROJECT_DIR:-.}"
STATE_DIR="${PROJECT_DIR}/.dev"
STATE_FILE="${STATE_DIR}/state.local.json"
SESSION_ID="${CLAUDE_SESSION_ID:-unknown}"

is_specify=$(echo "$USER_PROMPT" | grep -ci '/specify' || true)
is_execute=$(echo "$USER_PROMPT" | grep -ci '/execute' || true)

if [[ "$is_specify" -eq 0 && "$is_execute" -eq 0 ]]; then
  exit 0
fi

mkdir -p "$STATE_DIR"

if [[ ! -f "$STATE_FILE" ]]; then
  echo '{"sessions":{}}' > "$STATE_FILE"
fi

EXISTING=$(jq -r --arg sid "$SESSION_ID" '.sessions[$sid].phase // empty' "$STATE_FILE" 2>/dev/null || true)
if [[ -n "$EXISTING" ]]; then
  exit 0
fi

TIMESTAMP=$(date -u +"%Y-%m-%dT%H:%M:%SZ")

if [[ "$is_specify" -gt 0 ]]; then
  PHASE="specify_interview"
elif [[ "$is_execute" -gt 0 ]]; then
  PHASE="executing"
fi

TMPFILE=$(mktemp)
jq --arg sid "$SESSION_ID" \
   --arg phase "$PHASE" \
   --arg ts "$TIMESTAMP" \
   '.sessions[$sid] = {
     "phase": $phase,
     "created_at": $ts,
     "iteration": 0,
     "max_iterations": 20
   }' "$STATE_FILE" > "$TMPFILE" && mv "$TMPFILE" "$STATE_FILE"

exit 0
