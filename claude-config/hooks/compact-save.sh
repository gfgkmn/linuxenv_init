#!/bin/bash
# PostCompact hook: keep the compaction summary as a handoff file.
#
# Claude Code hands this hook the summary it has just written. The hook saves
# it as claude-handoff/<yymmdd>-handoff-compact-<HHMM>.md at the top of the
# git repository, where /handoff load finds it, so the summary can be read
# again later or on the other Mac. Outside a git repository it saves only
# where a claude-handoff/ folder already exists, so that compactions in
# arbitrary folders leave nothing behind.
#
# It writes one file and decides nothing.

set -uo pipefail

INPUT=$(cat)
SUMMARY=$(printf '%s' "$INPUT" | jq -r '.compact_summary // empty' 2>/dev/null)
[ -n "$SUMMARY" ] || exit 0
CWD=$(printf '%s' "$INPUT" | jq -r '.cwd // empty' 2>/dev/null)
[ -d "$CWD" ] || CWD="$PWD"
TRIGGER=$(printf '%s' "$INPUT" | jq -r '.trigger // "unknown"' 2>/dev/null)
SID=$(printf '%s' "$INPUT" | jq -r '.session_id // "unknown"' 2>/dev/null)

ROOT=$(cd "$CWD" 2>/dev/null && git rev-parse --show-toplevel 2>/dev/null)
if [ -n "$ROOT" ]; then
  DIR="$ROOT/claude-handoff"
elif [ -d "$CWD/claude-handoff" ]; then
  DIR="$CWD/claude-handoff"
else
  exit 0
fi
mkdir -p "$DIR" || exit 0

BASE="$DIR/$(date +%y%m%d)-handoff-compact-$(date +%H%M)"
FILE="$BASE.md"
N=2
while [ -e "$FILE" ]; do FILE="$BASE-$N.md"; N=$((N + 1)); done

{
  echo "# Handoff - compaction summary, $(date '+%Y-%m-%d %H:%M')"
  echo
  echo "Written by Claude Code when it compacted session $SID ($TRIGGER) in $CWD."
  echo
  printf '%s\n' "$SUMMARY"
} > "$FILE"
exit 0
