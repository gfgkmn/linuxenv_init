#!/bin/bash
# Start, attach to or stop the general maintainer: a long-running Claude Code
# session that takes maintenance tasks gfgkmn adds, from any device, to the
# OmniFocus project "General maintainer".
#
# Usage: general-maintainer.sh [start|attach|stop|status]
#
# tmux session claude-maint-general, in ~/Temp/Agent/general-maintainer:
#   window "claude": the session, with AGENT_ROLE=general-maintainer, so
#                    hooks/session-role.sh gives it agent-rules/jobs/general-maintainer.md
#   window "watch":  general-maint-watch.sh --loop, which types "task: ..." into
#                    window "claude" when a task is added or answered
# Both are started through an interactive login zsh, so claude, python and tmux
# are on PATH even when this is run over ssh.

set -uo pipefail

SESSION="claude-maint-general"
DIR="$HOME/Temp/Agent/general-maintainer"
WATCH="$HOME/.claude/scripts/general-maint-watch.sh"
PROJECT="General maintainer"
PROMPT="You are the general maintainer; your job file was added when this session started. Read it, read log.md in this folder, then handle every open task in the OmniFocus project '$PROJECT'. -- gfgkmn"

case "${1:-start}" in
  start)
    if tmux has-session -t "$SESSION" 2>/dev/null; then
      echo "The general maintainer is already running: tmux attach -t $SESSION"
      exit 0
    fi
    mkdir -p "$DIR"
    # Record the tasks already open, so the watcher does not announce them;
    # the first prompt tells the session to handle them.
    "$WATCH" --prime >/dev/null 2>&1
    tmux new-session -d -s "$SESSION" -n claude -c "$DIR" -e AGENT_ROLE=general-maintainer \
      "zsh -lic 'claude --permission-mode auto \"\$0\"' \"$PROMPT\"" || exit 1
    tmux new-window -d -t "$SESSION" -n watch -c "$DIR" "zsh -lic '\"$WATCH\" --loop'"
    echo "Started the general maintainer in tmux session $SESSION. Watch it: tmux attach -t $SESSION"
    ;;
  attach) exec tmux attach -t "$SESSION:claude" ;;
  stop)   tmux kill-session -t "$SESSION" && echo "Stopped the general maintainer." ;;
  status)
    if tmux has-session -t "$SESSION" 2>/dev/null; then echo running; else echo stopped; fi ;;
  *) echo "usage: $0 [start|attach|stop|status]" >&2; exit 1 ;;
esac
