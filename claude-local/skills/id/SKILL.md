---
name: id
description: Print this agent's own id (`@window.%pane`) and copy it to the clipboard, so Mario can paste it into another agent that must message this one. Use when the user types /id or asks for this agent's id.
disable-model-invocation: true
---

Run this single command and report its output:

```bash
id=$(tmux display-message -p -t "$TMUX_PANE" '#{window_id}.#{pane_id}') && printf '%s' "$id" | pbcopy && echo "$id"
```

Reply with the id in a code block, one line saying it is copied to the clipboard, and this session's name (the one `ListAgents` shows as "This session is ..."). Nothing else.

If `$TMUX_PANE` is empty (not inside tmux), say so and stop.
