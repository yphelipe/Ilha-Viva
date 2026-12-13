"""Testes offline com contêineres sintéticos em memória."""
from io import BytesIO
import unittest
from zipfile import ZIP_DEFLATED, ZIP_STORED, ZipFile

from auditar_conteudo_mm38 import assinaturas, audio, grupo, tamanho, progresso, avancar


def pacote(entradas, modo=ZIP_DEFLATED):
    f = BytesIO()
    with ZipFile(f, "w", compression=modo) as z:
        for nome, dados in entradas:
            z.writestr(nome, dados)
    return f


class Auditoria(unittest.TestCase):
    def test_variacao_em_mb(self):
        anterior = {"arquivo": "base.apk", "bytes": 40_000_000}
        for delta, esperado in [(1, "+0,000001 MB"), (-1, "-0,000001 MB"), (0, "0,000000 MB")]:
            atual = {"arquivo": "atual.apk", "bytes": anterior["bytes"] + delta}
            linhas = avancar(atual, anterior)
            self.assertTrue(linhas[0].endswith(f"({esperado})"))
            self.assertEqual("atingido" in linhas[2], delta >= 0)
        self.assertIn("referência fixa", avancar(anterior, None)[0])
        self.assertIn("Restam 0,000000 MB", avancar(dict(anterior, bytes=410_000_000), anterior)[2])

    def test_catalogos_de_conteudo(self):
        dados = progresso.fonte()
        progresso.verificar(dados)
        for nome, itens in dados.items():
            self.assertTrue(itens)
            trocado = {**dados, nome: ["outro_id"] + itens[1:]}
            self.assertTrue(progresso.perdas(dados, trocado), nome)
            duplicado = {**dados, nome: itens + [itens[0]]}
            with self.assertRaisesRegex(ValueError, "repetidos"):
                progresso.verificar(duplicado)
            progresso.verificar({**dados, nome: list(reversed(itens)) + ["novo_id"]})

    def test_reconciliacao_exata(self):
        dados = [("lib/arm64-v8a/test.so", b"a" * 500), ("classes.dex", b"b" * 200),
                 ("assets/.godot/imported/tema.sample", b"c" * 800),
                 ("assets/data/mapa.json", b"{}"), ("assets/art/_respostas/1.json", b"{}"),
                 ("assets/scripts/sim/a.gdc", b"d" * 20), ("META-INF/exemplo", b"xyz")]
        for modo in (ZIP_STORED, ZIP_DEFLATED):
            f = pacote(dados, modo)
            total = len(f.getvalue())
            with ZipFile(f) as z:
                medicao = tamanho(z, total)
                self.assertEqual(sum(g["bytes"] for g in medicao.values()), total)
                self.assertEqual(sum(g["entradas"] for g in medicao.values()), len(dados))
                self.assertEqual(sum(g["brutos"] or 0 for g in medicao.values()),
                                 sum(len(v) for _, v in dados))
                self.assertGreater(medicao["estrutura"]["bytes"], 0)
                self.assertEqual(medicao["recibos"]["entradas"], 1)
                self.assertEqual(medicao["audio"]["brutos"], 800)
                with self.assertRaises(ValueError):
                    tamanho(z, 1)

    def test_sem_duplicar_importacao_ou_icone_android(self):
        self.assertEqual(grupo("assets/.godot/imported/casa.ctex"), "arte")
        self.assertEqual(grupo("assets/art/casa.png.import"), "metadados")
        self.assertEqual(grupo("assets/audio/dia.wav.import"), "metadados")
        self.assertEqual(grupo("res/mipmap/icon.png"), "resto")
        self.assertEqual(grupo("assets/data/cenas/intro.json"), "dados")

    def test_hash_ignora_ordem_e_compressao_mas_detecta_troca_de_mesmo_tamanho(self):
        a = ("assets/audio/tema.ogg", b"c" * 128)
        b = ("assets/.godot/imported/porta.ctex", b"luz")
        with ZipFile(pacote([a, b])) as anterior, ZipFile(pacote([b, a], ZIP_STORED)) as atual:
            original = assinaturas(anterior)
            self.assertEqual(original, assinaturas(atual))
        with ZipFile(pacote([a, (b[0], b"sol")])) as novo:
            outro = assinaturas(novo)
            self.assertNotEqual(original["arte"], outro["arte"])
            self.assertEqual(original["audio"], outro["audio"])

    def test_ogg_e_wav_misturados_so_com_recurso_presente(self):
        entradas = [
            ("assets/audio/MANIFEST.json", b'{"arquivos":{"dia.wav":{"categoria":"musica","duracao_s":10}}}'),
            ("assets/audio/dia.wav.import", b'[remap]\npath="res://.godot/imported/dia.sample"\n\x00'),
            ("assets/.godot/imported/dia.sample", b"abc"),
            ("assets/audio/ilha/partituras.json", b'{"rio":{"duracao":2.765}}'),
            ("assets/audio/ilha/rio.ogg.import", b'[remap]\npath="res://.godot/imported/rio.oggvorbisstr"\n\x00'),
            ("assets/.godot/imported/rio.oggvorbisstr", b"defg"),
        ]
        with ZipFile(pacote(entradas, ZIP_STORED)) as z:
            inv = audio(z)
            self.assertEqual(inv["musica_bytes"], 7)
            self.assertEqual(inv["duracao_musica_s"], 12.765)
            self.assertEqual(inv["musica_ogg_importada"], 1)
            self.assertEqual(inv["manifesto_audio"], {"musica": 2})
        with ZipFile(pacote(entradas[:-1])) as incompleto:
            with self.assertRaisesRegex(ValueError, "ausente"):
                audio(incompleto)
        with ZipFile(pacote(entradas[:3] + entradas[4:])) as sem_catalogo:
            with self.assertRaisesRegex(ValueError, "partituras"):
                audio(sem_catalogo)


if __name__ == "__main__":
    unittest.main()
