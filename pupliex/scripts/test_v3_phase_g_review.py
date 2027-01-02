"""Synthetic-only unit tests; licensed corpus and real approvals are never needed."""
import csv
import hashlib
import io
import json
from pathlib import Path
import tempfile
import unittest
from PIL import Image
import v3_phase_g_review as review
from v3_phase_g_ocr import possible_leakage


class ReviewTests(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.root = Path(self.tmp.name)
        self.source = self.root / "source.json"
        self.data = {
            "version": 1,
            "units": [{"id": "unit", "title": "Unit", "color": "112233", "topics": ["t001"]}],
            "topics": [{"id": "t001", "unit": "unit", "title": "Fixture", "pages": [
                {"image": "p001.webp", "w": 256, "h": 256, "book": 1},
                {"image": "p002.webp", "w": 256, "h": 256, "book": 2},
            ], "words": [{"id": "w1", "label": "1", "text": "café", "kind": "word", "page": 0}]}],
        }
        self.write(self.source, self.data)
        folder = self.root / "assets/generated_words/bundled"
        folder.mkdir(parents=True)
        image = Image.new("RGB", (256, 256))
        image.putdata([(j % 256, (j // 256) % 256, 15) for j in range(256*256)])
        image.save(folder / "w1.png")
        raw = (folder / "w1.png").read_bytes()
        identity = hashlib.sha256('["w1","café","word","t001",0]'.encode()).hexdigest()
        self.manifest = {"schemaVersion": 1, "status":"development-preview", "entries": [
            {"wordId": "w1", "file":"w1.png", "reviewStatus":"pending", "identitySha256":identity,
             "bytes":len(raw), "sha256":review.digest(raw), "width":256, "height":256}
        ]}
        self.manifest_path = folder / "manifest.json"
        self.write(self.manifest_path, self.manifest)
        media = {"visualReview":"pending","rightsReview":"pending","gradedReview":"pending","gradedCapabilities":[]}
        self.write(self.root / "content/v3_pilot/compiled/manifest.json", {
            "schemaVersion":1,"status":"candidate-review-only",
            "media":[{"assetId":"word","senseId":"sense","type":"illustration",**media},
                     {"assetId":"scene","type":"scene","revision":1,**media}],
            "scenes":[{"sceneId":"scene","assetId":"scene","imageRevision":1}],
        })
        self.write(self.root / "content/v3_pilot/lexeme_review_candidates.json", {
            "schemaVersion":1,"kind":"editorial-candidates-only","reviewStatus":"pending",
            "records":[{"senseId":"sense","context":"The fixture","partOfSpeech":"noun",
                        "lexemes":[{"locale":lang,"headword":"fixture","reviewStatus":"pending"} for lang in review.LOCALES]}],
        })
        self.write(self.root / "docs/v3/content_scope.json", {
            "approvedCoursePairs":[{"sourceLocale":a,"targetLocale":b} for a,b in [("en","bn"),("en","es"),("bn","en")]],
            "approvedReleaseSenseCount":None,"approvedCourseIds":[],"approvedRightsRecords":[],
        })

    def tearDown(self):
        self.tmp.cleanup()

    @staticmethod
    def write(path, data):
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(json.dumps(data, ensure_ascii=False), encoding="utf-8")

    def queue(self):
        return review.make_queue(self.root, self.source, enforce_scope=False)

    @staticmethod
    def edit(queue, mutate):
        rows = list(csv.DictReader(io.StringIO(review.initial_ledger(queue).decode())))
        mutate(rows)
        out = io.StringIO(newline="")
        writer = csv.DictWriter(out, fieldnames=review.FIELDS)
        writer.writeheader()
        writer.writerows(rows)
        return out.getvalue().encode()

    def test_ocr_triggers_are_only_literal_hints(self):
        self.assertEqual(possible_leakage("chair/seat", "A CHAIR."), ["chair"])
        self.assertEqual(possible_leakage("bus", "business"), [])
        self.assertEqual(possible_leakage("one", "ONE DAY"), ["one"])
        self.assertEqual(possible_leakage("a", "A"), [])

    def test_scope_totals_and_empty_reference_page(self):
        q = self.queue()
        self.assertEqual(q["counts"], {"word":1,"page":2,"lexeme":3,"course":3})
        self.assertEqual(q["referenceOnlyPages"], 1)
        self.assertEqual(q["publicInventory"]["previewImageRightsOrEditorialApprovals"], 0)
        self.assertFalse(review.validate_ledger(q, review.initial_ledger(q))["releaseReady"])

    def test_source_identity_changed(self):
        self.data["topics"][0]["words"][0]["text"] = "not café"
        self.write(self.source, self.data)
        with self.assertRaisesRegex(ValueError, "identity"):
            self.queue()

    def test_raster_hash_changed(self):
        path = self.manifest_path.parent / "w1.png"
        path.write_bytes(path.read_bytes() + b"changed")
        with self.assertRaisesRegex(ValueError, "raster bytes"):
            self.queue()

    def test_preview_cannot_be_approved(self):
        self.manifest["entries"][0]["reviewStatus"] = "approved"
        self.write(self.manifest_path, self.manifest)
        with self.assertRaisesRegex(ValueError, "editorial approval"):
            self.queue()

    def test_reject_path_escape(self):
        self.manifest["entries"][0]["file"] = "../w1.png"
        self.write(self.manifest_path, self.manifest)
        with self.assertRaisesRegex(ValueError, "path"):
            self.queue()

    def test_stale_and_missing_and_duplicate_rows(self):
        q = self.queue()
        for mutation, error in (
            (lambda rows: rows[0].update(fingerprint="0"*64), "Stale"),
            (lambda rows: rows.pop(), "omitted"),
            (lambda rows: rows.append(rows[0]), "duplicate"),
        ):
            with self.subTest(error=error), self.assertRaisesRegex(ValueError,error):
                review.validate_ledger(q,self.edit(q,mutation))

    def test_review_needs_evidence_and_cannot_release(self):
        q = self.queue()
        with self.assertRaisesRegex(ValueError,"evidence"):
            review.validate_ledger(q,self.edit(q,lambda rows: rows[0].update(decision="needs_revision")))
        with self.assertRaisesRegex(ValueError,"not supported"):
            review.validate_ledger(q,self.edit(q,lambda rows: rows[0].update(decision="approved")))
        d = self.edit(q,lambda rows: rows[0].update(decision="needs_revision",reviewer="fixture",evidence="fixture evidence",notes="Wrong object"))
        result = review.validate_ledger(q,d)
        self.assertEqual(result["reviewCounts"]["word"], {"needs_revision":1})
        self.assertFalse(result["releaseReady"])

    def test_missing_scene_and_course_cannot_be_reviewed(self):
        q = self.queue()
        for kind in ("page","course"):
            def mutate(rows):
                row = next(r for r in rows if r["kind"] == kind)
                row.update(decision="reviewed_candidate",reviewer="fixture",evidence="fixture",notes="fixture")
            with self.assertRaisesRegex(ValueError,"unbound"):
                review.validate_ledger(q,self.edit(q,mutate))

    def test_review_outputs_private(self):
        with self.assertRaisesRegex(ValueError, "ignored"):
            review.private_path(self.root / "tracked", self.root)
        self.assertEqual(review.private_path(self.root / "content/v3_private_review/review", self.root),
                         self.root / "content/v3_private_review/review")

    def test_revision_digest_changes_when_image_changes(self):
        old = self.queue()
        path = self.manifest_path.parent / "w1.png"
        with Image.open(path) as im:
            im.load()
            im.putpixel((0,0),(99,100,101))
            im.save(path)
        raw = path.read_bytes()
        self.manifest["entries"][0].update(sha256=review.digest(raw),bytes=len(raw))
        self.write(self.manifest_path,self.manifest)
        new = self.queue()
        with self.assertRaisesRegex(ValueError, "Stale"):
            review.validate_ledger(new, review.initial_ledger(old))


if __name__ == "__main__":
    unittest.main()
