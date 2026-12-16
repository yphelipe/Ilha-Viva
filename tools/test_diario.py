import pathlib
import subprocess
import sys
import tempfile
import shutil
import unittest


class Diario(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.root = pathlib.Path(tmp.name)
        self.obs = self.root / "Obsidian"
        self.obs.mkdir()
        (self.root / "tools").mkdir()
        for name in ("missoes.py", "escopo_ilha_viva.txt"):
            shutil.copy(pathlib.Path(__file__).with_name(name), self.root / "tools")
        self.board = self.obs / "00_MISSOES.md"
        self.journal = self.obs / "00_DIARIO_DE_BORDO.md"

    def cmd(self, *args, ok=True):
        r = subprocess.run([sys.executable, "tools/missoes.py", *args], cwd=self.root, capture_output=True, text=True)
        self.assertEqual(r.returncode == 0, ok, r.stderr)
        return r.stdout

    def test_direcao(self):
        for out in (self.cmd(), self.cmd("1", "PARCIAL", "--revisao", "teste", "--a", "A", "--b", "B", "--falta", "provar")):
            self.assertIn("Teste antes/depois", out)
            for page in (self.board, self.journal):
                self.assertIn("MENTE_DO_JOGO.md", page.read_text(encoding="utf8"))

    def test_nota(self):
        self.cmd()
        old = self.board.read_bytes()
        self.cmd("--nota", "Em execução", "--revisao", "exemplo")
        self.assertEqual(old, self.board.read_bytes())
        self.assertIn("Em execução", self.journal.read_text(encoding="utf8"))
        self.cmd("--check")
        self.journal.write_text("alterado", encoding="utf8")
        self.cmd("--check", ok=False)
        self.cmd()
        self.cmd("--check")

    def test_historico(self):
        proof = ["--revisao", "teste", "--a", "prova A", "--b", "prova B"]
        self.assertIn("M02", self.cmd("1", "PARCIAL", "--falta", "retomar", *proof))
        self.assertIn("M02", self.cmd("1", "OK", *proof))
        self.cmd("--check")
        text = self.journal.read_text(encoding="utf8")
        self.assertIn("Faltou na entrega: retomar", text)
        self.assertNotIn("retomar", text.split("## Notas")[0])
        self.cmd("--nota", "sem revisão", ok=False)


if __name__ == "__main__":
    unittest.main()
