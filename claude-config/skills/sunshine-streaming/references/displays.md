# Displays: size, shape, sharpness, and BetterDisplay

## Three numbers, three effects

| You want | Decided by | Rule |
|---|---|---|
| Fills the client screen, no black bands | **aspect ratio** | equal to the client panel's aspect |
| Sharp, not blurry | **pixels** | equal to the client panel's pixel count |
| Big text | **points** | fewer points = bigger text |

Every macOS mode has two sizes. **Points** are the logical desktop; text size follows only
them. **Pixels** are what is rendered and what Sunshine streams. HiDPI means pixels =
2 × points: big text and sharp. A 1× mode (points = pixels) at a small size is big but is
upscaled by the client: blurry.

Worked example, BOOX (4:3, 3200×2400):

| Mode | Result |
|---|---|
| 1920×1080 | 16:9 on a 4:3 panel → black bands top and bottom |
| 3200×2400 pt / 3200×2400 px (1×) | fills, sharp, tiny text |
| 1600×1200 pt / 1600×1200 px (1×) | fills, big text, blurry (client upscales 2×) |
| **1600×1200 pt / 3200×2400 px (HiDPI)** | **fills, sharp, 2× text: the answer** |

**2× is the ceiling.** macOS has no 4× scaling, so points = panel ÷ 2 is the biggest text
that stays pixel-perfect. Beyond that, raise font size in apps or macOS accessibility,
not resolution.

Then set Moonlight's resolution to the **pixel** number (here 3200×2400).

Font-size ladder for a 16:9 display (Google TV):

| Points (pick this on the Mac) | Pixels (set this in Moonlight) | Text |
|---|---|---|
| 640×360 | 1280×720 | 3× |
| 960×540 | 1920×1080 | 2× |
| 1280×720 | 2560×1440 | 1.5× |
| 1920×1080 | 3840×2160 | 1× |

## Seeing what you have

```bash
bash ~/.claude/skills/sunshine-streaming/scripts/sunshine-display-modes.sh
# === display id 61  current: 2560x1920 px / 1280x960 pt ===
#   1600x1200 3200x2400 30 YES
```

It lists every mode, including the 1× duplicates macOS hides. macOS never shows the word
"HiDPI": System Settings lists point sizes, and the blurry 1× entries appear only when
Option-clicking the list. Always verify the `current:` line after switching.

## Selecting a mode: GUI only

HiDPI modes **cannot be set from a script.** `CGDisplaySetDisplayMode` and
`CGCompleteDisplayConfiguration` return `1001` (illegal argument) for them, and
`CGDisplayCopyAllDisplayModes(id, nil)` lists only the 1× modes. System Settings and
BetterDisplay use private APIs. Do not write another mode-setter; tell gfgkmn which
entry to pick:

- **BetterDisplay menu-bar icon → the display → Resolution.** Prefer this: it separates
  HiDPI from low-resolution entries.
- System Settings → Displays: works, but shows point sizes only and can hand over the
  1× duplicate.

(Untried: BetterDisplay's own CLI `betterdisplaycli`, which is not installed. Installing
it needs approval.)

## BetterDisplay virtual screens

A virtual screen is a display with no hardware: the framebuffer for a headless host, one
per client shape. Settings → Displays → the virtual screen. Its settings live in
`defaults read pro.betterdisplay.BetterDisplay`, keys suffixed `@VirtualScreen:<n>`
(the screen definition) and `@Display:<n>` (the display it produces):

| Key | Meaning |
|---|---|
| `customName@VirtualScreen:n` | the name; it does not set the shape |
| `aspectWidth`, `aspectHeight` | the shape the resolution ladder is generated from |
| `useResolutionList` | 1 = offer only `resolutionList`; absent/0 = generate a ladder |
| `resolutionList` | `[[w,h,0],...]`, **point** sizes; HiDPI doubles them into pixels |
| `multiplierStep` | step for derived sizes |
| `refreshRates` | e.g. `[30,60]`; e-ink needs only 30 |
| `connected@VirtualScreen:n` | which screens are live now |
| `defaultIsHiDPI@Display:n`, `hasHiDPI` | HiDPI available and default |

**Slider vs list.** The menu-bar Resolution control is a slider only when the display
offers a continuum. With `useResolutionList = 1` the screen offers only what you typed
(the Boox screen: 18 modes), so you get a short list. With it off, BetterDisplay
generates a ladder in 32-point steps from the aspect ratio (the Hanvon screen: ~150
modes) and the slider appears.

To build a screen for a client:

1. Create a virtual screen; set **aspect** = the client panel's aspect (4:3 for the
   e-ink tablets, 16:9 for the TV). The name is cosmetic: "Virtual 4:3 Boox" still
   carried `aspectWidth=16, aspectHeight=10` after a rename.
2. Leave **Use custom resolution list off** (you get the slider), or turn it on and enter
   the **point** sizes you want, e.g. `1600×1200` for a 3200×2400 panel.
3. Refresh rates: 30 for e-ink, 60 for the TV.
4. Connect it, pick the HiDPI mode, check `current:` with the script.

## One display per stream

Sunshine captures one display; one display holds one mode at a time. Two clients
streaming at once at different shapes collide: the first sets the geometry, the second
gets it scaled and looks stretched. On the Mac mini only one virtual screen is connected
at a time and the `output_name` pin is removed; when there is only one display there is
nothing to choose, and every pin went stale as screens were created and destroyed
(ids 29 → 43 → 49 → 53 → 55 → 56 → 61 within two days).

## Automatic mode switching (`dd_*`)

```
dd_configuration_option = verify_only     # the only mode macOS supports in 2026.914
dd_resolution_option = auto
dd_refresh_rate_option = auto
dd_config_revert_on_disconnect = enabled
```

Sunshine then switches the display to the client's requested size on connect and back on
disconnect, **but only to a mode the display already advertises.** Otherwise:

```
Error: Requested macOS display mode is not available for macos-cg-...!
Error: Display device configuration failed with result: DisplayModePrepFailed
```

It matches by **pixels**, which are ambiguous: 1920×1080 px is both `1920x1080 pt` (1×,
small text) and `960x540 pt` (HiDPI). A client asking for 1080p may land on the small-text
one. Matching the client to the current pixel size avoids any switch. Only on a headless
host: on a Mac with a person at it, `dd_*` would resize their desktop.
