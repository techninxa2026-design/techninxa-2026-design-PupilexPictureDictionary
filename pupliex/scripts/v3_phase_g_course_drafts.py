#!/usr/bin/env python3
"""Build reproducible, ungraded pilot curriculum proposals, not installable packs."""
import argparse
import json
from pathlib import Path
from install_resources import ROOT, atomic_write
from v3_phase_g_review import digest, require, read_json

GROUPS=(
    ("Food and fruit", "Identify and describe familiar foods", ["apple","banana","orange","pear","carrot","tomato","bread","egg","cheese","watermelon"]),
    ("Kitchen objects", "Name utensils, dishes and containers in everyday use", ["cup","bowl","plate","spoon","fork","knife","kettle","pan","pot","bottle"]),
    ("At home", "Describe familiar objects and furniture at home", ["chair","table","bed","lamp","clock","mirror","sofa","door","window","key"]),
    ("School supplies", "Identify materials used in study and art", ["book","pencil","eraser","ruler","scissors","backpack","notebook","paintbrush","glue","calculator"]),
    ("Clothes and accessories", "Describe common clothing and accessories", ["shirt","trousers","shoe","sock","hat","umbrella","glasses","watch","scarf","belt"]),
    ("Outdoors and travel", "Name familiar animals, plants and transport", ["tree","flower","bird","fish","cat","dog","bicycle","bus","car","boat"]),
    ("Daily routines", "Understand ordinary actions and personal routines", ["drink","eat","read","write","run","jump","sit","sleep","wash","brush"]),
    ("Activities and actions", "Describe actions in the home and outdoors", ["cook","cut","pour","open","close","carry","give","plant","swim","ride"]),
    ("Describing objects", "Distinguish size, height, quantity, temperature and moisture", ["big","small","tall","short","full","empty","hot","cold","wet","dry"]),
    ("Location and comparison", "Describe spatial relations, similarity and cleanliness", ["inside","outside","above","below","near","far","same","different","clean","dirty"]),
)
PAIRS=(("en","bn"),("en","es"),("bn","en"))


def build(root):
    lexeme_path=root/"content/v3_pilot/lexeme_review_candidates.json"
    media_path=root/"content/v3_pilot/compiled/manifest.json"
    lexemes=read_json(lexeme_path)
    media=read_json(media_path)
    scope=read_json(root/"docs/v3/content_scope.json")
    require(lexemes["reviewStatus"]=="pending" and lexemes["kind"]=="editorial-candidates-only" and
            lexemes.get("exampleStatus")=="machine-draft-pending-native-review",
            "Curriculum requires pending example drafts")
    senses={r["senseId"]:r for r in lexemes["records"]}
    require(len(senses)==len(lexemes["records"]) and len(senses)==100,"Expected exactly 100 pilot senses")
    expected=["v3-"+key for _,_,group in GROUPS for key in group]
    require(len(set(expected))==100 and set(expected)==set(senses),"Pilot course scope mismatch")
    require(media["status"]=="candidate-review-only" and
            {r["senseId"] for r in media["media"] if r["type"]!="scene"}==set(senses),
            "Pilot media and lexeme scope mismatch")
    require(all(r["rightsReview"]=="pending" and r["visualReview"]=="pending" and r["gradedReview"]=="pending" and
                r["gradedCapabilities"]==[] for r in media["media"]),
            "Draft must not use approved or graded media")
    for sense in senses.values():
        ls=sense["lexemes"]
        require(len(ls)==3 and {r["locale"] for r in ls}=={"en","bn","es"} and
                all(r["reviewStatus"]=="pending" and not r.get("reviewerId") and
                len(r["examples"])==1 and isinstance(r["examples"][0],str) and r["examples"][0].strip()
                for r in ls),"Missing pending pilot lexeme or example")
    require({(r["sourceLocale"],r["targetLocale"]) for r in scope["approvedCoursePairs"]}==set(PAIRS),
            "Unexpected owner course pair strategy")
    courses=[]
    for source,target in PAIRS:
        course_id=f"{source}-{target}"
        lessons=[]
        for i,(title,objective,ids) in enumerate(GROUPS,1):
            lessons.append({"lessonId":f"pilot-{course_id}-{i:02}","position":i,"titleDraft":title,
                "objectiveDraft":objective,"senseIds":["v3-"+k for k in ids],
                "activityProposal":["listen-and-study","guided-example-study","teacher-reviewed-recall-if-later-eligible"],
                "gradedCapabilities":[],"reviewStatus":"pending"})
        courses.append({"courseId":course_id,"sourceLocale":source,"targetLocale":target,
                        "status":"pilot-curriculum-proposal-not-installable","reviewStatus":"pending",
                        "signedPack":None,"approvedScope":None,"releaseEligible":False,"lessons":lessons})
    return {"schemaVersion":1,"kind":"editorial-course-proposals-only","reviewStatus":"pending",
            "pilotSenseCount":100,"approvedReleaseSenseCount":None,
            "lexemeRevision":digest(lexeme_path.read_bytes()),"mediaRevision":digest(media_path.read_bytes()),
            "courses":courses,"releaseReady":False}


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--root",type=Path,default=ROOT)
    parser.add_argument("--check",action="store_true")
    args=parser.parse_args()
    try:
        root=args.root.resolve()
        path=root/"content/v3_pilot/course_review_candidates.json"
        draft=build(root)
        if args.check:
            require(read_json(path)==draft,"Course proposals stale or modified")
        else:
            require(not path.exists(),"Use --check for existing draft; preserve editorial history before replacing")
            atomic_write(path,(json.dumps(draft,ensure_ascii=False,indent=2)+"\n").encode())
        print(json.dumps({"draftCourses":len(draft["courses"]),"draftLessons":sum(len(c["lessons"]) for c in draft["courses"]),
                          "pilotSensesPerCourse":draft["pilotSenseCount"],"approvedCourseCount":0,"releaseReady":False},sort_keys=True))
        return 0
    except (OSError,ValueError,KeyError,TypeError,AttributeError):
        print("Course proposal rejected: check pending pilot scope and exact lexeme/media revisions.")
        return 2


if __name__=="__main__":
    raise SystemExit(main())
