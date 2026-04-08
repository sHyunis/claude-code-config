#!/bin/bash
# PreToolUse hook: warns when Edit/Write is used during plan mode
# Helps enforce planning-first workflow

TOOL_NAME="${CLAUDE_TOOL_NAME:-}"
TOOL_INPUT="${CLAUDE_TOOL_INPUT:-}"

if [[ -z "$TOOL_NAME" ]]; then
  exit 0
fi

STATE_FILE="${CLAUDE_PROJECT_DIR:-.}/.dev/state.local.json"

if [[ ! -f "$STATE_FILE" ]]; then
  exit 0
fi

SESSION_ID="${CLAUDE_SESSION_ID:-}"
if [[ -z "$SESSION_ID" ]]; then
  exit 0
fi

HAS_EXECUTE=$(jq -r --arg sid "$SESSION_ID" '.sessions[$sid].execute // empty' "$STATE_FILE" 2>/dev/null || true)

if [[ -n "$HAS_EXECUTE" ]]; then
  exit 0
fi

FILE_PATH=$(echo "$TOOL_INPUT" | jq -r '.file_path // empty' 2>/dev/null || true)

if [[ -z "$FILE_PATH" ]]; then
  exit 0
fi

if [[ "$FILE_PATH" == *".dev/"* ]] || [[ "$FILE_PATH" == *".dev/specs/"* ]]; then
  exit 0
fi

cat <<EOF
{"additionalContext": "PLAN MODE: 현재 계획 수립 단계입니다. 코드 수정보다는 계획을 먼저 완성해주세요. .dev/ 디렉토리 내 파일만 수정 가능합니다."}
EOF
