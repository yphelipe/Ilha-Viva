"""Contratos do remap Android sem instalar APK. A CI confere também a importação verdadeira."""
from hashlib import sha256
from io import BytesIO
from PIL import Image
import json
from pathlib import Path
from tempfile import TemporaryDirectory
import unittest
from zipfile import ZipFile, ZIP_DEFLATED

from texturas_m10 import PROJETO, conferir, importar


class Texturas(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.manifesto = json.loads((PROJETO / "art/MANIFEST.json").read_text())["assets"]

    def pacote(self, nome="galinha_b", mudar="", adulterar=False):
        # Formato mínimo de teste. Só o corpo do PNG existente entra na comparação.
        arq = "art/sprites/galinha_b.png"
        destino = ".godot/imported/teste.ctex"
        b = b"GST2" + bytes(52) + (PROJETO / f"art/sprites/{nome}.png").read_bytes()
        with TemporaryDirectory() as d, ZipFile(BytesIO(), "w", ZIP_DEFLATED) as z:
            projeto = Path(d)
            (projeto / arq).parent.mkdir(parents=True)
            (projeto / arq).write_bytes((PROJETO / arq).read_bytes())
            (projeto / destino).parent.mkdir(parents=True)
            (projeto / destino).write_bytes(b)
            z.writestr("assets/" + arq + ".import", mudar or f'path="res://{destino}"')
            z.writestr("assets/" + destino, b[:-1] if adulterar else b)
            return importar(z, "res://" + arq, projeto, self.manifesto)

    def test_origem_m10(self):
        raiz = PROJETO.parent
        recibos = json.loads((raiz / "ledger/verificacao/m10_revisao.json").read_text())
        ledger = json.loads((raiz / "ledger/pixellab_ledger.json").read_text())
        pedidos = {e["id"]: e for e in ledger["entries"]}
        self.assertEqual(len({r["job_id"] for r in recibos}), 7)
        self.assertEqual(sum(r["actual"] for r in recibos), 32)
        self.assertEqual(sum("jogo" in r for r in recibos), 5)
        for r in recibos:
            e = pedidos[r["id"]]
            self.assertEqual(e["status"], "settled")
            self.assertEqual(e["job_id"], r["job_id"])
            self.assertAlmostEqual(e["balance_before"] - e["balance_after"], r["actual"])
            self.assertEqual(r["usage"]["generations"], r["actual"])
            arq = raiz / r["original"]["file"]
            self.assertEqual(sha256(arq.read_bytes()).hexdigest(), r["original"]["sha256"])
            if "jogo" not in r:
                self.assertEqual(r["original"]["status"], "rejeitado")
                continue
            destino = raiz / r["jogo"]["file"]
            if destino.name == "celeiro_m10.png":
                # Em e1d451e2 o arquivo de jogo ainda era idêntico ao bruto.
                self.assertEqual(r["jogo"]["sha256"], r["original"]["sha256"])
                atual = json.loads((raiz/"ledger/arte_local.json").read_text())["assets"]["sprites/celeiro_m10"]
                self.assertEqual(sha256(destino.read_bytes()).hexdigest(), atual["sha256"])
                self.assertNotEqual(atual["sha256"], r["original"]["sha256"])
                with Image.open(destino) as img:
                    self.assertEqual(img.size, (144, 88))
                continue
            self.assertEqual(sha256(destino.read_bytes()).hexdigest(), r["jogo"]["sha256"])
            # Só se admite translação sobre transparência, sem cortar ou reamostrar.
            def pixels(p):
                with Image.open(p) as im:
                    cor = im.convert("RGBA")
                    parte = cor.crop(cor.getchannel("A").getbbox())
                    return parte.size, parte.tobytes()
            self.assertEqual(pixels(arq), pixels(destino))

    def test_importada(self):
        r = self.pacote()
        self.assertGreater(r["bytes_zip"], 0)
        self.assertRegex(r["ctex_sha256"], r"^[a-f0-9]{64}$")

    def test_outro_desenho(self):
        with self.assertRaisesRegex(ValueError, "pixel"):
            self.pacote(nome="galinheiro_casa_poedeiras")

    def test_remap_invalido(self):
        for remap in ['path="res://art/outra.png"', '[remap]',
                      'path="res://.godot/imported/a.ctex"\npath="res://.godot/imported/b.ctex"']:
            with self.assertRaisesRegex(ValueError, "Remap"):
                self.pacote(mudar=remap)

    def test_antigas(self):
        for nome in ("art/sprites/celeiro_f3.png", "art/animals/zebu_f1/anim_walk/east_00.png"):
            with ZipFile(BytesIO(), "w") as z:
                z.writestr("assets/" + nome + ".import", "")
                with self.assertRaisesRegex(ValueError, "anterior"):
                    conferir(z, PROJETO, self.manifesto)

    def test_arquivo_orfao(self):
        with TemporaryDirectory() as d, ZipFile(BytesIO(), "w") as z:
            remap = Path(d) / "art/sprites/celeiro_f3.png.import"
            remap.parent.mkdir(parents=True)
            remap.write_text('path="res://.godot/imported/antigo.ctex"')
            z.writestr("assets/.godot/imported/antigo.ctex", b"")
            with self.assertRaisesRegex(ValueError, "anterior"):
                conferir(z, Path(d), {})

    def test_adulterada(self):
        with self.assertRaisesRegex(ValueError, "importação"):
            self.pacote(adulterar=True)


if __name__ == "__main__":
    unittest.main()
