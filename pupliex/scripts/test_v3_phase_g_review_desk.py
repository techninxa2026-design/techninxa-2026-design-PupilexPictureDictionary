import json
from pathlib import Path
import tempfile
from threading import Thread
import unittest
from http.client import HTTPConnection
from http.server import ThreadingHTTPServer

from v3_phase_g_review import digest, initial_ledger, validate_ledger
from v3_phase_g_review_desk import ReviewSession, handler_for


class ReviewDeskTests(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.root = Path(tmp.name)
        path = self.root / "assets/generated_words/bundled"
        path.mkdir(parents=True)
        self.image = path / "w1.png"
        self.image.write_bytes(b"synthetic-image-bytes")
        self.queue = {"rows": [
            {"kind": "word", "id": "w1", "fingerprint": "a"*64,
             "candidateAvailable": True, "image": "assets/generated_words/bundled/w1.png",
             "imageSha256": digest(self.image.read_bytes())},
            {"kind": "page", "id": "t1:0", "fingerprint": "b"*64,
             "candidateAvailable": False},
        ]}
        self.ledger = initial_ledger(self.queue)
        self.session = ReviewSession(self.root, self.queue, self.ledger)

    def entry(self, kind="word", item="w1", decision="reviewed_candidate"):
        return {**self.session.ledger[kind, item], "decision": decision,
                "reviewer": "synthetic", "evidence": "synthetic", "notes": "test only"}

    def test_export_complete_without_altering_original(self):
        self.session.decision(self.entry())
        result = validate_ledger(self.queue, self.session.export())
        self.assertEqual(result["reviewCounts"]["word"]["reviewed_candidate"], 1)
        self.assertFalse(result["releaseReady"])
        self.assertEqual(validate_ledger(self.queue, self.ledger)["reviewCounts"]["word"]["pending"], 1)

    def test_cannot_promote_missing_scene_or_approve_release(self):
        for row in [self.entry("page", "t1:0"), self.entry(decision="approved"),
                    {**self.entry(), "fingerprint": "c"*64}]:
            with self.assertRaises(ValueError):
                self.session.decision(row)
        self.assertEqual(self.session.export(), self.ledger)

    def test_changed_image_cannot_be_inspected_or_reviewed(self):
        self.image.write_bytes(b"changed")
        with self.assertRaises(ValueError):
            self.session.picture("w1")
        with self.assertRaises(ValueError):
            self.session.decision(self.entry())
        self.assertEqual(self.session.export(), self.ledger)

    def test_local_authorization_and_export(self):
        with ThreadingHTTPServer(("127.0.0.1", 0), handler_for(self.session)) as server:
            t = Thread(target=server.serve_forever, daemon=True)
            t.start()
            def request(url, method="GET", body=None, auth=True, host=None):
                conn = HTTPConnection("127.0.0.1", server.server_port, timeout=3)
                headers = {"Content-Type": "application/json"}
                if auth:
                    headers["X-Review-Token"] = self.session.token
                if host:
                    headers["Host"] = host
                try:
                    conn.request(method, url, body, headers)
                    r = conn.getresponse()
                    return r.status, r.read()
                finally:
                    conn.close()
            try:
                self.assertEqual(request("/data", auth=False)[0], 403)
                self.assertEqual(request("/data", host="evil.example")[0], 403)
                self.assertEqual(request("/?token=" + self.session.token)[0], 200)
                self.assertEqual(request("/image?id=w1")[1], self.image.read_bytes())
                self.assertEqual(request("/image?id=../secret")[0], 409)
                self.assertEqual(request("/decision", "POST", json.dumps(self.entry()))[0], 200)
                self.assertEqual(request("/export")[1], self.session.export())
                self.assertEqual(request("/decision", "POST", json.dumps(self.entry(decision="approved")))[0], 409)
            finally:
                server.shutdown()
                t.join()
