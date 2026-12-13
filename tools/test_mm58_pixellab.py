"""Regressao offline. Nenhum POST, saldo remoto ou arquivo de producao."""
import hashlib
import json
import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch

import mm58_pixellab_produzir as mm


class PreviaTest(unittest.TestCase):
    def test_contratos_reais_sem_cobranca(self):
        fila, _ = mm.dados()
        for item in fila["items"]:
            if item["status"] == "piloto":
                with self.subTest(id=item["id"]):
                    self.assertEqual(mm.executar(item, pagar=False), 0)


class FilaTest(unittest.TestCase):
    def setUp(self):
        self.fila, self.ledger = mm.dados()
        self.placa, self.pandano, self.lucia = mm.PILOTOS
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        root = Path(tmp.name)
        self.enterContext(patch.object(mm, "ROOT", root))
        self.manifest = root / "godot/art/MANIFEST.json"
        self.png = root / "godot/art/sprites" / (self.placa + ".png")
        self.png.parent.mkdir(parents=True)
        self.manifest.write_text('{"assets": {}}')
        self.ledger["entries"] = [e for e in self.ledger["entries"]
                                  if not e["id"].endswith("_mm58")]

    def erros(self, alvo):
        return mm.validar(self.fila, self.ledger, alvo)

    def test_ordem(self):
        self.assertFalse(self.erros(self.placa))
        self.assertTrue(self.erros(self.pandano))
        self.assertTrue(self.erros(self.lucia))
        self.fila["items"].reverse()
        self.assertTrue(self.erros(self.placa))

    def test_reserva(self):
        self.ledger["balance_verified"] = 306
        self.assertTrue(self.erros(self.placa))

    def test_continuidade(self):
        lid = "H3_" + self.placa
        self.ledger["entries"].append(dict(id=lid, status="settled", lot="H3",
                                           category="objetos_ui", actual=1))
        self.assertTrue(self.erros(self.placa))
        self.png.write_bytes(b"fixture")
        asset = dict(status="candidato", file="godot/art/sprites/" + self.png.name,
                     ledger_id=lid, sha256=hashlib.sha256(self.png.read_bytes()).hexdigest())
        def registrar():
            self.manifest.write_text(json.dumps({"assets": {"sprites/" + self.placa: asset}}))
        registrar()
        self.assertTrue(self.erros(self.pandano))
        asset["status"] = "aprovado_em_cena"
        registrar()
        self.assertTrue(self.erros(self.placa))
        self.assertFalse(self.erros(self.pandano))
        self.assertTrue(self.erros(self.lucia))
        self.png.write_bytes(b"alterado")
        self.assertTrue(self.erros(self.pandano))


if __name__ == "__main__":
    unittest.main()
