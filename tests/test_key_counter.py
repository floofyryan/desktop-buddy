"""Tests for tools/key_counter.py's full-screen watching. Run them with:

    python3 -m unittest discover -s tests -p "test_*.py"

They don't touch the keyboard or any window, so they run anywhere (the
Windows calls themselves are only tried on a real Windows desktop).
"""

import importlib.util
import os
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


if __name__ == "__main__":
    unittest.main()
