#!/bin/bash
# Restart Sunshine when it is alive but not serving.
#
# Division of labour:
#   launchd KeepAlive  -> process EXITED (crash). launchd restarts it.
#   this watchdog      -> process ALIVE but not serving. launchd cannot see this.
#
# Two distinct alive-but-broken states, both observed in production:
#
#   A) Hung AFTER binding ports. The nvhttp io_context blocked in
#      nvhttp::launch -> dummy_img -> semaphore_wait_trap. Ports are open,
#      connections are accepted, nothing is ever answered.
#      Signature: curl exits 28 (timeout).
#
#   B) Hung BEFORE binding ports. The startup encoder probe blocked in the same
#      dummy_img wait, so main loop is never reached and nothing listens.
#      Signature: connection refused, while the process is still alive.
#      An earlier version of this script ignored refused connections on the
#      assumption they meant "dead, KeepAlive will handle it". That was wrong -
#      the process was alive and hung, so nothing ever recovered it.
#
#   C) Up, listening AND answering - but with NO WORKING ENCODER. Build 2026.914
#      no longer hangs on a missing display: it fails the encoder probe, logs
#      "Video failed to find working encoder", and starts anyway. All four ports
#      bind and /serverinfo returns 200, so A and B both see perfect health while
#      streaming is impossible. This went unnoticed for 17 days (Nov 12-29 2026),
#      caused by a stale numeric output_name after macOS renumbered the displays.
#      Signature: the fatal string in Sunshine's own log.
#      NOT a restart case - a restart cannot fix a config/display mismatch, so this
#      reports and notifies instead of looping. Fix the config, then restart.
#
# Probe targets are the two nvhttp servers, each on its own io_context:
#   47984 (HTTPS, healthy exit 56 - client cert required), 47989 (HTTP, exit 0).
# The config UI on 47990 is a SEPARATE io_context and stayed fully responsive
# during a real hang, so it is deliberately NOT probed - it reports false health.

LABEL="${SUNSHINE_WD_LABEL:-local.sunshine}"
GRACE="${SUNSHINE_WD_GRACE:-90}" # seconds to allow for a normal startup
STATE="$HOME/.config/sunshine/.watchdog_fails"
LOG="$HOME/.config/sunshine/watchdog.log"
SLOG="${SUNSHINE_WD_SLOG:-$HOME/.config/sunshine/sunshine.log}"
NOENC="$HOME/.config/sunshine/.watchdog_noencoder"
TGCRED="$HOME/.config/sunshine/.watchdog_telegram"  # optional, chmod 600: TG_TOKEN= / TG_CHAT=
TIMEOUT=8
THRESHOLD=2

log() { echo "[$(date '+%Y-%m-%d %H:%M:%S')] $*" >>"$LOG"; }

# Alert the human. This box is HEADLESS, so a desktop notification is useless -
# nobody is looking at its screen. Telegram reaches the phone instead.
# Credentials live in $TGCRED (mode 600), never in this script:
#     TG_TOKEN=123456:AA...
#     TG_CHAT=987654321
# The host label is deliberately generic - no username or hostname is sent to
# Telegram, only that this host is broken.
notify() {
	local msg="$1"
	if [ ! -r "$TGCRED" ]; then
		log "  (no alert channel configured - create $TGCRED to get Telegram alerts)"
		return 0
	fi
	# shellcheck disable=SC1090
	. "$TGCRED"
	if [ -z "$TG_TOKEN" ] || [ -z "$TG_CHAT" ]; then
		log "  (alert channel misconfigured: TG_TOKEN or TG_CHAT missing in $TGCRED)"
		return 0
	fi
	local code
	code=$(curl -s -o /dev/null -w '%{http_code}' --max-time 10 \
		--form-string "chat_id=$TG_CHAT" \
		--form-string "text=Sunshine host: $msg" \
		"https://api.telegram.org/bot$TG_TOKEN/sendMessage" 2>/dev/null)
	if [ "$code" = "200" ]; then
		log "  (telegram alert sent)"
	else
		log "  (telegram alert FAILED, http=$code)"
	fi
}

# Elapsed seconds for a pid. BSD ps has no 'etimes' (that is GNU), only 'etime'
# formatted as [[DD-]HH:]MM:SS - so parse it. 10# forces base 10 past leading zeros.
proc_age_secs() {
	local e d=0 h=0 m=0 s=0
	e=$(ps -o etime= -p "$1" 2>/dev/null | tr -d ' ')
	[ -z "$e" ] && return 1
	case "$e" in
	*-*)
		d=${e%%-*}
		e=${e#*-}
		;;
	esac
	local IFS=:
	set -- $e
	case $# in
	3)
		h=$1
		m=$2
		s=$3
		;;
	2)
		m=$1
		s=$2
		;;
	1) s=$1 ;;
	esac
	echo $((10#$d * 86400 + 10#$h * 3600 + 10#$m * 60 + 10#$s))
}

pid=$(launchctl print "gui/$(id -u)/$LABEL" 2>/dev/null | awk '/^\tpid =/{print $3}')

hung=0
reason=""

if [ -z "$pid" ]; then
	# Not running at all. KeepAlive owns this case; do not interfere.
	echo 0 >"$STATE"
	exit 0
fi

if lsof -nP -iTCP:47989 -sTCP:LISTEN -a -p "$pid" >/dev/null 2>&1; then
	# State A: it is listening, so check whether it actually answers.
	curl -sk -o /dev/null --max-time "$TIMEOUT" https://127.0.0.1:47984/serverinfo
	[ $? -eq 28 ] && {
		hung=1
		reason="47984 probe timed out"
	}
	if [ "$hung" -eq 0 ]; then
		curl -s -o /dev/null --max-time "$TIMEOUT" "http://127.0.0.1:47989/serverinfo?uniqueid=watchdog"
		[ $? -eq 28 ] && {
			hung=1
			reason="47989 probe timed out"
		}
	fi
else
	# State B: alive but nothing listening. Only a fault once past startup grace.
	age=$(proc_age_secs "$pid")
	if [ -n "$age" ] && [ "$age" -gt "$GRACE" ]; then
		hung=1
		reason="pid $pid alive ${age}s but not listening on 47989"
	fi
fi

fails=$(cat "$STATE" 2>/dev/null || echo 0)

if [ "$hung" -eq 1 ]; then
	fails=$((fails + 1))
	echo "$fails" >"$STATE"
	log "$reason ($fails/$THRESHOLD)"
	if [ "$fails" -ge "$THRESHOLD" ]; then
		log "hang confirmed - restarting $LABEL"
		launchctl kickstart -k "gui/$(id -u)/$LABEL"
		echo 0 >"$STATE"
	fi
else
	[ "$fails" -ne 0 ] && log "recovered - resetting counter"
	echo 0 >"$STATE"
fi

# State C: serving, but no encoder. Independent of the A/B verdict above, because
# from the port's point of view this process looks completely healthy.
# Notify once per Sunshine pid: the flag file holds the pid already reported, so a
# restart (new pid) re-arms it and a steady fault does not notify every minute.
if [ -n "$pid" ] && [ -f "$SLOG" ] &&
	grep -q 'Video failed to find working encoder' "$SLOG" 2>/dev/null; then
	if [ "$(cat "$NOENC" 2>/dev/null)" != "$pid" ]; then
		log "NO ENCODER - pid $pid is listening but cannot stream; check output_name in sunshine.conf"
		notify "no working encoder - streaming will fail. Ports are open so everything else looks healthy. Check output_name in sunshine.conf."
		echo "$pid" >"$NOENC"
	fi
elif [ -f "$NOENC" ]; then
	log "encoder recovered - clearing no-encoder flag"
	rm -f "$NOENC"
fi

# keep the log from growing without bound
if [ -f "$LOG" ] && [ "$(wc -l <"$LOG")" -gt 1000 ]; then
	tail -300 "$LOG" >"$LOG.tmp" && mv "$LOG.tmp" "$LOG"
fi
