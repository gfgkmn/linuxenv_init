# Hosts, clients and networks

State as of 2026-11-30. Anything here can drift: confirm with `scripts/sunshine-health.sh`
before relying on it. Both hosts run the same build, `2026.914.233613`, from the
`lizardbyte/homebrew` tap, under the same two LaunchAgents.

## Network

```
          router A  192.168.50.0/24                router B  192.168.18.0/24
  ┌──────────────────────────────────┐      ┌──────────────────────────────┐
  │ Mac mini        192.168.50.167   │      │ MacBook Pro   192.168.18.170 │
  │ BOOX, Hanvon, Google TV, iPad    │─────▶│                              │
  └──────────────────────────────────┘      └──────────────────────────────┘
        clients reach the MacBook at 192.168.1.2 = router B's address,
        port-forwarded same-port to 192.168.18.170
```

- The clients share router A with the Mac mini, so they reach it directly.
- The MacBook is behind router B. Do not change this topology; gfgkmn wants it kept.
  Router B forwards, all to `192.168.18.170`, same external and internal port:
  TCP 22, 47984, 47989, 48010; UDP 47998, 47999, 48000, 48002, 48010.
  47990 (admin web UI) is deliberately **not** forwarded.
- Moonlight's automatic discovery (mDNS) does not cross routers. Clients add the
  MacBook by hand as `192.168.1.2`.
- Verify the path with `scripts/sunshine-net-probe.sh macbook 192.168.1.2`.

## Mac mini (user `fhqgqj`, ssh `macmini`)

- Usually headless: the DELL U2725QE is often moved to the MacBook. The framebuffer is a
  BetterDisplay virtual screen, **one connected at a time**, swapped per client:

  | Virtual screen | Shape | Resolution source | Refresh |
  |---|---|---|---|
  | Virtual 4:3 Boox | 4:3 (aspect fields still say 16:10) | custom list: 3200×2400, 1600×1200 | 30, 60 |
  | Virtual 4:3 Hanvon | 4:3 | generated ladder (custom list off) | 30 |
  | Virtual 16:9 Google TV | 16:9 | custom list: 1920×1080, 960×540, 1280×720 | 60 |

- `sunshine.conf`: **no `output_name` pin** (one display at a time, nothing to choose),
  plus `dd_configuration_option = verify_only`, `dd_resolution_option = auto`,
  `dd_refresh_rate_option = auto`, `dd_config_revert_on_disconnect = enabled`.
- `pmset`: `sleep 0`, `displaysleep 0` (required, see failure family 3).
- Paired: Hanvon m10, boox paper, yuhe ipad, eink, GoogleTV.
- Watchdog alerts go to Telegram once `~/.config/sunshine/.watchdog_telegram` exists
  (`TG_TOKEN=`, `TG_CHAT=`, mode 600). Not created yet.
- Expected noise: a crash report after most client disconnects (failure family 6).

## MacBook Pro (user `gfgkmn`, ssh `macbook`, reached at `192.168.1.2`)

- Someone works at it. Three real monitors: DELL U2725QE (main, 3360×1890 scaled),
  the built-in Color LCD, DS-DP (1800×3200, portrait). BetterDisplay installed; no
  virtual screens for streaming yet.
- `sunshine.conf`: no pin, so it streams the main display. `dd_*` deliberately **off**:
  a connecting client must not resize the desktop of the person sitting there.
- `pmset`: `sleep 0`, `displaysleep 180`. Left alone on purpose (a laptop in use).
- Paired so far: Android Boox. The other devices pair with this host separately; a host
  pairing does not transfer.
- Privacy grants given to `/opt/homebrew/Cellar/sunshine/2026.914.233613/bin/sunshine`:
  Screen Recording, Accessibility. Must be redone after every `brew upgrade`.

## Clients

| Device | Panel | Shape | Notes |
|---|---|---|---|
| BOOX (`boox paper`, `Android Boox`) | 3200×2400 | 4:3 | e-ink; Sunshine sees ~15 fps minimum target |
| Hanvon m10 (`Hanvon m10`) | not measured | 4:3 | e-ink |
| `eink` | not identified | — | a paired record; which device it is was not established |
| Google TV (`GoogleTV`) | 1920×1080 output | 16:9 | 60 Hz |
| iPad (`yuhe ipad`) | not measured | — | |

`scripts/sunshine-client-modes.sh` prints the modes clients have actually requested.
