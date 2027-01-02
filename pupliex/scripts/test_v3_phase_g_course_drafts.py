"""Synthetic independent pilot curriculum integrity tests."""
import json
from pathlib import Path
import tempfile
import unittest
from v3_phase_g_course_drafts import GROUPS,build

class CourseDraftTests(unittest.TestCase):
    def setUp(self):
        self.tmp=tempfile.TemporaryDirectory()
        self.addCleanup(self.tmp.cleanup)
        self.root=Path(self.tmp.name)
        self.pilot=self.root/"content/v3_pilot"
        (self.pilot/"compiled").mkdir(parents=True)
        (self.root/"docs/v3").mkdir(parents=True)
        ids=["v3-"+k for _,_,group in GROUPS for k in group]
        self.lexemes={"kind":"editorial-candidates-only","reviewStatus":"pending",
                      "exampleStatus":"machine-draft-pending-native-review","records":[
            {"senseId":sid,"lexemes":[{"locale":loc,"reviewStatus":"pending",
             "examples":[f"Fixture example {loc}"],"reviewerId":None} for loc in ("en","bn","es")]} for sid in ids
        ]}
        self.media={"status":"candidate-review-only","media":[{"senseId":sid,"type":"illustration",
             "rightsReview":"pending","visualReview":"pending","gradedReview":"pending","gradedCapabilities":[]}
             for sid in ids]}
        self.scope={"approvedCoursePairs":[{"sourceLocale":s,"targetLocale":t} for s,t in (("en","bn"),("en","es"),("bn","en"))]}
        self.write()
    def write(self):
        for p,data in [(self.pilot/"lexeme_review_candidates.json",self.lexemes),
                       (self.pilot/"compiled/manifest.json",self.media),
                       (self.root/"docs/v3/content_scope.json",self.scope)]:
            p.write_text(json.dumps(data))
    def test_complete_unique_scope_no_eligibility(self):
        value=build(self.root)
        self.assertEqual(len(value["courses"]),3)
        self.assertEqual(value["pilotSenseCount"],100)
        self.assertFalse(value["releaseReady"])
        for c in value["courses"]:
            self.assertEqual(len(c["lessons"]),10)
            self.assertEqual(len({s for l in c["lessons"] for s in l["senseIds"]}),100)
            self.assertTrue(all(l["gradedCapabilities"]==[] for l in c["lessons"]))
            self.assertFalse(c["releaseEligible"])
            self.assertIsNone(c["signedPack"])
            self.assertIsNone(c["approvedScope"])
    def test_example_loss_or_approval_rejected(self):
        self.lexemes["records"][0]["lexemes"][0]["examples"]=[]
        self.write()
        with self.assertRaisesRegex(ValueError,"example"):
            build(self.root)
        self.lexemes["records"][0]["lexemes"][0]["examples"]=["fixture"]
        self.media["media"][0]["gradedCapabilities"]=["recognition"]
        self.write()
        with self.assertRaisesRegex(ValueError,"graded media"):
            build(self.root)
