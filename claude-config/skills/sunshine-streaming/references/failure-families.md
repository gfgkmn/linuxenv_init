# Failure families: what broke, and the evidence

Copied from the Mac mini's incident record. Each family explains one rule in SKILL.md.
Some fixes below were later superseded: the `output_name` pin from family 4 was removed
entirely once the host ran one virtual screen at a time (see `displays.md`).

### Failure family 1 — crashes (Aug 5–10, 2026, six reports)

| Cause | Count | What happens |
|---|---|---|
| Shutdown watchdog (`main::$_3`) | 4 | Quit requested; shutdown takes >10 s; self-abort (SIGTRAP) |
| Session-teardown watchdog (`stream::session::join`) | 1 | Stream teardown hangs after disconnect; self-abort |
| Apple `FrontBoardServices` bug | 1 | XPC interrupted → `NSGenericException` in Apple's code → `abort()` |

Both watchdog strings are in the binary:

```
10 seconds passed, yet Sunshine's still running: Forcing shutdown
Hang detected! Session failed to terminate in 10 seconds.
```

The original Homebrew plist had `RunAtLoad` but **no `KeepAlive`**, so any crash kept
Sunshine down until the next login — after the Aug 10 05:04 crash it was dead ~27 hours.
`KeepAlive` bounds these to about one second.

Memory pressure was ruled out: Sunshine appears in Jetsam reports only as a ~26–36 MB
bystander, never the kill victim.

### Failure family 2 — hangs (Aug 11)

Moonlight could not connect. Sunshine had **not** crashed — same pid for 1h39m with 1.08 s
of CPU. `sample` showed:

```
nvhttp::launch()  →  video::probe_encoders()  →  video::validate_config()
  →  platf::av_display_t::dummy_img()  →  semaphore_wait_trap
```

The unified log gave the cause:

```
CMIOGraphStart (err=2003329396)      # 0x77686174 = 'what' = kCMIOHardwareUnspecifiedError
input_fps=0.00, enc_fps=0.00 ...     # logged every second, forever
```

macOS refused to start the capture graph, but AVFoundation still posted
`AVCaptureSessionDidStartRunningNotification`. Sunshine believed capture was live, waited
on a semaphore for frame #1 with **no timeout**, and blocked forever — on the thread that
answers Moonlight.

**Trigger:** the monitor being switched away. Sunshine's display enumeration at that moment
contained *only* the virtual display, and starting a capture during the topology change
failed. The virtual display itself is fine — it streamed for ~4 hours on Aug 9, and a
headless probe with the DELL disconnected succeeds in ~500 ms.

Two fixes, because there were two defects:

1. `output_name = 5` — Sunshine no longer auto-picks display index 0, so the capture target
   stops flipping as the monitor is attached/detached.
2. The watchdog — `KeepAlive` **cannot** catch this. launchd restarts processes that
   *exit*; a hung process looks perfectly alive. Only an active prober detects it.

### Failure family 3 — display sleep (Aug 11, 15:09)

Moonlight failed again. Sequence, from `pmset -g log` and `sunshine.log`:

1. Machine idled; **display slept** (`displaysleep 60`). `pmset` confirms it: the next
   `Display is turned on` was not until 15:25:09.
2. With the display off, the running Sunshine hung — the watchdog caught it correctly
   and restarted at 15:10:31. Working as designed.
3. But the restart landed *while the display was still off*. Startup logged
   `Detecting displays` with **no `Detected display:` line at all** — enumeration
   returned nothing. Because `output_name = 5` is pinned, Sunshine went ahead and
   logged `Configuring selected display (5)` for a display it could not see, then
   blocked in `dummy_img` — this time *before* `Starting main loop`, so no ports were
   ever bound.
4. Moonlight got connection-refused, not a timeout. The watchdog's first version
   ignored refused connections, so nothing recovered it for 16 minutes.

Fixes: `displaysleep 0` removes the trigger; watchdog state-B detection removes the
blind spot. The `output_name` pin was kept — it solves the display-flip problem and is
not the cause here, but note it does mean Sunshine will attempt a pinned display even
when enumeration comes back empty.

### Failure family 4 — stale numeric display pin (Nov 12–29, 2026, 17 days)

The worst outage so far, because **every health check reported success throughout.**

Two things had changed since August:

1. Sunshine was upgraded `2026.516.143833` → `2026.914.233613`.
2. Two more BetterDisplay virtuals (`Virtual 16:10`, `Virtual 16:12`) were created.

Adding displays renumbered the `CGDirectDisplayID`s. `Virtual 16:9` went from id **5**
to id **29**, so the pinned `output_name = 5` named a display that no longer existed:

```
config: 'output_name' = 5
Configuring selected display (5) to stream
Error: Video setup failed.          (x4, every encoder)
Fatal: Unable to find display or encoder during startup.
Error: Video failed to find working encoder
Info: Starting main loop            <-- still starts!
```

The new build does **not** hang on a missing display — unlike family 2, it fails the
encoder probe cleanly, then goes on to bind all four ports and serve. So:

| Check | Reported |
|---|---|
| `launchctl` state / runs | running, runs=1 |
| all four ports bound | yes |
| `curl …/serverinfo` | HTTP 200 |
| watchdog | healthy, counter 0 |
| **actual streaming** | **impossible — no encoder** |

Moonlight could see and pair with the host and fail only on launch. The watchdog probes
*ports*, so it is blind by construction: this is a **working server with no encoder**, not
a hang and not a crash.

Fix: pin the **stable `device_id`** instead of a numeric id.

```
output_name = macos-cg-ce603dc59953c7ef     # Virtual 16:9
```

Sunshine resolves it to the live numeric id at startup (`Configuring selected display
(29)`), so display renumbering no longer matters. After the change, startup reached
`Found H.264 encoder: h264_videotoolbox` in 0.6 s with zero `Video setup failed` lines.

**Verified follow-up (same day, 18:24).** The BetterDisplay setup was rebuilt — the three
virtuals replaced by a single `virtual16:10 ForBoox` — so the pinned *device id* stopped
matching anything too. Sunshine did **not** fail this time: it configured the one available
display (id 43) and found an encoder normally. So the two pin forms fail differently:

| Pin form | When it no longer matches |
|---|---|
| numeric (`output_name = 5`) | taken literally as a `CGDirectDisplayID` → every encoder fails → family 4 |
| device id (`output_name = macos-cg-…`) | cannot be resolved → falls back to the available display → keeps working |

That fallback was observed with only one display present, so it is not clear whether it
picks the primary or index 0 — with several displays attached it could stream the wrong
one. Keep the pin correct; do not rely on the fallback.

**Lesson for the watchdog:** port liveness is not service health. The only reliable
signal for this family is the encoder result in the log.

### Failure family 5 — duplicate pairing records (Nov 29, 2026)

Moonlight reported *certificate verification failed*; Sunshine logged 484 of these,
one every ~1.6 s:

```
Warning: SSL Verification error :: Client certificate identity is not enabled
```

"not **enabled**", not "not paired" — so the certificate *was* found. Yet every record in
`sunshine_state.json` had `"enabled": "true"`, which made the message actively misleading.

Cause: build `2026.914` accepts a client certificate only when **exactly one** paired
record holds it. The Google TV had **six** records sharing certificate `21dd1f17` (same
cert, different UUIDs) and `yuhe ipad` had two sharing `6ad231cb`. Both were refused.
Devices with a single record (`Hanvon m10`, `boox paper`, `eink`) were unaffected.

It is self-amplifying: each failed attempt adds another record with the same certificate,
which guarantees the next attempt also fails. **Re-pairing makes it worse, not better.**

The common advice is Web UI → Troubleshooting → Unpair All, then pair once. Deduplicating
is enough and avoids re-pairing anything:

```bash
launchctl bootout gui/$(id -u)/local.sunshine        # must be down, or it rewrites the file
# keep the newest record per unique certificate, then:
launchctl bootstrap gui/$(id -u) ~/Library/LaunchAgents/local.sunshine.plist
```

11 records → 5, one per certificate, every device still paired. Afterwards: zero
`SSL Verification error` lines, all four ports bound, probe 200, encoder up.

Check for this whenever a client suddenly cannot connect:

```bash
python -I -c "
import json,io,hashlib,collections
d=json.load(io.open('$HOME/.config/sunshine/sunshine_state.json'))
c=[hashlib.sha1(x['cert'].encode()).hexdigest()[:8] for x in d['root']['named_devices']]
print({k:v for k,v in collections.Counter(c).items() if v>1} or 'no duplicate certs')"
```

> `bootout` + `bootstrap` resets the `runs` counter to 1. That is the stop/start, not a
> crash loop — don't misread it as one.


### Failure family 6 — session teardown self-abort on every disconnect

Build `2026.914` on macOS reliably kills itself ~10 s after a client disconnects:

```
19:31:24.200  Info:  CLIENT DISCONNECTED
19:31:34.774  Fatal: Hang detected! Session failed to terminate in 10 seconds.
```

Crash is `EXC_CRASH SIGTRAP` on thread `TaskPool::worker`, stack
`stream::session::join → TaskPool::pushDelayed → raise`. This is Sunshine's own teardown
guard firing, not an external fault. Four occurrences on 2026-11-29 (17:37, 17:40, 17:43,
19:31), all identical.

It is **not** caused by the display misconfiguration — three of the four predate the
`dd_*` options being enabled and one followed a fully healthy start with a working
encoder. It is an upstream bug.

Practical impact is small because `KeepAlive` restarts within ~1 s, but note:

- any **other** concurrent session dies with it;
- ports are briefly unavailable during the restart;
- it produces a crash report every time, which makes the reports directory noisy.

Nothing to configure. Worth reporting upstream. Not yet established: whether
`dd_config_revert_on_disconnect = enabled` makes it more likely, since teardown now does
more work — only one post-change sample so far.

