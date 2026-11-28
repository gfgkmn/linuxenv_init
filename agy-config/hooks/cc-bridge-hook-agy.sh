#!/usr/bin/env bash
# Shim.  The bridge's hooks live in its own repo (gfgkmn/claude-code-bridge),
# cloned at ~/Applications/claude-code-bridge or $CC_BRIDGE_HOME; this runs
# the hook of the same name there.  With no clone this machine has no
# bridge: the event is read and dropped, nothing is printed, exit 0.
real="${CC_BRIDGE_HOME:-$HOME/Applications/claude-code-bridge}/hooks/$(basename "${BASH_SOURCE[0]}")"
[ -r "$real" ] && exec bash "$real" "$@"
echo "$(date -u +%Y-%m-%dT%H:%M:%SZ) [${1:-}] bridge not installed: $real" >> /tmp/cc-bridge-hook.log 2>/dev/null
cat > /dev/null
exit 0
