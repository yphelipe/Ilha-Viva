import json
import tempfile
import unittest
from pathlib import Path
from PIL import Image, ImageDraw
from qa_arquitetura_m18 import audit, measure, check_axis, sheet

class ArchitectureTests(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.root = Path(self.tmp.name)
        self.g = self.root/"godot"
        self.a = self.g/"art_pixellab/construcoes/coop"
        self.a.mkdir(parents=True)
        self.write("design/estados_visuais_m06.json", {"estruturas":{"coop":{s:{"sprite":f"res://art_pixellab/construcoes/coop/{s}.png"} for s in ("old","new")}}})
        self.write("design/interiores_m06.json", {"cômodos":{"coop":{}}})
        self.write("design/escala_ativos_m15.json", {"protagonista_altura_px":36,"tolerancia_pct":{"w":10},"ativos":{"store":{"cat":"construcao","eixo":"w","alvo_px":100}}})
        self.write("art_pixellab/construcoes/coop/origem.json",{"w":100,"h":80})
        for s in ("old","new"):
            self.png(self.a/f"{s}.png",100,80,100)
        self.write("data/field.json",{"buildings":[{"id":"coop","corners":[[0,0],[50,20],[100,0],[50,-20]]}]})
        self.write("data/world_art.json",{"sprites":{"x_store":{"file":"store.png","size":[100,80]}}})
        self.png(self.g/"data/store.png",100,80,100)
    def tearDown(self):
        self.tmp.cleanup()
    def write(self,p,d):
        path=self.g/p
        path.parent.mkdir(parents=True,exist_ok=True)
        path.write_text(json.dumps(d),encoding="utf-8")
    def png(self,p,w,h,opaque):
        im=Image.new("RGBA",(w,h))
        if opaque:
            ImageDraw.Draw(im).rectangle((0,0,opaque-1,h-1),fill=(120,80,40,255))
        im.save(p)
    def test_good_runtime_and_sheet(self):
        r,pics=audit(self.root,True)
        self.assertEqual(r["errors"],[])
        self.assertEqual(len(r["rows"]),3)
        self.assertFalse(r["art_approved"])
        sheet(pics,36,self.root/"sheet.png")
        self.assertTrue((self.root/"sheet.png").is_file())
    def test_missing_variant(self):
        (self.a/"new.png").unlink()
        self.assertTrue(any("coop/new" in e for e in audit(self.root)[0]["errors"]))
    def test_empty_alpha(self):
        self.png(self.a/"new.png",100,80,0)
        self.assertTrue(any("sem pixels" in e for e in audit(self.root)[0]["errors"]))
    def test_padding_cannot_hide_small_footprint(self):
        self.png(self.a/"new.png",100,80,30)
        self.assertEqual(measure(self.a/"new.png")[0]["opaco"],[30,80])
        self.assertTrue(any("pegada" in e for e in audit(self.root,True)[0]["errors"]))
    def test_wrong_atlas_width(self):
        self.png(self.g/"data/store.png",100,80,70)
        self.assertTrue(any("fora do alvo" in e for e in audit(self.root,True)[0]["errors"]))
    def test_oversize_and_undersize(self):
        self.assertFalse(check_axis(130,100,10))
        self.assertFalse(check_axis(70,100,10))
        self.assertTrue(check_axis(100,100,10))
    def test_missing_contract_not_approved(self):
        (self.a/"origem.json").unlink()
        r,_=audit(self.root)
        self.assertTrue(any("falta contrato" in p for p in r["pending"]))
        self.assertFalse(r["art_approved"])
    def test_missing_atlas_entry(self):
        self.write("data/world_art.json",{"sprites":{}})
        self.assertTrue(any("ausente no atlas" in e for e in audit(self.root,True)[0]["errors"]))

if __name__=="__main__":
    unittest.main(verbosity=2)
