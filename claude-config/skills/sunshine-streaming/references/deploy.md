# Deploying Sunshine on a Mac

The procedure that brought up the MacBook on 2026-11-30, end to end. Each step ends with
the check that proves it. Run commands on the target host (over `ssh -x <host>` when
working remotely). `S=~/.claude/skills/sunshine-streaming/scripts`.

## 1. Survey (read-only)

```bash
scutil --get ComputerName; sw_vers -productVersion; uname -m
brew --version | head -1; ls -d "$(brew --prefix)"/Cellar/sunshine 2>/dev/null || echo "not installed"
ipconfig getifaddr en0                                 # the host's LAN address
system_profiler SPDisplaysDataType | grep -E "^\s{8}[^ ].*:$|Resolution|Main Display"
ls -d /Applications/BetterDisplay.app; ls ~/Library/LaunchAgents | grep -i sunshine
```

Decide now: headless (virtual screen) or a person at real monitors (no `dd_*`).

## 2. Install

Not in homebrew-core:

```bash
brew install lizardbyte/homebrew/sunshine
```

After the install (or the first `sunshine --version`) `~/.config/sunshine/` holds a default
`sunshine.conf`, `apps.json` and `credentials/`. Keep `credentials/` (the host's identity:
re-creating it un-pairs every client).

## 3. Config

Start from nothing; every line must have a reason. Template for a host with a person at
it:

```
# No output_name pin: Sunshine streams the main display. Pin a macos-cg-... device_id
# (never a numeric id) only if the wrong monitor is streamed.
# dd_* left off: a connecting client must not resize the desktop of whoever sits here.
```

For a headless host with one virtual screen at a time, add the `dd_*` block from
`references/displays.md`.

## 4. The service

```bash
for f in local.sunshine local.sunshine-watchdog; do
  sed "s|__HOME__|$HOME|g" $S/$f.plist.template > ~/Library/LaunchAgents/$f.plist
done
cp $S/sunshine-watchdog.sh $S/sunshine-display-modes.sh $S/display-modes.swift \
   $S/sunshine-client-modes.sh ~/.config/sunshine/
plutil -lint ~/Library/LaunchAgents/local.sunshine*.plist
launchctl bootstrap gui/$(id -u) ~/Library/LaunchAgents/local.sunshine.plist
launchctl bootstrap gui/$(id -u) ~/Library/LaunchAgents/local.sunshine-watchdog.plist
```

`local.sunshine` has `RunAtLoad` + `KeepAlive` and points at the `opt` symlink, so
upgrades swap the binary without touching the agent. Never `brew services` (it rewrites
or deletes this plist). The watchdog runs every 60 s: restarts hangs (states A, B),
reports a missing encoder (state C) without restarting.

**Check:** `bash $S/sunshine-health.sh` shows 4 ports and http 200. The encoder line will
fail until step 5: `No screen capture permission!` is expected here.

## 5. Privacy grants (in person, at the host)

The binary is ad-hoc signed, so grants attach to the versioned Cellar path:

```bash
readlink -f "$(brew --prefix)/opt/sunshine/bin/sunshine"
# /opt/homebrew/Cellar/sunshine/2026.914.233613/bin/sunshine
```

System Settings → **Privacy & Security** → **Screen Recording** → `+` → Cmd-Shift-G →
paste that path. Then the same under **Accessibility** (in the Privacy & Security list,
scroll down; the separate "Accessibility" item in the sidebar is the wrong one). To open
the right pane remotely:

```bash
open "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility"
```

Then `launchctl kickstart -k gui/$(id -u)/local.sunshine`.

**Check:** health shows `encoder found` and 0 × `No screen capture permission`.
Without Accessibility, video works and input does nothing.

## 6. Reachability from the clients

Same LAN as the clients: nothing to do; Moonlight discovers the host.

Behind another router (keep the topology; add forwards next to the existing ones), to the
host's LAN address, **same external and internal port**:

| Protocol | Ports |
|---|---|
| TCP | 47984, 47989, 48010 |
| UDP | 47998, 47999, 48000, 48002, 48010 |

- Same-port matters: Sunshine tells clients its own port numbers, so a remapped port
  pairs but cannot stream.
- Never forward 47990, the admin web UI.
- Reserve the host's LAN address in that router's DHCP, or the rules point at nothing.
- Port ranges (TCP 47984-48010, UDP 47998-48010) work too.

**Check, from the clients' network:** `bash $S/sunshine-net-probe.sh <ssh-host> <address>`
→ `== all reachable`. It names any missing or mis-typed rule.

## 7. Pair

1. On the host, `https://localhost:47990` → create the admin login → **PIN** page.
2. On each device: Moonlight → **Add host manually** → the address clients use.
3. Type the 4-digit PIN the device shows into the web UI.

Each host pairs separately. Then set each device's stream settings once
(`references/clients.md`).

## 8. Power

Headless host: `sudo pmset -a displaysleep 0 sleep 0` (failure family 3). A laptop with a
person at it: leave it, but know that capture can fail if a client connects while every
display is asleep. Both are gfgkmn's call.

## 9. Final check

```bash
bash $S/sunshine-health.sh                              # every line OK
launchctl kill SIGKILL gui/$(id -u)/local.sunshine      # KeepAlive test: comes back, runs +1
```

## Upgrading later

```bash
brew upgrade sunshine && launchctl kickstart -k gui/$(id -u)/local.sunshine
bash $S/sunshine-health.sh      # expect "No screen capture permission" -> redo step 5 with the new path
```
