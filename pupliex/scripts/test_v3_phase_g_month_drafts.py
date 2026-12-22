import unittest
from v3_phase_g_month_drafts import build, bind_private_proposals


class MonthDraftTests(unittest.TestCase):
    def test_scope_and_revisions(self):
        draft = build()
        self.assertEqual([r["ordinal"] for r in draft["records"]], list(range(1, 13)))
        self.assertFalse(draft["releaseEligible"] or draft["pictureOnlyGrading"])
        self.assertFalse(draft["partOfPilotCurriculum"])
        self.assertEqual(draft["gradedCapabilities"], [])
        rows = [{"kind": "word", "id": str(i), "sourceText": m["lexemes"]["en"],
                 "imageSha256": str(i), "fingerprint": str(i)}
                for i, m in enumerate(draft["records"])]
        proposals = {"records": [
            {"id": r["id"], "imageSha256": r["imageSha256"], "fingerprint": r["fingerprint"],
             "pictureOnlyGrading": False, "proposedAssessment": "sequence-and-listening-or-text-recall"}
            for r in rows
        ]}
        bound = bind_private_proposals(proposals, rows, draft)
        self.assertEqual(len({r["independentDraftId"] for r in bound["records"]}), 12)
        bound["records"][0]["fingerprint"] = "stale"
        with self.assertRaises(ValueError):
            bind_private_proposals(bound, rows, draft)

    def test_reject_mutated_draft(self):
        draft = build()
        draft["releaseEligible"] = True
        with self.assertRaises(ValueError):
            bind_private_proposals({"records": []}, [], draft)


if __name__ == "__main__":
    unittest.main()
