#!/bin/bash
# Watch the OmniFocus project "General maintainer" and wake the general
# maintainer's Claude Code session when there is something for it.
#
# Usage: general-maint-watch.sh [--loop|--once|--prime]
#   --loop   check every 60 s (the launcher runs this in the session's second tmux window)
#   --once   check once
#   --prime  record the open tasks as seen, without waking the session
#
# It types into tmux session claude-maint-general:
#   "task: new <id> <name>"     a task gfgkmn added to the project
#   "task: answer <id> <name>"  gfgkmn wrote in a task's note after the maintainer
# The maintainer ends everything it writes in a note with the line "— maintainer".
# A note that changed and does not end with that line has news from gfgkmn.
# State (task id -> note length last seen): ~/.claude/cc-state/general-maint-watch.json

set -uo pipefail
SESSION="claude-maint-general"
PROJECT="General maintainer"
SIGN="— maintainer"
STATE="$HOME/.claude/cc-state/general-maint-watch.json"
INTERVAL=60
TMUX_BIN="$(command -v tmux || echo /opt/homebrew/bin/tmux)"

JS='(() => {
  const p = flattenedProjects.byName(PROJECT);
  if (!p) return "null";   // no project: change nothing
  return JSON.stringify(p.flattenedTasks
    .filter(t => !t.completed && !t.dropDate)
    .map(t => ({id: t.id.primaryKey, name: t.name, note: t.note})));
})()'

# Compare the open tasks (JSON on stdin) with the state file; print one line
# per thing to tell the session, and save the new state.
DIFF='
import json, os, sys
state_file, sign, prime = sys.argv[1], sys.argv[2], sys.argv[3] == "prime"
try: seen = json.load(open(state_file))
except Exception: seen = {}
now = {}
tasks = json.load(sys.stdin)
if tasks is None: sys.exit()
for t in tasks:
    i, n, note = t["id"], t["name"], t["note"]
    now[i] = len(note)
    if prime: continue
    if i not in seen:
        print(f"task: new {i} {n}")
    elif seen[i] != len(note) and not note.rstrip().endswith(sign):
        print(f"task: answer {i} {n}")
os.makedirs(os.path.dirname(state_file), exist_ok=True)
json.dump(now, open(state_file, "w"))
'

look() {   # prints the open tasks as JSON
  local f; f="$(mktemp -t gmaint).js"
  printf 'const PROJECT = %s;\n%s\n' "$(python -c 'import json,sys;print(json.dumps(sys.argv[1]))' "$PROJECT")" "$JS" > "$f"
  osascript -e 'tell application "OmniFocus" to tell default document to synchronize' >/dev/null 2>&1 || true
  osascript -e 'on run argv' \
            -e 'set src to read (POSIX file (item 1 of argv)) as «class utf8»' \
            -e 'tell application "OmniFocus" to return evaluate javascript src' \
            -e 'end run' "$f"
  local rc=$?; rm -f "$f"; return $rc
}

check() {   # check [prime]
  local tasks; tasks="$(look)" || { echo "$(date '+%F %T') OmniFocus did not answer"; return; }
  python -c "$DIFF" "$STATE" "$SIGN" "${1:-}" <<<"$tasks" | while IFS= read -r msg; do
    echo "$(date '+%F %T') $msg"
    "$TMUX_BIN" send-keys -t "$SESSION:claude" -l "$msg" && "$TMUX_BIN" send-keys -t "$SESSION:claude" Enter
    sleep 1
  done
}

case "${1:---once}" in
  --prime) check prime; echo "primed" ;;
  --once)  check ;;
  --loop)
    while "$TMUX_BIN" has-session -t "$SESSION" 2>/dev/null; do
      check; sleep "$INTERVAL"
    done ;;
  *) echo "usage: $0 [--loop|--once|--prime]" >&2; exit 1 ;;
esac
