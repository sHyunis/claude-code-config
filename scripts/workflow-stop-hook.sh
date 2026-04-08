#!/bin/bash
# Stop hook: /specify → /execute 파이프라인 자동 전환
# Claude가 멈추려 할 때 다음 단계로 자동 진행

set -euo pipefail

PROJECT_DIR="${CLAUDE_PROJECT_DIR:-.}"
STATE_FILE="${PROJECT_DIR}/.dev/state.local.json"
SESSION_ID="${CLAUDE_SESSION_ID:-unknown}"

if [[ ! -f "$STATE_FILE" ]]; then
  exit 0
fi

PHASE=$(jq -r --arg sid "$SESSION_ID" '.sessions[$sid].phase // empty' "$STATE_FILE" 2>/dev/null || true)
ITERATION=$(jq -r --arg sid "$SESSION_ID" '.sessions[$sid].iteration // 0' "$STATE_FILE" 2>/dev/null || true)
MAX_ITER=$(jq -r --arg sid "$SESSION_ID" '.sessions[$sid].max_iterations // 20' "$STATE_FILE" 2>/dev/null || true)

if [[ -z "$PHASE" || "$PHASE" == "done" ]]; then
  exit 0
fi

if [[ "$ITERATION" -ge "$MAX_ITER" ]]; then
  TMPFILE=$(mktemp)
  jq --arg sid "$SESSION_ID" '.sessions[$sid].phase = "done"' "$STATE_FILE" > "$TMPFILE" && mv "$TMPFILE" "$STATE_FILE"
  exit 0
fi

increment_iteration() {
  TMPFILE=$(mktemp)
  jq --arg sid "$SESSION_ID" '.sessions[$sid].iteration += 1' "$STATE_FILE" > "$TMPFILE" && mv "$TMPFILE" "$STATE_FILE"
}

set_phase() {
  TMPFILE=$(mktemp)
  jq --arg sid "$SESSION_ID" --arg phase "$1" '.sessions[$sid].phase = $phase' "$STATE_FILE" > "$TMPFILE" && mv "$TMPFILE" "$STATE_FILE"
}

cleanup_session() {
  TMPFILE=$(mktemp)
  jq --arg sid "$SESSION_ID" 'del(.sessions[$sid])' "$STATE_FILE" > "$TMPFILE" && mv "$TMPFILE" "$STATE_FILE"
}

case "$PHASE" in
  "specify_interview")
    PLAN_DIR=$(find "${PROJECT_DIR}/.dev/specs" -name "DRAFT.md" -o -name "PLAN.md" 2>/dev/null | head -1 || true)

    if [[ -n "$PLAN_DIR" && "$PLAN_DIR" == *"PLAN.md" ]]; then
      set_phase "executing"
      increment_iteration
      cat <<'EOF'
{"decision":"block","reason":"워크플로우 자동 전환: 계획서가 완성되었습니다. /execute를 실행하여 구현을 시작합니다.\n\nSkill('execute')를 호출하세요."}
EOF
      exit 0
    fi

    if [[ -n "$PLAN_DIR" && "$PLAN_DIR" == *"DRAFT.md" ]]; then
      set_phase "specify_plan"
      increment_iteration
      cat <<'EOF'
{"decision":"block","reason":"워크플로우 자동 전환: 인터뷰 초안이 작성되었습니다. 이제 계획서를 생성하세요.\n\n사용자에게 '계획으로 만들까요?'라고 물어보세요."}
EOF
      exit 0
    fi

    exit 0
    ;;

  "specify_plan")
    PLAN_FILE=$(find "${PROJECT_DIR}/.dev/specs" -name "PLAN.md" 2>/dev/null | head -1 || true)

    if [[ -n "$PLAN_FILE" ]]; then
      set_phase "executing"
      increment_iteration
      cat <<'EOF'
{"decision":"block","reason":"워크플로우 자동 전환: 계획서가 승인되었습니다. /execute를 실행하여 구현을 시작합니다.\n\nSkill('execute')를 호출하세요."}
EOF
      exit 0
    fi

    increment_iteration
    cat <<'EOF'
{"decision":"block","reason":"계획서(PLAN.md)가 아직 생성되지 않았습니다. 계획 생성을 계속 진행하세요."}
EOF
    exit 0
    ;;

  "executing")
    PLAN_FILE=$(find "${PROJECT_DIR}/.dev/specs" -name "PLAN.md" 2>/dev/null | head -1 || true)

    if [[ -n "$PLAN_FILE" ]]; then
      UNCHECKED=$(grep -c '^\s*- \[ \]' "$PLAN_FILE" 2>/dev/null || true)
      UNCOMMITTED=$(cd "$PROJECT_DIR" && git status --porcelain 2>/dev/null | wc -l | tr -d ' ' || echo "0")

      if [[ "$UNCHECKED" -eq 0 && "$UNCOMMITTED" -eq 0 ]]; then
        cleanup_session
        exit 0
      fi

      increment_iteration

      REASON="구현이 아직 완료되지 않았습니다."
      if [[ "$UNCHECKED" -gt 0 ]]; then
        REASON="${REASON} 미완료 TODO: ${UNCHECKED}개."
      fi
      if [[ "$UNCOMMITTED" -gt 0 ]]; then
        REASON="${REASON} 커밋되지 않은 변경: ${UNCOMMITTED}개 파일."
      fi

      cat <<EOF
{"decision":"block","reason":"${REASON} 계속 진행하세요."}
EOF
      exit 0
    fi

    cleanup_session
    exit 0
    ;;

  *)
    exit 0
    ;;
esac
