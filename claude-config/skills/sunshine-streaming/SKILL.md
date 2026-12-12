---
name: sunshine-streaming
description: Run, diagnose and tune the Sunshine game-stream servers on gfgkmn's Macs (Mac mini, MacBook Pro) and the Moonlight clients that connect to them (BOOX and Hanvon e-ink tablets, Google TV, iPad). Use when Moonlight cannot find, pair with or connect to a host; on "certificate verification failed"; a black, frozen, stretched, letterboxed or blurry stream; text too small; picking a resolution, FPS or bitrate for a client; adding or switching BetterDisplay virtual screens; installing Sunshine on another Mac; or making a host reachable across routers.
allowed-tools: Bash, Read, Edit, Write
---

# Sunshine + Moonlight

Start every task by measuring, not by reading config:

```bash
S=~/.claude/skills/sunshine-streaming/scripts
bash $S/sunshine-health.sh                               # on this host
ssh -x macbook 'bash -s' < $S/sunshine-health.sh         # on the other Mac
bash $S/sunshine-net-probe.sh macbook 192.168.1.2        # from the clients' network
bash $S/sunshine-display-modes.sh                        # points vs pixels, current mode
```

Then open the reference for the job:

| Job | Read |
|---|---|
| Which hosts, clients, networks exist; current setup | `references/hosts.md` |
| Something is broken: probe, read logs, match a failure | `references/probe.md` |
| Install Sunshine on a new Mac, as a service, reachable across routers | `references/deploy.md` |
| Text size, full screen vs black bands, blur; BetterDisplay virtual screens | `references/displays.md` |
| Moonlight settings per device; finding the best config; pairing | `references/clients.md` |
| Why the setup looks like this (six failure families, with evidence) | `references/failure-families.md` |

## Rules that hold everywhere

- **Running + ports bound + HTTP 200 is not health.** A server with no encoder passes all
  three and cannot stream. The verdict is `Found H.264 encoder` and zero
  `Video setup failed` in the current `sunshine.log`.
- **Never `brew services start|stop|restart sunshine`.** It rewrites or deletes the
  hand-made LaunchAgent (drops `KeepAlive`). Use `launchctl kickstart -k
  gui/$(id -u)/local.sunshine`. `launchctl stop` does nothing useful under KeepAlive.
- **Never pin a numeric `output_name`.** Display ids renumber whenever a display is added
  or removed. With one display, use no pin; with several, a `macos-cg-…` device_id.
- **The client owns resolution, FPS and bitrate.** The server stores nothing per client.
  Set each Moonlight once.
- **Three numbers, three effects.** Aspect ratio decides full screen vs black bands;
  pixels decide sharpness; points decide text size. See `references/displays.md`.
- **Re-pairing makes certificate errors worse** on build 2026.914. Deduplicate instead.
- After `brew upgrade sunshine`, re-grant Screen Recording and Accessibility to the new
  Cellar path: the binary is ad-hoc signed, so the grant does not carry over.
- `bootout` + `bootstrap` resets launchd's `runs` to 1. That is not a crash loop.

## Boundary

Installing or upgrading Sunshine, changing a host's LaunchAgents, `pmset`, BetterDisplay
settings, or anything on the other Mac needs gfgkmn's approval unless they asked for that
action. Router changes and privacy grants are theirs to do in person: give exact steps,
then verify with the scripts above.
