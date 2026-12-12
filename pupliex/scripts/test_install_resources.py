import json
import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch
import install_resources as installer

def fixture(n):
    return {"version":1,"units":[{"id":"u","title":"Fixture","color":"087C9D","topics":["t"]}],"topics":[{"id":"t","title":"Fixture","unit":"u","pages":[{"image":"p1.webp","w":100,"h":100,"book":1}],"words":[{"id":f"w{i}","label":str(i),"text":f"fixture {i}","kind":"word","page":0} for i in range(n)]}]}

class InstallerTest(unittest.TestCase):
    def test_private_upgrade_preserves_ids_and_exact_backup(self):
        with tempfile.TemporaryDirectory() as tmp, patch.object(installer,"inspect",side_effect=lambda data: self.inspect(data)):
            root=Path(tmp)
            src=root/"source.json"
            before=json.dumps(fixture(2)).encode()
            src.write_bytes(before)
            installer.install(src,root=root)
            after=fixture(3)
            after["topics"][0]["words"][0]["text"]="corrected fixture"
            src.write_text(json.dumps(after),encoding="utf-8")
            result=installer.install(src,root=root)
            self.assertEqual((result["addedEntries"],result["changedEntries"]),(1,1))
            self.assertEqual(next((root/".private-corpus").glob("*.json")).read_bytes(),before)
            self.assertEqual((root/"assets/data/pupilex.json").read_bytes(),src.read_bytes())
            src.write_bytes(before)
            with self.assertRaisesRegex(ValueError,"remove existing"):
                installer.install(src,root=root)
            self.assertEqual(json.loads((root/"assets/data/pupilex.json").read_bytes()),after)

    def inspect(self,data):
        return ORIGINAL_INSPECT(data,enforce_scope=False)

    def test_invalid_rows(self):
        for change in ("duplicate","page","coordinate","membership"):
            d=fixture(2)
            w=d["topics"][0]["words"]
            if change=="duplicate": w[1]["id"]=w[0]["id"]
            elif change=="page": w[1]["page"]=1
            elif change=="coordinate": w[1]["hx"]=.5
            else: d["units"][0]["topics"].append("unknown")
            with self.assertRaises(ValueError):
                ORIGINAL_INSPECT(json.dumps(d).encode(),enforce_scope=False)

ORIGINAL_INSPECT=installer.inspect
if __name__=="__main__":
    unittest.main()
