"""Verify transactional candidate upgrades with synthetic private fixtures."""
import copy
import csv
import io
from pathlib import Path
import unittest

from PIL import Image
import test_v3_phase_g_study_boards as board_fixture
from test_v3_phase_g_scene_author import region
from v3_phase_g_review import digest, initial_ledger, validate_ledger
from v3_phase_g_review_desk import encode_ledger
from v3_phase_g_scene_author import enrich_queue
from v3_phase_g_scene_upgrade import upgrade
from v3_phase_g_study_boards import compile_boards


class UpgradeTests(unittest.TestCase):
    def setUp(self):
        helper=board_fixture.StudyBoardTests("test_native_board_preview_and_no_contextual_review")
        helper.setUp()
        self.addCleanup(helper.doCleanups)
        self.root=helper.root
        self.base=helper.queue
        self.boards=helper.output
        self.stage=Path(helper.temp.name)
        compile_boards(self.root,self.base,self.boards)
        self.old=enrich_queue(self.base,self.boards)
        page=next(r for r in self.old["rows"] if r["kind"]=="page" and r["candidateAvailable"])
        self.prior=page["sceneBinding"]
        self.page=page["id"]
        rows=list(csv.DictReader(io.StringIO(initial_ledger(self.old).decode())))
        for r in rows:
            if r["id"]==self.page or r["kind"]=="word":
                r.update(decision="needs_revision",reviewer="Synthetic",evidence="test",notes="preserve")
        self.ledger=encode_ledger(rows)
        self.batch=self.stage/"batch"
        self.batch.mkdir()
        picture=self.batch/"scene.png"
        raster=Image.new("RGB",(2400,600))
        raster.putdata([(i%256,(i//2400)%256,91) for i in range(2400*600)])
        raster.save(picture)
        self.entry={"pageId":self.page,"previousImageSha256":self.prior["imageRevision"],
                    "image":"scene.png","imageSha256":digest(picture.read_bytes()),
                    "regions":[region("w1")],"provenance":{
                        "creator":"Synthetic","origin":"Original fixture","creationEvidence":"Test only",
                        "altText":"Synthetic scene","independentOriginal":True,"candidateKind":"context-scene"}}
        self.dest=self.stage/"new"

    def run_upgrade(self,entries=None):
        return upgrade(self.root,self.base,self.old,self.ledger,self.boards,self.batch,
                       [self.entry] if entries is None else entries,self.dest)

    def test_archives_board_and_preserves_unrelated_decision(self):
        before={p.name:p.read_bytes() for p in self.boards.iterdir()}
        report=self.run_upgrade()
        self.assertEqual(report["studyBoardDrafts"],0)
        self.assertEqual(report["contextualSceneCandidates"],1)
        self.assertEqual(report["replacedHotspotBindings"],1)
        self.assertFalse(report["releaseReady"])
        self.assertEqual(before,{p.name:p.read_bytes() for p in self.boards.iterdir()})
        self.assertEqual(before,{p.name:p.read_bytes() for p in (self.dest/"superseded_scene_candidates").iterdir()})
        new=enrich_queue(self.base,self.dest/"scene_candidates")
        validate_ledger(new,(self.dest/"review_ledger.csv").read_bytes())
        rows=list(csv.DictReader(io.StringIO((self.dest/"review_ledger.csv").read_text())))
        self.assertEqual(next(r for r in rows if r["id"]==self.page)["decision"],"pending")
        self.assertEqual(next(r for r in rows if r["kind"]=="word")["decision"],"needs_revision")
        self.assertFalse(next(r["sceneBinding"]["gradedEligibility"] for r in new["rows"] if r["id"]==self.page))

    def test_rejects_stale_digest_duplicate_and_missing_geometry(self):
        for entry in ({**self.entry,"previousImageSha256":"0"*64},
                      {**self.entry,"imageSha256":"0"*64},
                      {**self.entry,"image":"../scene.png"},
                      {**self.entry,"regions":[]}):
            with self.subTest(entry=entry),self.assertRaises(ValueError):
                self.run_upgrade([entry])
            self.assertFalse(self.dest.exists())
        with self.assertRaises(ValueError):
            self.run_upgrade([self.entry,self.entry])
        self.assertFalse(self.dest.exists())

    def test_rejects_modified_previous_queue(self):
        self.old=copy.deepcopy(self.old)
        self.old["sourceSha256"]="0"*64
        with self.assertRaises(ValueError):
            self.run_upgrade()
        self.assertFalse(self.dest.exists())
