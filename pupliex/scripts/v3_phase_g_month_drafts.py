"""Independent Gregorian month learning drafts, never graded or signed content."""
import hashlib
import json

MONTHS = (
    ("January", "জানুয়ারি", "enero"),
    ("February", "ফেব্রুয়ারি", "febrero"),
    ("March", "মার্চ", "marzo"),
    ("April", "এপ্রিল", "abril"),
    ("May", "মে", "mayo"),
    ("June", "জুন", "junio"),
    ("July", "জুলাই", "julio"),
    ("August", "আগস্ট", "agosto"),
    ("September", "সেপ্টেম্বর", "septiembre"),
    ("October", "অক্টোবর", "octubre"),
    ("November", "নভেম্বর", "noviembre"),
    ("December", "ডিসেম্বর", "diciembre"),
)


def build():
    return {
        "schemaVersion": 1,
        "status": "editorial-candidates-only",
        "calendar": "Gregorian",
        "reviewStatus": "pending-native-editorial-and-rights-review",
        "releaseEligible": False,
        "partOfPilotCurriculum": False,
        "pictureOnlyGrading": False,
        "gradedCapabilities": [],
        "suggestedModalities": ["sequence", "listening", "text-recall"],
        "records": [
            {"id": f"calendar-month-{i:02d}", "ordinal": i,
             "lexemes": dict(zip(("en", "bn", "es"), values)),
             "reviewStatus": "pending", "gradedCapabilities": []}
            for i, values in enumerate(MONTHS, 1)
        ],
    }


def bind_private_proposals(proposals, rows, draft):
    """Bind only exact month source texts; leave all other proposals untouched."""
    if draft != build():
        raise ValueError("Unexpected calendar proposal")
    by_name = {r["lexemes"]["en"]: r for r in draft["records"]}
    by_id = {r["id"]: r for r in rows if r["kind"] == "word"}
    seen = set()
    revisions = hashlib.sha256(json.dumps(
        draft, sort_keys=True, ensure_ascii=False, separators=(",", ":")
    ).encode()).hexdigest()
    for proposal in proposals["records"]:
        if proposal["proposedAssessment"] != "sequence-and-listening-or-text-recall":
            continue
        row = by_id[proposal["id"]]
        month = by_name[row["sourceText"]]
        if (month["id"] in seen or proposal["fingerprint"] != row["fingerprint"]
                or proposal["imageSha256"] != row["imageSha256"]
                or proposal["pictureOnlyGrading"] is not False):
            raise ValueError("Invalid or stale month proposal")
        seen.add(month["id"])
        proposal["independentDraftId"] = month["id"]
        proposal["monthDraftSha256"] = revisions
    if seen != {r["id"] for r in draft["records"]}:
        raise ValueError("Incomplete month proposal coverage")
    return proposals
