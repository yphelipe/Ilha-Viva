"""MM49. Projeção por função, sem rede, arquivos de paleta ou débitos."""
import contextlib
import io
import os
import unittest
from unittest.mock import patch

import pl
import pl_fluxo as fluxo
import pl_metodo as M

EP = "/create-image-pixflux"


class FrenteMM49(unittest.TestCase):
    def setUp(self):
        pilha = contextlib.ExitStack()
        self.addCleanup(pilha.close)
        pilha.enter_context(patch.dict(os.environ, {"PL_GO": "0", "MANTER_FUNDO": "0"}))
        pilha.enter_context(contextlib.redirect_stdout(io.StringIO()))
        pilha.enter_context(patch.object(pl, "call", side_effect=AssertionError("sem rede")))
        self.pedido = pilha.enter_context(patch.object(pl, "paid", return_value=(False, {"dry_run": True}, None)))
        # A paleta é fictícia. O teste exercita o schema e a projeção, sem tocar no acervo.
        pilha.enter_context(patch.object(M, "exigir_fonte_paleta"))
        self.paleta = pilha.enter_context(patch.object(M, "paleta_png", return_value="ficticia.png"))
        pilha.enter_context(patch.object(M, "b64", return_value={"type": "base64", "base64": "AAAA", "format": "png"}))
        pilha.enter_context(patch.object(M, "_checar_origem", return_value=[]))

    def gerar(self, rid="novo_49", w=40, h=32, **op):
        self.pedido.reset_mock()
        return fluxo.sprite(rid, w, h, "objeto", "objetos_ui", "wood", lot="H2", paleta=["cor.png"], **op)

    def corpo(self, rid="novo_49", **op):
        self.assertTrue(self.gerar(rid, **op)["dry_run"])
        self.pedido.assert_called_once()
        return self.pedido.call_args.args[5]

    def validar(self, corpo, rid="novo_49", **op):
        ctx = M.contexto_geracao("H2_" + rid, "H2", "objetos_ui", EP, "objeto", **op)
        return M.validar(EP, corpo, "objeto", {"/color_image": ["cor.png"]}, contexto=ctx)

    def test_funcao_independe_de_id_e_texto(self):
        corpo = self.corpo(mobiliario_vila=True)
        self.assertNotIn("mobiliario_vila", corpo)
        self.assertNotIn("oblique_projection", corpo)
        self.assertIn(M.FRENTE_VILA, corpo["description"])
        self.assertEqual(self.validar(corpo), [])
        campos = {"view": "side", "direction": "south", "no_background": True, "isometric": False}
        for k, v in campos.items():
            self.assertEqual(corpo[k], v)
        # Assinatura do fluxo no corpo e sinalização explícita em contexto
        # protegem independentemente o pedido que perder uma opção.
        for alteracao in ({"view": "low top-down"}, {"direction": "west"}, {"no_background": False},
                          {"isometric": True}, {"oblique_projection": True},
                          *({k: None} for k in (*campos, "image_size"))):
            campo, valor = next(iter(alteracao.items()))
            c = {**corpo, **alteracao}
            if valor is None:
                del c[campo]
            with self.subTest(alteracao=alteracao):
                for erros in (self.validar(c), self.validar(dict(c, description="wood"), mobiliario_vila=True)):
                    self.assertTrue(any(campo in e and not e.startswith("schema:") for e in erros), erros)

    def test_ids_e_opcoes_contraditorias(self):
        for rid in ("bancada_triagem_mm49", "mesa_ripas_mm49", "vila-poco-f2", "banca_f3", "balanca_praca_mm49"):
            c = self.corpo(rid)
            self.assertTrue(self.validar(dict(c, description="wood", view="high top-down"), rid))
        for op in ({"view": "low top-down"}, {"obliquo": False}, {"obliquo": None}, {}):
            with patch.dict(os.environ, {"MANTER_FUNDO": "0" if op else "1"}):
                self.assertFalse(self.gerar(mobiliario_vila=True, **op)["ok"])
                self.pedido.assert_not_called()

    def test_limites_antes_de_pagar(self):
        for w, h in ((34, 31), (33, 40), (16, 63), (15, 100), (32, 401), (None, 40), (32.0, 32), (True, 40)):
            with self.subTest(tamanho=(w, h)):
                self.assertFalse(self.gerar(w=w, h=h, mobiliario_vila=True)["ok"])
                self.pedido.assert_not_called()
                self.paleta.assert_not_called()
        for w, h in ((16, 64), (32, 32), (64, 16)):
            self.assertEqual(self.validar(self.corpo(w=w, h=h, mobiliario_vila=True)), [])

    def test_tela_impar_livre(self):
        self.assertTrue(M.validar_tela_pixflux(dict(width=34, height=31)))
        self.assertEqual([], M.validar_tela_pixflux(dict(width=34, height=32)))

    def test_itens_e_vegetacao_livres(self):
        for rid in ("jasmim_feira_mm49", "ramo_laranjas_mm49", "milho_seco_mm49", "bancolongo", "icone_poco"):
            c = self.corpo(rid, view="high top-down")
            self.assertNotIn("direction", c)
            self.assertEqual(c["view"], "high top-down")
            self.assertEqual(self.validar(dict(c, description="plant near a bancada"), rid), [])


if __name__ == "__main__":
    unittest.main()
