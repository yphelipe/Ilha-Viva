"""Prova offline do comparador. A imagem de teste nunca é exportada para o jogo."""
from hashlib import sha256
from io import BytesIO
import json
from pathlib import Path
from tempfile import TemporaryDirectory
import unittest
from zipfile import ZipFile

from PIL import Image

from texturas_fachadas1812 import ANTIGAS, PRESERVADAS, PROJETO, SPRITES, auditar, conferir


class Fachadas(unittest.TestCase):
    def setUp(self):
        tmp = TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.raiz = Path(tmp.name)
        self.projeto = self.raiz / "godot"
        self.png = (PROJETO / "art/sprites/galinha_b.png").read_bytes()
        self.ctex = b"GST2" + bytes(52) + self.png
        self.arte = "teste_1812"
        self.original = self.raiz / "art_candidatos/fachadas1812/teste_1812.png"
        self.salvar(self.original, self.png)
        self.salvar(self.projeto / "art/sprites/teste_1812.png", self.png)
        self.salvar(self.projeto / self.destino(self.arte), self.ctex)
        with Image.open(BytesIO(self.png)) as im:
            w, h = im.size
        self.ficha = dict(file="godot/art/sprites/teste_1812.png", w=w, h=h,
                          sha256=sha256(self.png).hexdigest(), pixellab_job="job-teste",
                          ledger_id="teste", status="integrado", cost=1)
        self.pedido = dict(id="teste", job_id="job-teste", status="settled", actual=1,
                           balance_before=12.6, balance_after=11.6)

    @staticmethod
    def salvar(p, dados):
        p.parent.mkdir(parents=True, exist_ok=True)
        p.write_bytes(dados)

    @staticmethod
    def destino(nome):
        return f".godot/imported/{nome}.png-exemplo.ctex"

    def pacote(self, anterior, perder=False, retirar=(), orfa=False, nova=True):
        z = ZipFile(BytesIO(), "w")
        self.addCleanup(z.close)
        z.writestr("lib/arm64-v8a/libgodot_android.so", b"")
        data = dict(farm_layout=dict(mundo=dict(destinos=[] if perder else ["vila"]), salas=[]),
                    pedidos_comunidade=dict(moradores={}), correio=dict(cartas=[]),
                    receitas_variantes=dict(receitas=[]), profissoes=dict(pericias={}),
                    agendas_npc=dict(variantes=[]))
        for nome, d in data.items():
            z.writestr(f"assets/data/{nome}.json", json.dumps(d))
        nomes = ANTIGAS + PRESERVADAS + (() if anterior or not nova else (self.arte,))
        for nome in nomes:
            caminho = self.destino(nome)
            if nome not in retirar:
                z.writestr(SPRITES + nome + ".png.import", f'path="res://{caminho}"')
            if nome not in retirar or orfa:
                z.writestr("assets/" + caminho, self.ctex if nome == self.arte else nome.encode())
        return z

    def comparar(self, repetir=False, **opcoes):
        def dados(arq, **d):
            self.salvar(arq, json.dumps(d).encode())
        origem = dict(self.ficha, file=self.original.relative_to(self.raiz).as_posix(), source="PixelLab /teste")
        dados(self.projeto / "art/MANIFEST.json", assets={
            "sprites/" + self.arte: self.ficha, "fachadas1812/original/" + self.arte: origem})
        dados(self.raiz / "ledger/pixellab_ledger.json", entries=[self.pedido])
        base = self.pacote(True)
        if repetir:
            base.writestr("assets/.godot/imported/antiga.ctex", self.ctex)
        return conferir(base, self.pacote(False, **opcoes), self.projeto)

    def test_preservar_e_substituir(self):
        self.assertEqual(self.comparar()["delta_ctex"], len(self.ctex))
        d = self.comparar(retirar=ANTIGAS[:2])
        self.assertEqual(d["delta_ctex"], len(self.ctex) - sum(map(len, ANTIGAS[:2])))
        self.assertEqual(d["recursos"][0]["pixellab_job"], "job-teste")

    def test_identificadores(self):
        with self.assertRaisesRegex(ValueError, "vila"):
            self.comparar(perder=True)

    def test_remaps(self):
        for erro in (dict(retirar=PRESERVADAS[:1]), dict(retirar=ANTIGAS, orfa=True), dict(nova=False)):
            with self.subTest(erro=erro), self.assertRaisesRegex(ValueError, "ausente"):
                self.comparar(**erro)

    def test_candidato_ou_debito(self):
        original = self.pedido
        for erro in (dict(status="pendente"), dict(job_id="outro"), dict(balance_after=8.6)):
            with self.subTest(erro=erro), self.assertRaisesRegex(ValueError, "débito"):
                self.pedido = dict(original, **erro)
                self.comparar()
        self.pedido = original
        self.ficha.update(status="candidato")
        with self.assertRaisesRegex(ValueError, "Manifesto"):
            self.comparar()

    def test_origem(self):
        with self.assertRaisesRegex(ValueError, "repetida"):
            self.comparar(repetir=True)
        self.original.write_bytes(b"diferente")
        with self.assertRaisesRegex(ValueError, "Original"):
            self.comparar()

    def test_referencia(self):
        with self.assertRaisesRegex(ValueError, "f97adef9"):
            auditar(self.original, self.original)


if __name__ == "__main__":
    unittest.main()
