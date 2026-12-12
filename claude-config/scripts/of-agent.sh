#!/bin/bash
# Start, attach to or stop a long-running Claude Code agent whose board is an
# OmniFocus project: gfgkmn adds a task there from any device, the agent does it.
#
# Usage: of-agent.sh <agent> [start|attach|stop|status]
#        of-agent.sh list
#
# For each agent, tmux session <session>, in <dir>:
#   window "claude": the session, named <name>, with AGENT_ROLE=<agent>, so
#                    hooks/session-role.sh gives it the files roles.map lists
#                    (jobs/omnifocus-board.md and jobs/<agent>.md)
#   window "watch":  of-board-watch.sh --loop, which types "task: ..." into
#                    window "claude" when a task is added or answered
# Both start through an interactive login zsh, so claude, python and tmux are on
# PATH even when this is run over ssh.
#
# The general maintainer predates this script and keeps its own launcher
# (general-maintainer.sh); the Emacs maintainer is board.org-based (emacs-maintainer.sh).

set -uo pipefail

# agent | tmux session | working dir | OmniFocus project | session name | note signature
AGENTS='
chronovigil-developer|claude-dev-chronovigil|$HOME/Coding/timingapp|Chronovigil Developer|Chronovigil Developer:OmniFocus|— chronovigil-developer
voiceagent-developer|claude-dev-voiceagent|$HOME/Coding/qwen3-tts|VoiceAgent Creator|VoiceAgent Developer:OmniFocus|— voiceagent-developer
'
WATCH="$HOME/.claude/scripts/of-board-watch.sh"

if [ "${1:-}" = list ] || [ -z "${1:-}" ]; then
  printf '%s\n' "$AGENTS" | awk -F'|' 'NF { printf "%-22s %-24s %s\n", $1, $2, $4 }'
  [ -n "${1:-}" ] || { echo "usage: $0 <agent> [start|attach|stop|status]" >&2; exit 1; }
  exit 0
fi

AGENT="$1"
LINE=$(printf '%s\n' "$AGENTS" | awk -F'|' -v a="$AGENT" '$1 == a')
[ -n "$LINE" ] || { echo "unknown agent: $AGENT (try: $0 list)" >&2; exit 1; }
IFS='|' read -r _ SESSION DIR PROJECT NAME SIGN <<<"$LINE"
DIR=$(eval echo "$DIR")
LOGDIR="$HOME/Temp/Agent/$AGENT"
PROMPT="You are the $PROJECT agent; your job files were added when this session started. Read them, read $LOGDIR/log.md, then handle every open task in the OmniFocus project '$PROJECT'. -- gfgkmn"

case "${2:-start}" in
  start)
    if tmux has-session -t "$SESSION" 2>/dev/null; then
      echo "$NAME is already running: tmux attach -t $SESSION"
      exit 0
    fi
    [ -d "$DIR" ] || { echo "no such folder: $DIR" >&2; exit 1; }
    mkdir -p "$LOGDIR"
    # Record the tasks already open, so the watcher does not announce them;
    # the first prompt tells the session to handle them.
    "$WATCH" "$SESSION" "$PROJECT" "$SIGN" --prime >/dev/null 2>&1
    tmux new-session -d -s "$SESSION" -n claude -c "$DIR" -e AGENT_ROLE="$AGENT" \
      "zsh -lic 'claude --permission-mode auto -n \"\$1\" \"\$0\"' \"$PROMPT\" \"$NAME\"" || exit 1
    tmux new-window -d -t "$SESSION" -n watch -c "$DIR" \
      "zsh -lic '\"$WATCH\" \"\$0\" \"\$1\" \"\$2\" --loop' \"$SESSION\" \"$PROJECT\" \"$SIGN\""
    echo "Started $NAME in tmux session $SESSION. Watch it: tmux attach -t $SESSION"
    ;;
  attach) exec tmux attach -t "$SESSION:claude" ;;
  stop)   tmux kill-session -t "$SESSION" && echo "Stopped $NAME." ;;
  status)
    if tmux has-session -t "$SESSION" 2>/dev/null; then echo running; else echo stopped; fi ;;
  *) echo "usage: $0 <agent> [start|attach|stop|status]" >&2; exit 1 ;;
esac
