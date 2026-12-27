from pathlib import Path
import json
import tempfile
import unittest
from v3_phase_i_release_gate import digest, report, DEVICE_CHECKS


class ReleaseGateTests(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.root = Path(tmp.name)
        self.scope = self.root / "docs/v3/content_scope.json"
        self.scope.parent.mkdir(parents=True)
        self.scope.write_text(json.dumps({
            "rightsStatus":"approved","reviewedCorpusAvailable":True,
            "approvedReleaseSenseCount":100,"approvedCourseIds":["a","b","c"],
            "approvedRightsRecords":["test-only"],
            "approvedCoursePairs":[{"sourceLocale":a,"targetLocale":b}
                for a,b in [("en","bn"),("en","es"),("bn","en")]],
        }))
        self.pubspec=self.root/"pubspec.yaml"
        self.pubspec.write_text("flutter:\n  assets:\n    - assets/ui_emoji/\n")
        goldens=self.root/"visual_tests/goldens"
        goldens.mkdir(parents=True)
        files=[]
        for t in ("light","dark"):
            for s in ("home","topic","correct","wrong","result","progress"):
                f=goldens/f"{t}_{s}.png"
                f.write_bytes((t+s).encode())
                files.append({"path":"pupliex/"+f.relative_to(self.root).as_posix(),"sha256":digest(f)})
        self.visual=self.scope.parent/"phase_g_visual_approval.json"
        self.visual.write_text(json.dumps({"files":files}))
        self.receipt=self.root/"private_approval.json"
        self.record={
            "status":"owner-approved-for-release","ownerReviewer":"synthetic",
            "contentScopeSha256":digest(self.scope),"pubspecSha256":digest(self.pubspec),
            "visualApprovalSha256":digest(self.visual),
            "signedCatalogManifestSha256":"a"*64,"independentReviewEvidence":"synthetic",
            "engineeringCommit":"b"*40,"exactHeadCiEvidence":"synthetic",
            "deviceChecks":{k:{"status":"pass","evidence":"synthetic"} for k in DEVICE_CHECKS},
        }
        self.receipt.write_text(json.dumps(self.record))

    def test_only_structurally_complete_fixture_passes(self):
        self.assertFalse(report(self.root)["releaseReady"])
        self.assertTrue(report(self.root,self.receipt)["releaseReady"])

    def test_preview_assets_block_release_even_with_receipt(self):
        for path in ("assets/generated_words/bundled/", "content/v3_pilot/compiled/images/",
                     "content/v3_pilot/lexeme_review_candidates.json"):
            with self.subTest(path=path):
                self.pubspec.write_text(f"flutter:\n  assets:\n    - {path}\n")
                self.record["pubspecSha256"]=digest(self.pubspec)
                self.receipt.write_text(json.dumps(self.record))
                self.assertIn("unapproved-preview-assets-in-release-bundle",
                              report(self.root,self.receipt)["blockers"])

    def test_scope_and_device_evidence_cannot_be_omitted(self):
        self.record["deviceChecks"].pop("talkback")
        self.receipt.write_text(json.dumps(self.record))
        data=json.loads(self.scope.read_text())
        data["rightsStatus"]="pending"
        self.scope.write_text(json.dumps(data))
        blockers=report(self.root,self.receipt)["blockers"]
        self.assertIn("rights-review-pending",blockers)
        self.assertIn("physical-device-evidence-incomplete",blockers)
        self.assertIn("stale-content-scope-approval",blockers)

    def test_changed_goldens_and_legacy_asset_block_release(self):
        (self.root/"visual_tests/goldens/light_home.png").write_bytes(b"changed")
        p=self.root/"assets/data/pupilex.json"
        p.parent.mkdir(parents=True)
        p.write_bytes(b"test-only")
        blockers=report(self.root,self.receipt)["blockers"]
        self.assertIn("approved-ui-baseline-mismatch",blockers)
        self.assertIn("unapproved-legacy-asset",blockers)
