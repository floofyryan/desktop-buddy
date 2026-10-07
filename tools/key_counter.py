#!/usr/bin/env python3
"""Counts keystrokes system-wide for Desktop Buddy.

Only the *number* of key presses is sent to the game (over a localhost TCP
connection); which keys were pressed is never recorded or sent anywhere.
Holding a key down counts once, so auto-repeat doesn't earn extra coins.

The game starts this automatically. You can also run it yourself, e.g. at
login, and it will keep counting while the game is closed and hand over the
total the next time the game starts:

    python3 tools/key_counter.py

Requires: pip install pynput
"""

import argparse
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
                while True:
                    time.sleep(0.25)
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
