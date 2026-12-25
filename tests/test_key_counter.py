"""Tests for tools/key_counter.py's full-screen watching. Run them with:

    python3 -m unittest discover -s tests -p "test_*.py"

They don't touch the keyboard or any window, so they run anywhere (the
Windows calls themselves are only tried on a real Windows desktop).
"""

import importlib.util
import os
import time
import unittest
from unittest import mock

_PATH = os.path.join(os.path.dirname(__file__), "..", "tools", "key_counter.py")
_spec = importlib.util.spec_from_file_location("key_counter", _PATH)
key_counter = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(key_counter)

MONITOR = (0, 0, 1920, 1080)
SECOND_MONITOR = (1920, 0, 3840, 1080)


class CoversMonitor(unittest.TestCase):
    def test_full_screen(self):
        self.assertTrue(key_counter.covers_monitor((0, 0, 1920, 1080), MONITOR))
        # Some games make their window a little bigger than the screen.
        self.assertTrue(key_counter.covers_monitor((-8, -8, 1928, 1088), MONITOR))
        self.assertTrue(key_counter.covers_monitor(SECOND_MONITOR, SECOND_MONITOR))

    def test_not_full_screen(self):
        # A maximised window leaves the taskbar showing.
        self.assertFalse(key_counter.covers_monitor((0, 0, 1920, 1040), MONITOR))
        self.assertFalse(key_counter.covers_monitor((100, 100, 900, 700), MONITOR))
        self.assertFalse(key_counter.covers_monitor(SECOND_MONITOR, MONITOR))

    def test_maximised_with_hidden_taskbar(self):
        # With the taskbar set to hide itself, a maximised window covers the
        # screen, but it's still an ordinary window with a title bar.
        self.assertFalse(key_counter.covers_monitor((-8, -8, 1928, 1088), MONITOR, captioned_and_maximised=True))


class Watch(unittest.TestCase):
    def test_changes_once_steady(self):
        watch = key_counter.FullscreenWatch(steady=2)
        self.assertIsNone(watch.update(False), "nothing to tell at first")
        self.assertIsNone(watch.update(True), "one reading isn't enough")
        self.assertIs(watch.update(True), True, "two in a row is")
        self.assertIsNone(watch.update(True), "and it's told once")
        self.assertIsNone(watch.update(False))
        self.assertIs(watch.update(False), False, "and back")

    def test_a_blink_is_ignored(self):
        watch = key_counter.FullscreenWatch(steady=2)
        for reading in [True, False, True, False, True, False]:
            self.assertIsNone(watch.update(reading), "switching windows back and forth changes nothing")
        self.assertFalse(watch.state)


class SessionCommands(unittest.TestCase):
    def setUp(self):
        self.shown = []
        patch = mock.patch.object(key_counter, "show_window", lambda hwnd, show: self.shown.append((hwnd, show)))
        patch.start()
        self.addCleanup(patch.stop)

    def test_nothing_sent_until_asked(self):
        # A game from before full-screen hiding never asks, so it never gets
        # a line it doesn't understand.
        session = key_counter.Session()
        for _ in range(5):
            self.assertEqual(session.fullscreen_news(True), b"")

    def test_news_after_watch(self):
        session = key_counter.Session()
        session.command("watch_fullscreen 1234")
        self.assertEqual(session.watch_hwnd, 1234)
        sent = [session.fullscreen_news(r) for r in [True, True, True, False, False]]
        self.assertEqual(sent, [b"", b"fullscreen 1\n", b"", b"", b"fullscreen 0\n"])
        # Only a yes or no goes to the game: no window names, no keys.
        for line in b"".join(sent).splitlines():
            self.assertIn(line, [b"fullscreen 1", b"fullscreen 0"])

    def test_hide_and_show(self):
        session = key_counter.Session()
        session.command("hide_window 77")
        self.assertEqual(self.shown, [(77, False)])
        session.command("show_window 77")
        self.assertEqual(self.shown, [(77, False), (77, True)])
        session.end()
        self.assertEqual(len(self.shown), 2, "nothing to put back")

    def test_shown_again_when_the_game_goes(self):
        session = key_counter.Session()
        session.command("hide_window 77")
        session.end()
        self.assertEqual(self.shown, [(77, False), (77, True)])

    def test_taskbar_and_back(self):
        # Stream mode: an ordinary window (in the taskbar) so OBS can find it,
        # sent behind a full-screen game rather than hidden.
        calls = []
        with mock.patch.object(key_counter, "hide_from_taskbar", lambda hwnd, hide=True: calls.append(("taskbar", hwnd, hide))), \
                mock.patch.object(key_counter, "send_to_back", lambda hwnd: calls.append(("back", hwnd))):
            session = key_counter.Session()
            session.command("hide_from_taskbar 5")
            session.command("show_in_taskbar 5")
            session.command("send_to_back 5")
            session.command("show_in_taskbar x")
        self.assertEqual(calls, [("taskbar", 5, True), ("taskbar", 5, False), ("back", 5)])

    def test_odd_commands_are_ignored(self):
        session = key_counter.Session()
        for line in ["", "hide_window", "hide_window abc", "watch_fullscreen x y", "dance 3"]:
            session.command(line)
        self.assertIsNone(session.watch_hwnd)
        self.assertEqual(self.shown, [])

    def test_looking(self):
        if key_counter.sys.platform != "win32":
            self.assertFalse(key_counter.fullscreen_app_over(1234), "only Windows is watched")
            return
        # On Windows (the CI runner) it looks at the real windows, and must
        # come back with an answer rather than fail, whatever's in front.
        self.assertIsInstance(key_counter.fullscreen_app_over(1234), bool)


class Ledges(unittest.TestCase):
    def test_a_lone_window(self):
        self.assertEqual(key_counter.visible_ledges([(1, (100, 200, 900, 700), True)]), [(1, 100, 900, 200)])

    def test_a_window_in_front_hides_part_of_the_edge(self):
        windows = [(2, (300, 100, 500, 400), True), (1, (100, 200, 900, 700), True)]
        self.assertEqual(key_counter.visible_ledges(windows),
                         [(2, 300, 500, 100), (1, 100, 300, 200), (1, 500, 900, 200)])

    def test_behind_and_lower_down_is_still_seen(self):
        # The window in front starts below the other's top edge: no cover.
        windows = [(2, (300, 250, 500, 400), True), (1, (100, 200, 900, 700), True)]
        self.assertEqual(key_counter.visible_ledges(windows), [(2, 300, 500, 250), (1, 100, 900, 200)])

    def test_covered_completely(self):
        windows = [(2, (0, 0, 1920, 1040), True), (1, (100, 200, 900, 700), True)]
        self.assertEqual(key_counter.visible_ledges(windows), [(2, 0, 1920, 0)])

    def test_not_ledges_still_hide_what_is_behind(self):
        # The taskbar, a menu or the game's own Garage isn't stood on, but
        # it does hide the windows behind it.
        windows = [(9, (0, 0, 400, 1080), False), (1, (100, 200, 900, 700), True)]
        self.assertEqual(key_counter.visible_ledges(windows), [(1, 400, 900, 200)])

    def test_slivers_are_left_out(self):
        windows = [(2, (120, 100, 880, 400), True), (1, (100, 200, 900, 700), True)]
        self.assertEqual(key_counter.visible_ledges(windows, min_width=48), [(2, 120, 880, 100)])

    def test_empty_windows_are_skipped(self):
        self.assertEqual(key_counter.visible_ledges([(3, (10, 10, 10, 500), True), (4, (5, 5, 50, 5), True)]), [])

    def test_line(self):
        self.assertEqual(key_counter.ledges_line([(1, 100, 300, 200), (7, -50, 20, 0)]),
                         b"ledges 1,100,300,200 7,-50,20,0\n")
        self.assertEqual(key_counter.ledges_line([]), b"ledges\n")

    def test_looking(self):
        if key_counter.sys.platform != "win32":
            self.assertEqual(key_counter.windows_on_desktop(1234), [], "only Windows is watched")
            return
        # On Windows (the CI runner) it looks at the real windows.
        for wid, rect, ledge in key_counter.windows_on_desktop(1234):
            self.assertIsInstance(wid, int)
            self.assertEqual(len(rect), 4)
            self.assertIsInstance(ledge, bool)
        key_counter.visible_ledges(key_counter.windows_on_desktop(1234))


class SessionWindows(unittest.TestCase):
    def test_nothing_sent_until_asked(self):
        session = key_counter.Session()
        self.assertEqual(session.windows_news([(1, 0, 100, 50)]), b"")

    def test_told_when_they_change(self):
        session = key_counter.Session()
        session.command("watch_windows 1234")
        first = [(1, 0, 100, 50)]
        self.assertEqual(session.windows_news(first), b"ledges 1,0,100,50\n")
        self.assertEqual(session.windows_news(list(first)), b"", "the same again isn't sent")
        self.assertEqual(session.windows_news([(1, 10, 110, 60)]), b"ledges 1,10,110,60\n", "a window moved")
        self.assertEqual(session.windows_news([]), b"ledges\n", "and closed")

    def test_stop_and_start_again(self):
        session = key_counter.Session()
        session.command("watch_windows 1234")
        session.windows_news([(1, 0, 100, 50)])
        session.command("watch_windows 0")
        self.assertIsNone(session.windows_hwnd)
        self.assertEqual(session.windows_news([(1, 0, 100, 50)]), b"")
        session.command("watch_windows 1234")
        self.assertEqual(session.windows_news([(1, 0, 100, 50)]), b"ledges 1,0,100,50\n",
                         "told again after starting over")


class Mouse(unittest.TestCase):
    def setUp(self):
        key_counter._take_mouse()
        key_counter._mouse_last_second = None

    def test_seconds_and_clicks(self):
        for now in [100.0, 100.2, 100.9]:
            key_counter._on_mouse(now=now)
        key_counter._on_mouse(clicks=1, now=101.5)
        key_counter._on_mouse(clicks=2, now=101.6)
        self.assertEqual(key_counter._take_mouse(), (2, 3), "a busy second counts once, every click counts")
        self.assertEqual(key_counter._take_mouse(), (0, 0), "and it's handed over once")

    def test_given_back_if_not_sent(self):
        key_counter._on_mouse(clicks=1, now=5.0)
        used = key_counter._take_mouse()
        key_counter._give_back_mouse(used)
        self.assertEqual(key_counter._take_mouse(), (1, 1))

    def test_line_is_amounts_only(self):
        self.assertEqual(key_counter.mouse_line((3, 7)), b"mouse 3 7\n")
        self.assertEqual(key_counter.mouse_line((0, 0)), b"", "nothing to say")

    def test_raw_input_clicks(self):
        self.assertEqual(key_counter.mouse_clicks(0x0001), 1, "left down")
        self.assertEqual(key_counter.mouse_clicks(0x0002), 0, "left up isn't a click")
        self.assertEqual(key_counter.mouse_clicks(0x0001 | 0x0004), 2, "left and right together")
        self.assertEqual(key_counter.mouse_clicks(0x0400), 0, "scrolling isn't a click")

    def test_pointer_watch(self):
        watch = key_counter.PointerWatch()
        self.assertFalse(watch.moved((10, 10)), "the first look has nothing to compare")
        self.assertFalse(watch.moved((10, 10)))
        self.assertTrue(watch.moved((11, 10)))
        self.assertFalse(key_counter.PointerWatch().moved(None), "nowhere to look (not Windows)")


@unittest.skipUnless(key_counter.sys.platform == "win32", "needs a Windows desktop")
class MouseOnARealDesktop(unittest.TestCase):
    """Moves the mouse and clicks its middle button with SendInput, and checks
    Raw Input hears it (run on CI's Windows runner)."""

    def test_heard(self):
        import ctypes
        from ctypes import wintypes

        class MOUSEINPUT(ctypes.Structure):
            _fields_ = [("dx", wintypes.LONG), ("dy", wintypes.LONG), ("mouseData", wintypes.DWORD),
                        ("dwFlags", wintypes.DWORD), ("time", wintypes.DWORD), ("dwExtraInfo", ctypes.c_size_t)]

        class INPUT(ctypes.Structure):
            # The union's largest member is MOUSEINPUT, so it alone gives the right size.
            _fields_ = [("type", wintypes.DWORD), ("mi", MOUSEINPUT)]

        key_counter.start_listening()
        key_counter._take_mouse()
        moves = [INPUT(0, MOUSEINPUT(5, 0, 0, 0x0001, 0, 0)), INPUT(0, MOUSEINPUT(0, 0, 0, 0x0020, 0, 0)),
                 INPUT(0, MOUSEINPUT(0, 0, 0, 0x0040, 0, 0)), INPUT(0, MOUSEINPUT(-5, 0, 0, 0x0001, 0, 0))]
        sent = ctypes.windll.user32.SendInput(len(moves), (INPUT * len(moves))(*moves), ctypes.sizeof(INPUT))
        self.assertEqual(sent, len(moves))
        deadline = time.monotonic() + 5
        used = (0, 0)
        while time.monotonic() < deadline and used[1] == 0:
            time.sleep(0.1)
            seconds, clicks = key_counter._take_mouse()
            used = (used[0] + seconds, used[1] + clicks)
        self.assertGreaterEqual(used[0], 1, "used in at least a second")
        self.assertEqual(used[1], 1, "one click (the middle button)")


class SessionMouse(unittest.TestCase):
    def setUp(self):
        key_counter._take_mouse()
        key_counter._mouse_last_second = None

    def test_off_until_asked(self):
        self.assertFalse(key_counter.Session().watch_mouse, "a game from before never gets a mouse line")

    def test_on_and_off(self):
        session = key_counter.Session()
        session.command("watch_mouse 1")
        self.assertTrue(session.watch_mouse)
        key_counter._on_mouse(clicks=4, now=9.0)
        session.command("watch_mouse 0")
        self.assertFalse(session.watch_mouse)
        self.assertEqual(key_counter._take_mouse(), (0, 0), "turned off, what was counted is thrown away")


@unittest.skipUnless(key_counter.sys.platform == "win32", "needs a Windows desktop")
class LedgesOnARealWindow(unittest.TestCase):
    """Opens Notepad and checks its top edge is seen, follows it when it
    moves, and goes when it's minimised (run on CI's Windows runner)."""

    def setUp(self):
        import ctypes
        import subprocess
        from ctypes import wintypes
        self.user32 = ctypes.windll.user32
        self.user32.SetWindowPos.argtypes = [wintypes.HWND, wintypes.HWND] + [ctypes.c_int] * 4 + [wintypes.UINT]
        self.user32.ShowWindow.argtypes = [wintypes.HWND, ctypes.c_int]
        key_counter.windows_on_desktop(0)  # sets up real pixels first, as the helper does
        self.notepad = subprocess.Popen(["notepad.exe"])
        self.addCleanup(self.notepad.kill)
        self.hwnd = None
        for _ in range(50):
            self.hwnd = self._find_window()
            if self.hwnd:
                break
            time.sleep(0.2)
        self.assertTrue(self.hwnd, "Notepad's window opened")

    def _find_window(self):
        import ctypes
        from ctypes import wintypes
        found = []

        @ctypes.WINFUNCTYPE(wintypes.BOOL, wintypes.HWND, wintypes.LPARAM)
        def each(hwnd, _):
            pid = wintypes.DWORD()
            self.user32.GetWindowThreadProcessId(hwnd, ctypes.byref(pid))
            if pid.value == self.notepad.pid and self.user32.IsWindowVisible(hwnd):
                found.append(hwnd)
            return True

        self.user32.EnumWindows(each, 0)
        return found[0] if found else None

    def _place(self, x, y):
        HWND_TOPMOST, SWP_SHOWWINDOW = -1, 0x40
        self.user32.SetWindowPos(self.hwnd, HWND_TOPMOST, x, y, 700, 400, SWP_SHOWWINDOW)
        time.sleep(0.5)

    def _edge(self):
        ledges = key_counter.visible_ledges(key_counter.windows_on_desktop(0))
        return [ledge for ledge in ledges if ledge[0] == self.hwnd]

    def test_seen_followed_and_gone(self):
        self._place(200, 150)
        edge = self._edge()
        self.assertEqual(len(edge), 1, "Notepad's top edge is seen: %r" % (edge,))
        _, left, right, y = edge[0]
        self.assertLessEqual(abs(y - 150), 2)
        self.assertLessEqual(abs(left - 200), 10)
        self.assertGreater(right - left, 600)
        self._place(450, 320)
        _, left2, _, y2 = self._edge()[0]
        self.assertEqual((left2 - left, y2 - y), (250, 170), "it moved with the window")
        self.user32.ShowWindow(self.hwnd, 6)  # SW_MINIMIZE
        time.sleep(0.5)
        self.assertEqual(self._edge(), [], "minimised, it's gone")


@unittest.skipUnless(key_counter.sys.platform == "win32", "needs a Windows desktop")
class StreamWindowOnARealWindow(LedgesOnARealWindow):
    """Stream mode's window changes, on Notepad's window (CI's Windows runner):
    out of the taskbar and back in (where OBS's Window Capture lists it), and
    sent behind the other windows, no longer on top."""

    def _ex_style(self):
        import ctypes
        get_style = getattr(self.user32, "GetWindowLongPtrW", self.user32.GetWindowLongW)
        get_style.restype = ctypes.c_ssize_t
        get_style.argtypes = [ctypes.c_void_p, ctypes.c_int]
        return get_style(self.hwnd, -20)  # GWL_EXSTYLE

    def test_seen_followed_and_gone(self):
        pass  # the Notepad edge test is LedgesOnARealWindow's

    def test_taskbar_and_back(self):
        WS_EX_TOOLWINDOW, WS_EX_TOPMOST = 0x80, 0x8
        hwnd = int(self.hwnd)
        key_counter.hide_from_taskbar(hwnd)
        self.assertTrue(self._ex_style() & WS_EX_TOOLWINDOW, "a tool window, out of the taskbar")
        key_counter.hide_from_taskbar(hwnd, hide=False)
        self.assertFalse(self._ex_style() & WS_EX_TOOLWINDOW, "an ordinary window again, for OBS to find")
        self.assertTrue(self.user32.IsWindowVisible(self.hwnd), "and still showing")
        self._place(200, 150)  # on top
        self.assertTrue(self._ex_style() & WS_EX_TOPMOST)
        key_counter.send_to_back(hwnd)
        time.sleep(0.3)
        self.assertFalse(self._ex_style() & WS_EX_TOPMOST, "sent back, it's no longer on top")
        self.assertTrue(self.user32.IsWindowVisible(self.hwnd), "but still showing, so OBS can capture it")


if __name__ == "__main__":
    unittest.main()


class HideShortcut(unittest.TestCase):
    def setUp(self):
        self.asked = []
        patch = mock.patch.object(key_counter, "listen_for_shortcut", self.asked.append)
        patch.start()
        self.addCleanup(patch.stop)
        key_counter._take_shortcut_news()

    def test_listens_only_when_asked(self):
        session = key_counter.Session()
        self.assertEqual(self.asked, [])
        session.command("hide_shortcut 1")
        self.assertEqual(self.asked, [True])
        session.command("hide_shortcut 0")
        self.assertEqual(self.asked, [True, False])
        session.end()
        self.assertEqual(self.asked, [True, False], "nothing to let go of")

    def test_let_go_when_the_game_goes(self):
        session = key_counter.Session()
        session.command("hide_shortcut 1")
        session.end()
        self.assertEqual(self.asked, [True, False])

    def test_news(self):
        key_counter._shortcut_pressed()
        key_counter._set_shortcut_news(b"hide_shortcut taken\n")
        key_counter._shortcut_pressed()
        news = key_counter._take_shortcut_news()
        self.assertEqual(news, b"hide_shortcut taken\nhide_shortcut\nhide_shortcut\n")
        self.assertEqual(key_counter._take_shortcut_news(), b"", "said once")


@unittest.skipUnless(key_counter.sys.platform == "win32", "needs a Windows desktop")
class HideShortcutOnWindows(unittest.TestCase):
    """Registers Ctrl+Alt+B with Windows, presses it (as a program can), and
    checks Windows told us, without our ever seeing which keys (CI runner)."""

    def _press(self):
        import ctypes
        user32 = ctypes.windll.user32
        KEYUP, CTRL, ALT = 0x0002, 0x11, 0x12
        for vk in (CTRL, ALT, key_counter.SHORTCUT_VK):
            user32.keybd_event(vk, 0, 0, 0)
        for vk in (key_counter.SHORTCUT_VK, ALT, CTRL):
            user32.keybd_event(vk, 0, KEYUP, 0)

    def _wait_for(self, want):
        news = b""
        for _ in range(30):
            news += key_counter._take_shortcut_news()
            if want(news):
                break
            time.sleep(0.1)
        return news

    def test_pressed(self):
        key_counter.start_listening()
        key_counter._take_shortcut_news()
        key_counter.listen_for_shortcut(True)
        self.addCleanup(key_counter.listen_for_shortcut, False)
        news = self._wait_for(lambda n: b"hide_shortcut " in n)
        if b"hide_shortcut taken" in news:
            self.skipTest("another program has Ctrl+Alt+B on this machine")
        self.assertIn(b"hide_shortcut ok", news)
        self._press()
        news = self._wait_for(lambda n: n.count(b"hide_shortcut\n") >= 1)
        self.assertEqual(news.count(b"hide_shortcut\n"), 1, "told once: %r" % news)
        key_counter.listen_for_shortcut(False)
        time.sleep(0.3)
        self._press()
        time.sleep(0.5)
        self.assertEqual(key_counter._take_shortcut_news(), b"", "not after letting go")


class HideShortcutWithPynput(unittest.TestCase):
    """Elsewhere pynput's HotKey picks out the shortcut, in the script."""

    def setUp(self):
        if key_counter.sys.platform == "win32":
            self.skipTest("Windows uses RegisterHotKey")
        try:
            from pynput import keyboard
        except Exception:  # not installed, or no display to talk to
            self.skipTest("needs pynput")
        self.keyboard = keyboard
        listener = mock.Mock()
        listener.canonical = lambda key: key
        patch = mock.patch.object(key_counter, "_listener", listener)
        patch.start()
        self.addCleanup(patch.stop)
        self.addCleanup(key_counter.listen_for_shortcut, False)
        key_counter._take_shortcut_news()

    def _type(self, *keys):
        for key in keys:
            key_counter._on_press(key)
        for key in reversed(keys):
            key_counter._on_release(key)

    def test_pressed(self):
        k = self.keyboard
        b = k.KeyCode.from_char("b")
        self._type(k.Key.ctrl, k.Key.alt, b)
        self.assertEqual(key_counter._take_shortcut_news(), b"", "not until asked")
        key_counter.listen_for_shortcut(True)
        self._type(b)
        self._type(k.Key.ctrl, b)
        self.assertEqual(key_counter._take_shortcut_news(), b"", "only all three")
        self._type(k.Key.ctrl, k.Key.alt, b)
        self.assertEqual(key_counter._take_shortcut_news(), b"hide_shortcut\n")
        key_counter.listen_for_shortcut(False)
        self._type(k.Key.ctrl, k.Key.alt, b)
        self.assertEqual(key_counter._take_shortcut_news(), b"")
