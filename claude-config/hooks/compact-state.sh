#!/bin/bash
# PreCompact hook: tell the compaction summary what Claude Code's own summary
# leaves out.
#
# Claude Code uses this hook's stdout as extra instructions for the summary.
# The summary already keeps the user's messages, files, errors and the current
# work, but it is written without tools, so it never sees the state of the
# machine. This hook collects that state (git, the tmux pane, GPUs, recent
# checkpoints and logs) and asks the summary to carry it, together with the
# two things a summary tends to drop: abandoned approaches and experiment
# results.
#
# It only adds instructions. It never blocks a compaction.

set -uo pipefail

LIMIT=9000   # Claude Code caps hook output at 10,000 characters
INPUT=$(cat)
CWD=$(printf '%s' "$INPUT" | jq -r '.cwd // empty' 2>/dev/null)
[ -d "$CWD" ] || CWD="$PWD"
cd "$CWD" 2>/dev/null || exit 0

run() { timeout 5 "$@" 2>/dev/null; }

STATE=""
add() {  # add <title> <text>: add a section if the text is not empty
  [ -n "$2" ] && STATE="$STATE"$'\n'"## $1"$'\n'"$2"$'\n'
}

if run git rev-parse --is-inside-work-tree >/dev/null; then
  BRANCH=$(run git branch --show-current)
  add "Git" "branch: ${BRANCH:-detached at $(run git rev-parse --short HEAD)}
$(run git log --oneline -5)
uncommitted:
$(run git status --short | head -30)"
fi

SESSION="claude-running-$(basename "$CWD")"
if run tmux has-session -t "$SESSION"; then
  add "tmux pane $SESSION (last 40 lines)" "$(run tmux capture-pane -t "$SESSION" -p -S -40 | sed '/^[[:space:]]*$/d')"
fi

if command -v nvidia-smi >/dev/null; then
  add "GPUs" "$(run nvidia-smi --query-gpu=index,name,memory.used,memory.total,utilization.gpu --format=csv,noheader)"
fi

FILES=$(run find . -maxdepth 4 \( -name .git -o -name node_modules -o -name .venv \) -prune -o \
  \( -name 'checkpoint-*' -o -name '*.pt' -o -name '*.safetensors' -o -name '*.ckpt' \
     -o -name 'trainer_state.json' -o -name '*.log' -o -name 'events.out.tfevents.*' \) \
  -mmin -1440 -print | head -15)
add "Checkpoints and logs changed in the last day" "$FILES"

OUT=$(cat <<EOF
Keep every section the summary normally holds, and add these sections after them, under these headings:

- "Dropped approaches": each approach that was tried or considered and then dropped, with the reason, so the next turn does not retry it. Write "none" if there were none.
- "Experiment log": only if the work ran experiments, training or measurements. A table with one row per run: configuration, exact command, result or metrics. Then the last known numbers.
- "Risks": what is easy to get wrong when continuing.
- "Live state": the state below, as it was at compaction. Keep paths, branch names, session names and numbers exactly; drop lines that do not matter for continuing the work.
${STATE:+
# Live state at compaction
$STATE}
EOF
)
printf '%s\n' "${OUT:0:$LIMIT}"
exit 0
