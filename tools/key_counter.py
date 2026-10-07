#!/usr/bin/env python3
"""Counts keystrokes system-wide for Desktop Buddy.

Only the *number* of key presses is sent to the game (over a localhost TCP
connection); which keys were pressed is never recorded or sent anywhere.
Holding a key down counts once, so auto-repeat doesn't earn extra coins.

On Windows it also hides the buddy's window from the taskbar and Alt-Tab
when the game asks (Godot can't do that itself).

The game starts this automatically. You can also run it yourself, e.g. at
login, and it will keep counting while the game is closed and hand over the
total the next time the game starts:

    python3 tools/key_counter.py

Requires: pip install pynput
"""

import argparse
import select
import socket
import sys
import threading
import time

try:
    from pynput import keyboard
except ImportError as e:
    # Also raised when pynput is installed but can't reach the display/keyboard.
    sys.exit("Could not load pynput: %s\nIf it isn't installed, run: pip install pynput" % e)

_count = 0
_held = set()
_lock = threading.Lock()


def _on_press(key):
    global _count
    with _lock:
        if key in _held:
            return  # auto-repeat
        _held.add(key)
        _count += 1


def _on_release(key):
    with _lock:
        _held.discard(key)


def _take():
    global _count
    with _lock:
        n, _count = _count, 0
    return n


def _give_back(n):
    global _count
    with _lock:
        _count += n


def hide_from_taskbar(hwnd):
    """Turns the window into a 'tool window', which Windows leaves out of the taskbar and Alt-Tab."""
    if sys.platform != "win32":
        return
    import ctypes
    user32 = ctypes.windll.user32
    gwl_exstyle, ws_ex_toolwindow, ws_ex_appwindow = -20, 0x80, 0x40000
    get_style = getattr(user32, "GetWindowLongPtrW", user32.GetWindowLongW)
    set_style = getattr(user32, "SetWindowLongPtrW", user32.SetWindowLongW)
    get_style.restype = set_style.restype = ctypes.c_ssize_t
    get_style.argtypes = [ctypes.c_void_p, ctypes.c_int]
    set_style.argtypes = [ctypes.c_void_p, ctypes.c_int, ctypes.c_ssize_t]
    style = get_style(hwnd, gwl_exstyle)
    set_style(hwnd, gwl_exstyle, (style | ws_ex_toolwindow) & ~ws_ex_appwindow)
    # The taskbar only notices the change when the window is shown again.
    user32.ShowWindow(ctypes.c_void_p(hwnd), 0)  # SW_HIDE
    user32.ShowWindow(ctypes.c_void_p(hwnd), 4)  # SW_SHOWNOACTIVATE


def _handle_commands(sock, pending):
    """Reads any commands the game sent. Raises OSError if the game disconnected."""
    while select.select([sock], [], [], 0)[0]:
        data = sock.recv(4096)
        if not data:
            raise ConnectionError("game disconnected")
        pending += data
        *lines, pending = pending.split(b"\n")
        for line in lines:
            parts = line.decode("utf-8", "replace").split()
            if len(parts) == 2 and parts[0] == "hide_from_taskbar":
                try:
                    hide_from_taskbar(int(parts[1]))
                except (OSError, ValueError) as e:
                    print("Could not hide from taskbar:", e, flush=True)
    return pending


def main():
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--port", type=int, default=47811)
    parser.add_argument("--exit-with-game", action="store_true",
                        help="exit when the game disconnects (used when the game launches us)")
    args = parser.parse_args()

    listener = keyboard.Listener(on_press=_on_press, on_release=_on_release)
    listener.daemon = True
    listener.start()

    started = time.monotonic()
    was_connected = False
    while True:
        try:
            with socket.create_connection(("127.0.0.1", args.port), timeout=5) as sock:
                was_connected = True
                print("Connected to Desktop Buddy.", flush=True)
                pending = b""
                while True:
                    time.sleep(0.25)
                    pending = _handle_commands(sock, pending)
                    n = _take()
                    try:
                        # Send even when 0 so a closed game is noticed quickly.
                        sock.sendall(b"%d\n" % n)
                    except OSError:
                        _give_back(n)
                        raise
        except OSError:
            if args.exit_with_game and (was_connected or time.monotonic() - started > 30):
                return
            time.sleep(2)


if __name__ == "__main__":
    main()
