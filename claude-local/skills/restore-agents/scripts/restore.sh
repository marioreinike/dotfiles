#!/usr/bin/env bash
# Resume every agent in ~/.claude/restore-agents/manifest.tsv inside tmux.
# Pane session:win.pane exists and is idle at a shell -> send the command there.
# Pane already runs something else -> skipped. Pane missing -> created.
# Usage: restore.sh [--dry-run] [--skip session:window]...
set -u
M="$HOME/.claude/restore-agents/manifest.tsv"
DRY=0; SKIP=()
while [ $# -gt 0 ]; do
  case "$1" in --dry-run) DRY=1 ;; --skip) shift; SKIP+=("$1") ;; esac; shift
done

tail -n +2 "$M" | while IFS=$'\t' read -r s w p cwd sid flags title; do
  [ -z "$s" ] && continue
  skip=0; for k in "${SKIP[@]:-}"; do [ "$k" = "$s:$w" ] && skip=1; done
  [ "$skip" = 1 ] && { echo "skip $s:$w.$p"; continue; }
  cmd="cd '$cwd' && claude $flags --resume $sid"
  t="$s:$w.$p"
  if tmux display -p -t "$t" '#{pane_current_command}' >/dev/null 2>&1; then
    cur=$(tmux display -p -t "$t" '#{pane_current_command}')
    case "$cur" in zsh|bash|sh|fish) ;; *) echo "busy ($cur) $t"; continue ;; esac
  elif ! tmux has-session -t "$s" 2>/dev/null; then
    [ "$DRY" = 1 ] || tmux new-session -d -s "$s" -c "$cwd"
  elif ! tmux list-windows -t "$s" -F '#{window_index}' | grep -qx "$w"; then
    [ "$DRY" = 1 ] || tmux new-window -t "$s:$w" -c "$cwd"
  else
    [ "$DRY" = 1 ] || { tmux split-window -t "$s:$w" -c "$cwd"; tmux select-layout -t "$s:$w" tiled; t=$(tmux display -p -t "$s:$w" '#{pane_id}'); }
  fi
  if [ "$DRY" = 1 ]; then echo "+ $t  $cmd"; else tmux send-keys -t "$t" "$cmd" Enter; echo "ok $t  $title"; fi
done
