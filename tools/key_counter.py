#!/usr/bin/env python3
"""Counts keystrokes system-wide for Desktop Buddy.

Only the *number* of key presses is sent to the game (over a localhost TCP
connection); which keys were pressed is never recorded or sent anywhere.
Holding a key down counts once, so auto-repeat doesn't add extra steps.

On Windows it also hides the buddy's window from the taskbar and Alt-Tab
when the game asks (Godot can't do that itself), and, once the game asks it
to watch, tells the game whether another program is running full screen on
the buddy's screen ("fullscreen 1" or "fullscreen 0": a yes or no, never
which program), and hides or shows the buddy's window when the game says.
Asked to ("watch_windows"), it also says where the top edges of other
windows can be seen, for the buddy to land and sit on ("ledges", positions
only: never a window's title or which program it is).

Asked to ("hide_shortcut 1"), it also listens for the shortcut that hides the
buddy for a while (Ctrl+Alt+B) and says "hide_shortcut" when it's pressed.
On Windows, Windows itself says when (RegisterHotKey), so the shortcut is
never picked out of your typing; it says "hide_shortcut taken" if another
program has it already. Elsewhere pynput's HotKey watches for it, here in
this script; either way only "it was pressed" is sent.

Asked to ("watch_mouse 1"), it also says how much the mouse was used, for
drawing and gaming days to move the buddy along a little too: "mouse
<seconds> <clicks>", how many seconds the mouse moved, scrolled or clicked in,
and how many clicks. Never where the pointer was, what was clicked, or in
which program.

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
import select
import socket
import sys
import threading
import time

_count = 0
_held = set()
_lock = threading.Lock()
# Mouse use: how many seconds it was used in, and how many clicks.
_mouse_seconds = 0
_mouse_clicks = 0
_mouse_last_second = None


# Set once the listener is up (or has failed, with _listen_error saying why).
_listening = threading.Event()
_listen_error = None

# The hide shortcut: how many times it was pressed since we last said, and
# news about it for the game (b"hide_shortcut taken\n" or b"hide_shortcut ok\n").
_shortcut_presses = 0
_shortcut_news = b""
# Windows: the listening thread, which registers the shortcut (a hot key
# belongs to the thread that registers it).
_listen_thread_id = None
WM_APP_HIDE_SHORTCUT = 0x8000 + 1  # WM_APP + 1: wparam 1 registers, 0 unregisters
HOTKEY_ID = 1
MOD_ALT, MOD_CONTROL, MOD_NOREPEAT = 0x0001, 0x0002, 0x4000
SHORTCUT_VK = 0x42  # B
# Elsewhere: pynput's HotKey while the game wants the shortcut, and the
# listener (for its canonical()).
_hotkey = None
_listener = None


def _on_press(key):
    global _count
    with _lock:
        if key in _held:
            return  # auto-repeat
        _held.add(key)
        _count += 1
        hotkey = _hotkey
    if hotkey is not None and _listener is not None:
        hotkey.press(_listener.canonical(key))


def _on_release(key):
    with _lock:
        _held.discard(key)
        hotkey = _hotkey
    if hotkey is not None and _listener is not None:
        hotkey.release(_listener.canonical(key))


def _shortcut_pressed():
    global _shortcut_presses
    with _lock:
        _shortcut_presses += 1


def _take_shortcut_news():
    """What to tell the game about the shortcut since we last said (bytes)."""
    global _shortcut_presses, _shortcut_news
    with _lock:
        news = _shortcut_news + b"hide_shortcut\n" * _shortcut_presses
        _shortcut_presses, _shortcut_news = 0, b""
    return news


def _set_shortcut_news(news):
    global _shortcut_news
    with _lock:
        _shortcut_news = news


def listen_for_shortcut(on):
    """Starts or stops listening for the hide shortcut (Ctrl+Alt+B)."""
    global _hotkey
    if sys.platform == "win32":
        if _listen_thread_id is not None:
            import ctypes
            ctypes.windll.user32.PostThreadMessageW(_listen_thread_id, WM_APP_HIDE_SHORTCUT, int(bool(on)), 0)
        return
    if not on:
        _hotkey = None
        return
    try:
        from pynput import keyboard
    except ImportError:
        return
    _hotkey = keyboard.HotKey(keyboard.HotKey.parse("<ctrl>+<alt>+b"), _shortcut_pressed)


def _take():
    global _count
    with _lock:
        n, _count = _count, 0
    return n


def _give_back(n):
    global _count
    with _lock:
        _count += n


def _on_mouse(clicks=0, now=None):
    """The mouse moved, scrolled or was clicked (`clicks` buttons pressed).
    Counts the second it happened in once, however busy the mouse was."""
    global _mouse_seconds, _mouse_clicks, _mouse_last_second
    second = int(time.monotonic() if now is None else now)
    with _lock:
        if second != _mouse_last_second:
            _mouse_last_second = second
            _mouse_seconds += 1
        _mouse_clicks += clicks


def _take_mouse():
    """(seconds, clicks) of mouse use since last taken."""
    global _mouse_seconds, _mouse_clicks
    with _lock:
        used, _mouse_seconds, _mouse_clicks = (_mouse_seconds, _mouse_clicks), 0, 0
    return used


def _give_back_mouse(used):
    global _mouse_seconds, _mouse_clicks
    with _lock:
        _mouse_seconds += used[0]
        _mouse_clicks += used[1]


def mouse_line(used):
    """What to tell the game about mouse use: amounts only, or b"" for none."""
    seconds, clicks = used
    return b"mouse %d %d\n" % (seconds, clicks) if seconds or clicks else b""


# Raw Input mouse button flags (RAWMOUSE.usButtonFlags).
_BUTTONS_DOWN = 0x0001 | 0x0004 | 0x0010 | 0x0040 | 0x0100  # left, right, middle, back, forward
_WHEEL = 0x0400 | 0x0800  # up/down, left/right


def mouse_clicks(button_flags):
    """How many buttons a Raw Input mouse report says went down."""
    return bin(button_flags & _BUTTONS_DOWN).count("1")


def _listen_windows():
    """Counts key presses (and mouse use) with Raw Input, in a hidden
    message-only window.

    Raw Input is delivered to us after the key has gone to the program you're
    typing in, so (unlike a low-level keyboard hook) it can't slow typing down,
    however busy this script is. Runs a message loop, so call it in a thread.
    """
    global _listen_error, _listen_thread_id
    import ctypes
    from ctypes import wintypes

    user32 = ctypes.WinDLL("user32", use_last_error=True)
    kernel32 = ctypes.WinDLL("kernel32", use_last_error=True)
    WM_INPUT = 0x00FF
    RIDEV_INPUTSINK = 0x00000100  # also while another program has the focus
    RID_INPUT = 0x10000003
    RIM_TYPEMOUSE = 0
    RIM_TYPEKEYBOARD = 1
    MOUSE_MOVE_ABSOLUTE = 0x01  # pens, tablets and remote desktops say where, not how far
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

    class RAWMOUSE(ctypes.Structure):
        # usButtonFlags and usButtonData share a 4-byte-aligned union with ulButtons.
        _fields_ = [("usFlags", wintypes.USHORT), ("_pad", wintypes.USHORT), ("usButtonFlags", wintypes.USHORT),
                    ("usButtonData", wintypes.USHORT), ("ulRawButtons", wintypes.ULONG), ("lLastX", wintypes.LONG),
                    ("lLastY", wintypes.LONG), ("ulExtraInformation", wintypes.ULONG)]

    class RAWINPUTDATA(ctypes.Union):
        _fields_ = [("mouse", RAWMOUSE), ("keyboard", RAWKEYBOARD)]

    class RAWINPUT(ctypes.Structure):
        _fields_ = [("header", RAWINPUTHEADER), ("data", RAWINPUTDATA)]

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
                keyboard = raw.data.keyboard
                if raw.header.dwType == RIM_TYPEKEYBOARD and keyboard.VKey != 0xFF:
                    key = (keyboard.VKey, keyboard.MakeCode, keyboard.Flags & RI_KEY_E0_E1)
                    if keyboard.Flags & RI_KEY_BREAK:
                        _on_release(key)
                    else:
                        _on_press(key)
                elif raw.header.dwType == RIM_TYPEMOUSE:
                    # Only that it was used, and how many clicks: never where.
                    mouse = raw.data.mouse
                    if (mouse.lLastX or mouse.lLastY or mouse.usFlags & MOUSE_MOVE_ABSOLUTE
                            or mouse.usButtonFlags & (_BUTTONS_DOWN | _WHEEL)):
                        _on_mouse(mouse_clicks(mouse.usButtonFlags))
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
    # The mouse too, for how much it's used. Keys still count if this fails.
    mouse_device = RAWINPUTDEVICE(0x01, 0x02, RIDEV_INPUTSINK, hwnd)  # generic desktop: mouse
    if not user32.RegisterRawInputDevices(ctypes.byref(mouse_device), 1, ctypes.sizeof(RAWINPUTDEVICE)):
        print("Not counting mouse use (%d)." % ctypes.get_last_error(), flush=True)
    _listen_thread_id = kernel32.GetCurrentThreadId()
    _listening.set()
    WM_HOTKEY = 0x0312
    user32.RegisterHotKey.argtypes = [wintypes.HWND, ctypes.c_int, wintypes.UINT, wintypes.UINT]
    user32.UnregisterHotKey.argtypes = [wintypes.HWND, ctypes.c_int]
    registered = False
    msg = wintypes.MSG()
    while user32.GetMessageW(ctypes.byref(msg), None, 0, 0) > 0:
        if msg.message == WM_APP_HIDE_SHORTCUT:
            if msg.wParam and not registered:
                # Windows tells us when these keys are pressed together (and
                # keeps them from other programs): we never see which keys.
                registered = bool(user32.RegisterHotKey(hwnd, HOTKEY_ID, MOD_CONTROL | MOD_ALT | MOD_NOREPEAT,
                                                        SHORTCUT_VK))
                _set_shortcut_news(b"hide_shortcut ok\n" if registered else b"hide_shortcut taken\n")
            elif not msg.wParam and registered:
                user32.UnregisterHotKey(hwnd, HOTKEY_ID)
                registered = False
            continue
        if msg.message == WM_HOTKEY and msg.wParam == HOTKEY_ID:
            _shortcut_pressed()
            continue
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
    global _listener
    listener = keyboard.Listener(on_press=_on_press, on_release=_on_release)
    listener.daemon = True
    _listener = listener
    listener.start()
    try:
        from pynput import mouse
        mouse_listener = mouse.Listener(on_move=lambda x, y: _on_mouse(),
                                        on_click=lambda x, y, button, pressed: _on_mouse(1 if pressed else 0),
                                        on_scroll=lambda x, y, dx, dy: _on_mouse())
        mouse_listener.daemon = True
        mouse_listener.start()
    except Exception as e:  # keys still count without it
        print("Not counting mouse use:", e, flush=True)
    return "pynput"


class PointerWatch:
    """Notices the pointer moving (Windows only), for pens and touch screens,
    which move it without always sending mouse input. Positions are only
    compared, never kept or sent."""

    def __init__(self):
        self._last = None

    def moved(self, position):
        moved = self._last is not None and position != self._last
        self._last = position
        return moved


def cursor_position():
    """Where the pointer is now, or None (only on Windows)."""
    if sys.platform != "win32":
        return None
    import ctypes
    from ctypes import wintypes
    point = wintypes.POINT()
    if not ctypes.windll.user32.GetCursorPos(ctypes.byref(point)):
        return None
    return (point.x, point.y)


def hide_from_taskbar(hwnd, hide=True):
    """Turns the window into a 'tool window', which Windows leaves out of the
    taskbar and Alt-Tab, or (hide=False) back into an ordinary one, which
    OBS's Window Capture can find (it leaves tool windows off its list)."""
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
    wanted = (style | ws_ex_toolwindow) & ~ws_ex_appwindow if hide else style & ~ws_ex_toolwindow
    if wanted == style:
        return
    set_style(hwnd, gwl_exstyle, wanted)
    # The taskbar only notices the change when the window is shown again.
    user32.ShowWindow(ctypes.c_void_p(hwnd), 0)  # SW_HIDE
    user32.ShowWindow(ctypes.c_void_p(hwnd), 4)  # SW_SHOWNOACTIVATE


def send_to_back(hwnd):
    """Puts the window behind every other one (and so no longer on top), so a
    full-screen game covers it while OBS still captures it."""
    if sys.platform != "win32":
        return
    import ctypes
    from ctypes import wintypes
    user32 = ctypes.windll.user32
    user32.SetWindowPos.argtypes = [wintypes.HWND, wintypes.HWND] + [ctypes.c_int] * 4 + [wintypes.UINT]
    HWND_BOTTOM, SWP_NOSIZE, SWP_NOMOVE, SWP_NOACTIVATE = 1, 0x1, 0x2, 0x10
    user32.SetWindowPos(hwnd, HWND_BOTTOM, 0, 0, 0, 0, SWP_NOSIZE | SWP_NOMOVE | SWP_NOACTIVATE)


# --- Full-screen programs ------------------------------------------------------

def covers_monitor(window, monitor, captioned_and_maximised=False):
    """Whether a window's rectangle (left, top, right, bottom) covers the whole
    monitor's, as a full-screen program's does.

    A maximised window with a title bar can cover it too when the taskbar
    hides itself; that's an ordinary window, not a full-screen one."""
    if captioned_and_maximised:
        return False
    return (window[0] <= monitor[0] and window[1] <= monitor[1]
            and window[2] >= monitor[2] and window[3] >= monitor[3])


class FullscreenWatch:
    """Turns readings ("is a full-screen program in front?") into changes to
    tell the game, once a reading has held for `steady` checks in a row, so
    the moment of switching windows (Alt-Tab, a game starting up) doesn't
    make the buddy blink in and out."""

    def __init__(self, steady=2):
        self.steady = steady
        self.state = False
        self._seen = False
        self._count = 0

    def update(self, reading):
        """Returns the new state if it just changed, otherwise None."""
        if reading != self._seen:
            self._seen = reading
            self._count = 0
        self._count += 1
        if reading != self.state and self._count >= self.steady:
            self.state = reading
            return reading
        return None


# Windows that are part of the desktop itself, not programs.
_SHELL_CLASSES = {"Progman", "WorkerW", "Shell_TrayWnd", "Shell_SecondaryTrayWnd"}


def fullscreen_app_over(game_hwnd):
    """Whether the window in front is another program's, covering the whole
    screen the buddy is on. Windows only (elsewhere always False)."""
    if sys.platform != "win32":
        return False
    import ctypes
    from ctypes import wintypes

    user32 = ctypes.windll.user32
    user32.GetForegroundWindow.restype = wintypes.HWND
    user32.MonitorFromWindow.restype = wintypes.HANDLE
    user32.MonitorFromWindow.argtypes = [wintypes.HWND, wintypes.DWORD]
    user32.GetWindowThreadProcessId.argtypes = [wintypes.HWND, ctypes.POINTER(wintypes.DWORD)]
    user32.GetWindowRect.argtypes = [wintypes.HWND, ctypes.POINTER(wintypes.RECT)]
    user32.GetClassNameW.argtypes = [wintypes.HWND, wintypes.LPWSTR, ctypes.c_int]
    user32.IsWindowVisible.argtypes = user32.IsIconic.argtypes = user32.IsZoomed.argtypes = [wintypes.HWND]
    get_style = getattr(user32, "GetWindowLongPtrW", user32.GetWindowLongW)
    get_style.restype = ctypes.c_ssize_t
    get_style.argtypes = [wintypes.HWND, ctypes.c_int]

    class MONITORINFO(ctypes.Structure):
        _fields_ = [("cbSize", wintypes.DWORD), ("rcMonitor", wintypes.RECT),
                    ("rcWork", wintypes.RECT), ("dwFlags", wintypes.DWORD)]

    user32.GetMonitorInfoW.argtypes = [wintypes.HANDLE, ctypes.POINTER(MONITORINFO)]
    MONITOR_DEFAULTTONULL, MONITOR_DEFAULTTONEAREST = 0, 2
    GWL_STYLE, WS_CAPTION = -16, 0x00C00000

    game = wintypes.HWND(game_hwnd)
    front = user32.GetForegroundWindow()
    if not front or not user32.IsWindowVisible(front) or user32.IsIconic(front):
        return False
    # The game's own windows (the Garage, maximised) aren't in the buddy's way.
    front_pid, game_pid = wintypes.DWORD(), wintypes.DWORD()
    user32.GetWindowThreadProcessId(front, ctypes.byref(front_pid))
    user32.GetWindowThreadProcessId(game, ctypes.byref(game_pid))
    if front_pid.value == game_pid.value:
        return False
    name = ctypes.create_unicode_buffer(64)
    user32.GetClassNameW(front, name, 64)
    if name.value in _SHELL_CLASSES:
        return False
    # Only a program on the buddy's own screen: one full screen on another
    # monitor leaves the buddy where it is.
    monitor = user32.MonitorFromWindow(front, MONITOR_DEFAULTTONULL)
    if not monitor or monitor != user32.MonitorFromWindow(game, MONITOR_DEFAULTTONEAREST):
        return False
    info = MONITORINFO(cbSize=ctypes.sizeof(MONITORINFO))
    rect = wintypes.RECT()
    if not user32.GetMonitorInfoW(monitor, ctypes.byref(info)) or not user32.GetWindowRect(front, ctypes.byref(rect)):
        return False
    captioned = get_style(front, GWL_STYLE) & WS_CAPTION == WS_CAPTION
    m = info.rcMonitor
    return covers_monitor((rect.left, rect.top, rect.right, rect.bottom), (m.left, m.top, m.right, m.bottom),
                          captioned and bool(user32.IsZoomed(front)))


def show_window(hwnd, show):
    """Hides the buddy's window, or shows it again without taking the focus
    from what you're doing."""
    if sys.platform != "win32":
        return
    import ctypes
    ctypes.windll.user32.ShowWindow(ctypes.c_void_p(hwnd), 4 if show else 0)  # SW_SHOWNOACTIVATE / SW_HIDE


# --- Other windows' top edges ----------------------------------------------------

# Narrower than this (in screen pixels), a window's top edge is no place to stand.
MIN_LEDGE = 48
# Windows that are part of the desktop or pop up for a moment (menus, tooltips).
_NOT_LEDGES = _SHELL_CLASSES | {"#32768", "tooltips_class32", "Windows.UI.Core.CoreWindow",
                                "ForegroundStaging", "MultitaskingViewFrame", "XamlExplorerHostIslandWindow"}


def visible_ledges(windows, min_width=MIN_LEDGE):
    """The parts of windows' top edges that can be seen, to stand on.

    `windows` is every window on the desktop, front to back, as (id, rect,
    ledge) with rect (left, top, right, bottom); ledge says whether its top
    edge is a place to stand (otherwise it only hides what's behind it).
    Returns [(id, left, right, y)], one for each stretch of a top edge that
    no window in front covers, at least `min_width` wide."""
    ledges = []
    in_front = []
    for wid, rect, ledge in windows:
        left, top, right, bottom = rect
        if right <= left or bottom <= top:
            continue
        if ledge:
            spans = [(left, right)]
            for f_left, f_top, f_right, f_bottom in in_front:
                if f_top <= top < f_bottom:
                    spans = _cut(spans, f_left, f_right)
            ledges.extend((wid, a, b, top) for a, b in spans if b - a >= min_width)
        in_front.append(rect)
    return ledges


def _cut(spans, left, right):
    """Spans [(a, b)] with the stretch from left to right taken out."""
    kept = []
    for a, b in spans:
        if left >= b or right <= a:
            kept.append((a, b))
            continue
        if a < left:
            kept.append((a, left))
        if right < b:
            kept.append((right, b))
    return kept


def ledges_line(ledges):
    """What to tell the game: "ledges" then id,left,right,y for each, with
    the positions only (never a window's title or program)."""
    return ("ledges " + " ".join("%d,%d,%d,%d" % ledge for ledge in ledges)).strip().encode() + b"\n"


_dpi_aware = False


def windows_on_desktop(game_hwnd):
    """Every window on the desktop, front to back, for visible_ledges(), in
    the game's screen coordinates (Godot puts 0,0 at the top-left corner of
    all the screens together). Windows only (elsewhere, none)."""
    global _dpi_aware
    if sys.platform != "win32":
        return []
    import ctypes
    from ctypes import wintypes

    user32 = ctypes.windll.user32
    if not _dpi_aware:
        # Real pixels, as the game sees them, not ones scaled for an old program.
        try:
            user32.SetProcessDpiAwarenessContext(ctypes.c_void_p(-4))  # per monitor, v2
        except (AttributeError, OSError):
            pass
        _dpi_aware = True
    dwmapi = ctypes.windll.dwmapi
    user32.IsWindowVisible.argtypes = user32.IsIconic.argtypes = [wintypes.HWND]
    user32.GetWindowThreadProcessId.argtypes = [wintypes.HWND, ctypes.POINTER(wintypes.DWORD)]
    user32.GetWindowRect.argtypes = [wintypes.HWND, ctypes.POINTER(wintypes.RECT)]
    user32.GetClassNameW.argtypes = [wintypes.HWND, wintypes.LPWSTR, ctypes.c_int]
    get_style = getattr(user32, "GetWindowLongPtrW", user32.GetWindowLongW)
    get_style.restype = ctypes.c_ssize_t
    get_style.argtypes = [wintypes.HWND, ctypes.c_int]
    dwmapi.DwmGetWindowAttribute.argtypes = [wintypes.HWND, wintypes.DWORD, ctypes.c_void_p, wintypes.DWORD]
    GWL_STYLE, GWL_EXSTYLE = -16, -20
    WS_CAPTION, WS_THICKFRAME, WS_EX_TOOLWINDOW, WS_EX_TRANSPARENT = 0x00C00000, 0x00040000, 0x00000080, 0x00000020
    DWMWA_EXTENDED_FRAME_BOUNDS, DWMWA_CLOAKED = 9, 14
    SM_XVIRTUALSCREEN, SM_YVIRTUALSCREEN = 76, 77
    origin_x = user32.GetSystemMetrics(SM_XVIRTUALSCREEN)
    origin_y = user32.GetSystemMetrics(SM_YVIRTUALSCREEN)

    game = wintypes.HWND(game_hwnd)
    game_pid = wintypes.DWORD()
    user32.GetWindowThreadProcessId(game, ctypes.byref(game_pid))
    found = []

    @ctypes.WINFUNCTYPE(wintypes.BOOL, wintypes.HWND, wintypes.LPARAM)
    def each(hwnd, _):
        if not user32.IsWindowVisible(hwnd) or user32.IsIconic(hwnd):
            return True
        cloaked = wintypes.DWORD()  # on another virtual desktop, or a hidden app
        if dwmapi.DwmGetWindowAttribute(hwnd, DWMWA_CLOAKED, ctypes.byref(cloaked), ctypes.sizeof(cloaked)) == 0 \
                and cloaked.value:
            return True
        ex_style = get_style(hwnd, GWL_EXSTYLE)
        if ex_style & WS_EX_TRANSPARENT:
            return True  # see-through to the mouse: an overlay, not a window to see
        pid = wintypes.DWORD()
        user32.GetWindowThreadProcessId(hwnd, ctypes.byref(pid))
        if pid.value == game_pid.value and hwnd == game.value:
            return True  # the buddy itself
        name = ctypes.create_unicode_buffer(64)
        user32.GetClassNameW(hwnd, name, 64)
        if name.value in ("Progman", "WorkerW"):
            return True  # the desktop behind everything
        # The edges you see, without the invisible borders for resizing.
        rect = wintypes.RECT()
        if dwmapi.DwmGetWindowAttribute(hwnd, DWMWA_EXTENDED_FRAME_BOUNDS, ctypes.byref(rect),
                                        ctypes.sizeof(rect)) != 0 and not user32.GetWindowRect(hwnd, ctypes.byref(rect)):
            return True
        # Only other programs' ordinary windows, with a frame, to stand on:
        # not the game's own (the Garage), menus, tooltips or the taskbar.
        ledge = (pid.value != game_pid.value and not ex_style & WS_EX_TOOLWINDOW
                 and get_style(hwnd, GWL_STYLE) & (WS_CAPTION | WS_THICKFRAME) != 0 and name.value not in _NOT_LEDGES)
        found.append((int(hwnd), (rect.left - origin_x, rect.top - origin_y, rect.right - origin_x,
                                  rect.bottom - origin_y), ledge))
        return True

    user32.EnumWindows(each, 0)  # front to back
    return found


class Session:
    """What the game has asked of us over one connection."""

    def __init__(self):
        self.watch_hwnd = None  # set by "watch_fullscreen": tell the game about full-screen programs
        self.hidden_hwnd = None  # a window we hid, to show again if the game goes away
        self.watch = FullscreenWatch()
        self.windows_hwnd = None  # set by "watch_windows": tell the game where other windows' top edges are
        self._ledges_sent = None
        self.hide_shortcut = False  # set by "hide_shortcut 1": listen for the hide shortcut
        self.watch_mouse = False  # set by "watch_mouse 1": tell the game how much the mouse was used

    def command(self, line):
        parts = line.split()
        if len(parts) != 2:
            return
        try:
            if parts[0] == "hide_from_taskbar":
                hide_from_taskbar(int(parts[1]))
            elif parts[0] == "show_in_taskbar":
                hide_from_taskbar(int(parts[1]), hide=False)
            elif parts[0] == "send_to_back":
                send_to_back(int(parts[1]))
            elif parts[0] == "watch_fullscreen":
                self.watch_hwnd = int(parts[1])
            elif parts[0] == "watch_windows":
                # 0 stops (the setting was turned off).
                self.windows_hwnd = int(parts[1]) or None
                self._ledges_sent = None
            elif parts[0] == "hide_shortcut":
                self.hide_shortcut = parts[1] == "1"
                listen_for_shortcut(self.hide_shortcut)
            elif parts[0] == "watch_mouse":
                self.watch_mouse = parts[1] == "1"
                if not self.watch_mouse:
                    _take_mouse()  # turned off: what was counted is thrown away
            elif parts[0] == "hide_window":
                self.hidden_hwnd = int(parts[1])
                show_window(self.hidden_hwnd, False)
            elif parts[0] == "show_window":
                show_window(int(parts[1]), True)
                self.hidden_hwnd = None
        except (OSError, ValueError) as e:
            print("Could not do %r:" % parts[0], e, flush=True)

    def fullscreen_news(self, reading):
        """The line to send the game if the full-screen state changed, else b""."""
        if self.watch_hwnd is None:
            return b""
        changed = self.watch.update(reading)
        return b"" if changed is None else b"fullscreen %d\n" % changed

    def windows_news(self, ledges):
        """The line to send the game if the ledges (visible_ledges()) changed, else b""."""
        if self.windows_hwnd is None or ledges == self._ledges_sent:
            return b""
        self._ledges_sent = ledges
        return ledges_line(ledges)

    def end(self):
        """The game went away: never leave its window hidden, and let go of the shortcut."""
        if self.hide_shortcut:
            listen_for_shortcut(False)
            self.hide_shortcut = False
            _take_shortcut_news()
        if self.hidden_hwnd is not None:
            try:
                show_window(self.hidden_hwnd, True)
            except OSError:
                pass
            self.hidden_hwnd = None


def _handle_commands(sock, pending, session):
    """Reads any commands the game sent. Raises OSError if the game disconnected."""
    while select.select([sock], [], [], 0)[0]:
        data = sock.recv(4096)
        if not data:
            raise ConnectionError("game disconnected")
        pending += data
        *lines, pending = pending.split(b"\n")
        for line in lines:
            session.command(line.decode("utf-8", "replace"))
    return pending


def main():
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--port", type=int, default=47811)
    parser.add_argument("--exit-with-game", action="store_true",
                        help="exit when the game disconnects (used when the game launches us)")
    parser.add_argument("--check", action="store_true", help="start listening, say how, and exit")
    args = parser.parse_args()

    how = start_listening()
    if args.check:
        print("Listening to the keyboard with %s." % how, flush=True)
        return

    started = time.monotonic()
    was_connected = False
    while True:
        try:
            with socket.create_connection(("127.0.0.1", args.port), timeout=5) as sock:
                was_connected = True
                print("Connected to Desktop Buddy.", flush=True)
                pending = b""
                session = Session()
                pointer = PointerWatch()
                next_fullscreen_check = 0.0
                try:
                    while True:
                        # Ten times a second while the buddy may be standing on a
                        # window, so it keeps up when you move the window.
                        time.sleep(0.1 if session.windows_hwnd is not None else 0.25)
                        pending = _handle_commands(sock, pending, session)
                        news = b""
                        now = time.monotonic()
                        if session.watch_hwnd is not None and now >= next_fullscreen_check:  # twice a second
                            next_fullscreen_check = now + 0.5
                            try:
                                reading = fullscreen_app_over(session.watch_hwnd)
                            except OSError:
                                reading = False
                            news = session.fullscreen_news(reading)
                        if session.windows_hwnd is not None:
                            try:
                                ledges = visible_ledges(windows_on_desktop(session.windows_hwnd))
                            except OSError:
                                ledges = []
                            news += session.windows_news(ledges)
                        news += _take_shortcut_news()
                        used = (0, 0)
                        if session.watch_mouse:
                            if pointer.moved(cursor_position()):
                                _on_mouse()
                            used = _take_mouse()
                            news += mouse_line(used)
                        n = _take()
                        try:
                            # Send even when 0 so a closed game is noticed quickly.
                            sock.sendall(news + b"%d\n" % n)
                        except OSError:
                            _give_back(n)
                            _give_back_mouse(used)
                            raise
                finally:
                    session.end()
        except OSError:
            if args.exit_with_game and (was_connected or time.monotonic() - started > 30):
                return
            time.sleep(2)


if __name__ == "__main__":
    main()
