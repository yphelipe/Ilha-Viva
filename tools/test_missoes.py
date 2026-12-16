import unittest
from missoes import SCOPE, render


class Fila(unittest.TestCase):
    def setUp(self):
        self.scope = dict(enumerate([l.split("|") for l in SCOPE.read_text(encoding="utf8").splitlines()], 1))
        self.ok = [dict(id=i, estado="OK", data="2026-12-16", revisao="teste", a="prova A", b="prova B", falta="") for i in self.scope]
        self.partial = dict(self.ok[1], estado="PARCIAL", falta="retestar")

    def test_avanco(self):
        nxt, board = render(self.scope, [self.ok[0], self.partial])
        self.assertTrue(nxt.startswith("M03"))
        self.assertIn("retestar", board)

    def test_fechamento(self):
        with self.assertRaises(ValueError):
            render(self.scope, [self.ok[0], self.partial] + self.ok[2:])
        self.assertEqual(render(self.scope, self.ok)[0], "Escopo concluído")

    def test_retorno(self):
        seq = self.ok[:30] + [self.partial] + [dict(e, estado="PARCIAL", falta="aguardar") for e in self.ok[30:]]
        self.assertTrue(render(self.scope, seq)[0].startswith("M02"))
        self.assertTrue(render(self.scope, seq + [self.ok[1]])[0].startswith("M31"))

    def test_incompletos(self):
        for item in [dict(self.partial, falta=""), dict(self.ok[0], a=""), dict(self.ok[0], falta="falhou")]:
            with self.assertRaises(ValueError):
                render(self.scope, [item])


if __name__ == "__main__":
    unittest.main()
