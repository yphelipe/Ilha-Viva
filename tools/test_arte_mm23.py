"""Regressões com os próprios controles negativos do acervo."""
import unittest

from PIL import Image

from arte_mm23 import MADURO, SPRITES, painel, triagem


class ArteMM23(unittest.TestCase):
    def test_maduro_com_frutos(self):
        with Image.open(MADURO) as im:
            r = triagem(im)
        self.assertEqual(r["iou"], 1)
        self.assertEqual(r["deslocamento_base"], 0)
        self.assertEqual(r["alertas"], ["possível fruto"])

    def test_jovem_nao_substitui_adulto(self):
        with Image.open(SPRITES / "cultura_tomate_2.png") as im:
            r = triagem(im)
        self.assertIn("porte", r["alertas"])
        self.assertIn("silhueta", r["alertas"])

    def test_sem_conteudo(self):
        with self.assertRaisesRegex(ValueError, "vazia"):
            triagem(Image.new("RGBA", (20, 20)))

    def test_painel_local(self):
        html = "\n".join(painel())
        self.assertEqual(html.count('<img src="file:'), 516)
        self.assertEqual(html.count("<section>"), 72)
        self.assertNotIn("https:", html)


if __name__ == "__main__":
    unittest.main()
