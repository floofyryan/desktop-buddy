# Desktop Buddy

A little pixel-art pilot built with [Godot 4](https://godotengine.org) (4.4+) that lives on top of your other windows. **Typing earns coins**: every key you press anywhere on your computer is worth 1 coin, more during a typing combo. Spend coins in the Garage on vehicles, outfits, paint jobs and upgrades.

## Quick start (Windows, no installs)

Every push builds a ready-to-run zip on GitHub: open the repository's **Actions** tab, then the latest **Windows build** run, and download **DesktopBuddy-windows** under *Artifacts*. Unzip it anywhere and run `DesktopBuddy.exe`. The zip includes `key_counter.exe`, so you don't need Python.

Pushing a tag such as `v1.0` also publishes the zip as a GitHub release.

> Some antivirus tools are suspicious of small programs that read the keyboard. If `key_counter.exe` gets blocked, delete it and set up Python as below. The game then uses `key_counter.py` instead.

## Setup from source (Windows)

1. Install **Godot 4.4 or newer** (the standard build; you don't need the .NET build).
2. Install **Python 3** from python.org and tick **"Add python.exe to PATH"** in the installer.
3. In this folder, open PowerShell and install the keyboard library:
   ```powershell
   python -m pip install -r tools\requirements.txt
   ```
4. Open Godot, click **Import**, select `project.godot`, and press **F5**.

The game starts the key counter automatically. The Garage shows whether it's connected.

## Controls

| Input | Action |
| --- | --- |
| Type anywhere | Earn coins; the buddy gets excited and speeds up |
| Left-drag | Pick up and throw |
| Rub the mouse over it | Pet it |
| Double-click | Vehicle trick: jump, honk, take off or loop, warp, breathe fire |
| Right-click (or the tray icon) | Menu: Garage, Pause typing coins, Mute sounds, Start with Windows, Quit |
| Left-click the tray icon | Open the Garage |

## What you can unlock

**Vehicles:** each one moves differently.

| Vehicle | Price | How it moves |
| --- | --- | --- |
| On Foot | free | Walks along the taskbar |
| Little Car | 3,000 | Drives along the taskbar |
| Sailboat | 8,000 | Sails along the bottom on its own little sea |
| Prop Plane | 20,000 | Takes off, flies laps of the screen, does loops, lands |
| Magic Carpet | 35,000 | Glides and swoops across the screen trailing sparkles |
| Flying Saucer | 50,000 | Hovers anywhere, comes to visit your mouse cursor |
| Dragon | 100,000 | Flaps around on a wavy path, breathes fire on combos |

**Outfits:** 9 hats, 6 suits and 4 extras (sunglasses, scarf, goggles, cape).
**Paint:** 9 colours that apply to every vehicle, including Gold and an animated Rainbow.
**Car decals:** a racing stripe, a lucky number 7, and flames.
**Engine:** 3 upgrades that speed up every vehicle, up to x2.5.

Some items can't be bought: they're **achievement rewards** (Golden Helmet, Flower Crown, Cape, Royal Robe, Solid Gold and Rainbow paint, Hot Flames decal).

## Ways to earn

- **Typing:** 1 coin per key. Holding a key down counts once.
- **Combos:** keep typing at 3+ keys/second for a few seconds for **x1.5** coins, or 6+ keys/second for **x2**. Vehicles shoot boost flames while a combo is going.
- **Daily bonus:** +500 coins after your first 1,000 keys each day.
- **Achievements:** 13 of them, for total keys, your best day, day streaks (500+ keys a day), combos, petting and throwing your buddy, and collecting. See the Garage's **Achievements** tab.

The **Stats** tab shows keys today, best day, streak and a 14-day chart.

## Little touches

- The buddy **falls asleep** after 5 minutes without typing or clicks (flying vehicles land first) and drops to 10 FPS to save CPU. Typing or clicking wakes it up.
- It says hello, chats now and then, and cheers when you unlock something. Pet it and it gets hearts.
- It remembers where it was on screen and comes back there next time.
- It breathes, blinks, squashes when it lands and stretches when it jumps, and casts a soft shadow on the taskbar. Fire, sparkles and lights glow.
- Retro sound effects are generated in code (no audio files). Mute them from the menu.
- On Windows it hides from the **taskbar and Alt-Tab** and has a **tray icon** instead.

## How typing is counted

Godot only sees keys typed while its own window is focused, so `tools/key_counter.py` listens system-wide with [pynput](https://pypi.org/project/pynput/) and sends the game **only the number** of key presses, over a localhost-only connection. Which keys you pressed is never recorded.

You can also run the counter yourself (`python tools\key_counter.py`). It keeps counting while the game is closed and hands the total over the next time the game starts.

**Windows notes:**
- Keys typed into windows running as administrator (Task Manager, an admin terminal) aren't counted. Windows doesn't let normal apps see them.
- The key counter is also what hides the buddy from the taskbar, so if it isn't running, the buddy shows in the taskbar.
- **Start with Windows** adds a `DesktopBuddy` entry under *HKCU\…\CurrentVersion\Run*. If you move the game, toggle it off and on again so the entry points to the new location.

**Other OSes:** on macOS, allow the app running Python under *System Settings → Privacy & Security → Input Monitoring*. On Linux, it works on X11 but not Wayland. The tray icon is Windows and macOS only.

## Project layout

| Path | What it is |
| --- | --- |
| `scripts/buddy.gd` | The buddy window: dragging, sleep, speech bubbles, particles, menu, tray |
| `scripts/vehicles/` | One script per vehicle. `vehicle.gd` is the base class with ground movement |
| `scripts/catalog.gd` | **All unlockables, prices and achievements.** Add new items here |
| `scripts/game_state.gd` | Coins, stats, combos, achievements, save/load (autoload) |
| `scripts/garage.gd` | The Garage window |
| `scripts/ui_theme.gd` | The Garage's look: colours, buttons, tabs and font |
| `scripts/paint.gdshader` | Recolours vehicle paint while keeping its shading |
| `scripts/sfx.gd` | Synthesized sound effects (autoload) |
| `scripts/key_counter.gd` | Talks to the keystroke counter (autoload) |
| `scripts/autostart.gd` | "Start with Windows" |
| `tools/key_counter.py` | System-wide keystroke counter; also hides the window from the taskbar on Windows |
| `tools/make_sprites.py` | Draws all the pixel art in `art/` |
| `tools/spritekit.py` | The shape-shading toolkit `make_sprites.py` uses |
| `fonts/` | [Pixelify Sans](https://github.com/eifetx/Pixelify-Sans), under the SIL Open Font License (`fonts/OFL.txt`) |

Progress is saved to Godot's user data folder as `save.json` (on Windows: `%APPDATA%\Godot\app_userdata\Desktop Buddy`). When run from the editor, the Garage has a **+1000 coins (debug)** button.

## Art

All of the art is drawn by `tools/make_sprites.py` out of shapes (ellipses, rounded boxes, polygons). Each part is shaded as if lit from the top left and outlined in a darker shade of its own colour, using a cosy palette in `tools/spritekit.py`. To change the art, edit the script and run it (it needs `pip install numpy pillow`):

```bash
python3 tools/make_sprites.py
```

Images are drawn at **2x detail**: one pixel in `art/` is 2 screen pixels, and the game draws them at half size (`Buddy.ART_RES`). The buddy is 32×44 pixels.

**Paint:** vehicle parts that take the paint job are in separate `_paint.png` images, drawn in five greys (`spritekit.PAINT_GREYS`). `scripts/paint.gdshader` turns those greys into a shaded ramp of the paint colour, with cool shadows and warm highlights.

**Hand-drawn art:** you can draw over any PNG in `art/` (e.g. in Aseprite), keeping its canvas size and position, and stop running the generator, or delete just that item's function from it. Keep paint layers to the five paint greys.

## Adding content

- **Hat, suit or extra:** add a function that draws it to `HATS`, `SUITS` or `EXTRAS` in `tools/make_sprites.py` (or draw a 32×44 PNG lined up with `art/pilot_idle.png`, with only the new pixels), and add an entry to `HATS`, `SUITS` or `EXTRAS` in `scripts/catalog.gd`.
- **Paint:** add a colour to `PAINTS`.
- **Vehicle:** add art as `art/vehicles/<id>_front0_paint.png` / `_lines.png` (more frames: `front1`, ...; a `back` layer is drawn behind the pilot). Write `scripts/vehicles/<id>.gd` extending `Vehicle` (copy `car.gd` for something that drives, or `dragon.gd` for something that flies), and add it to `VEHICLES`. Vehicles are laid out on a 48×48 grid of art pixels (96×96 image pixels).
- **Achievement:** add an entry to `ACHIEVEMENTS` with a stat, a goal and a reward.

## Building it yourself

The **Windows build** workflow (`.github/workflows/windows-build.yml`) does this automatically. To do it by hand:

1. **Project → Export**, choose the included **Windows Desktop** preset, and export (Godot offers to download the export templates).
2. Put `key_counter.exe` (built with `pyinstaller --onefile --noconsole tools/key_counter.py`) or `tools\key_counter.py` next to the exported `.exe`.
3. Run the `.exe` and switch on **Start with Windows** from the right-click menu.
