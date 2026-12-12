"""Contrato de projeção testado com os schemas e paletas reais, sem rede nem créditos."""
import contextlib
import io
import os
from pathlib import Path
import tempfile
import unittest
from unittest.mock import patch

import pl
import pl_fluxo as fluxo
import pl_metodo as M


class ProjecaoVila(unittest.TestCase):
    def setUp(self):
        pilha = contextlib.ExitStack()
        self.addCleanup(pilha.close)
        pilha.enter_context(patch.dict(os.environ, {"PL_GO": "0", "MANTER_FUNDO": "0"}))
        pilha.enter_context(patch.object(pl, "call", side_effect=AssertionError("rede proibida")))
        self.pedido = pilha.enter_context(patch.object(pl, "paid", wraps=pl.paid))
        pasta = Path(pilha.enter_context(tempfile.TemporaryDirectory()))
        salvar = M.paleta_png
        pilha.enter_context(patch.object(M, "paleta_png", lambda fontes, dest, **kw:
                                         salvar(fontes, pasta / Path(dest).name, **kw)))

    def gerar(self, rid, familia="objeto", **opcoes):
        self.pedido.reset_mock()
        cat = "arquitetura" if familia == "construcao" else "objetos"
        with contextlib.redirect_stdout(io.StringIO()) as log:
            r = fluxo.sprite(rid, 40, 40, familia, cat, "wooden structure", lot="H1", **opcoes)
        self.assertTrue(r.get("dry_run"), log.getvalue())
        self.pedido.assert_called_once()
        return self.pedido.call_args.args[5]

    def test_familias(self):
        for rid in (*M.MOBILIARIO_VILA, "vila_poco", "mesa_feira"):
            with self.subTest(rid=rid):
                corpo = self.gerar(rid + "_f2")
                self.assertEqual((corpo["view"], corpo["direction"]), ("side", "south"))
                self.assertFalse(corpo["isometric"])
                self.assertTrue(corpo["no_background"])
                self.assertIn(M.FRENTE_VILA, corpo["description"])
                self.assertEqual(corpo["negative_description"], M.NEGATIVO_VILA)
                self.assertNotIn("oblique_projection", corpo)  # só Bitforge suporta o campo
                self.assertEqual(self.pedido.call_args.kwargs["origens"]["/color_image"], M.paleta_fontes("objeto"))

    def test_motores_e_opcao_explicita(self):
        fachada = self.gerar("loja_f6", "construcao", motor="bitforge")
        self.assertTrue(fachada["oblique_projection"])
        self.assertEqual(fachada["view"], "side")
        self.assertEqual(self.pedido.call_args.kwargs["origens"]["/color_image"], M.paleta_fontes("construcao"))
        placa = self.gerar("placa_b", motor="pixen")
        self.assertEqual(placa["direction"], "south")
        self.assertNotIn("negative_description", placa)
        outro = self.gerar("coreto", mobiliario_vila=True, view="side", negativo="diamond")
        self.assertEqual(outro["negative_description"], "diamond")
        self.assertIn(M.FRENTE_VILA, outro["description"])

    def test_sem_interferir(self):
        for rid in ("galinha", "arvore", "bancolongo", "orelha_gato", "erva", "icone_poco"):
            corpo = self.gerar(rid)
            self.assertEqual(corpo["view"], "low top-down")
            self.assertNotIn("negative_description", corpo)
            self.assertNotIn("direction", corpo)
        self.assertNotIn("view", self.gerar("placa", "icone"))
        self.assertEqual(self.gerar("taboa", view="high top-down")["view"], "high top-down")

    def test_bloqueio_antes_de_pagar(self):
        for fam, rid in (("construcao", "fachada"), ("objeto", "poco_f2")):
            for op in ({"view": "low top-down"}, {"view": "high top-down"}, {"obliquo": False}, {}):
                with patch.dict(os.environ, {"MANTER_FUNDO": "0" if op else "1"}):
                    r = fluxo.sprite(rid, 40, 40, fam, "objetos", "wood", **op)
                    self.assertEqual(r["bloqueado"], "projecao_vila")
        self.pedido.assert_not_called()

    def test_pedido_direto(self):
        corpo = self.gerar("vila_poco_f2", motor="bitforge")
        contexto = M.contexto_geracao("H1_vila_poco_f2", "H1", "objetos", "/create-image-bitforge", "objeto")
        for campo, valor in (("direction", "west"), ("view", "low top-down"),
                             ("oblique_projection", False), ("no_background", False)):
            erros = M.validar(contexto["endpoint"], {**corpo, campo: valor}, "objeto",
                              self.pedido.call_args.kwargs["origens"], contexto)
            self.assertTrue(any("projecao da vila exige " + campo in e for e in erros))


if __name__ == "__main__":
    unittest.main()
