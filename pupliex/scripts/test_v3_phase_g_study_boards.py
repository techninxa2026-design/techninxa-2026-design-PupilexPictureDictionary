"""Native-tile draft compiler and non-promotion regression tests (synthetic)."""
import copy
import csv
import io
import json
from pathlib import Path
import tempfile
import unittest

from PIL import Image
import test_v3_phase_g_review as fixture
from v3_phase_g_review import digest, fingerprint, initial_ledger, validate_ledger
from v3_phase_g_review_desk import ReviewSession, encode_ledger
from v3_phase_g_scene_author import base_payload, enrich_queue, register
from v3_phase_g_study_boards import compile_boards


class StudyBoardTests(unittest.TestCase):
    def setUp(self):
        self.fixture=fixture.ReviewTests()
        self.fixture.setUp()
        self.addCleanup(self.fixture.tearDown)
        self.root=self.fixture.root
        self.temp=tempfile.TemporaryDirectory()
        self.addCleanup(self.temp.cleanup)
        self.output=Path(self.temp.name)/"boards"
        image=self.root/"assets/generated_words/bundled/w1.png"
        tile=Image.new("RGB",(320,320))
        tile.putdata([(i%256,(i//320)%256,90) for i in range(320*320)])
        tile.save(image)
        m=self.fixture.manifest["entries"][0]
        m.update(bytes=image.stat().st_size,sha256=digest(image.read_bytes()),width=320,height=320)
        self.fixture.write(self.fixture.manifest_path,self.fixture.manifest)
        self.queue=self.fixture.queue()

    def test_native_board_preview_and_no_contextual_review(self):
        report=compile_boards(self.root,self.queue,self.output)
        self.assertEqual(report,{"studyBoards":1,"referencePagesStillUnbound":1,"exactTileBindings":1,
                                 "contextualScenesApproved":0,"releaseReady":False})
        bound=enrich_queue(self.queue,self.output)
        page=next(r for r in bound["rows"] if r["kind"]=="page")
        scene=page["sceneBinding"]
        self.assertTrue(page["candidateAvailable"])
        self.assertEqual(scene["provenance"]["candidateKind"],"study-board")
        self.assertEqual(scene["asset"]["width"],384) # native 320px tile, not a padded 2400px scene
        self.assertEqual(scene["asset"]["height"],384)
        self.assertFalse(scene["gradedEligibility"])
        self.assertEqual(scene["regions"][0]["wordId"],"w1")
        led=initial_ledger(bound)
        sess=ReviewSession(self.root,bound,led,self.output)
        self.assertEqual(digest(sess.picture(page["id"],"page")[0]),scene["imageRevision"])
        entry=next(x for x in csv.DictReader(io.StringIO(led.decode())) if x["id"]==page["id"])
        entry.update(decision="reviewed_candidate",reviewer="Synthetic",evidence="fixture",notes="must reject")
        with self.assertRaisesRegex(ValueError,"study board"):
            sess.decision(entry)
        self.assertFalse(validate_ledger(bound,sess.export())["releaseReady"])

    def test_larger_month_picture_fits_a_legacy_tile_without_changing_the_source(self):
        path=self.root/"assets/generated_words/bundled/w1.png"
        with Image.open(path) as original:
            original.resize((512,512)).save(path)
        data=path.read_bytes()
        self.fixture.manifest["entries"][0].update(width=512,height=512,bytes=len(data),sha256=digest(data))
        self.fixture.write(self.fixture.manifest_path,self.fixture.manifest)
        queue=self.fixture.queue()
        compile_boards(self.root,queue,self.output)
        page=next(r for r in enrich_queue(queue,self.output)["rows"] if r["kind"]=="page")
        self.assertEqual(page["sceneBinding"]["asset"]["width"],384)
        self.assertEqual(path.read_bytes(),data)

    def test_stale_word_revision_and_wrong_page_rejected(self):
        compile_boards(self.root,self.queue,self.output)
        changed=copy.deepcopy(self.queue)
        word=next(r for r in changed["rows"] if r["kind"]=="word")
        word["imageSha256"]="0"*64
        word["fingerprint"]=fingerprint(base_payload(word))
        with self.assertRaisesRegex(ValueError,"component image revision"):
            enrich_queue(changed,self.output)
        altered=copy.deepcopy(self.queue)
        page=next(r for r in altered["rows"] if r["kind"]=="page")
        page["requiredWordIds"]=["unknown"]
        page["fingerprint"]=fingerprint(base_payload(page))
        with self.assertRaises(ValueError):
            compile_boards(self.root,altered,Path(self.temp.name)/"invalid")
        self.assertFalse((Path(self.temp.name)/"invalid").exists())
        with self.assertRaises(ValueError):
            compile_boards(self.root,self.queue,self.output)

    def test_study_board_cannot_be_registered_as_reference_gallery(self):
        compile_boards(self.root,self.queue,self.output)
        bound=enrich_queue(self.queue,self.output)
        page=next(r for r in bound["rows"] if r["kind"]=="page")
        scene=page["sceneBinding"]
        origin={**scene["provenance"],"candidateKind":"reference-gallery"}
        del origin["components"]
        with self.assertRaisesRegex(ValueError,"Reference galleries"):
            register(self.queue,page["id"],self.output/scene["image"],scene["regions"],origin,
                     Path(self.temp.name)/"wrong")
