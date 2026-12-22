"""Optional headless end-to-end UI test on synthetic data only."""
from pathlib import Path
import os
import json
from threading import Thread
from http.server import ThreadingHTTPServer
import tempfile
import unittest

from PIL import Image, ImageDraw
from v3_phase_g_review import digest, initial_ledger, validate_ledger
from v3_phase_g_review_desk import ReviewSession, handler_for


@unittest.skipUnless(os.environ.get("PUPILEX_BROWSER_TESTS") == "1",
                     "explicit headless-browser CI job")
class PrivateDeskBrowserTests(unittest.TestCase):
    def test_local_desk_picture_review_and_safe_export(self):
        from playwright.sync_api import sync_playwright
        with tempfile.TemporaryDirectory() as tmp:
            root=Path(tmp)
            folder=root/"assets/generated_words/bundled"
            folder.mkdir(parents=True)
            path=folder/"w1.png"
            im=Image.new("RGB",(320,320),"white")
            ImageDraw.Draw(im).ellipse((50,60,270,275),fill="#087c91")
            im.save(path)
            q={"rows":[
                {"kind":"word","id":"w1","fingerprint":"a"*64,"candidateAvailable":True,
                 "sourceText":"synthetic object","criteria":"Synthetic review only",
                 "image":"assets/generated_words/bundled/w1.png","imageSha256":digest(path.read_bytes())},
                {"kind":"page","id":"p:0","fingerprint":"b"*64,"candidateAvailable":False,
                 "criteria":"Synthetic missing scene"},
            ]}
            original=initial_ledger(q)
            session=ReviewSession(root,q,original)
            with ThreadingHTTPServer(("127.0.0.1",0),handler_for(session)) as server:
                worker=Thread(target=server.serve_forever,daemon=True);worker.start()
                try:
                    with sync_playwright() as pw:
                        browser=pw.chromium.launch(headless=True,args=["--no-sandbox"])
                        page=browser.new_page(accept_downloads=True,viewport={"width":1100,"height":850})
                        errors=[]
                        page.on("pageerror",lambda error: errors.append(str(error)))
                        page.goto(f"http://127.0.0.1:{server.server_port}/?token={session.token}")
                        page.locator("#picture img").wait_for()
                        page.wait_for_function("document.querySelector('#picture img').naturalWidth === 320")
                        page.fill("#reviewer","synthetic-reviewer")
                        page.fill("#evidence","synthetic image checked")
                        page.fill("#notes","test-only decision")
                        page.select_option("#decision","reviewed_candidate")
                        page.click("#save")
                        page.wait_for_function("document.querySelector('#counts').textContent.includes('1 reviewed candidates')")
                        page.select_option("#kind","page")
                        page.locator("#item").wait_for()
                        self.assertTrue(page.locator('#decision option[value="reviewed_candidate"]').is_disabled())
                        with page.expect_download() as saved:
                            page.click("#export")
                        export=root/"export.csv"; saved.value.save_as(export)
                        result=validate_ledger(q,export.read_bytes())
                        self.assertEqual(result["reviewCounts"]["word"]["reviewed_candidate"],1)
                        self.assertEqual(result["reviewCounts"]["page"]["pending"],1)
                        self.assertFalse(result["releaseReady"])
                        self.assertEqual(validate_ledger(q,original)["reviewCounts"]["word"]["pending"],1)
                        self.assertEqual(errors,[])
                        browser.close()
                finally:
                    server.shutdown()
                    worker.join()
