#!/bin/bash
# One-shot, read-only health report for a Sunshine host (macOS, Homebrew + local.sunshine agent).
# Run on the host:   bash sunshine-health.sh
# Or remotely:       ssh -x <host> 'bash -s' < sunshine-health.sh
#
# "Running + ports bound + HTTP 200" is NOT health: a server with no encoder passes all
# three and cannot stream. The encoder lines below are the real verdict.
export PATH="/opt/homebrew/bin:/usr/local/bin:$PATH"
CFG="$HOME/.config/sunshine"; LOG="${SUNSHINE_LOG:-$CFG/sunshine.log}"; U=$(id -u); G=/usr/bin/grep
ok() { printf '  OK       %s\n' "$*"; }
bad() { printf '  PROBLEM  %s\n' "$*"; }
cnt() { local n; n=$($G -ac "$1" "$LOG" 2>/dev/null); echo "${n:-0}"; }

BIN=$(readlink -f /opt/homebrew/opt/sunshine/bin/sunshine 2>/dev/null)
echo "== $(scutil --get ComputerName)   build: $(basename "$(dirname "$(dirname "$BIN")")" 2>/dev/null)"

echo "-- service"
for L in local.sunshine local.sunshine-watchdog; do
	S=$(launchctl print "gui/$U/$L" 2>/dev/null | $G -E $'^\t(state|pid|runs) =' | head -3 | tr -s ' \t' ' ' | tr '\n' ' ')
	[ -n "$S" ] && ok "$L:$S" || bad "$L not loaded"
done

echo "-- ports"
P=$(lsof -nP -iTCP -sTCP:LISTEN 2>/dev/null | awk '/sunshine/{sub(/.*:/,"",$9); print $9}' | sort -u | tr '\n' ' ')
[ "$(echo $P | wc -w)" -ge 4 ] && ok "listening: $P" || bad "listening: ${P:-none} (want 47984 47989 47990 48010)"
C=$(curl -s -o /dev/null -w '%{http_code}' --max-time 5 http://127.0.0.1:47989/serverinfo)
[ "$C" = 200 ] && ok "serverinfo http=$C" || bad "serverinfo http=$C"

echo "-- capture and encoder (current run: $LOG)"
[ "$(cnt 'Found H.264 encoder')" -gt 0 ] && ok "encoder found" || bad "no 'Found H.264 encoder' line"
for pat in 'Video failed to find working encoder' 'Video setup failed' 'No screen capture permission' 'SSL Verification error'; do
	n=$(cnt "$pat"); [ "$n" -eq 0 ] && ok "0 x '$pat'" || bad "$n x '$pat'"
done
$G -a 'Configuring selected display' "$LOG" 2>/dev/null | tail -1 | sed 's/^/  info     /'
$G -aE "^output_name" "$CFG/sunshine.conf" 2>/dev/null | sed 's/^/  info     pin: /' || echo "  info     no output_name pin"

echo "-- pairing"
python -I - "$CFG/sunshine_state.json" <<'PY' 2>/dev/null || echo "  info     no sunshine_state.json yet"
import json, sys, hashlib, collections
d = json.load(open(sys.argv[1]))
devs = d.get('root', {}).get('named_devices', [])
c = collections.Counter(hashlib.sha1(x['cert'].encode()).hexdigest()[:8] for x in devs)
dup = {k: v for k, v in c.items() if v > 1}
print(f"  {'PROBLEM ' if dup else 'OK      '} {len(devs)} paired: " + ", ".join(x.get('name', '?') for x in devs))
if dup: print(f"  PROBLEM  duplicate certs {dup} -> dedupe (see references/clients.md)")
PY

echo "-- power"
pmset -g | $G -E '^ (sleep|displaysleep) ' | sed 's/^ */  info     /'

echo "-- recent trouble"
n=$(find ~/Library/Logs/DiagnosticReports -iname 'sunshine*' -mtime -7 2>/dev/null | wc -l | tr -d ' ')
echo "  info     crash reports in last 7 days: $n"
[ -s "$CFG/watchdog.log" ] && tail -2 "$CFG/watchdog.log" | sed 's/^/  info     watchdog: /'
exit 0
