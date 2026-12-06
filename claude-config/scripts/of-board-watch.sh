#!/bin/bash
# Watch one agent's OmniFocus board project and wake that agent's Claude Code
# session when there is something for it. Shared by the agents of of-agent.sh;
# the general maintainer still uses its own copy, general-maint-watch.sh.
#
# Usage: of-board-watch.sh <session> <project> <signature> [--loop|--once|--prime]
#   --loop   check every 60 s (the launcher runs this in the session's second tmux window)
#   --once   check once
#   --prime  record the open tasks as seen, without waking the session
#
# It types into the agent's pane of tmux session <session> (window "claude"
# first), through tmux-send-agent.sh, which refuses a shell and checks arrival:
#   "task: new <id> <name>"     a task gfgkmn added to the project
#   "task: closed <id> <name>"  gfgkmn completed or dropped a task tagged 给人
#   "task: answer <id> <name>"  gfgkmn wrote in a task's note after the maintainer
# The agent ends everything it writes in a note with the line "<signature>".
# A note that does not end with that line waits for the maintainer: it is announced
# when it appears or changes, and again every 5 minutes until the maintainer writes,
# in case a message typed into the session was lost.
# State (task id -> note length and last announcement): ~/.claude/cc-state/of-board-watch-<session>.json

set -uo pipefail
SESSION="${1:?session}"
PROJECT="${2:?OmniFocus project}"
SIGN="${3:?note signature}"; shift 3
STATE="$HOME/.claude/cc-state/of-board-watch-$SESSION.json"
INTERVAL=60
TMUX_BIN="$(command -v tmux || echo /opt/homebrew/bin/tmux)"

JS='(() => {
  const p = flattenedProjects.byName(PROJECT);
  if (!p) return "null";   // no project: change nothing
  return JSON.stringify(p.flattenedTasks
    .filter(t => !t.completed && !t.dropDate)
    .map(t => ({id: t.id.primaryKey, name: t.name, note: t.note,
                human: t.tags.some(g => g.name === "给人")})));
})()'

# Compare the open tasks (JSON on stdin) with the state file; print one line
# per thing to tell the session, and save the new state.
DIFF='
import json, os, sys, time
state_file, sign, prime = sys.argv[1], sys.argv[2], sys.argv[3] == "prime"
NUDGE = 300   # re-send after this many seconds while a task still waits for the maintainer
try: seen = json.load(open(state_file))
except Exception: seen = {}
tasks = json.load(sys.stdin)
if tasks is None: sys.exit()
now, t0 = {}, time.time()
for t in tasks:
    i, n, note = t["id"], t["name"], t["note"]
    old = seen.get(i)
    if not isinstance(old, dict): old = None
    e = {"len": len(note), "ping": old["ping"] if old else 0, "name": n, "human": t.get("human", False)}
    now[i] = e
    if prime: e["ping"] = t0; continue
    # Waiting for the maintainer: the note does not end with its signature.
    if note.rstrip().endswith(sign): continue
    if old is None or old["len"] != len(note) or t0 - old["ping"] > NUDGE:
        kind = "answer" if sign in note else "new"
        print(f"task: {kind} {i} {n}")
        e["ping"] = t0
# A task for gfgkmn (tag 给人) that has left the open list: gfgkmn completed or dropped it.
if not prime:
    for i, old in seen.items():
        if i not in now and isinstance(old, dict) and old.get("human"):
            name = old.get("name", "")
            print(f"task: closed {i} {name}")
os.makedirs(os.path.dirname(state_file), exist_ok=True)
json.dump(now, open(state_file, "w"))
'

look() {   # prints the open tasks as JSON
  local f; f="$(mktemp -t ofboard).js"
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
    # Only into the pane the agent runs in, checked after: tmux-send-agent.sh.
    "$(dirname "$0")/tmux-send-agent.sh" "$SESSION" "$msg" \
      || echo "$(date '+%F %T') the line above did not reach the agent (exit $?)"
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
