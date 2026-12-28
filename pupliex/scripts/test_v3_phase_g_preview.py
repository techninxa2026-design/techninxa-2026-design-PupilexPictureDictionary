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

    def test_blocks_unreferenced_private_files_and_inconsistent_checkpoint(self):
        target = self.index.parent / ("private-" + "a" * 64 + ".webp")
        target.write_bytes(b"earlier draft")
        with self.assertRaisesRegex(ValueError, "Unrelated private files"):
            self.stage()
        self.assertFalse(self.index.exists())
        self.assertEqual(target.read_bytes(), b"earlier draft")
        target.unlink()
        summary = {"releaseReady": False, "privatePageCandidates": 2, "studyBoardDrafts": 1,
                   "referenceGalleryCandidates": 1, "contextualSceneCandidates": 0,
                   "contextualSceneHotspots": 0, "exactTotalRegionBindings": 1}
        checkpoint = self.folder / "checkpoint.json"
        queue = json.loads((self.folder / "review_queue.json").read_bytes())
        data = {"sourceRevision": queue["sourceSha256"], "reviewSummary": summary}
        checkpoint.write_text(json.dumps(data))
        self.stage()
        before = self.index.read_bytes()
        for invalid in ([], {**summary, "privatePageCandidates": 3},
                        {**summary, "exactTotalRegionBindings": 0},
                        {**summary, "studyBoardDrafts": True},
                        {**summary, "contextualSceneCandidates": 1},
                        {**summary, "releaseReady": True}):
            checkpoint.write_text(json.dumps({**data, "reviewSummary": invalid}))
            with self.assertRaisesRegex(ValueError, "Checkpoint coverage"):
                self.stage()
            self.assertEqual(self.index.read_bytes(), before)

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

    def test_translation_source_and_data_fingerprints_and_review_state(self):
        queue = json.loads((self.folder / "review_queue.json").read_bytes())
        w = next(r for r in queue["rows"] if r["kind"] == "word")
        word = {"id": w["id"], "status": "pending", "identity": w["identitySha256"],
                "bn": "বই", "es": "libro"}
        draft = {"schemaVersion": 1, "status": "pending-language-and-rights-review",
                 "gradedEligibility": False, "releaseEligible": False, "origin": "Synthetic",
                 "sourceSha256": queue["sourceSha256"], "entries": [word]}
        path = self.folder / "private-glosses.json"
        path.write_text(json.dumps(draft))
        import struct
        from hashlib import sha256
        out = self.folder / "sample.pxstudy"
        result = stage(self.root, self.source, self.folder, enforce_scope=False, portable=out)
        raw = out.read_bytes()
        self.assertEqual(sha256(raw).hexdigest(), result["studySha256"])
        self.assertFalse(self.index.exists())
        self.assertFalse(self.corpus.exists())
        self.assertNotIn(b"reviewer", raw)
        magic, a, b, c = struct.unpack(">8sIII", raw[:20])
        self.assertEqual(magic, b"PXSTUDY1")
        self.assertEqual(raw[20:20+a], self.source.read_bytes())
        self.assertEqual(raw[20+a:20+a+b], path.read_bytes())
        pos = 20+a+b
        manifest = json.loads(raw[pos:pos+c])
        pos += c
        for page in manifest["pages"]:
            size = page["bytes"]
            self.assertEqual(sha256(raw[pos:pos+size]).hexdigest(), page["sha256"])
            pos += size
        self.assertEqual(len(raw), pos)
        for invalid in (out, self.root / "private.pxstudy", self.folder / "sample.pxpack"):
            with self.assertRaises(ValueError):
                stage(self.root, self.source, self.folder, enforce_scope=False, portable=invalid)
        self.assertEqual(out.read_bytes(), raw)
        self.stage()
        self.assertEqual(json.loads(self.index.read_bytes())["glossarySha256"],
                         sha256(path.read_bytes()).hexdigest())
        before = self.index.read_bytes()
        for invalid in ({"releaseEligible": True}, {"sourceSha256": "stale"}, {"entries": []},
                        {"entries": [word, word]}, {"entries": [{**word, "bn": "English"}]},
                        {"entries": [{**word, "identity": "0" * 64}]},
                        {"entries": [{**word, "status": "source-unclear"}]},
                        {"entries": [{**word, "reviewer": "private"}]}):
            with self.subTest(invalid=invalid), self.assertRaises(ValueError):
                path.write_text(json.dumps({**draft, **invalid}))
                self.stage()
            self.assertEqual(self.index.read_bytes(), before)
        path.write_text(json.dumps({**draft, "entries": [{"id": w["id"],
            "identity": w["identitySha256"], "status": "source-unclear"}]}))
        self.stage()
        self.assertNotIn(b"libro", (self.index.parent / path.name).read_bytes())
