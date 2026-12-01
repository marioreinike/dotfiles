#!/bin/bash
input=$(cat)
MODEL=$(echo "$input" | jq -r '.model.display_name // "unknown"')
EFFORT=$(echo "$input" | jq -r '.effort.level // empty')
DIR=$(echo "$input" | jq -r '.workspace.current_dir // .cwd // ""')
USED=$(echo "$input" | jq -r '
  .context_window.current_usage as $u |
  if $u == null then 0
  else (($u.input_tokens // 0) + ($u.cache_creation_input_tokens // 0) + ($u.cache_read_input_tokens // 0))
  end
')
TOTAL=$(echo "$input" | jq -r '.context_window.context_window_size // 0')
fmt_tokens() {
  local t=$1
  if [ "$t" -ge 1000000 ]; then
    printf "%.1fM" "$(echo "scale=1; $t / 1000000" | bc)"
  elif [ "$t" -ge 1000 ]; then
    printf "%.0fK" "$(echo "scale=0; $t / 1000" | bc)"
  else
    echo "$t"
  fi
}
PCT=$(echo "$input" | jq -r '.context_window.used_percentage // 0' | cut -d. -f1)
case "$DIR" in
  "$HOME") DISPLAY_DIR="~" ;;
  "$HOME"/*) DISPLAY_DIR="~${DIR#$HOME}" ;;
  *) DISPLAY_DIR="$DIR" ;;
esac
BRANCH=""
if [ -n "$DIR" ]; then
  BRANCH=$(git -C "$DIR" --no-optional-locks branch --show-current 2>/dev/null)
  if [ -z "$BRANCH" ]; then
    SHA=$(git -C "$DIR" --no-optional-locks rev-parse --short HEAD 2>/dev/null)
    [ -n "$SHA" ] && BRANCH="detached@$SHA"
  fi
fi
BRANCH_LABEL=""
[ -n "$BRANCH" ] && BRANCH_LABEL="  $BRANCH"
if [ -n "$EFFORT" ]; then
  MODEL_LABEL="$MODEL · $EFFORT"
else
  MODEL_LABEL="$MODEL"
fi
TEXT="📁 ${DISPLAY_DIR}${BRANCH_LABEL} [$MODEL_LABEL] Context: $(fmt_tokens "$USED") / $(fmt_tokens "$TOTAL") (${PCT}%)"
if [ "$USED" -ge 650000 ]; then
  echo -e "\033[31m${TEXT}\033[0m"
elif [ "$USED" -ge 500000 ]; then
  echo -e "\033[33m${TEXT}\033[0m"
elif [ "$USED" -ge 250000 ]; then
  echo -e "\033[32m${TEXT}\033[0m"
else
  echo "$TEXT"
fi
