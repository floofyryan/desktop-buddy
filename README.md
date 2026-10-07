# Desktop Buddy

A little pixel-art pilot built with [Godot 4](https://godotengine.org) (4.4+) that lives on top of your other windows and drives around your taskbar. **Typing earns coins**: every key you press anywhere on your computer is worth 1 coin. Spend coins in the Garage on vehicles, outfits, paint jobs and upgrades.

## Setup

1. Install Godot 4.4 or newer (the standard build; you don't need the .NET build).
2. Install Python 3 and the keyboard library the key counter uses:
   ```bash
   pip install -r tools/requirements.txt
   ```
3. Open Godot, click **Import**, select this folder's `project.godot`, and press **F5** (Run Project).

The game starts the key counter automatically. The Garage window shows whether it's connected.

| Input | Action |
| --- | --- |
| Type anywhere | Earn coins (the buddy gets excited and speeds up) |
| Left-drag | Pick up and throw |
| Double-click | Jump |
| Right-click | Menu: Garage, Quit |

## How typing is counted

Godot only sees keys typed while its own window is focused, so `tools/key_counter.py` listens system-wide with [pynput](https://pypi.org/project/pynput/) and sends the game **only the number** of key presses, over a localhost-only connection. Which keys you pressed is never recorded. Holding a key down counts once.

You can also run `python3 tools/key_counter.py` yourself, e.g. at login. It keeps counting while the game is closed and hands the total over the next time the game starts.

**Per-OS notes:**
- **Windows:** works out of the box. The game launches it with `pythonw`, so no console window appears.
- **macOS:** the first time, allow the app running Python (Terminal or Godot) under *System Settings → Privacy & Security → Input Monitoring* (and *Accessibility* if asked).
- **Linux:** works on X11. On Wayland, apps can't see global key presses, so log in to an X11 session to earn coins from typing.

## Project layout

| Path | What it is |
| --- | --- |
| `scripts/buddy.gd` | The buddy: movement, states, drawing, typing reactions |
| `scripts/catalog.gd` | **All unlockables and prices.** Add new items here |
| `scripts/game_state.gd` | Coins, owned items, loadout, save/load (autoload) |
| `scripts/key_counter.gd` | Receives keystroke counts from the helper (autoload) |
| `scripts/garage.gd` | The Garage shop window |
| `tools/key_counter.py` | System-wide keystroke counter |
| `tools/make_sprites.py` | Generates the placeholder pixel art in `art/` |
| `art/` | Sprites: pilot 16×22, hats/suits drawn over the pilot, car 32×20 |

Progress is saved to Godot's per-user data folder as `save.json`. In the editor: **Project → Open User Data Folder**.

When run from the editor, the Garage has a **+1000 coins (debug)** button for testing.

## Adding content

- **New hat or suit:** draw a 16×22 PNG lined up with `art/pilot_idle.png` (only the hat or clothes pixels), save it in `art/`, and add an entry to `HATS` or `SUITS` in `scripts/catalog.gd`.
- **New paint:** add a colour to `PAINTS`. The car's paint layer (`art/car_paint.png`) is white or grey and gets tinted by that colour.
- **Real art:** draw over the PNGs in `art/` (e.g. in Aseprite), keeping the canvas sizes. `tools/make_sprites.py` only generates the placeholders.

## Platform notes

- Transparency and click-through work on Windows, macOS and Linux X11.
- On Linux Wayland, Godot uses X11 by default (through XWayland), so the window works. Don't turn on Godot's native Wayland driver: the buddy couldn't move its window.
- Exported builds: put `tools/key_counter.py` next to the exported executable.
