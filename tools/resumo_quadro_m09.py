"""Resumir pares alternados de perfil_quadro_m09.gd. Tempos em ms."""
import csv
import json
import math
import statistics as st
import sys
from pathlib import Path


def percentis(valores, escala=1000):
    tempos = sorted(valores)
    return " / ".join(f"{t/escala:.3f}" for t in (
        st.median(tempos), tempos[math.ceil(.95*len(tempos))-1]))


def ler(pasta):
    log = (pasta / "log").read_text()
    assert "PERFIL_QUADRO_OK" in log and "ERROR" not in log, pasta
    abertura, continuar = [json.loads(linha.split(" ", 1)[1]) for linha in log.splitlines()
                           if linha.startswith(("ABERTURA_US ", "CONTINUAR_US "))]
    for tempos in (abertura, continuar):
        assert sum(tempos[:-1]) == tempos[-1]
    with (pasta / "quadros.csv").open() as arquivo:
        quadros = list(csv.DictReader(arquivo))
    assert len(quadros) == 330
    for i, dados in enumerate(quadros):
        trecho = 0 if i < 120 else (i-120)//35+1
        assert dados["fase"] == ("marcha" if trecho else "titulo") and int(dados["trecho"]) == trecho
        assert sum(int(dados[k]) for k in ("controlador_us", "preparo_us", "render_us")) == int(dados["quadro_us"])
    return abertura, continuar, quadros


def resumir(raiz):
    pastas = sorted(raiz.glob("serie[0-9][0-9]-[ab]"))
    assert len(pastas) >= 4 and len(pastas) % 2 == 0
    for a, b in zip(pastas[::2], pastas[1::2]):
        assert a.name[-1] != b.name[-1]
    for variante in "ab":
        grupo = {p.name: ler(p) for p in pastas if p.name.endswith(variante)}
        print(variante, len(grupo), "processos")
        for i, etapa in enumerate(("abertura", "continuar")):
            print(etapa, *[percentis(col) for col in zip(*(v[i] for v in grupo.values()))], sep=" | ")
        for fase in ("titulo", "marcha"):
            dados = [q for _, _, qs in grupo.values() for q in qs if q["fase"] == fase]
            print(fase, len(dados), *[percentis((int(q[k]) for q in dados), 1 if k=="draws" else 1000)
                                      for k in list(dados[0])[2:]], sep=" | ")
            for nome, (_, _, qs) in grupo.items():
                print(nome, fase, percentis(int(q["quadro_us"]) for q in qs if q["fase"] == fase))


if __name__ == "__main__":
    resumir(Path(sys.argv[1]))
