"""Fail-closed structural readiness check, not editorial/rights certification.

Status mode is safe in CI: it reports blockers without creating an approval,
signing key, APK or release. Require-ready also needs a private owner receipt
and a sanitized checkout. A receipt does not itself prove human review.
"""
import argparse
import hashlib
import json
from pathlib import Path
import re
from v3_bundle_reviewed_courses import verify_index

REQUIRED_PAIRS = {("en", "bn"), ("en", "es"), ("bn", "en")}
DEVICE_CHECKS = {
    "fresh-install", "offline-course-import", "offline-bundled-course-setup", "offline-learning", "tts-en",
    "tts-bn", "tts-es", "speech-permission-denied", "talkback", "large-text",
    "rotation", "process-death-resume", "upgrade-keeps-progress",
    "startup-frame-memory-profile",
}
SHA = re.compile(r"[0-9a-f]{64}\Z")
COMMIT = re.compile(r"[0-9a-f]{40}\Z")


def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def load(path):
    return json.loads(path.read_text(encoding="utf-8"))


def valid_hash(value):
    return isinstance(value, str) and SHA.fullmatch(value) is not None


def report(root, receipt_path=None):
    root = Path(root)
    scope_path = root / "docs/v3/content_scope.json"
    scope = load(scope_path)
    reasons = []
    def check(ok, code):
        if not ok:
            reasons.append(code)
    check(scope.get("rightsStatus") == "approved", "rights-review-pending")
    check(scope.get("reviewedCorpusAvailable") is True, "reviewed-corpus-missing")
    count = scope.get("approvedReleaseSenseCount")
    check(type(count) is int and count > 0, "approved-release-scope-missing")
    ids = scope.get("approvedCourseIds", [])
    check(isinstance(ids, list) and len(ids) == 3 and len(set(ids)) == 3
          and all(isinstance(i, str) and bool(i.strip()) for i in ids),
          "approved-course-ids-missing")
    pairs = {(p["sourceLocale"], p["targetLocale"]) for p in scope["approvedCoursePairs"]}
    check(pairs == REQUIRED_PAIRS, "course-pairs-incomplete")
    check(isinstance(scope.get("approvedRightsRecords"), list)
          and bool(scope["approvedRightsRecords"]), "rights-evidence-missing")

    ui_path = root / "docs/v3/phase_g_visual_approval.json"
    ui = load(ui_path)
    expected = {
        f"pupliex/visual_tests/goldens/{theme}_{screen}.png"
        for theme in ("light", "dark")
        for screen in ("home","topic","correct","wrong","result","progress")
    }
    files = ui["files"]
    check(len(files) == 12 and {f["path"] for f in files} == expected
          and all(valid_hash(f["sha256"]) and digest(root / f["path"].removeprefix("pupliex/")) == f["sha256"] for f in files),
          "approved-ui-baseline-mismatch")

    pubspec = root / "pubspec.yaml"
    declarations = pubspec.read_text(encoding="utf-8").splitlines()
    check(not any(re.match(r"\s*-\s*(?:assets/generated_words|content/v3_pilot)(?:/|$)", line) for line in declarations),
          "unapproved-preview-assets-in-release-bundle")
    check(any(line.strip() == "- assets/reviewed_courses/" for line in declarations),
          "bundled-course-assets-not-declared")
    check((root / "assets/reviewed_courses/index.json").is_file(),
          "bundled-course-index-missing")
    receipt = load(receipt_path) if receipt_path and Path(receipt_path).is_file() else None
    if not receipt:
        reasons.append("private-owner-release-receipt-missing")
    else:
        check(receipt.get("status") == "owner-approved-for-release"
              and isinstance(receipt.get("ownerReviewer"), str) and bool(receipt["ownerReviewer"].strip()),
              "owner-release-approval-missing")
        check(receipt.get("contentScopeSha256") == digest(scope_path), "stale-content-scope-approval")
        check(receipt.get("pubspecSha256") == digest(pubspec), "stale-release-asset-approval")
        check(receipt.get("visualApprovalSha256") == digest(ui_path), "stale-visual-approval")
        check(valid_hash(receipt.get("signedCatalogManifestSha256")), "signed-catalog-evidence-missing")
        try:
            verify_index(root, receipt.get("bundledCourseIndexSha256"),
                         receipt.get("signedCatalogManifestSha256"))
        except (ValueError, OSError, TypeError, KeyError, IndexError, AttributeError):
            reasons.append("bundled-course-evidence-missing-or-stale")
        check(isinstance(receipt.get("independentReviewEvidence"), str)
              and bool(receipt["independentReviewEvidence"].strip()), "editorial-rights-evidence-missing")
        check(isinstance(receipt.get("engineeringCommit"), str)
              and COMMIT.fullmatch(receipt["engineeringCommit"]) is not None
              and isinstance(receipt.get("exactHeadCiEvidence"), str)
              and bool(receipt["exactHeadCiEvidence"].strip()), "exact-head-ci-evidence-missing")
        tests = receipt.get("deviceChecks", {})
        check(isinstance(tests, dict) and all(
            isinstance(tests.get(k), dict) and tests[k].get("status") == "pass"
            and isinstance(tests[k].get("evidence"), str) and bool(tests[k]["evidence"].strip())
            for k in DEVICE_CHECKS), "physical-device-evidence-incomplete")
        for name in ("pupilex.json", "approved_pictures.json"):
            path = root / "assets/data" / name
            if path.is_file():
                check(receipt.get("approvedLegacyAssets", {}).get(name) == digest(path),
                      "unapproved-legacy-asset")
    return {"releaseReady": not reasons, "blockers": reasons,
            "note": "Structural gate only; owner must independently verify actual signed packs, editorial/rights records, device evidence and exact build."}


def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("--root", type=Path, default=Path(__file__).resolve().parents[1])
    p.add_argument("--receipt", type=Path)
    p.add_argument("--require-ready", action="store_true")
    a = p.parse_args()
    try:
        result = report(a.root, a.receipt)
        print(json.dumps(result, indent=2))
        return 2 if a.require_ready and not result["releaseReady"] else 0
    except (ValueError, OSError, TypeError, KeyError):
        print(json.dumps({"releaseReady":False,"blockers":["missing-malformed-or-stale-gate-input"]}))
        return 2


if __name__=="__main__":
    raise SystemExit(main())
