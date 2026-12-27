"""Synthetic scene registration and immutable editorial binding tests."""
import csv
import io
import json
from pathlib import Path
import tempfile
import unittest

from PIL import Image
from v3_phase_g_review import fingerprint, initial_ledger, validate_ledger
from v3_phase_g_review_desk import ReviewSession, encode_ledger
from v3_phase_g_scene_author import (enrich_queue, migrate_ledger, register,
                                    validate_component_revisions, validate_regions)


def row(page, words):
    payload={"topicId":"t1","topicTitle":"Fixture","page":page,
             "requiredWordIds":words,"referenceOnly":not words,
             "sceneBinding":None,"sourceRevision":"a"*64}
    return {"kind":"page","id":f"t1:{page}","fingerprint":fingerprint(payload),
            "candidateAvailable":False,"criteria":"synthetic",**payload}


def region(wid, x=.1, y=.1):
    return {"wordId":wid,"polygon":[[x,y],[x+.15,y],[x+.15,y+.15],[x,y+.15]],
            "accessibleLabel":"Fixture object"}


class SceneAuthorTests(unittest.TestCase):
    def setUp(self):
        self.tmp=tempfile.TemporaryDirectory()
        self.addCleanup(self.tmp.cleanup)
        self.root=Path(self.tmp.name)/"repo"/"pupliex"
        self.root.mkdir(parents=True)
        self.scenes=Path(self.tmp.name)/"scenes"
        self.image=Path(self.tmp.name)/"fixture.png"
        im=Image.new("RGB",(2400,600))
        im.putdata([(j%256,(j//2400)%256,42) for j in range(2400*600)])
        im.save(self.image)
        self.origin={"creator":"Synthetic fixture","origin":"Test generator",
                     "creationEvidence":"Unit test only","altText":"Synthetic gradient",
                     "independentOriginal":True}
        self.q={"rows":[row(0,["w1","w2"]),row(1,[]),row(2,[])]}
        self.regions=[region("w1"),region("w2",.6,.6)]

    def register(self, page="t1:0", regions=None, image=None, origin=None):
        return register(self.q,page,image or self.image,self.regions if regions is None else regions,
                        self.origin if origin is None else origin,self.scenes)

    def test_registration_review_migration_and_byte_revision(self):
        old=initial_ledger(self.q)
        ledger=list(csv.DictReader(io.StringIO(old.decode())))
        ledger[0].update(decision="needs_revision",reviewer="Synthetic",evidence="test",notes="test")
        ledger[2].update(decision="needs_revision",reviewer="Synthetic",evidence="test",notes="keep")
        old=encode_ledger(ledger)
        item=self.register()
        self.assertEqual(item["rightsReview"],"pending")
        self.assertFalse(item["gradedEligibility"])
        bound=enrich_queue(self.q,self.scenes)
        self.assertTrue(bound["rows"][0]["candidateAvailable"])
        self.assertFalse(bound["rows"][1]["candidateAvailable"])
        migrated,archived=migrate_ledger(self.q,old,bound)
        self.assertEqual(len(archived),1)
        self.assertEqual(archived[0]["decision"],"needs_revision")
        self.assertEqual(list(csv.DictReader(io.StringIO(migrated.decode())))[2]["notes"],"keep")
        session=ReviewSession(self.root,bound,migrated,self.scenes)
        self.assertEqual(session.picture("t1:0","page")[0],self.image.read_bytes())
        decision={**session.ledger["page","t1:0"],"decision":"reviewed_candidate",
                  "reviewer":"Synthetic","evidence":"test","notes":"test"}
        session.decision(decision)
        self.assertFalse(validate_ledger(bound,session.export())["releaseReady"])
        (self.scenes/item["image"]).write_bytes(b"changed")
        for fn in (lambda:enrich_queue(self.q,self.scenes),lambda:session.picture("t1:0","page"),
                   lambda:session.decision(decision)):
            with self.assertRaises((ValueError,OSError)):
                fn()

    def test_map_groups_are_an_ordered_partition_and_cannot_approve_a_scene(self):
        groups=[{"label":"First","wordIds":["w1"]},{"label":"Second","wordIds":["w2"]}]
        revisions={"w1":"1"*64,"w2":"2"*64}
        components=[{"wordId":k,"imageSha256":v} for k,v in revisions.items()]
        origin={**self.origin,"candidateKind":"topic-map","components":components,"groups":groups}
        for change in ({"groups":[]},{"groups":groups[:1]},{"groups":groups[::-1]},
                       {"groups":[groups[0],{**groups[1],"label":"FIRST"}]},
                       {"groups":[groups[0],{**groups[1],"wordIds":["w1"]}]},
                       {"groups":[groups[0],{**groups[1],"wordIds":[]}]},
                       {"components":components[::-1]},{"candidateKind":"study-board"}):
            with self.subTest(change=change),self.assertRaises(ValueError):
                self.register(origin={**origin,**change})
        for wid,revision in revisions.items():
            self.q["rows"].append({"kind":"word","id":wid,"imageSha256":revision,
                                   "fingerprint":revision,"candidateAvailable":True})
        item=self.register(origin=origin)
        validate_component_revisions(item,revisions)
        with self.assertRaisesRegex(ValueError,"component image revision"):
            validate_component_revisions(item,{**revisions,"w1":"0"*64})
        bound=enrich_queue(self.q,self.scenes)
        ledger=list(csv.DictReader(io.StringIO(initial_ledger(bound).decode())))
        ledger[0].update(decision="reviewed_candidate",reviewer="Tester",evidence="test",notes="draft")
        with self.assertRaisesRegex(ValueError,"topic map"):
            validate_ledger(bound,encode_ledger(ledger))

    def test_reference_page_has_no_hotspots(self):
        with self.assertRaises(ValueError):
            self.register(page="t1:1",regions=self.regions)
        self.register(page="t1:1",regions=[])
        self.assertTrue(enrich_queue(self.q,self.scenes)["rows"][1]["candidateAvailable"])
        with self.assertRaises(ValueError):
            self.register(page="t1:1",regions=[])
        with self.assertRaisesRegex(ValueError,"Duplicate scene raster"):
            self.register(page="t1:2",regions=[])
        self.assertFalse(enrich_queue(self.q,self.scenes)["rows"][2]["candidateAvailable"])

    def test_incomplete_and_overlapping_geometry_rejected(self):
        invalid=[
            [region("w1")],
            [region("w1"),region("w1",.6,.6)],
            [region("w1"),region("other",.6,.6)],
            [region("w1"),region("w2",.2,.2)],
            [region("w1"),region("w2",.25,.1)],
            [region("w1"),region("w2",.95,.9)],
            [{"wordId":"w1","accessibleLabel":"test","polygon":[[.1,.1],[.3,.3],[.3,.1],[.1,.3]]},region("w2",.6,.6)],
            [{"wordId":"w1","accessibleLabel":"test","polygon":[[float("nan"),.1],[.3,.2],[.3,.3]]},region("w2",.6,.6)],
        ]
        for regions in invalid:
            with self.subTest(regions=regions), self.assertRaises(ValueError):
                validate_regions(self.q["rows"][0],regions)

    def test_small_master_and_unverified_origin_rejected(self):
        small=self.image.with_name("small.png")
        Image.new("RGB",(100,100)).save(small)
        with self.assertRaisesRegex(ValueError,"2400"):
            self.register(image=small)
        with self.assertRaisesRegex(ValueError,"independently"):
            self.register(origin={**self.origin,"independentOriginal":False})
        self.assertFalse(self.scenes.exists())

    def test_descriptor_tampering_and_path_escape_rejected(self):
        self.register()
        p=self.scenes/"t1--0.json"
        good=json.loads(p.read_text())
        for corrupt in ({**good,"rightsReview":"approved"},{**good,"image":"../fixture.png"},
                        {**good,"pageFingerprint":"0"*64},{**good,"sourceRevision":"0"*64}):
            p.write_text(json.dumps(corrupt))
            with self.assertRaises(ValueError):
                enrich_queue(self.q,self.scenes)
        p.write_text(json.dumps(good))
        (self.scenes/"unexpected.json").write_text("{}")
        with self.assertRaisesRegex(ValueError,"Unexpected"):
            enrich_queue(self.q,self.scenes)
