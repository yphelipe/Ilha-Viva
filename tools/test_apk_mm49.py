"""Verifica a comparação consecutiva sem exportar APK ou acessar a rede."""
import unittest
from io import BytesIO
from zipfile import ZipFile, ZIP_DEFLATED

from medir_apk_mm45 import VALIDADOS, comparar_mm48, conferir_historico, teto_jogo


class ComparacaoAndroid(unittest.TestCase):
    def setUp(self):
        tamanho, digest = VALIDADOS["MM48"]
        self.base = {
            "bytes": tamanho,
            "sha256": digest,
            "permissao_internet": False,
            "destinos_layout": 28,
            "musicas": {"tema": 10},
            "cancoes_mm46_sha256": {"ilha/canto_pomar.ogg": "A"},
            "grupos": {g: {"bytes": 100} for g in ("arte", "audio", "dados", "scripts")},
        }

    def test_teto_sem_duplicatas_testes_ou_midia_solteira(self):
        with ZipFile(BytesIO(), "w", compression=ZIP_DEFLATED) as z:
            itens = ["assets/scripts/c.gdc", "assets/data/catalogo.json",
                     "assets/.godot/imported/c.ctex"]
            for i, n in enumerate(itens):
                z.writestr(n, bytes([i]) * 1000)
            esperado = sum(z.getinfo(n).compress_size for n in itens)
            z.writestr("assets/art/c.png.import", 'path="res://.godot/imported/c.ctex"')
            z.writestr("assets/scripts/d.gdc", bytes(1000))
            for n in ("assets/scripts/tests/t.gdc", "assets/data/pilotos/teste.json",
                      "assets/.godot/imported/o.ctex", "assets/audio/a.wav",
                      "assets/data/MANIFEST.json", "lib/arm64-v8a/a.so"):
                z.writestr(n, n)
            self.assertEqual(teto_jogo(z), esperado)

    def test_meta_fixa_e_liquido_separados(self):
        base = dict(self.base, teto_jogo_bytes=5000)
        atual = dict(base, bytes=60_660_406, teto_jogo_bytes=4999)
        aviso = comparar_mm48(atual, base)
        self.assertIn("alvo49=60660407 faltam49_fisicos=1", aviso)
        self.assertIn("delta_teto_provisorio=-1 lacuna_util_minima=20000001", aviso)
        self.assertIn("lacuna_util=indeterminada", comparar_mm48(atual, None))
        self.assertIn("uso_em_jogo=não_certificado", aviso)

    def test_assinatura_e_tamanho_da_referencia(self):
        for versao, (n, digest) in VALIDADOS.items():
            for tamanho, assinatura in [(n, "desconhecida"), (n - 1, digest)]:
                with self.assertRaisesRegex(ValueError, "divergente"):
                    conferir_historico({"bytes": tamanho, "sha256": assinatura}, versao)

    def test_bytes_assinados_e_destinos(self):
        for delta in (-1, 0, 1):
            atual = dict(self.base, bytes=self.base["bytes"] + delta, destinos_layout=29)
            atual["grupos"] = dict(atual["grupos"], arte={"bytes": 100 + delta})
            texto = comparar_mm48(atual, self.base)
            self.assertIn(f"delta_bytes={delta:+d}", texto)
            self.assertIn(f"destinos=28→29 arte={delta:+d} audio=+0", texto)

    def test_rotula_referencia_fixa_sem_artefato(self):
        texto = comparar_mm48(self.base, None)
        self.assertIn("referência fixa", texto)
        self.assertIn("40,660407 MB → 40,660407 MB (+0,000000 MB)", texto)

    def test_sem_musica_nova_ou_substituicao_de_canto(self):
        for campo in ("musicas", "cancoes_mm46_sha256"):
            with self.assertRaisesRegex(ValueError, "trilha"):
                comparar_mm48(dict(self.base, **{campo: {}}), self.base)

    def test_offline_sem_excecao_para_historico_ausente(self):
        for internet in (True, None):
            for base in (None, self.base):
                with self.assertRaisesRegex(ValueError, "INTERNET"):
                    comparar_mm48(dict(self.base, permissao_internet=internet), base)


if __name__ == "__main__":
    unittest.main()
