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
        from playwright.sync_api import sync_playwright, expect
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
                        expect(page.locator("#picture img")).to_have_js_property("naturalWidth",320)
                        page.fill("#reviewer","synthetic-reviewer")
                        page.fill("#evidence","synthetic image checked")
                        page.fill("#notes","test-only decision")
                        page.select_option("#decision","reviewed_candidate")
                        page.click("#save")
                        expect(page.locator("#counts")).to_contain_text("1 reviewed candidates")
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

    def test_scene_preview_polygon_overlay_and_review(self):
        from playwright.sync_api import sync_playwright, expect
        from v3_phase_g_scene_author import register, enrich_queue
        from test_v3_phase_g_scene_author import row, region
        with tempfile.TemporaryDirectory() as tmp:
            root=Path(tmp)/"checkout"/"pupliex"
            root.mkdir(parents=True)
            folder=Path(tmp)/"scenes"
            scene=Path(tmp)/"fixture.png"
            image=Image.new("RGB",(2400,600),"white")
            draw=ImageDraw.Draw(image)
            for i in range(16):
                draw.rectangle((i*100,50,i*100+90,400),fill=(i*15,80,120))
            image.save(scene)
            q={"rows":[row(0,["w1","w2"]),row(1,[])]}
            register(q,"t1:0",scene,[region("w1"),region("w2",.6,.6)],
                {"creator":"Synthetic fixture","origin":"Test generator","creationEvidence":"Test only",
                 "altText":"Synthetic scene","independentOriginal":True},folder)
            bound=enrich_queue(q,folder)
            session=ReviewSession(root,bound,initial_ledger(bound),folder)
            with ThreadingHTTPServer(("127.0.0.1",0),handler_for(session)) as server:
                worker=Thread(target=server.serve_forever,daemon=True)
                worker.start()
                try:
                    with sync_playwright() as pw:
                        browser=pw.chromium.launch(headless=True,args=["--no-sandbox"])
                        page=browser.new_page(viewport={"width":1100,"height":850})
                        errors=[]
                        page.on("pageerror",lambda error: errors.append(str(error)))
                        page.goto(f"http://127.0.0.1:{server.server_port}/?token={session.token}")
                        page.locator("#counts").wait_for()
                        expect(page.locator("#counts")).to_contain_text("2 candidates")
                        page.select_option("#kind","page")
                        expect(page.locator("#picture img")).to_have_js_property("naturalWidth",2400)
                        self.assertEqual(page.locator("#picture polygon").count(),2)
                        self.assertEqual(page.locator("#picture img").get_attribute("alt"),"Synthetic scene")
                        self.assertFalse(page.locator('#decision option[value="reviewed_candidate"]').is_disabled())
                        page.fill("#reviewer","Synthetic")
                        page.fill("#evidence","Checked scene")
                        page.fill("#notes","Test only")
                        page.select_option("#decision","reviewed_candidate")
                        page.click("#save")
                        expect(page.locator("#counts")).to_contain_text("1 reviewed candidates")
                        self.assertEqual(errors,[])
                        self.assertFalse(validate_ledger(bound,session.export())["releaseReady"])
                        expect(page.locator('#decision option[value="reviewed_candidate"]')).to_be_disabled()
                        browser.close()
                finally:
                    server.shutdown()
                    worker.join()

    def test_local_hotspot_draft_export_does_not_approve(self):
        from playwright.sync_api import sync_playwright, expect
        from v3_phase_g_scene_author import validate_regions
        from test_v3_phase_g_scene_author import row, region
        with tempfile.TemporaryDirectory() as tmp:
            root=Path(tmp)
            path=root/"master.png"
            image=Image.new("RGB",(2400,600),"white")
            ImageDraw.Draw(image).rectangle((100,100,2200,500),fill="#087c91")
            image.save(path)
            q={"rows":[row(0,["w1","w2"]),row(1,[])]}
            ledger=initial_ledger(q)
            session=ReviewSession(root,q,ledger)
            with ThreadingHTTPServer(("127.0.0.1",0),handler_for(session)) as server:
                worker=Thread(target=server.serve_forever,daemon=True)
                worker.start()
                try:
                    with sync_playwright() as pw:
                        browser=pw.chromium.launch(headless=True,args=["--no-sandbox"])
                        page=browser.new_page(accept_downloads=True,viewport={"width":1100,"height":850})
                        errors=[]
                        page.on("pageerror",lambda error: errors.append(str(error)))
                        page.goto(f"http://127.0.0.1:{server.server_port}/?token={session.token}")
                        expect(page.locator("#counts")).to_contain_text("2 candidates")
                        page.select_option("#kind","page")
                        page.click("#author summary")
                        page.locator("#author-image").set_input_files(path)
                        expect(page.locator("#author-region")).to_be_enabled()
                        expect(page.locator("#author-export")).to_be_disabled()
                        self.assertTrue(page.locator('#decision option[value="reviewed_candidate"]').is_disabled())
                        for wid,x in [("w1",.1),("w2",.6)]:
                            page.select_option("#author-word",wid)
                            page.fill("#author-label","Fixture object")
                            page.fill("#author-points",json.dumps(region(wid,x,x)["polygon"]))
                            page.click("#author-region")
                        expect(page.locator("#author-export")).to_be_enabled()
                        with page.expect_download() as saved:
                            page.click("#author-export")
                        target=root/"regions.json"
                        saved.value.save_as(target)
                        data=json.loads(target.read_text())
                        validate_regions(q["rows"][0],data)
                        self.assertEqual(session.export(),ledger)
                        self.assertEqual(errors,[])
                        browser.close()
                finally:
                    server.shutdown()
                    worker.join()
