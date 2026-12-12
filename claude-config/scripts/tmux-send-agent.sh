#!/bin/bash
# Type one line into the agent of a tmux session, and check that it landed.
#
# Usage: tmux-send-agent.sh <session> <text>
#
# Before: the text goes only to a pane of exactly <session> (`=<session>:`)
# in which an agent program runs (claude, codex, antigravity, agy), the
# window named "claude" first, then the active pane. `send-keys -t SESSION`
# alone types into the session's active window, and that can be a shell
# another agent opened with `tmux new-window`. Newlines in <text> become
# spaces: in a shell a newline runs a command, and in an agent it submits.
# After: two seconds later the pane is read. Text still in the agent's
# prompt box gets one more Enter and another look.
#
# Exit status, and a line on stderr for each failure:
#   0  sent, and it left the prompt box
#   3  NOT SENT: no pane of <session> runs an agent; nothing was typed
#   4  NOT DELIVERED: still in the prompt box after one more Enter
#   5  NOT CONFIRMED: the pane could not be read afterwards
#   6  NOT SENT: the prompt box holds unsent text, or (through ccbd) a dialog
#      or menu covers it, or the session is paused. Without ccbd, only with
#      TMUX_SEND_REFUSE_DRAFT=1.
#   8  NOT SENT (through ccbd): the send did not start within 20 s, so ccbd
#      cancelled it; nothing was typed. Send again later.
#   1  tmux or ccbd failed
# Exit 2 is internal: ccbd did not take the text, and the old path runs.
#
# The Claude Code bridge does the same in Emacs
# (claude-code-bridge--tmux-agent-sh, claude-code-bridge--place-send-prompt).

set -uo pipefail
SESSION="${1:?session}"
TEXT="${2?text}"
TMUX_BIN="$(command -v tmux || echo /opt/homebrew/bin/tmux)"
AGENTS='(^|/)(claude|codex|antigravity|agy)$'

agent_pane() {
  # Window "claude" first, then the active window and pane, then the rest.
  "$TMUX_BIN" list-panes -s -t "=$SESSION:" \
      -F '#{?#{==:#{window_name},claude},2,0}#{window_active}#{pane_active} #{pane_id} #{pane_tty}' 2>/dev/null \
    | sort -r | while read -r _ id tty; do
        if /bin/ps -o comm= -t "${tty#/dev/}" 2>/dev/null | /usr/bin/grep -qE "$AGENTS"; then
          echo "$id"; break
        fi
      done
}

# The text in the prompt box: between the last two rule lines (the top one
# may carry the session's name). Dim text (SGR 2) is dropped: Claude Code shows
# its predicted next prompt there in grey, and that is not a draft; Tab would
# accept it, typing replaces it.
box_text() {
  "$TMUX_BIN" capture-pane -p -e -t "$1" 2>/dev/null | /usr/bin/perl -pe '
    my $dim = 0; my $out = "";
    for my $tok (split /(\e\[[0-9;]*m)/) {
      if ($tok =~ /^\e\[([0-9;]*)m$/) {
        for my $p (split /;/, ($1 eq "" ? "0" : $1)) {
          $dim = 1 if $p eq "2"; $dim = 0 if $p eq "0" || $p eq "22";
        }
      } elsif (!$dim) { $out .= $tok }
    }
    $_ = $out; s/\e\[[0-9;?]*[A-Za-z]//g;' | awk '
    /^[ \t]*─────────────────────/ { n++; start[n] = NR; next }
    { line[NR] = $0 }
    END { if (n >= 2) for (i = start[n-1] + 1; i < start[n]; i++) print line[i] }'
}

# Through ccbd, the CCBridge daemon (~/Applications/claude-code-bridge/daemon),
# when it runs and knows the session: one send path for every sender, with a
# receipt (ccbd receipts). It never types over a person's draft, into a dialog
# or menu, or into a paused session (exit 6), and counts a send as delivered
# only when the prompt reached the transcript. --no-queue: one try; if it has
# not started within the wait, ccbd cancels it and exits 8 (nothing typed; send
# again later, through ccbd). Exit 2 means ccbd did not take the text and typed
# nothing (no daemon, or a session it does not know such as a Codex or agy
# one): only then the old path below runs. Every other code is final and
# returned as is (0, 3-6 as below, 8; 1 failed).
# TMUX_SEND_NO_CCBD=1 skips ccbd.
CCBD="${CCBD_BIN:-$HOME/.local/bin/ccbd}"
if [ -x "$CCBD" ] && [ "${TMUX_SEND_NO_CCBD:-0}" != 1 ]; then
  "$CCBD" send --no-queue --wait 20 --from "${CCBD_FROM:-tmux-send-agent}" -- "$SESSION" "$TEXT"
  rc=$?
  [ "$rc" -ne 2 ] && exit "$rc"
fi

PANE="$(agent_pane)"
if [ -z "$PANE" ]; then
  echo "NOT SENT: no window of tmux session $SESSION runs an agent; nothing was typed" >&2
  exit 3
fi

# Opt-in (TMUX_SEND_REFUSE_DRAFT=1, used by zulip-agent.py): if the prompt box
# already holds text, gfgkmn is typing or left a draft; typing after it would
# send both as one prompt. Refuse instead.
if [ "${TMUX_SEND_REFUSE_DRAFT:-0}" = 1 ] &&
   box_text "$PANE" | sed 's/^[[:space:]]*❯//' | /usr/bin/grep -q '[^[:space:]]'; then
  echo "NOT SENT: the prompt box of $SESSION ($PANE) holds unsent text; nothing was typed" >&2
  exit 6
fi

LINE="$(printf '%s' "$TEXT" | tr '\r\n' '  ')"
"$TMUX_BIN" send-keys -t "$PANE" -l -- "$LINE" && "$TMUX_BIN" send-keys -t "$PANE" Enter || {
  echo "tmux send-keys to $SESSION ($PANE) failed" >&2; exit 1; }

PROBE="${LINE:0:24}"
for try in 1 2; do
  sleep 2
  if ! "$TMUX_BIN" capture-pane -p -t "$PANE" >/dev/null 2>&1; then
    echo "NOT CONFIRMED: could not read $SESSION ($PANE) after sending" >&2
    exit 5
  fi
  if ! box_text "$PANE" | /usr/bin/grep -qF -- "$PROBE"; then
    exit 0
  fi
  [ "$try" = 1 ] && "$TMUX_BIN" send-keys -t "$PANE" Enter
done
echo "NOT DELIVERED: the text is still in the prompt box of $SESSION ($PANE)" >&2
exit 4
