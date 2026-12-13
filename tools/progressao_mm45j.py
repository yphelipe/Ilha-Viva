"""Contratos de conteúdo por identidade nos dados do projeto e no APK Android."""
from pathlib import Path
import json

BASE = Path(__file__).with_name("conteudo_mm45j.json")
META = 400_000_000
BYTES_MM44 = 34_536_279


def catalogos(ler):
    mapa = ler("farm_layout")
    pedidos = ler("pedidos_comunidade")["moradores"]
    return {
        "destinos": list(mapa["mundo"]["destinos"]),
        "interiores": ["casa", *mapa["salas"]],
        "cartas": [c["id"] for c in ler("correio")["cartas"]],
        "pedidos": [dono + "/" + p["id"] for dono in pedidos for p in pedidos[dono]],
        "tecnicas": [r["id"] for r in ler("receitas_variantes")["receitas"]],
        "profissoes": [k + "/" + p["id"] for k, v in ler("profissoes")["pericias"].items() for p in v],
        "agendas": [e["id"] for e in ler("agendas_npc")["variantes"]],
    }


def fonte():
    raiz = Path(__file__).resolve().parents[1] / "godot/data"
    return catalogos(lambda nome: json.loads((raiz / (nome + ".json")).read_text(encoding="utf-8")))


def perdas(anterior, atual):
    erros = []
    for categoria, ids in anterior.items():
        novos = atual.get(categoria, [])
        if len(novos) != len(set(novos)):
            erros.append(categoria + " com IDs repetidos")
        faltam = sorted(set(ids) - set(novos))
        if faltam:
            erros.append(categoria + " ausentes " + ", ".join(faltam))
    return erros


def verificar(dados):
    erros = perdas(json.loads(BASE.read_text(encoding="utf-8")), dados)
    if erros:
        raise ValueError("Revisar perda de conteúdo. " + ". ".join(erros))


if __name__ == "__main__":
    dados = fonte()
    verificar(dados)
    print("CATALOGOS_OK", {k: len(v) for k, v in dados.items()})
