from pathlib import Path
import unittest
from v3_phase_g_calendar_art import DAYS, PATTERNS, render


class CalendarArtworkTests(unittest.TestCase):
    def test_exact_patterns(self):
        self.assertEqual(DAYS, ("M", "Tu", "W", "Th", "F", "Sa", "Su"))
        self.assertEqual(PATTERNS["workdays"], (0, 1, 2, 3, 4))
        self.assertEqual(PATTERNS["weekend"], (5, 6))
        self.assertEqual([len(PATTERNS[k]) for k in ("once", "twice", "three", "daily")], [1, 2, 3, 7])
        self.assertEqual(len(set(PATTERNS.values())), 6)

    def test_unique_images_and_correct_size(self):
        root = Path(__file__).resolve().parents[1]
        font = root / "assets/fonts/Nunito-Variable.ttf"
        if not font.exists():
            self.skipTest("source staging does not contain bundled font")
        images = [render(pattern, str(font)) for pattern in PATTERNS.values()]
        self.assertTrue(all(im.size == (320, 320) for im in images))
        self.assertEqual(len({im.tobytes() for im in images}), 6)
