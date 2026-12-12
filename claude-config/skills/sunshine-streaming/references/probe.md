# Probing and diagnosis

Measure first. Each check below says what it proves and what it does not.

## 1. The host

```bash
bash ~/.claude/skills/sunshine-streaming/scripts/sunshine-health.sh
```

Read the lines in this order; the first PROBLEM is usually the cause.

| Line | PROBLEM means | Go to |
|---|---|---|
| `local.sunshine not loaded` | service is off | `launchctl bootstrap gui/$(id -u) ~/Library/LaunchAgents/local.sunshine.plist` |
| fewer than 4 ports | hung before binding (family 3) or starting | wait 90 s; the watchdog restarts state B |
| `serverinfo` not 200 | hung after binding (family 2) | watchdog restarts state A; or `kickstart -k` |
| `No screen capture permission` | TCC grant missing or lost by an upgrade | grant the **Cellar** path, then `kickstart -k` |
| no encoder / `Video setup failed` | wrong or vanished display (family 4) | `references/displays.md`, check the pin |
| `SSL Verification error` | duplicate pairing records (family 5) | `references/clients.md` → dedupe |
| `duplicate certs` | same | same |
| `displaysleep` not 0 on a headless host | capture dies when the display sleeps (family 3) | `sudo pmset -a displaysleep 0` (ask first) |

## 2. The network path

Run from a machine on the **clients'** network, against the address the clients use:

```bash
bash ~/.claude/skills/sunshine-streaming/scripts/sunshine-net-probe.sh macbook 192.168.1.2
```

- TCP is tested by connecting to Sunshine itself.
- UDP is tested by starting a throwaway `nc -u -l` on each idle port on the host over
  ssh, sending three datagrams, and checking they arrived. `nc -u` without a listener
  "succeeds" whatever happens, so never trust a UDP send alone.
- Ports busy with a live session are skipped; retest when idle.
- To tell router from host: if a port fails through the router, run the same listener
  and connect to the host's **LAN** address from the host itself. Works there but not
  through the router = a forwarding rule is missing or set to the wrong protocol
  (UDP 48000 was once entered as TCP: video worked, sound did not).
- macOS application firewall: `/usr/libexec/ApplicationFirewall/socketfilterfw --getglobalstate`.

## 3. What the client asked for

```bash
bash ~/.claude/skills/sunshine-streaming/scripts/sunshine-client-modes.sh
/usr/bin/grep -a 'active sessions' ~/.config/sunshine/sunshine.log | tail -3
```

At `info` log level the requested resolution is recorded only when `dd_resolution_option`
tries a mode change (`Changing macOS display modes to:`). `Minimum FPS target set to ~15fps`
marks an e-ink client. Two live sessions share one display mode: the second is scaled,
which looks stretched.

## 4. Logs and crash reports

```bash
L=~/.config/sunshine
tail -50 $L/sunshine.log            # current run only; earlier runs are sunshine.log.1 .. .4
cat $L/launchd.err.log              # stderr, uncaught exceptions
cat $L/watchdog.log                 # writes only when something is wrong
sed -n '/Currently available display devices/,/^]/p' $L/sunshine.log   # displays + device_ids
ls -lt ~/Library/Logs/DiagnosticReports/ | /usr/bin/grep -i sunshine
sample $(launchctl print gui/$(id -u)/local.sunshine | awk '/^\tpid =/{print $3}') 3   # if alive but stuck
```

Signatures worth knowing on sight:

| Log line | Meaning |
|---|---|
| `Hang detected! Session failed to terminate in 10 seconds.` ~10 s after `CLIENT DISCONNECTED` | family 6, upstream bug; KeepAlive restarts in ~1 s |
| `10 seconds passed, yet Sunshine's still running: Forcing shutdown` | family 1, shutdown watchdog |
| `Requested macOS display mode is not available` / `DisplayModePrepFailed` | the client asked for a mode the display does not advertise |
| `Client certificate identity is not enabled` | duplicate pairing records, not a missing pairing |
| `Configuring selected display (N)` then `Video setup failed` x4 | pinned display does not exist |

Crash reports: the `.ips` files are JSON after the first line. The faulting thread and its
frames identify the family; `TaskPool::worker` + `stream::session::join` is family 6.

## Shell traps on these Macs

- `grep` is `ggrep -i` (ignores case). Use `/usr/bin/grep` when case matters.
- Foreground `sleep` is blocked for the agent; inside an ssh command it is fine.
- BSD `ps` has `etime`, not `etimes`.
- `ssh -x` avoids the `X11 forwarding request failed` line polluting output.
- zsh aborts the whole line on an unmatched glob; quote patterns.
