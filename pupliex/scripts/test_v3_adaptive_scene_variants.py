"""Synthetic-only tests for disposable private runtime scene variants."""
import hashlib
import json
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

from PIL import Image, ImageDraw

SCRIPT = Path(__file__).with_name('v3_adaptive_scene_variants.py')
COMPACT = Path(__file__).with_name('v3_compact_offline.py')


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


class AdaptiveSceneTests(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self.tmp.cleanup)
        self.root = Path(self.tmp.name)
        self.base = self.root / 'assets/generated_words'
        (self.base / 'bundled').mkdir(parents=True)
        (self.root / 'assets/data').mkdir()
        self.source = self.root / 'assets/data/pupilex.json'
        self.source.write_text('{}')
        self.manifest = self.base / 'bundled/manifest.json'
        self.manifest.write_text('{"status":"development-preview","entries":[]}')
        self.glossary = self.base / 'private-glosses.json'
        self.glossary.write_text('{}')
        self.rows = []
        self.add_page('context-scene', 0, 2400, 1200, (20, 78, 140, 220))
        self.add_page('reference-gallery', 1, 300, 220, (30, 20, 80, 255))
        self.index = self.base / 'private-scenes.json'
        self.write_index()

    def add_page(self, kind, page, width, height, color):
        temporary = self.base / f'synthetic-{page}.png'
        image = Image.new('RGBA', (width, height), color)
        draw = ImageDraw.Draw(image)
        draw.rectangle((width//4, height//5, width//2, height//2), fill=(255, 160, 0, 255))
        draw.ellipse((width//2, height//2, width-1, height-1), fill=(0, 0, 0, 0))
        image.save(temporary, format='PNG', compress_level=0)
        digest = sha(temporary)
        path = self.base / f'private-{digest}.png'
        temporary.rename(path)
        self.rows.append({'topic':'synthetic','page':page,'kind':kind,'alt':'fixture',
                          'regions':[{'senseId':f'sense-{page}','x':.25,'y':.5,'w':.1,'h':.1}],
                          'sha256':digest,'bytes':path.stat().st_size,
                          'width':width,'height':height,'format':'png'})
        return path

    def write_index(self):
        self.index.write_text(json.dumps({
            'version':1,'mode':'development-preview','gradedEligibility':False,
            'sourceSha256':sha(self.source),'wordManifestSha256':sha(self.manifest),
            'glossarySha256':sha(self.glossary),'pages':self.rows
        }))

    def run_script(self, script=SCRIPT, *args):
        return subprocess.run([sys.executable,str(script),*args],cwd=self.root,
                              capture_output=True,text=True,timeout=60)

    def test_variant_updates_digest_dimensions_and_preserves_regions_and_gallery(self):
        old = self.rows[0].copy()
        original = self.base / f"private-{old['sha256']}.png"
        result = self.run_script()
        self.assertEqual(result.returncode,0,result.stderr)
        changed = json.loads(self.index.read_text())['pages']
        updated = changed[0]
        self.assertEqual(updated['regions'],old['regions'])
        self.assertEqual(updated['alt'],old['alt'])
        self.assertEqual(updated['format'],'webp')
        self.assertEqual((updated['width'],updated['height']),(1600,800))
        self.assertLess(updated['bytes'],old['bytes'])
        encoded = self.base / f"private-{updated['sha256']}.webp"
        self.assertEqual(sha(encoded),updated['sha256'])
        self.assertEqual(encoded.stat().st_size,updated['bytes'])
        with Image.open(encoded) as image:
            self.assertEqual(image.size,(1600,800))
            self.assertEqual(image.format,'WEBP')
        self.assertFalse(original.exists())
        self.assertEqual(changed[1],self.rows[1])
        gallery = self.base / f"private-{changed[1]['sha256']}.png"
        self.assertEqual(sha(gallery),changed[1]['sha256'])

    def test_corruption_rejects_before_rewriting_any_scene(self):
        old = self.index.read_bytes()
        path=self.base / f"private-{self.rows[0]['sha256']}.png"
        good=path.read_bytes()
        path.write_bytes(good+b'bad')
        result = self.run_script()
        self.assertNotEqual(result.returncode,0)
        self.assertIn('Source scene changed',result.stderr)
        self.assertEqual(self.index.read_bytes(),old)
        self.assertFalse(list(self.base.glob('private-*.webp')))

    def test_real_git_marker_rejects_write(self):
        (self.root / '.git').mkdir()
        (self.root / '.git/HEAD').write_text('ref: refs/heads/main')
        old=self.index.read_bytes()
        result=self.run_script()
        self.assertNotEqual(result.returncode,0)
        self.assertIn('disposable git archive',result.stderr)
        self.assertEqual(self.index.read_bytes(),old)

    def test_symlinked_assets_ancestor_never_rewrites_an_external_master(self):
        with tempfile.TemporaryDirectory() as outside:
            external = Path(outside) / 'assets'
            (self.root / 'assets').rename(external)
            (self.root / 'assets').symlink_to(external, target_is_directory=True)
            original_index = self.index.read_bytes()
            result = self.run_script()
            self.assertNotEqual(result.returncode,0)
            self.assertIn('symlinked staged assets',result.stderr)
            self.assertEqual(self.index.read_bytes(),original_index)
            self.assertFalse(list(self.base.glob('private-*.webp')))

    def test_compactor_rejects_word_alpha_loss_before_replacing_source(self):
        bundled = self.base / 'bundled'
        png = bundled / 'synthetic_word.png'
        Image.new('RGBA', (40, 40), (10, 20, 30, 90)).save(png)
        self.manifest.write_text(json.dumps({'status':'development-preview','entries':[
            {'wordId':'synthetic_word','file':png.name,'sha256':sha(png),
             'bytes':png.stat().st_size,'width':40,'height':40}
        ]}))
        self.write_index()
        old_index, old_manifest, old_word = self.index.read_bytes(), self.manifest.read_bytes(), png.read_bytes()
        converted = self.root / 'encoded'
        converted.mkdir()
        Image.new('RGB', (40, 40), (10, 20, 30)).save(converted / 'synthetic_word.webp', format='WEBP')
        result = self.run_script(COMPACT,str(converted),'--preserve-context-scenes')
        self.assertNotEqual(result.returncode,0)
        self.assertIn('Encoded alpha differs',result.stderr)
        self.assertEqual(self.index.read_bytes(),old_index)
        self.assertEqual(self.manifest.read_bytes(),old_manifest)
        self.assertEqual(png.read_bytes(),old_word)
        self.assertFalse((bundled/'synthetic_word.webp').exists())

    def test_compactor_preserves_context_png_when_adaptive_selected(self):
        old = self.index.read_bytes()
        converted = self.root / 'encoded'
        converted.mkdir()
        result=self.run_script(COMPACT,str(converted),'--preserve-context-scenes')
        self.assertEqual(result.returncode,0,result.stderr)
        self.assertEqual(json.loads(self.index.read_text())['pages'],json.loads(old)['pages'])


if __name__ == '__main__':
    unittest.main()
