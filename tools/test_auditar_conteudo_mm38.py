"""Testes offline com contêineres sintéticos em memória."""
from io import BytesIO
import json
import unittest
from zipfile import ZIP_DEFLATED, ZIP_STORED, ZipFile

from auditar_conteudo_mm38 import (
    assinaturas, audio, grupo, tamanho, progresso, avancar,
    CANCOES_MM46, SEROES_MM48, variacao, verificar_entrega,
)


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

    def test_comparacao_assinada_entre_entregas(self):
        anterior = {"bytes": 40_000_000}
        for n, sinal in [(0, "+0,000000"), (-1, "-0,000001"), (1, "+0,000001")]:
            aviso = variacao({"bytes": 40_000_000 + n}, anterior)
            self.assertIn(f"({sinal} MB)", aviso)
            self.assertIn(f"delta_bytes={n:+d} faltam40={max(0, -n)} faltam400={360_000_000-n}", aviso)

    def test_identidades_e_cancoes_da_entrega(self):
        # Cada caminho de áudio precisa apontar para um recurso físico distinto.
        self.assertEqual(len(CANCOES_MM46), 6)
        self.assertEqual(len(SEROES_MM48), 8)
        ids = sorted(CANCOES_MM46) + sorted(SEROES_MM48)
        partituras = {nome[5:-4]: {"duracao": 10} for nome in ids}
        itens = [("assets/audio/MANIFEST.json", b'{"arquivos":{}}'),
                 ("assets/audio/ilha/partituras.json", json.dumps(partituras).encode())]
        midias = [("assets/audio/" + nome, nome.encode()) for nome in ids]
        dados = json.loads(progresso.BASE.read_text(encoding="utf-8"))
        self.assertEqual([len(dados[k]) for k in ("destinos", "pedidos", "tecnicas")], [28, 40, 15])
        self.assertEqual(len(set(dados["destinos"]) - {"baixio", "mesa_mares", "banca_mares", "secador"}), 24)

        def relatorio(arquivos):
            with ZipFile(pacote(itens + arquivos)) as z:
                return {"inventario": {"catalogos": dados, **audio(z)}}

        atual = relatorio(midias)
        verificar_entrega(atual, atual)
        with self.assertRaisesRegex(ValueError, "Áudio ausente"):
            relatorio(midias[:-1])
        duplo = relatorio(midias[:-1] + [(midias[-1][0], midias[0][1])])
        with self.assertRaisesRegex(ValueError, "distintos"):
            verificar_entrega(duplo)
        sem_canto = relatorio(midias)
        del sem_canto["inventario"]["cancoes_mm46_sha256"][ids[0]]
        with self.assertRaisesRegex(ValueError, "ausentes"):
            verificar_entrega(sem_canto)
        sem_serao = relatorio(midias)
        del sem_serao["inventario"]["seroes_mm48_sha256"][ids[-1]]
        with self.assertRaisesRegex(ValueError, "Serões MM48 ausentes"):
            verificar_entrega(sem_serao)
        for i, j, erro in [(0, 1, "Canções MM46"), (-1, -2, "Serões MM48"), (-1, 0, "Serões MM48")]:
            copia = midias.copy()
            copia[i] = (midias[i][0], midias[j][1])
            with self.assertRaisesRegex(ValueError, erro):
                verificar_entrega(relatorio(copia))
        # MM47 não tinha serões. A comparação histórica aceita essa diferença.
        anterior = relatorio(midias)
        anterior["inventario"]["seroes_mm48_sha256"] = {}
        for nome in SEROES_MM48:
            del anterior["inventario"]["temas_segundos"][nome]
        anterior["inventario"]["catalogos"] = {**dados, "destinos": [d for d in dados["destinos"] if d != "secador"]}
        verificar_entrega(atual, anterior)
        anterior["inventario"]["catalogos"] = {**dados, "destinos": dados["destinos"] + ["acesso_extra"]}
        with self.assertRaisesRegex(ValueError, "acesso_extra"):
            verificar_entrega(atual, anterior)

    def test_seroes_importados(self):
        ids = sorted(CANCOES_MM46 | SEROES_MM48) + ["ilha/rio.ogg"]
        fichas = {nome[5:-4]: {"duracao": 124.125} for nome in ids}
        entradas = [("assets/audio/MANIFEST.json", b'{"arquivos":{}}'),
                    ("assets/audio/ilha/partituras.json", json.dumps(fichas).encode())]
        for nome in ids:
            dest = ".godot/imported/" + nome[5:] + ".oggvorbisstr"
            entradas += [("assets/audio/" + nome + ".import", f'[remap]\npath="res://{dest}"\n'.encode()),
                         ("assets/" + dest, nome.encode())]
        with ZipFile(pacote(entradas, ZIP_STORED)) as z:
            inv = audio(z)
            self.assertEqual(set(inv["seroes_mm48_sha256"]), SEROES_MM48)
            self.assertEqual(inv["seroes_mm48_bytes"], sum(len(n.encode()) for n in SEROES_MM48))
            self.assertEqual(inv["seroes_mm48_s"], 993.0)
        entradas[-1] = (entradas[-1][0], entradas[-3][1])
        with ZipFile(pacote(entradas)) as z:
            with self.assertRaisesRegex(ValueError, "Serões MM48"):
                verificar_entrega({"inventario": {"catalogos": progresso.fonte(), **audio(z)}})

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
