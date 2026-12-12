#!/bin/bash
# Start, attach to or stop the Emacs maintainer: a long-running Claude Code
# session that works through the board in ~/.config/doom/maintainer/board.org.
#
# Usage: emacs-maintainer.sh [start|attach|stop|status]
#
# The session runs in tmux session claude-maint-doom with AGENT_ROLE set, so
# hooks/session-role.sh gives it agent-rules/jobs/ccbridge-developer.md.
# Emacs (site-lisp/emacs-maint.el) types "board: ..." into that session when
# gfgkmn files an item.

set -uo pipefail

SESSION="claude-maint-doom"
DIR="$HOME/.config/doom"
PROMPT="You are the Emacs maintainer; your job file was added when this session started. As that file says, I approve committing and pushing in ~/.config/doom for board items, and evaluating code in my running Emacs. Read the board and handle every open item. -- gfgkmn"

case "${1:-start}" in
  start)
    if tmux has-session -t "$SESSION" 2>/dev/null; then
      echo "The maintainer is already running: tmux attach -t $SESSION"
      exit 0
    fi
    tmux new-session -d -s "$SESSION" -c "$DIR" -e AGENT_ROLE=ccbridge-developer \
      "claude --permission-mode auto \"$PROMPT\"" || exit 1
    echo "Started the maintainer in tmux session $SESSION. Watch it: tmux attach -t $SESSION"
    ;;
  attach) exec tmux attach -t "$SESSION" ;;
  stop)   tmux kill-session -t "$SESSION" && echo "Stopped the maintainer." ;;
  status)
    if tmux has-session -t "$SESSION" 2>/dev/null; then echo running; else echo stopped; fi ;;
  *) echo "usage: $0 [start|attach|stop|status]" >&2; exit 1 ;;
esac
