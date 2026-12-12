# Moonlight clients: settings, the best config, pairing

## Who owns what

Moonlight's protocol gives the **client** the resolution, FPS and bitrate. Sunshine has
no per-client settings store, and `apps.json` has no display or bitrate key. Each
Moonlight install remembers its own settings (Android Moonlight can also keep per-app
settings). So "remember the best config per device" means: set each device once.

## Finding the best config for a device

Work it out, do not tune by trial:

1. **Panel size and shape.** From the device's specs, or connect once with Moonlight's
   resolution set to the panel's native size. This is the pixel target.
2. **Text size.** Points = panel pixels ÷ 2 for 2× text (the maximum that stays sharp);
   ÷ 1.5 for 1.5×. The display on the host must offer that HiDPI mode in the same shape
   (`references/displays.md`).
3. **Moonlight resolution = the pixel number.** Custom resolution if not in the list.
4. **FPS by panel type.** e-ink: 30 or less, refresh is the bottleneck, not the stream.
   TV: 60.
5. **Bitrate.** Not measured on these devices. Start from Moonlight's default for the
   chosen resolution and FPS; lower it only if the stream stutters on Wi-Fi.
6. **Check**, on the host, after connecting:
   ```bash
   bash ~/.claude/skills/sunshine-streaming/scripts/sunshine-display-modes.sh | head -1
   ```
   `current:` pixels must equal what Moonlight asks for.

Results so far:

| Device | Panel | Host display mode | Moonlight |
|---|---|---|---|
| BOOX | 3200×2400, 4:3 | 1600×1200 pt / 3200×2400 px (HiDPI) on a 4:3 screen | 3200×2400, 30 fps |
| Google TV | 16:9 | 1280×720 pt / 2560×1440 px (1.5× text), or 960×540 pt / 1920×1080 px (2×) | 1440p or 1080p to match, 60 fps |
| Hanvon m10 | 4:3, size not measured | a 4:3 HiDPI mode at panel ÷ 2 | the pixel size, 30 fps |

On the MacBook (real monitors, no virtual screen yet) every client sees the main 16:9
monitor: the TV fits, the 4:3 tablets get black bands. The fix is a 4:3 virtual screen
there too.

## Where to set it in Moonlight

In every Moonlight build the three numbers are in the app's **Settings** (gear icon on the
host list): resolution, frame rate, bitrate. Exact menu names vary by platform and version
and were not recorded here; on a TV, navigate with the remote. Android Moonlight can also
keep per-app overrides.

## Pairing

1. Host: `https://localhost:47990` → admin login (created on first visit) → **PIN**.
2. Device: Moonlight → **Add host manually** → the host's address. Same LAN: it is usually
   discovered on its own. Across routers it never is (`references/hosts.md`).
3. Type the device's 4-digit PIN into the web UI.

Each host is paired separately; a device paired with the Mac mini is not paired with the
MacBook.

## "Certificate verification failed"

Sunshine logs `SSL Verification error :: Client certificate identity is not enabled`.
"Not enabled", not "not paired": the certificate is known. Build 2026.914 accepts a client
certificate only when **exactly one** paired record holds it, and each failed attempt adds
another record, so re-pairing makes it worse.

`sunshine-health.sh` reports duplicates. Fix by keeping the newest record per certificate
(no device needs re-pairing). Sunshine must be stopped, or it rewrites the file:

```bash
C=~/.config/sunshine
launchctl bootout gui/$(id -u)/local.sunshine
cp $C/sunshine_state.json $C/sunshine_state.json.bak-$(date +%H%M%S)
python -I - $C/sunshine_state.json <<'PY'
import json, sys
p = sys.argv[1]; d = json.load(open(p))
devs = d['root']['named_devices']; keep = {}
for x in devs:                      # later records are newer; last one per cert wins
    keep[x['cert']] = x
d['root']['named_devices'] = list(keep.values())
json.dump(d, open(p, 'w'), indent=4)
print(len(devs), '->', len(keep))
PY
launchctl bootstrap gui/$(id -u) ~/Library/LaunchAgents/local.sunshine.plist
```

Check: health shows `0 x 'SSL Verification error'` after the device reconnects. The
"Unpair All" button also fixes it, but every device must pair again.

## Stretched picture

Two clients streaming at the same time from one host at different shapes. Check
`active sessions:` in the log; stream from one device at a time.
