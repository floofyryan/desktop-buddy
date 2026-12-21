#!/usr/bin/env python3
"""Counts keystrokes system-wide for Desktop Buddy.

Only the *number* of key presses is sent to the game (over a localhost TCP
connection); which keys were pressed is never recorded or sent anywhere.
Holding a key down counts once, so auto-repeat doesn't add extra steps.

On Windows it also hides the buddy's window from the taskbar and Alt-Tab
when the game asks (Godot can't do that itself).

The game starts this automatically. You can also run it yourself, e.g. at
login, and it will keep counting while the game is closed and hand over the
total the next time the game starts:

    python3 tools/key_counter.py

On Windows it listens with Raw Input: Windows hands it a copy of each key
press after the fact, so it never holds up your typing. (A keyboard hook,
which pynput uses, makes every key in every program wait for this script.)
Elsewhere it uses pynput: pip install pynput
"""

import argparse
import os
import select
import socket
import sys
import threading
import time

_count = 0
_held = set()
_lock = threading.Lock()


# Set once the listener is up (or has failed, with _listen_error saying why).
_listening = threading.Event()
_listen_error = None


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


def _listen_windows():
    """Counts key presses with Raw Input, in a hidden message-only window.

    Raw Input is delivered to us after the key has gone to the program you're
    typing in, so (unlike a low-level keyboard hook) it can't slow typing down,
    however busy this script is. Runs a message loop, so call it in a thread.
    """
    global _listen_error
    import ctypes
    from ctypes import wintypes

    user32 = ctypes.WinDLL("user32", use_last_error=True)
    kernel32 = ctypes.WinDLL("kernel32", use_last_error=True)
    WM_INPUT = 0x00FF
    RIDEV_INPUTSINK = 0x00000100  # also while another program has the focus
    RID_INPUT = 0x10000003
    RIM_TYPEKEYBOARD = 1
    RI_KEY_BREAK = 0x01  # key up
    RI_KEY_E0_E1 = 0x06  # tells apart keys sharing a code (e.g. both Enters)
    HWND_MESSAGE = wintypes.HWND(-3)
    LRESULT = ctypes.c_ssize_t
    WNDPROC = ctypes.WINFUNCTYPE(LRESULT, wintypes.HWND, wintypes.UINT, wintypes.WPARAM, wintypes.LPARAM)

    class WNDCLASSW(ctypes.Structure):
        _fields_ = [("style", wintypes.UINT), ("lpfnWndProc", WNDPROC), ("cbClsExtra", ctypes.c_int),
                    ("cbWndExtra", ctypes.c_int), ("hInstance", wintypes.HINSTANCE), ("hIcon", wintypes.HICON),
                    ("hCursor", wintypes.HANDLE), ("hbrBackground", wintypes.HBRUSH),
                    ("lpszMenuName", wintypes.LPCWSTR), ("lpszClassName", wintypes.LPCWSTR)]

    class RAWINPUTDEVICE(ctypes.Structure):
        _fields_ = [("usUsagePage", wintypes.USHORT), ("usUsage", wintypes.USHORT),
                    ("dwFlags", wintypes.DWORD), ("hwndTarget", wintypes.HWND)]

    class RAWINPUTHEADER(ctypes.Structure):
        _fields_ = [("dwType", wintypes.DWORD), ("dwSize", wintypes.DWORD),
                    ("hDevice", wintypes.HANDLE), ("wParam", wintypes.WPARAM)]

    class RAWKEYBOARD(ctypes.Structure):
        _fields_ = [("MakeCode", wintypes.USHORT), ("Flags", wintypes.USHORT), ("Reserved", wintypes.USHORT),
                    ("VKey", wintypes.USHORT), ("Message", wintypes.UINT), ("ExtraInformation", wintypes.ULONG)]

    class RAWINPUT(ctypes.Structure):
        _fields_ = [("header", RAWINPUTHEADER), ("keyboard", RAWKEYBOARD)]

    user32.DefWindowProcW.restype = LRESULT
    user32.DefWindowProcW.argtypes = [wintypes.HWND, wintypes.UINT, wintypes.WPARAM, wintypes.LPARAM]
    user32.GetRawInputData.restype = wintypes.UINT
    user32.GetRawInputData.argtypes = [wintypes.HANDLE, wintypes.UINT, ctypes.c_void_p,
                                       ctypes.POINTER(wintypes.UINT), wintypes.UINT]
    user32.CreateWindowExW.restype = wintypes.HWND
    user32.CreateWindowExW.argtypes = [wintypes.DWORD, wintypes.LPCWSTR, wintypes.LPCWSTR, wintypes.DWORD,
                                       ctypes.c_int, ctypes.c_int, ctypes.c_int, ctypes.c_int, wintypes.HWND,
                                       wintypes.HMENU, wintypes.HINSTANCE, wintypes.LPVOID]
    user32.RegisterClassW.argtypes = [ctypes.POINTER(WNDCLASSW)]
    user32.RegisterRawInputDevices.argtypes = [ctypes.POINTER(RAWINPUTDEVICE), wintypes.UINT, wintypes.UINT]
    user32.GetMessageW.argtypes = [ctypes.POINTER(wintypes.MSG), wintypes.HWND, wintypes.UINT, wintypes.UINT]
    user32.DispatchMessageW.argtypes = [ctypes.POINTER(wintypes.MSG)]
    kernel32.GetModuleHandleW.restype = wintypes.HMODULE

    header_size = ctypes.sizeof(RAWINPUTHEADER)
    buffer = ctypes.create_string_buffer(256)

    def window_proc(hwnd, msg, wparam, lparam):
        if msg == WM_INPUT:
            size = wintypes.UINT(ctypes.sizeof(buffer))
            got = user32.GetRawInputData(lparam, RID_INPUT, buffer, ctypes.byref(size), header_size)
            if 0 < got <= ctypes.sizeof(buffer):
                raw = RAWINPUT.from_buffer_copy(buffer.raw[:ctypes.sizeof(RAWINPUT)])
                if raw.header.dwType == RIM_TYPEKEYBOARD and raw.keyboard.VKey != 0xFF:
                    key = (raw.keyboard.VKey, raw.keyboard.MakeCode, raw.keyboard.Flags & RI_KEY_E0_E1)
                    if raw.keyboard.Flags & RI_KEY_BREAK:
                        _on_release(key)
                    else:
                        _on_press(key)
        return user32.DefWindowProcW(hwnd, msg, wparam, lparam)

    proc = WNDPROC(window_proc)  # kept alive for as long as the loop runs
    instance = kernel32.GetModuleHandleW(None)
    window_class = WNDCLASSW(lpfnWndProc=proc, hInstance=instance, lpszClassName="DesktopBuddyKeyCounter")
    if not user32.RegisterClassW(ctypes.byref(window_class)):
        _listen_error = "RegisterClass failed (%d)" % ctypes.get_last_error()
        _listening.set()
        return
    hwnd = user32.CreateWindowExW(0, "DesktopBuddyKeyCounter", "Desktop Buddy key counter", 0, 0, 0, 0, 0,
                                  HWND_MESSAGE, None, instance, None)
    keyboard_device = RAWINPUTDEVICE(0x01, 0x06, RIDEV_INPUTSINK, hwnd)  # generic desktop: keyboard
    if not hwnd or not user32.RegisterRawInputDevices(ctypes.byref(keyboard_device), 1,
                                                      ctypes.sizeof(RAWINPUTDEVICE)):
        _listen_error = "could not register for keyboard input (%d)" % ctypes.get_last_error()
        _listening.set()
        return
    _listening.set()
    msg = wintypes.MSG()
    while user32.GetMessageW(ctypes.byref(msg), None, 0, 0) > 0:
        user32.DispatchMessageW(ctypes.byref(msg))


def start_listening():
    """Starts counting key presses in the background. Exits if it can't."""
    global _listen_error
    if sys.platform == "win32":
        threading.Thread(target=_listen_windows, daemon=True).start()
        _listening.wait(5)
        if _listen_error or not _listening.is_set():
            sys.exit("Could not listen to the keyboard: %s" % (_listen_error or "no answer"))
        return "raw input"
    try:
        from pynput import keyboard
    except ImportError as e:
        # Also raised when pynput is installed but can't reach the display/keyboard.
        sys.exit("Could not load pynput: %s\nIf it isn't installed, run: pip install pynput" % e)
    listener = keyboard.Listener(on_press=_on_press, on_release=_on_release)
    listener.daemon = True
    listener.start()
    return "pynput"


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


def game_running(pid):
    """Whether the game's process (pid) is still there."""
    if sys.platform == "win32":
        import ctypes
        kernel32 = ctypes.windll.kernel32
        kernel32.OpenProcess.restype = ctypes.c_void_p
        handle = kernel32.OpenProcess(0x1000, False, pid)  # PROCESS_QUERY_LIMITED_INFORMATION
        if not handle:
            return False
        code = ctypes.c_ulong()
        ok = kernel32.GetExitCodeProcess(ctypes.c_void_p(handle), ctypes.byref(code))
        kernel32.CloseHandle(ctypes.c_void_p(handle))
        return not ok or code.value == 259  # STILL_ACTIVE
    try:
        os.kill(pid, 0)
    except ProcessLookupError:
        return False
    except OSError:
        pass  # it's there, just not ours to signal
    return True


def main():
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--port", type=int, default=47811)
    parser.add_argument("--exit-with-game", action="store_true",
                        help="exit when the game disconnects (used when the game launches us)")
    parser.add_argument("--game-pid", type=int, default=0,
                        help="exit as soon as this process (the game that launched us) has gone")
    parser.add_argument("--check", action="store_true", help="start listening, say how, and exit")
    args = parser.parse_args()

    how = start_listening()
    if args.check:
        print("Listening to the keyboard with %s." % how, flush=True)
        return

    started = time.monotonic()
    was_connected = False
    checked = time.monotonic()
    while True:
        if args.game_pid and not game_running(args.game_pid):
            return
        try:
            with socket.create_connection(("127.0.0.1", args.port), timeout=5) as sock:
                was_connected = True
                print("Connected to Desktop Buddy.", flush=True)
                pending = b""
                while True:
                    time.sleep(0.25)
                    if args.game_pid and time.monotonic() - checked > 1.0:
                        checked = time.monotonic()
                        if not game_running(args.game_pid):
                            return  # the game's gone, however it went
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
