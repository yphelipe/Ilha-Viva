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
        # Fila histórica sem os sete pedidos. O saldo real de hoje não é o de antes do lote.
        self.ledger["balance_verified"] = 7.0

    def erros(self, alvo):
        return mm.validar(self.fila, self.ledger, alvo)

    def test_ordem(self):
        self.assertFalse(self.erros(self.placa))
        self.assertTrue(self.erros(self.pandano))
        self.assertTrue(self.erros(self.lucia))
        self.fila["items"].reverse()
        self.assertTrue(self.erros(self.placa))

    def test_saldo_integral(self):
        self.ledger["balance_verified"] = 306
        self.assertFalse(self.erros(self.placa))
        self.ledger["balance_verified"] = 1.6
        self.assertTrue(self.erros(self.placa))
        self.ledger["balance_verified"] = 0
        self.assertTrue(self.erros(self.placa))

    def test_reserva(self):
        self.ledger.pop("politica_creditos", None)
        self.ledger["reserve"] = 300
        self.ledger["balance_verified"] = 306
        self.assertTrue(self.erros(self.placa))

    def test_ensaio_sem_promocao(self):
        def ensaio(alvo):
            return mm.validar(self.fila, self.ledger, alvo, independente=True)
        self.assertTrue(ensaio(self.pandano))
        self.assertTrue(ensaio(self.placa))
        lid = "H3_" + self.placa
        e = dict(id=lid, lot="H3", category="objetos_ui", job_id=lid+":sync",
                 status="settled", actual=1)
        self.ledger["entries"].append(e)
        chave = "rejeitados/mm58/" + self.placa
        arquivo = "art_" + chave + ".png"
        png = mm.ROOT / arquivo
        png.parent.mkdir(parents=True)
        png.write_bytes(b"amostra")
        asset = dict(status="rejeitado", file=arquivo, ledger_id=lid,
                     pixellab_job=e["job_id"], sha256=hashlib.sha256(png.read_bytes()).hexdigest())
        self.manifest.write_text(json.dumps({"assets": {chave: asset}}))
        self.assertFalse(ensaio(self.pandano))
        self.assertTrue(self.erros(self.pandano))
        self.assertTrue(self.erros(self.placa))
        self.assertTrue(ensaio(self.lucia))
        self.assertTrue(ensaio(mm.ENSAIOS[-1]))
        for campo, valor in (("status","submitted"), ("actual",2), ("job_id","outro")):
            with patch.dict(e, {campo:valor}):
                self.assertTrue(ensaio(self.pandano))
        png.write_bytes(b"alterado")
        self.assertTrue(ensaio(self.pandano))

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
