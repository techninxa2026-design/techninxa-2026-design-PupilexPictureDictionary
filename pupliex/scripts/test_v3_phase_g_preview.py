"""Only synthetic previews can be present in public CI."""
import json
from pathlib import Path
import tempfile
import unittest

from PIL import Image
import test_v3_phase_g_study_boards as fixtures
from v3_phase_g_preview import stage
from v3_phase_g_review import initial_ledger
from v3_phase_g_scene_author import enrich_queue, register
from v3_phase_g_study_boards import compile_boards


class PreviewTests(unittest.TestCase):
    def setUp(self):
        helper = fixtures.StudyBoardTests("test_native_board_preview_and_no_contextual_review")
        helper.setUp()
        self.addCleanup(helper.doCleanups)
        self.root = helper.root
        self.source = helper.fixture.source
        private = tempfile.TemporaryDirectory()
        self.addCleanup(private.cleanup)
        self.folder = Path(private.name)
        self.scenes = self.folder / "scene_candidates"
        compile_boards(self.root, helper.queue, self.scenes)
        image = self.folder / "ref.png"
        canvas = Image.new("RGB", (2400, 600))
        canvas.putdata([(i % 256, i // 2400 % 256, 99) for i in range(2400 * 600)])
        canvas.save(image)
        register(helper.queue, "t001:1", image, [], {
            "creator": "Fixture", "origin": "Test", "creationEvidence": "Fixture",
            "candidateKind": "reference-gallery", "altText": "Gradient", "independentOriginal": True,
        }, self.scenes)
        queue = enrich_queue(helper.queue, self.scenes)
        helper.fixture.write(self.folder / "review_queue.json", queue)
        (self.folder / "review_ledger.csv").write_bytes(initial_ledger(queue))
        self.index = self.root / "assets/generated_words/private-scenes.json"
        self.corpus = self.root / "assets/data/pupilex.json"

    def stage(self):
        return stage(self.root, self.source, self.folder, enforce_scope=False)

    def test_exact_pages_no_promotion_or_private_ledger(self):
        self.assertEqual(self.stage(), {"pages": 2, "hotspots": 1,
                                        "gradedEligibility": False, "releaseReady": False})
        data = self.index.read_bytes()
        self.stage()
        self.assertEqual(self.index.read_bytes(), data)
        self.assertEqual(self.corpus.read_bytes(), self.source.read_bytes())
        self.assertNotIn(b"reviewer", data)
        self.assertNotIn(b"creationEvidence", data)
        pages = json.loads(data)["pages"]
        self.assertEqual([p["kind"] for p in pages], ["study-board", "reference-gallery"])
        self.assertEqual(pages[1]["regions"], [])

    def test_never_overwrites_other_corpus_or_stale_index(self):
        self.corpus.parent.mkdir(exist_ok=True)
        self.corpus.write_bytes(b"keep")
        with self.assertRaises(ValueError):
            self.stage()
        self.assertEqual(self.corpus.read_bytes(), b"keep")
        self.assertFalse(self.index.exists())
        self.corpus.unlink()
        self.stage()
        before = self.index.read_bytes()
        (self.folder / "review_ledger.csv").write_bytes(b"stale")
        with self.assertRaises(ValueError):
            self.stage()
        self.assertEqual(self.index.read_bytes(), before)
