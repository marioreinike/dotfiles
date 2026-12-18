# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Purpose

This repo is Mario's personal dotfiles/setup repository. It stores all computer configurations and Claude Code configurations as a single source of truth. When Mario asks to update a configuration, the workflow is:

1. **Read** the current config from the live location on the computer
2. **Modify** the config as requested (on the computer if instructed, or just in the repo)
3. **Update** the corresponding file in this repo
4. **Commit** the change with a short, precise message

## Repo Structure

```
.claude/          → Project-level: sync skills and repo permissions (NOT backed up configs)
claude-local/     → Mirror of ~/.claude/ (backup for restoring on a new computer)
git/              → Git config (~/.gitconfig, includes delta diff config), global gitignore (~/.config/git/ignore) and `git aic` AI-commit script (~/.local/bin/git-aic)
lazygit/          → Lazygit config (~/.config/lazygit/config.yml)
zsh/              → Zsh shell config (~/.zshrc) and Powerlevel10k theme (~/.p10k.zsh)
atuin/            → Atuin shell history config (~/.config/atuin/config.toml)
gh/               → GitHub CLI config (~/.config/gh/config.yml)
zed/              → Zed editor settings and keymap (~/.config/zed/)
1password/        → 1Password SSH agent config (~/.config/1Password/ssh/agent.toml)
nvim/             → Neovim config with NvChad (~/.config/nvim/lua/ and .stylua.toml)
tmux/             → Tmux terminal multiplexer config (~/.config/tmux/)
nano/             → Nano editor config (~/.nanorc)
agent-monitor/    → Claude Code agent dashboard and notification scripts (~/.local/bin/) and SwiftBar menu bar plugin
applock/          → Port-lease manager so competing agents don't collide running apps (~/.local/bin/applock)
```

## File-to-System Mapping

| Repo file | Live location |
|---|---|
| `git/gitconfig` | `~/.gitconfig` |
| `git/gitignore_global` | `~/.config/git/ignore` |
| `git/hooks/pre-push` | `~/.config/git/hooks/pre-push` (global hooks dir, set via `core.hooksPath`) |
| `git/git-aic` | `~/.local/bin/git-aic` (`git aic`: commit with a message written by `claude -p` via the `commit-style` skill) |
| `lazygit/config.yml` | `~/.config/lazygit/config.yml` |
| `zsh/zshrc` | `~/.zshrc` |
| `zsh/p10k.zsh` | `~/.p10k.zsh` |
| `atuin/config.toml` | `~/.config/atuin/config.toml` |
| `gh/config.yml` | `~/.config/gh/config.yml` |
| `zed/settings.json` | `~/.config/zed/settings.json` |
| `zed/keymap.json` | `~/.config/zed/keymap.json` |
| `1password/ssh-agent.toml` | `~/.config/1Password/ssh/agent.toml` |
| `nvim/lua/*` | `~/.config/nvim/lua/*` |
| `nvim/.stylua.toml` | `~/.config/nvim/.stylua.toml` |
| `nano/nanorc` | `~/.nanorc` |
| `nano/typescript.nanorc` | `~/.nano/typescript.nanorc` |
| `tmux/tmux.conf` | `~/.config/tmux/tmux.conf` |
| `tmux/tmux-cheatsheet` | `~/.config/tmux/tmux-cheatsheet` |
| `tmux/tmux-pane-manager.sh` | `~/.config/tmux/tmux-pane-manager.sh` |
| `tmux/tmux-stat.sh` | `~/.config/tmux/tmux-stat.sh` (fixed-width CPU/RAM for status-right) |
| `agent-monitor/claude-dashboard` | `~/.local/bin/claude-dashboard` |
| `agent-monitor/claude-state-hook` | `~/.local/bin/claude-state-hook` (state for the dashboard and the tmux window-tab icon, see "Agent State Icons") |
| `agent-monitor/agent-notify` | `~/.local/bin/agent-notify` (Stop/PermissionRequest hook: macOS notification via `terminal-notifier` with a message preview; skipped while you are looking at the agent's pane) |
| `agent-monitor/agent-focus` | `~/.local/bin/agent-focus` (notification and menu bar click handler: jumps the tmux client to the agent's pane and brings iTerm2 to the front) |
| `agent-monitor/claude-menubar` | `~/.config/swiftbar/claude-agents.2s.sh` (SwiftBar plugin, see "Agent Menu Bar"; the `.2s.` in the name is its refresh interval) |
| `applock/applock` | `~/.local/bin/applock` |
| `applock/services.example.json` | (seeds `~/.applock/services.json` on first use; runtime state under `~/.applock/` is NOT tracked) |
| `claude-local/CLAUDE.md` | `~/.claude/CLAUDE.md` |
| `claude-local/settings.json` | `~/.claude/settings.json` |
| `claude-local/plugins/config.json` | `~/.claude/plugins/config.json` |
| `claude-local/plugins/installed_plugins.json` | `~/.claude/plugins/installed_plugins.json` |
| `claude-local/plugins/known_marketplaces.json` | `~/.claude/plugins/known_marketplaces.json` |
| `claude-local/skills/*/` (whole dir: SKILL.md + bundled scripts/config) | `~/.claude/skills/*/` |
| `claude-local/agents/*.md` | `~/.claude/agents/*.md` (user-level custom subagents) |
| `claude-local/statusline.sh` | `~/.claude/statusline.sh` |
| `claude-local/mcp-servers.json` | `~/.claude.json` (mcpServers key only) |

## Commit Conventions

- Keep commits atomic: group related changes logically
- Messages should be short and precise (e.g., "add lazygit alias to zshrc", "update delta side-by-side config")

## Security

- **Never commit secrets** (API tokens, passwords, keys)
- The `zsh/zshrc` file has `CLAUDE_API_TOKEN` and `NPM_TASKFORCESH_TOKEN` redacted with `# REDACTED - set this manually`
- The `claude-local/mcp-servers.json` file has the Datadog API keys and the Metabase password redacted with `# REDACTED - set this manually`
- If adding new env vars with secrets to zshrc or MCP configs, always redact them in the repo copy

## Oh My Zsh Details

- Framework: Oh My Zsh at `~/.oh-my-zsh`
- Theme: `powerlevel10k/powerlevel10k` (custom theme)
- Plugins: `git`, `zsh-autosuggestions`, `zsh-syntax-highlighting` (last two are custom plugins)

## Git Diff Tools (delta + lazygit)

Two linked tools handle git diffs; their configs live in two different files:

- **delta** — the diff pager. Configured entirely in `~/.gitconfig` (tracked at `git/gitconfig`), NOT in a delta-specific file. Relevant sections: `[core] pager`, `[interactive] diffFilter`, `[delta]`, and the named feature blocks `[delta "default"]` (side-by-side, line numbers, navigate — used for normal `git diff`) and `[delta "lazygit"]` (a compact, non-side-by-side variant).
- **lazygit** — the TUI. Config at `~/.config/lazygit/config.yml` (tracked at `lazygit/config.yml`). On Linux that's lazygit's default location; on macOS lazygit defaults to `~/Library/Application Support/lazygit/`, so `zsh/zshrc` exports `XDG_CONFIG_HOME="$HOME/.config"` to point lazygit (and other XDG-aware tools) at `~/.config` on every OS. It only sets its pager to `delta --paging=never --features lazygit`, which pulls in the `[delta "lazygit"]` feature block from gitconfig.

So delta's appearance inside lazygit is controlled by the `[delta "lazygit"]` section in `git/gitconfig`, not by the lazygit config. Lazygit's `state.yml` (sibling of `config.yml`) is runtime state and is intentionally NOT tracked.

## Agent Notifications (agent-notify)

Claude Code's `Stop` and `PermissionRequest` hooks run `~/.local/bin/agent-notify claude`, which sends a macOS notification through `terminal-notifier`: "terminó" with a preview of the last message (sound `Morse`), or "espera permiso" / "te hace una pregunta" with the tool call or question (sound `Sosumi`). Nothing is sent while iTerm2 is frontmost and the agent's pane is the active one. Clicking a notification runs `agent-focus`, which jumps the tmux client to the agent's pane. `agent-notify` tags the agent's pane with the tmux option `@agent_notify`, and tmux's `pane-focus-in` and `client-focus-in` hooks (in `tmux.conf`, with `focus-events on`) retract the notification when you enter that pane or bring iTerm2 to the front while it is the active pane. tmux itself makes no sounds (`activity-action none`, `monitor-bell off`).

Setup on a new computer:
1. `brew install terminal-notifier`
2. Run `terminal-notifier -title test -message test` once so macOS registers the app, then allow it under System Settings → Notifications → terminal-notifier (Banners or Alerts, sound on).
3. Focus modes block it (including its sound). Add terminal-notifier to Allowed Notifications → Apps in each Focus that should still show agent notifications.

## Agent State Icons (tmux window tabs)

`claude-state-hook` runs on Claude Code's `SessionStart`, `UserPromptSubmit`, `PreToolUse`, `PostToolUse`, `PermissionRequest`, `Stop`, `Notification` and `SessionEnd` hooks. Besides the state file read by `claude-dashboard`, it sets the pane option `@agent_state` (`idle` | `thinking` | `waiting`) on the agent's pane. `window-status-format` and `window-status-current-format` in `tmux.conf` join the values of all panes in a window with `#{P:...}` and show one icon on the tab, ordered by how much the agent needs you: waiting 󰀩 (amber, asked a question or wants a permission) > unread 󰗠 (pink, "por revisar": finished with output you have not seen) > thinking 󰚩 (cyan, working on its own) > idle 󱙺 (purple, finished and seen). "Unread" reuses the `@agent_notify` pane tag from agent-notify: it is set when the agent finishes while you are not looking at its pane and cleared when you enter the pane. `prefix + u` toggles a sticky manual unread mark (`@agent_notify=manual`) on the current agent pane, for answers you read but cannot act on yet: the focus hooks skip it, and `claude-state-hook` clears it on the next `UserPromptSubmit` (or `SessionEnd`). A window with no agent keeps the normal activity dot. The option is cleared on `SessionEnd`, and a zsh `precmd` hook in `zshrc` clears it whenever the shell prompt comes back, so a crashed agent leaves no stale icon. Known gaps: interrupting with Esc fires no `Stop`, so the tab shows "thinking" until the next prompt.

## Agent Menu Bar (SwiftBar)

`claude-menubar` is a SwiftBar plugin, rerun every 2 seconds, that reads the same pane options as the tmux tabs (`@agent_state`, `@agent_state_since`, `@agent_notify`) with one `tmux list-panes -a`. It is deliberately not a streamable plugin: SwiftBar hides a streamable item for an instant on every update, and macOS then moves it to the end of the menu bar. The menu bar title shows icon and count, in the menu bar's own text color, for each of waiting 󰀩, unread 󰗠 and thinking 󰚩 that has agents (idle is left out, it needs nothing from you); when none of those has agents it shows a grey 󱙺 without a count rather than hiding, since a hidden item loses its menu bar position. ANSI colors in the title render as broken blocks in SwiftBar. The menu lists agents in four groups (Esperando, Por revisar, Trabajando, Idle) with window, Claude's pane title and time since the last state change; clicking one runs `agent-focus`. Only agents inside tmux are listed.

`CMD+OPTION+A` (`HOTKEY` in the script) opens the menu from any app, and pressing it again closes it; arrows and Enter pick an agent. SwiftBar pauses its own hotkeys while a menu is open, so closing relies on the no-op "Cerrar" row, which carries the same `shortcut=` as the title: do not remove it. Group headers are colored with ANSI 256-color codes (`ansi=true`) instead of `color=`, because SwiftBar makes every row with `color=` selectable and the arrow keys would stop on it.

Setup on a new computer:
1. `brew install --cask swiftbar`
2. `defaults write com.ameba.SwiftBar PluginDirectory -string "$HOME/.config/swiftbar"` (the folder must hold only plugins), then copy the plugin there as `claude-agents.2s.sh` (executable).
3. Install SF Mono (agent rows use `SFMono-Regular`): `cp /System/Applications/Utilities/Terminal.app/Contents/Resources/Fonts/SF-Mono-Regular.otf ~/Library/Fonts/`
4. Open SwiftBar and enable "Launch at Login" in its preferences.

## Key Shell Aliases

- `lg` → lazygit, `lgs` → lazygit with delta side-by-side
- `lt` → `ls -lht`
- `py` → python3, `tf` → terraform
- `cdwt <branch>` → navigate to git worktree by branch name
- `plan [file.md]` → live preview of the latest Claude Code plan (or the given file) with `leaf` (`brew install leaf-markdown-viewer`, not the unrelated `leaf` formula)
- `git aic` → `git commit` with a Claude-written message (`-a`, `-y` skip editor, `--amend`, `-p` print only; `GIT_AIC_MODEL` overrides the default `sonnet`)
- Git: `pl`=pull, `ps`=push, `cm`=commit -m, `s`=status, `ch`=checkout, `l`=log --oneline

## Claude Code Skills and Commands

**Project skills** (in `.claude/commands/`, for this repo only):
- `/push` — Read live configs from the computer and update this repo
- `/pull` — Pull from origin, then restore configs from this repo to the computer

**User-level skills** (backed up in `claude-local/skills/`, synced to `~/.claude/skills/`):
- `/tmux` — Inspect tmux environment: list panes, read output, send commands, create panes/windows/sessions
- `/vambe-dbs` — Query Vambe's databases directly (postgres-vambe-prod, postgres-vambe-dev, mongo-vambe, mongo-apollo). Auto-invokes when a question could be answered with real data instead of code; no permission gate — goes straight to the right DB when confident, only asks when unsure which DB or whether to query at all.
- `/dispatch` — Workspace dispatcher for git worktrees. Reports workspace status (free vs. unfinished/unmerged) and prepares new features: finds a free workspace, forks branches across the touched repos, and launches a Claude session in a fresh tmux session `wsN-<feature>`. Bundles `scripts/ws-scan.sh` + `repos.conf` (alias→repo→base map).
- `/repo-status` — Per-workspace freeness snapshot across all dispatch workspaces: for each workspace, lists every repo alias in it with branch/base/ahead/behind/tree-cleanliness columns. Wraps dispatch's `ws-scan.sh`/`repos.conf` directly (`scripts/repo-status.sh`), so it stays in sync automatically.
- `/applock` — Lease a `(service, port)` before running an app for local testing, so competing agents never bind the same port. Atomic flock acquire + heartbeat renewal + TTL reclaim; waits when the port is busy; auto-releases on exit. Backed by the `~/.local/bin/applock` CLI (tracked at `applock/applock`); ports dictionary at `~/.applock/services.json`.
- `/aws` — AWS CLI usage rules: every `aws` command must run with `AWS_PROFILE=mfa` (default profile lacks the MFA session and gets denied). On an expired token, auto-refreshes it via `(cd ~/REPOS/infra && source .envrc && make aws)` in a subshell (1Password mints the OTP; may pop a Touch ID prompt), then retries. Read-only vs. mutating call etiquette included.
- `/ui-preview` — Fast visual check of turborepo-frontend components without running Next.js. Copies a Vite harness (`harness/`) into `apps/<app>/.ui-preview/` (git-excluded via `info/exclude`, works in worktrees), mounts a component with mercur's real Tailwind/theme/i18n providers, mocks the API at the axios layer via per-scenario fixtures (hook-level module mocks via `mocks.json`), screenshots each state with headless Chrome (`scripts/shoot.mjs`) into labelled contact sheets the agent reads. `scripts/context.mjs` pre-digests a branch (components, hooks resolved to fixture keys, changed i18n keys per locale, ⚠ terminology / unthemed-color flags) so the agent skips exploration. `scripts/upload-pr.sh` posts screenshots to an existing PR (images on hidden ref `refs/ui-previews/pr-<N>`); also attaches to an existing ClickUp task/artifact — never creates one just for screenshots.
- `/restore-agents` — Reboot survival for Claude agents. `scripts/snapshot.py` writes `~/.claude/restore-agents/manifest.tsv` (tmux session/window/pane, cwd, full session id, model/effort/permission flags, title) from live `ps` + `/tmp/claude-agent-states`; `scripts/restore.sh [--dry-run] [--skip session:window]` resumes each with `claude <flags> --resume <id>` in its pane (reuses existing shell panes, creates missing ones, skips busy ones). Manifest is runtime state, NOT tracked.
- `/id` — Prints this agent's own id (`@window.%pane`, the form `ListAgents` shows) and copies it to the clipboard, to paste into another agent that must message this one. Same value as tmux `prefix + e`, but typed from inside the session. User-invoked only.
- `/bullboard` — Read-only queries of Vambe prod BullMQ queues via the Bull Board HTTP API (6 instances: vambe, ads, corps, apollo, vibe-flow, salesforce-bridge). Bundles `scripts/bb`: GET-only, basic-auth creds fetched from 1Password once and cached as a curl config (dir 0700/file 0600, 60 min TTL) so Touch ID isn't prompted per call; job payload values hidden unless `--data`. `bb where` greps the local owning repo live for a queue's definition/processor/producer. Deliberately keeps NO static list of queue names (use `bb names`/`bb queues`). Never sends retry/clean/delete/concurrency PUT.

**User-level agents** (backed up in `claude-local/agents/`, synced to `~/.claude/agents/`):
- `ui-verifier` — Background subagent (Sonnet, medium effort — benchmarked: same findings as high at ~45% of the tokens; low misses some) that preloads the `ui-preview` skill: given a frontend checkout/worktree, base branch, targets and upload mode (auto|none|final), it writes scenarios, screenshots all relevant states, inspects them and returns a verdict with defects (severity, screenshot path, likely `file:line` cause, fix). Never edits product code, never runs typecheck/lint/build/test.
- `pr-reviewer` — Background subagent (Opus, high effort) for correctness review of an existing PR. Given a repo checkout/worktree and PR number, it uses that repo's `.claude/commands/review-pr.md` (backend, turborepo-frontend, infra) as evaluation instructions, falling back to a generic review when absent. Read-only: never posts comments, never checks out branches in the checkout (fetches `pull/<n>/head`), never runs typecheck/lint/build/test. Returns verdict, issues, and ready-to-post inline comment bodies for the caller to post after approval.

When Mario asks to create global skills, save them to both `~/.claude/skills/<name>/SKILL.md` and `claude-local/skills/<name>/SKILL.md`.

## MCP Servers (Global)

Global MCP servers are configured in `~/.claude.json` (mcpServers key). The full `~/.claude.json` is NOT tracked (too large/ephemeral), but the `mcpServers` portion is backed up in `claude-local/mcp-servers.json` with secrets redacted.

To restore on a new computer, use the `/pull` skill which merges `mcp-servers.json` into `~/.claude.json`, then manually set the redacted secrets:
- `datadog-mcp`: headers `DD_API_KEY` and `DD_APPLICATION_KEY`
- `vambe-product-os`: header `Authorization` (Bearer `vbpk_…` product key)
- `vambe-backoffice`: header `Authorization` (Bearer `mcp_pt_…` personal token)
- `postgres-vambe-dev`: env `PG_PASSWORD` (password for the `dev-db.vambe.ai` / `railway` Postgres instance)
- `postgres-vambe-prod`: env `PG_PASSWORD` (password for the `vambeai-prod-read-replica-1` / `railway` Postgres read replica)

Tool permissions for these servers are tracked in `claude-local/settings.json`.

## Adding New Configurations

When a new tool config needs tracking:
1. Create a new directory in the repo named after the tool
2. Copy the config file(s) with secrets redacted
3. Add the mapping to the table above (edit this CLAUDE.md)
4. Commit with a descriptive message
