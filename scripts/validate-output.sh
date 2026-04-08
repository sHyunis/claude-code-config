#!/bin/bash
# PostToolUse hook: validates agent/skill output against validate_prompt frontmatter
# Fires after Task or Skill tool completes

set -euo pipefail

TOOL_NAME="${CLAUDE_TOOL_NAME:-}"
TOOL_INPUT="${CLAUDE_TOOL_INPUT:-}"

if [[ -z "$TOOL_NAME" ]]; then
  exit 0
fi

find_file() {
  local name="$1"
  local type="$2"
  local search_dirs=(
    "${CLAUDE_PROJECT_DIR:-.}/.claude/${type}s"
    "${HOME}/.claude/${type}s"
  )

  for dir in "${search_dirs[@]}"; do
    if [[ "$type" == "agent" ]]; then
      local file="${dir}/${name}.md"
      if [[ -f "$file" ]]; then
        echo "$file"
        return 0
      fi
    elif [[ "$type" == "skill" ]]; then
      local file="${dir}/${name}/SKILL.md"
      if [[ -f "$file" ]]; then
        echo "$file"
        return 0
      fi
      file="${dir}/${name}.md"
      if [[ -f "$file" ]]; then
        echo "$file"
        return 0
      fi
    fi
  done
  return 1
}

extract_validate_prompt() {
  local file="$1"
  local in_frontmatter=false
  local in_validate=false
  local prompt=""

  while IFS= read -r line; do
    if [[ "$line" == "---" ]]; then
      if $in_frontmatter; then
        break
      else
        in_frontmatter=true
        continue
      fi
    fi

    if ! $in_frontmatter; then
      continue
    fi

    if [[ "$line" =~ ^validate_prompt:\ *\|\ *$ ]]; then
      in_validate=true
      continue
    elif [[ "$line" =~ ^validate_prompt:\ *(.+)$ ]]; then
      prompt="${BASH_REMATCH[1]}"
      break
    fi

    if $in_validate; then
      if [[ "$line" =~ ^[a-zA-Z_]+: ]] || [[ "$line" == "---" ]]; then
        break
      fi
      prompt="${prompt}${line}
"
    fi
  done < "$file"

  echo "$prompt"
}

target_name=""
target_type=""

if [[ "$TOOL_NAME" == "Task" ]]; then
  target_name=$(echo "$TOOL_INPUT" | jq -r '.subagent_type // empty' 2>/dev/null || true)
  target_type="agent"
elif [[ "$TOOL_NAME" == "Skill" ]]; then
  target_name=$(echo "$TOOL_INPUT" | jq -r '.skill // empty' 2>/dev/null || true)
  target_type="skill"
fi

if [[ -z "$target_name" || -z "$target_type" ]]; then
  exit 0
fi

target_file=$(find_file "$target_name" "$target_type" 2>/dev/null || true)

if [[ -z "$target_file" ]]; then
  exit 0
fi

validate_prompt=$(extract_validate_prompt "$target_file")

if [[ -z "$validate_prompt" ]]; then
  exit 0
fi

cat <<EOF
{"additionalContext": "VALIDATION REQUIRED: Before proceeding, validate the ${target_type} output against these criteria:\n${validate_prompt}\nIf the output does not meet these criteria, re-run the ${target_type} with corrections."}
EOF
