import random
from pathlib import Path
from tempfile import TemporaryDirectory
import unittest
from unittest.mock import patch
from zipfile import ZipFile, ZIP_DEFLATED, ZIP_STORED
import meta_expansao_mm50 as m


class TestMeta(unittest.TestCase):
    def setUp(self):
        tmp = TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.raiz = Path(tmp.name)
        self.bloco = random.Random(42).randbytes(2048)

    def apk(self, nome, dados, abi="arm64-v8a", modo=ZIP_DEFLATED):
        p = self.raiz / nome
        with ZipFile(p, "w", compression=modo) as z:
            z.writestr("AndroidManifest.xml", b"x")
            z.writestr("lib/"+abi+"/libgodot_android.so", b"y")
            for k, v in dados.items():
                z.writestr("assets/"+k, v)
        return p

    def test_abi_base(self):
        with self.assertRaises(ValueError):
            m.medir(self.apk("erro", {}, "x86_64"))
        with self.assertRaises(ValueError):
            m.medir(self.apk("falso", {}), base=True)

    def test_renomear_copiar_audio_e_compressao(self):
        a = self.apk("a", {"scripts/x.gdc": self.bloco})
        b = self.apk("b", {"scripts/y.gdc": self.bloco, "art/y.png": self.bloco,
                           "audio/musica.ogg": self.bloco * 3}, modo=ZIP_STORED)
        r = m.comparar(m.medir(a), m.medir(b))
        self.assertEqual(r["delta_util"], 0)
        self.assertEqual(len(r["candidato"]["copias"]), 1)
        self.assertFalse(r["meta_atingida"])

    @patch.object(m, "META", 1000)
    def test_ganho_e_remocao(self):
        a = m.medir(self.apk("a", {}))
        b = m.medir(self.apk("b", {".godot/imported/a.ctex": self.bloco}))
        self.assertTrue(m.comparar(a, b)["meta_atingida"])
        self.assertLess(m.comparar(b, a)["delta_util"], 0)
        c = m.medir(self.apk("c", {"data/x.json": b" " * 5000}, modo=ZIP_STORED))
        self.assertFalse(m.comparar(a, c)["meta_atingida"])


if __name__ == "__main__":
    unittest.main()
