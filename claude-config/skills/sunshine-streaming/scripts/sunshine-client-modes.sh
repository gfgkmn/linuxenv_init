#!/bin/bash
# Print the display mode each client asked for, so you know exactly which
# resolutions to add to the virtual display in BetterDisplay.
#
# macOS can only switch to a mode the display ALREADY ADVERTISES - Sunshine
# cannot invent one. If a client's mode is missing, the log shows:
#   Error: Requested macOS display mode is not available for <device_id>!
#   Error: Display device configuration failed with result: DisplayModePrepFailed
# Add that exact width x height @ refresh in BetterDisplay and it will switch.

python3 -I - "$HOME/.config/sunshine" <<'PY'
import re, io, os, sys, glob, json
cfg = sys.argv[1]
files = sorted(glob.glob(os.path.join(cfg, 'sunshine.log*')), key=os.path.getmtime)
rows, fails = [], []
for f in files:
    s = io.open(f, encoding='utf-8', errors='replace').read()
    for m in re.finditer(r'Changing macOS display modes to:\s*(\{.*?\n\})', s, re.S):
        try:
            d = json.loads(m.group(1))
        except Exception:
            continue
        for dev, want in d.items():
            r, rr = want.get('resolution', {}), want.get('refresh_rate', {})
            hz = rr.get('numerator', 0) / float(rr.get('denominator', 1) or 1)
            rows.append((r.get('width'), r.get('height'), round(hz), dev))
    fails += re.findall(r'Requested macOS display mode is not available for (\S+?)!', s)

seen, uniq = set(), []
for r in rows:
    if r[:3] not in seen:
        seen.add(r[:3]); uniq.append(r)

if not uniq:
    print("No display-mode requests found yet.")
    print("Connect each client once, then re-run this.")
else:
    print("Modes clients have requested — add each of these in BetterDisplay:\n")
    print("  %-12s %-8s %s" % ("RESOLUTION", "REFRESH", "ASPECT"))
    for w, h, hz, dev in uniq:
        from math import gcd
        g = gcd(w, h) or 1
        print("  %-12s %-8s %d:%d" % ("%dx%d" % (w, h), "%dHz" % hz, w // g, h // g))
    print("\n  target display: %s" % uniq[0][3])
print("\nmode-change failures recorded: %d" % len(fails))
PY
