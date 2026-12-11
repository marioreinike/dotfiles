#!/usr/bin/env python3
"""Snapshot every running Claude agent in tmux into manifest.tsv (for restore.sh).

Columns: session, window, pane, cwd, session_id, flags, title.
Session id: state file written by claude-state-hook (tty -> id), else the
--resume arg, else the newest transcript in the cwd's project dir whose aiTitle
matches the pane title.
"""
import glob, os, re, subprocess, sys

OUT_DIR = os.path.expanduser("~/.claude/restore-agents")
VALUE_FLAGS = {"--model", "--effort", "--permission-mode"}
DROP_VALUE_FLAGS = {"--resume", "-w", "--worktree", "--name", "-n"}


def sh(*a):
    return subprocess.check_output(a).decode()


panes = {}
for l in sh("tmux", "list-panes", "-a", "-F",
            "#{pane_tty}\t#{session_name}\t#{window_index}\t#{pane_index}\t#{pane_current_path}\t#{pane_title}").splitlines():
    tty, s, w, p, cwd, title = l.split("\t", 5)
    panes[tty.replace("/dev/", "")] = (s, w, p, cwd, re.sub(r"^\S+ ", "", title) if not title[:1].isalnum() else title)

state_ids = {}
for f in glob.glob("/tmp/claude-agent-states/*"):
    parts = open(f).read().split()
    if len(parts) > 1:
        state_ids[parts[1]] = os.path.basename(f)


def flags_of(cmd):
    toks, out, i = cmd.split(), [], 1  # toks[0] == claude
    while i < len(toks) and toks[i].startswith("-"):
        t = toks[i]
        if t in DROP_VALUE_FLAGS:
            i += 2
        elif t in VALUE_FLAGS:
            out += [t, toks[i + 1]]; i += 2
        else:
            out.append(t); i += 1
    return " ".join(out)


def transcript_id(cwd, title):
    d = os.path.expanduser("~/.claude/projects/") + re.sub(r"[/.]", "-", cwd)
    files = sorted(glob.glob(d + "/*.jsonl"), key=os.path.getmtime, reverse=True)
    for f in files[:15]:
        if title and title in open(f, errors="ignore").read()[-200000:]:
            return os.path.basename(f)[:-6]
    return None


rows = []
for l in sh("ps", "-axo", "pid=,tty=,command=").splitlines():
    m = re.match(r"\s*\d+\s+(\S+)\s+(claude(?: .*)?)$", l)
    if not m or m.group(1) not in panes:
        continue
    tty, cmd = m.groups()
    s, w, p, cwd, title = panes[tty]
    r = re.search(r"--resume (\S+)", cmd)
    sid = state_ids.get(tty) or (r.group(1) if r else None) or transcript_id(cwd, title)
    rows.append((s, w, p, cwd, sid or "UNKNOWN", flags_of(cmd), title))

rows.sort(key=lambda r: (r[0], int(r[1]), int(r[2])))
os.makedirs(OUT_DIR, exist_ok=True)
with open(OUT_DIR + "/manifest.tsv", "w") as f:
    f.write("# session\twindow\tpane\tcwd\tsession_id\tflags\ttitle\n")
    for r in rows:
        f.write("\t".join(r) + "\n")
print(f"{len(rows)} agents -> {OUT_DIR}/manifest.tsv")
for r in rows:
    print(f"{r[0]}:{r[1]}.{r[2]}  {r[4]}  {r[6]}")
if any(r[4] == "UNKNOWN" for r in rows):
    sys.exit("WARNING: some session ids UNKNOWN, fix them by hand")
