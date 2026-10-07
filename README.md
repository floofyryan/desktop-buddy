# Desktop Buddy

A little desktop pet built with [Godot 4](https://godotengine.org) (4.4+). It lives on top of your other windows, walks along the taskbar, and can be picked up and thrown.

## Running

1. Install Godot 4.4 or newer (the standard build; you don't need the .NET build).
2. Open Godot, click **Import**, and select this folder's `project.godot`.
3. Press **F5** (Run Project).

| Input | Action |
| --- | --- |
| Left-drag | Pick up and throw |
| Double-click | Jump |
| Right-click | Quit |

## How it works

The whole OS window *is* the buddy. Project settings make the 128×128 window borderless, always on top, and per-pixel transparent. `buddy.gd` then:

- moves the **window itself** (`get_window().position`) to walk, fall, and get dragged around the screen;
- uses `DisplayServer.screen_get_usable_rect()` so the floor is the top of the taskbar or dock;
- sets `Window.mouse_passthrough_polygon` so only the body catches clicks and the transparent corners click through to the apps underneath.

The buddy is drawn in code (`_draw()`), so there are no art assets yet. To use sprites, add an `AnimatedSprite2D` child and switch animations in `_set_state()`.

## Platform notes

- **Windows / macOS / Linux X11**: transparency and click-through work.
- **Linux Wayland**: Godot uses X11 by default (through XWayland on Wayland desktops), which works. Don't turn on Godot's native Wayland driver: Wayland doesn't let apps set their own window position, so the buddy couldn't move.
- Exported builds keep these window settings. Use **Project → Export** to build them.
