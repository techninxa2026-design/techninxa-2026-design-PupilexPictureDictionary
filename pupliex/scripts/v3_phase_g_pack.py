"""Owner-local detached Ed25519 manifest preparation, review and signing.

No source data, key material, real approval or release pack is included here.
The owner must independently validate payload semantics and rights before signing.
"""
from __future__ import annotations

import argparse
import base64
import hashlib
import json
import os
from pathlib import Path
import re
import stat
import struct
import sys

from cryptography.exceptions import InvalidSignature
from cryptography.hazmat.primitives import serialization
from cryptography.hazmat.primitives.asymmetric.ed25519 import (
    Ed25519PrivateKey, Ed25519PublicKey,
)

MAX_BYTES = 512 * 1024 * 1024
MAX_FILES = 20000
IDENTIFIER = re.compile(r"[a-z0-9][a-z0-9._-]{0,79}")
SEGMENT = re.compile(r"[A-Za-z0-9][A-Za-z0-9._-]{0,79}")
RESERVED = re.compile(r"^(con|prn|aux|nul|com[1-9]|lpt[1-9])(?:\.|$)", re.I)
VERSION = re.compile(r"(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)")
LOCALE = re.compile(r"[a-z]{2,8}(?:-[A-Za-z0-9]{1,8})*")
HEX = re.compile(r"[a-f0-9]{64}")
HEADER_KEYS = {"packId", "version", "locale", "minimumAppVersion", "licenseRightsIds", "dependencies"}


def require(ok, message):
    if not ok:
        raise ValueError(message)


def unique_object(pairs):
    result = {}
    for key, value in pairs:
        require(key not in result, "duplicate JSON key")
        result[key] = value
    return result


def load(path):
    return json.loads(Path(path).read_text(encoding="utf-8"), object_pairs_hook=unique_object)


def canonical(value):
    # Only the fixed manifest schema is signed. Reject floating-point values,
    # unusual keys and surrogate strings instead of relying on implementation
    # differences between Python and Dart JSON encoding.
    def check(v):
        if isinstance(v, dict):
            require(all(isinstance(k, str) and k.isascii() for k in v), "non-ASCII JSON key")
            for x in v.values():
                check(x)
        elif isinstance(v, list):
            for x in v:
                check(x)
        else:
            require(v is None or type(v) in (str, int, bool), "noncanonical JSON value")
            if isinstance(v, str):
                v.encode("utf-8", errors="strict")
                require(not any(ord(c) < 32 for c in v), "control character in signed string")
    check(value)
    return json.dumps(value, sort_keys=True, separators=(",", ":"), ensure_ascii=False).encode("utf-8")


def sha(data):
    return hashlib.sha256(data).hexdigest()


def match(pattern, value, label):
    require(isinstance(value, str) and pattern.fullmatch(value) is not None, f"invalid {label}")


def pack_id(value):
    match(IDENTIFIER, value, "pack ID")
    require(not value.endswith("."), "invalid pack ID")


def version(value):
    match(VERSION, value, "version")
    parts = tuple(int(x) for x in value.split("."))
    require(max(parts) <= 1000000, "version out of range")
    return parts


def nonempty(value, label):
    require(isinstance(value, str) and bool(value.strip()) and len(value) <= 512, f"invalid {label}")
    return value


def safe_path(value):
    require(isinstance(value, str) and 0 < len(value) <= 240, "unsafe path length")
    for part in value.split("/"):
        match(SEGMENT, part, "path segment")
        require(not part.endswith(".") and not RESERVED.match(part), "unsafe path segment")


def validated_header(config):
    require(isinstance(config, dict) and set(config) == HEADER_KEYS, "incorrect header fields")
    pack_id(config["packId"])
    version(config["version"])
    version(config["minimumAppVersion"])
    match(LOCALE, config["locale"], "locale")
    rights = config["licenseRightsIds"]
    require(isinstance(rights, list) and bool(rights), "missing rights IDs")
    for right in rights:
        nonempty(right, "rights ID")
    require(len(set(rights)) == len(rights), "duplicate rights ID")
    deps = config["dependencies"]
    require(isinstance(deps, list), "invalid dependencies")
    seen = {config["packId"]}
    for dep in deps:
        require(isinstance(dep, dict) and set(dep) == {"packId", "version"}, "invalid dependency records")
        pack_id(dep["packId"])
        version(dep["version"])
        require(dep["packId"] not in seen, "self/duplicate dependency")
        seen.add(dep["packId"])
    return config


def scan_payload(root):
    root = Path(root)
    require(root.is_dir() and not root.is_symlink(), "invalid payload root")
    files, seen, total = [], set(), 0
    for folder, dirs, names in os.walk(root, followlinks=False):
        for name in dirs + names:
            p = Path(folder, name)
            rel = p.relative_to(root).as_posix()
            safe_path(rel)
            require(rel.lower() not in seen, "case-conflicting path")
            seen.add(rel.lower())
            mode = p.lstat().st_mode
            require(stat.S_ISDIR(mode) if name in dirs else stat.S_ISREG(mode), "non-regular payload entry")
            if name in dirs:
                continue
            # Detached metadata and keys never belong inside a payload.
            require(p.suffix.lower() not in {".pem", ".key", ".p12", ".pfx", ".jks", ".keystore"}, "key-like payload file")
            size = p.stat().st_size
            total += size
            require(total <= MAX_BYTES and len(files) < MAX_FILES, "payload bounds exceeded")
            digest = hashlib.sha256()
            count = 0
            with p.open("rb") as f:
                for block in iter(lambda: f.read(1024 * 1024), b""):
                    count += len(block)
                    require(count <= size, "payload changed during scan")
                    digest.update(block)
            require(count == size, "payload changed during scan")
            files.append({"path": rel, "bytes": size, "sha256": digest.hexdigest()})
    require(files and total > 0, "empty payload")
    return sorted(files, key=lambda f: f["path"]), total


def prepare(root, config):
    config = validated_header(config)
    files, size = scan_payload(root)
    manifest = {**config, "compatibility": "v3-exchange-1", "files": files, "bytes": size}
    canonical(manifest)
    return manifest


def verify_payload(root, manifest):
    require(isinstance(manifest, dict), "invalid manifest")
    header = {k: manifest[k] for k in HEADER_KEYS}
    expected = prepare(root, header)
    require(canonical(expected) == canonical(manifest), "payload/manifest mismatch")
    return expected


def validate_receipt(manifest, receipt):
    # This receipt is a private owner workflow record, not proof that a reviewer
    # actually did the work. Only the owner, after review, may invoke signing.
    require(isinstance(receipt, dict) and set(receipt) == {
        "status", "manifestSha256", "editorialReviewer", "rightsReviewer",
        "editorialEvidence", "rightsEvidence", "licenseRightsIds",
    }, "invalid approval receipt fields")
    require(receipt["status"] == "owner-approved-for-release", "release approval missing")
    require(receipt["manifestSha256"] == sha(canonical(manifest)), "approval does not match exact manifest")
    for field in ("editorialReviewer", "rightsReviewer", "editorialEvidence", "rightsEvidence"):
        nonempty(receipt[field], field)
    require(receipt["licenseRightsIds"] == manifest["licenseRightsIds"], "rights approval mismatch")


def raw_public(key):
    return key.public_bytes(serialization.Encoding.Raw, serialization.PublicFormat.Raw)


def sign(root, manifest, receipt, private_key, key_id, expected_public):
    verify_payload(root, manifest)
    validate_receipt(manifest, receipt)
    require(isinstance(private_key, Ed25519PrivateKey), "Ed25519 key required")
    nonempty(key_id, "key ID")
    require(len(key_id) <= 160, "key ID too long")
    require(raw_public(private_key.public_key()) == expected_public, "private key differs from pinned owner public key")
    # Bind the signature to the owner-approved manifest; no key is emitted.
    return {**manifest, "signature": {"algorithm": "Ed25519", "keyId": key_id,
        "value": base64.b64encode(private_key.sign(canonical(manifest))).decode("ascii")}}


def verify(root, signed, key_id, public, app_version):
    require(isinstance(signed, dict), "invalid signed manifest")
    sig = signed.get("signature")
    require(isinstance(sig, dict) and set(sig) == {"algorithm", "keyId", "value"}, "invalid signature fields")
    require(sig["algorithm"] == "Ed25519" and sig["keyId"] == key_id, "unknown signing key")
    unsigned = {k: v for k, v in signed.items() if k != "signature"}
    verify_payload(root, unsigned)
    require(version(app_version) >= version(unsigned["minimumAppVersion"]), "app update required")
    encoded = base64.b64decode(sig["value"], validate=True)
    require(len(encoded) == 64, "invalid signature size")
    Ed25519PublicKey.from_public_bytes(public).verify(encoded, canonical(unsigned))
    return unsigned


def outside(root, path):
    require(not Path(path).resolve().is_relative_to(Path(root).resolve()), "metadata/key must be outside payload")


def write_new(root, path, obj):
    outside(root, path)
    # Never overwrite an existing approval, manifest or other file.
    with Path(path).open("xb") as f:
        f.write(canonical(obj) + b"\n")


def bundle(root, signed, key_id, public, app_version, output):
    """Create a bounded, uncompressed PXPK1 stream from exact signed bytes."""
    outside(root, output)
    unsigned = verify(root, signed, key_id, public, app_version)
    manifest = canonical(signed)
    require(0 < len(manifest) <= 8 * 1024 * 1024, "manifest size out of bounds")
    output = Path(output)
    created = False
    try:
        with output.open("xb") as dest:
            created = True
            dest.write(b"PXPK1\r\n\0")
            dest.write(struct.pack(">I", len(manifest)))
            dest.write(manifest)
            for spec in unsigned["files"]:
                p = Path(root) / spec["path"]
                require(p.is_file() and not p.is_symlink(), "invalid payload file")
                digest = hashlib.sha256()
                count = 0
                with p.open("rb") as src:
                    for chunk in iter(lambda: src.read(65536), b""):
                        count += len(chunk)
                        require(count <= spec["bytes"], "file changed while bundling")
                        digest.update(chunk)
                        dest.write(chunk)
                require(count == spec["bytes"] and digest.hexdigest() == spec["sha256"],
                        "file changed while bundling")
            dest.flush()
            os.fsync(dest.fileno())
    except BaseException:
        if created:
            output.unlink(missing_ok=True)
        raise
    return unsigned


def main():
    cli = argparse.ArgumentParser(description=__doc__)
    subs = cli.add_subparsers(dest="command", required=True)
    for name in ("prepare", "sign", "verify", "bundle"):
        p = subs.add_parser(name)
        p.add_argument("--payload", required=True, type=Path)
        if name == "prepare":
            p.add_argument("--config", required=True, type=Path)
        else:
            p.add_argument("--manifest", required=True, type=Path)
            p.add_argument("--key-id", required=True)
            p.add_argument("--public-key-base64", required=True)
        if name != "verify":
            p.add_argument("--output", required=True, type=Path)
        if name == "sign":
            p.add_argument("--approval", required=True, type=Path)
            p.add_argument("--private-key", required=True, type=Path)
            p.add_argument("--confirm-owner-reviewed", action="store_true", required=True)
        if name in ("verify", "bundle"):
            p.add_argument("--app-version", required=True)
    a = cli.parse_args()
    try:
        if a.command == "prepare":
            outside(a.payload, a.config)
            result = prepare(a.payload, load(a.config))
            write_new(a.payload, a.output, result)
        elif a.command == "sign":
            for p in (a.manifest, a.approval, a.private_key, a.output):
                outside(a.payload, p)
            pinned = base64.b64decode(a.public_key_base64, validate=True)
            key = serialization.load_pem_private_key(a.private_key.read_bytes(), password=None)
            result = sign(a.payload, load(a.manifest), load(a.approval), key, a.key_id, pinned)
            verify(a.payload, result, a.key_id, pinned, result["minimumAppVersion"])
            write_new(a.payload, a.output, result)
        else:
            outside(a.payload, a.manifest)
            signed = load(a.manifest)
            public = base64.b64decode(a.public_key_base64, validate=True)
            result = (bundle(a.payload, signed, a.key_id, public, a.app_version, a.output)
                      if a.command == "bundle" else
                      verify(a.payload, signed, a.key_id, public, a.app_version))
        unsigned = {k: v for k, v in result.items() if k != "signature"}
        print(json.dumps({"manifestSha256": sha(canonical(unsigned)), "files": len(unsigned["files"]),
            "bytes": unsigned["bytes"], "operation": a.command}))
        return 0
    except (ValueError, TypeError, KeyError, OSError, InvalidSignature) as exc:
        print(f"Pack operation refused: {type(exc).__name__}: {exc}", file=sys.stderr)
        return 1


if __name__ == "__main__":
    sys.exit(main())
