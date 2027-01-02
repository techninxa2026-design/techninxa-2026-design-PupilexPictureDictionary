import base64
import json
import struct
from pathlib import Path
import tempfile
import unittest

from cryptography.exceptions import InvalidSignature
from cryptography.hazmat.primitives.asymmetric.ed25519 import Ed25519PrivateKey
from v3_phase_g_pack import (
    bundle, canonical, load, prepare, raw_public, sha, sign, verify, write_new,
)


class PackTests(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self.tmp.cleanup)
        self.root = Path(self.tmp.name) / "payload"
        self.root.mkdir()
        (self.root / "catalog.json").write_bytes(b'{"demo":true}')
        self.config = {"packId": "synthetic", "version": "1.0.0",
            "locale": "en", "minimumAppVersion": "0.1.0",
            "licenseRightsIds": ["test-only"], "dependencies": []}
        self.manifest = prepare(self.root, self.config)
        self.approval = {"status": "owner-approved-for-release",
            "manifestSha256": sha(canonical(self.manifest)),
            "editorialReviewer": "synthetic-only", "rightsReviewer": "synthetic-only",
            "editorialEvidence": "unit test", "rightsEvidence": "unit test",
            "licenseRightsIds": ["test-only"]}
        self.key = Ed25519PrivateKey.generate()
        self.public = raw_public(self.key.public_key())

    def signed(self):
        return sign(self.root, self.manifest, self.approval, self.key, "test-key", self.public)

    def test_round_trip(self):
        self.assertEqual(verify(self.root, self.signed(), "test-key", self.public, "0.1.0"), self.manifest)

    def test_rejects_changed_payload(self):
        signed = self.signed()
        (self.root / "catalog.json").write_bytes(b'{"demo":false}')
        with self.assertRaises(ValueError):
            verify(self.root, signed, "test-key", self.public, "0.1.0")
        with self.assertRaises(ValueError):
            self.signed()

    def test_rejects_stale_pending_missing_rights(self):
        for key, value in [("status", "pending"), ("manifestSha256", "0"*64),
                           ("rightsEvidence", ""), ("licenseRightsIds", ["other"])]:
            with self.subTest(key=key), self.assertRaises(ValueError):
                sign(self.root, self.manifest, {**self.approval, key: value},
                     self.key, "test-key", self.public)

    def test_rejects_wrong_signing_key(self):
        wrong = raw_public(Ed25519PrivateKey.generate().public_key())
        with self.assertRaises(ValueError):
            sign(self.root, self.manifest, self.approval, self.key, "test-key", wrong)
        with self.assertRaises(InvalidSignature):
            verify(self.root, self.signed(), "test-key", wrong, "0.1.0")

    def test_rejects_signature_tamper_and_old_app(self):
        signed = self.signed()
        with self.assertRaises(ValueError):
            verify(self.root, signed, "test-key", self.public, "0.0.9")
        sig = bytearray(base64.b64decode(signed["signature"]["value"]))
        sig[0] ^= 1
        signed["signature"]["value"] = base64.b64encode(sig).decode()
        with self.assertRaises(InvalidSignature):
            verify(self.root, signed, "test-key", self.public, "0.1.0")

    def test_refuses_symlink_case_collision_reserved_and_keys(self):
        for name in ("CATALOG.json", "CON.txt", "signing.pem", "space name"):
            p = self.root / name
            p.write_text("x")
            with self.subTest(name=name), self.assertRaises(ValueError):
                prepare(self.root, self.config)
            p.unlink()
        (self.root / "link").symlink_to(self.root / "catalog.json")
        with self.assertRaises(ValueError):
            prepare(self.root, self.config)

    def test_rejects_duplicate_json_and_dependency(self):
        p = self.root.parent / "duplicate.json"
        p.write_text('{"id":1,"id":2}')
        with self.assertRaises(ValueError):
            load(p)
        for deps in ([{"packId": "synthetic", "version": "1.0.0"}],
                     [{"packId": "other", "version": "1.0.0"}]*2):
            with self.assertRaises(ValueError):
                prepare(self.root, {**self.config, "dependencies": deps})

    def test_never_overwrites_or_places_metadata_in_payload(self):
        with self.assertRaises(ValueError):
            write_new(self.root, self.root / "manifest.json", {})
        p = self.root.parent / "manifest.json"
        write_new(self.root, p, self.manifest)
        with self.assertRaises(FileExistsError):
            write_new(self.root, p, {})
        self.assertEqual(load(p), self.manifest)

    def test_signed_metadata_exact(self):
        signed = self.signed()
        signed["licenseRightsIds"] = ["substituted"]
        with self.assertRaises(InvalidSignature):
            verify(self.root, signed, "test-key", self.public, "0.1.0")


    def test_transport_exact_format_no_overwrite(self):
        signed = self.signed()
        p = self.root.parent / "signed.pxpack"
        bundle(self.root, signed, "test-key", self.public, "0.1.0", p)
        raw = p.read_bytes()
        self.assertEqual(raw[:8], b"PXPK1\r\n\0")
        n = struct.unpack(">I", raw[8:12])[0]
        self.assertEqual(json.loads(raw[12:12+n]), signed)
        self.assertEqual(raw[12+n:], (self.root / "catalog.json").read_bytes())
        with self.assertRaises(FileExistsError):
            bundle(self.root, signed, "test-key", self.public, "0.1.0", p)
        self.assertEqual(p.read_bytes(), raw)
        (self.root / "catalog.json").write_bytes(b"changed")
        bad = self.root.parent / "bad.pxpack"
        with self.assertRaises(ValueError):
            bundle(self.root, signed, "test-key", self.public, "0.1.0", bad)
        self.assertFalse(bad.exists())
