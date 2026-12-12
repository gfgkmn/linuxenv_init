#!/bin/bash
# Can clients reach a Sunshine host through the network path THEY use?
#
# Run from a machine on the CLIENTS' network (not on the host itself).
#   usage: sunshine-net-probe.sh <ssh-host> <address-clients-use>
#   e.g.   sunshine-net-probe.sh macbook 192.168.1.2
#
# TCP: Sunshine itself listens, so a plain connect test is enough.
# UDP: connectionless, so "no error" proves nothing. For each UDP port that is idle on the
# host (no session running), start a throwaway listener there over ssh, send 3 datagrams
# through the clients' path, and check they arrived. Listeners are removed afterwards.
# Needs: ssh access to the host (BatchMode), BSD nc on both ends.
H="${1:?usage: $0 <ssh-host> <address-clients-use>}"; A="${2:?usage: $0 <ssh-host> <address-clients-use>}"
TCP="47984 47989 48010"; UDP="47998 47999 48000 48002 48010"
fail=0; SSH="ssh -x -o BatchMode=yes -o ConnectTimeout=8 $H"

echo "-- TCP to $A"
for p in $TCP; do
	if nc -z -G 3 "$A" "$p" >/dev/null 2>&1; then echo "  OK       tcp $p"; else echo "  PROBLEM  tcp $p unreachable"; fail=1; fi
done
c=$(curl -s -o /dev/null -w '%{http_code}' --max-time 5 "http://$A:47989/serverinfo")
[ "$c" = 200 ] && echo "  OK       serverinfo http=$c" || { echo "  PROBLEM  serverinfo http=$c"; fail=1; }

echo "-- UDP to $A (via throwaway listeners on $H)"
for p in $UDP; do
	busy=$($SSH "lsof -nP -iUDP:$p 2>/dev/null | tail -n +2 | head -1")
	if [ -n "$busy" ]; then echo "  skip     udp $p in use on host (a session is running?) - retest when idle"; continue; fi
	$SSH "rm -f /tmp/sunprobe.$p; (nohup nc -u -l $p >/tmp/sunprobe.$p 2>/dev/null &); sleep 1"
	for i in 1 2 3; do echo "probe-$i" | nc -u -w1 "$A" "$p"; done
	got=$($SSH "[ -s /tmp/sunprobe.$p ] && echo yes; pkill -f 'nc -u -l $p'; rm -f /tmp/sunprobe.$p")
	if [ "$got" = yes ]; then echo "  OK       udp $p"; else echo "  PROBLEM  udp $p not delivered (forward missing, or set to TCP?)"; fail=1; fi
done
[ $fail = 0 ] && echo "== all reachable" || echo "== fix the PROBLEM ports: forward them SAME-PORT to the host's LAN address"
exit $fail
