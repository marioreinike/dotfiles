---
name: restore-agents
description: Snapshot all running Claude Code agents (tmux pane, cwd, session id, model/effort/permission flags) before a reboot, and resume them all in their panes afterwards. Use when the user says they will restart/reboot the computer and wants agents saved, or after a reboot asks to revive/relaunch/restore the claudes. Keywords - reboot, reiniciar, reiniciar computador, revivir agentes, restaurar claudes, resume agents, guardar panes, session ids.
---

# restore-agents

Two phases. State lives in `~/.claude/restore-agents/manifest.tsv` (outside any repo, it is point-in-time state).

## Before reboot: snapshot

```bash
python3 ~/.claude/skills/restore-agents/scripts/snapshot.py
```

Walks `ps` for `claude` processes attached to tmux panes and writes one row per agent: session, window, pane, cwd, session id, flags, title. Session id comes from `/tmp/claude-agent-states/<id>` (tty mapping written by `claude-state-hook`), else the `--resume` arg, else the newest transcript whose aiTitle matches the pane title. Exits non-zero if any id is `UNKNOWN`; fix it by hand in the TSV.

Then print the table to the user with FULL session ids (never truncate). If the user says they killed some agents, re-run snapshot (it only lists live ones) instead of hand-editing.

Notes baked into the snapshot:
- `-w <worktree>`, `--name` and the initial prompt are dropped; `--resume` brings the conversation back and the cwd is already the worktree.
- This session's own pane is included; skip it when restoring with `--skip session:window`.
- Plain shell panes are not agents and are ignored.

## After reboot: restore

User recreates the tmux panes first (tmux-resurrect/continuum or by hand), or lets the script create missing ones.

```bash
~/.claude/skills/restore-agents/scripts/restore.sh --dry-run        # preview
~/.claude/skills/restore-agents/scripts/restore.sh --skip main:8    # skip the pane you are running in
```

Per row: pane exists and sits at a shell -> `send-keys` `cd <cwd> && claude <flags> --resume <id>`; pane busy -> skipped; pane missing -> session/window/split created. Verify ~8s later: `tmux list-panes -a -F '#{session_name}:#{window_index}.#{pane_index} #{pane_current_command}'` should show claude version strings, and `tmux capture-pane -p -t <pane>` shows the prompt. A `Context: 0` footer after resume can mean the transcript resumed empty; warn the user.

## Menu bar check

After restore, the SwiftBar agent list reads `@agent_state` pane options set by `SessionStart` hooks. If agents do not show up, run the plugin with a clean env: `env -i HOME=$HOME PATH=/usr/bin:/bin /bin/bash ~/.config/swiftbar/claude-agents.2s.sh`. Known cause (fixed): SwiftBar has no UTF-8 locale, so tmux replaced the tab separators in `-F` output with `_`; the plugin must call `tmux -u`.
