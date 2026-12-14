"""Verifica as respostas arquivadas e o recorte alfa sem qualquer operação de rede."""
import base64
from collections import Counter
from hashlib import sha256
from io import BytesIO
import json
import math
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
RECIBOS = ROOT / "ledger" / "oficios_exclusivos"


def ler(path):
    return json.loads(path.read_text(encoding="utf-8"))


def verificar():
    manifesto = ler(ROOT / "godot/art/MANIFEST.json")["assets"]
    ledger = ler(ROOT / "ledger/pixellab_ledger.json")
    salas = ler(ROOT / "tools/oficios_exclusivos.json")
    pedidos = {}
    for sala in salas:
        for nome, w, h, *_ in sala["pecas"]:
            lote = sala.get("lotes", {}).get(nome, sala["lote"])
            chave = f"{lote}_oficio_{sala['id']}_{nome}"
            assert chave not in pedidos
            pedidos[chave] = (w, h)
    entradas = [e for e in ledger["entries"] if "_oficio_" in e["id"]]
    assert len(entradas) == len(pedidos)
    por_sala = Counter()
    hashes = set()
    custo = Counter()
    anterior = 720.6
    for e in entradas:
        chave = e["id"]
        dimensoes = pedidos.pop(chave)
        resposta = ler(RECIBOS / (chave + ".json"))
        assert math.isclose(anterior, e["balance_before"])
        anterior = e["balance_after"]
        assert math.isclose(e["balance_before"] - anterior, e["actual"])
        associados = [v for v in manifesto.values() if v.get("ledger_id") == chave]
        if e["status"] == "failed":
            assert chave == "H3_oficio_remendos_piso" and not associados
            assert e["actual"] == 0 and resposta == {"raw": "Internal Server Error"}
            continue
        assert e["status"] == "settled" and e["category"] == "arquitetura"
        assert resposta["usage"]["generations"] == e["actual"] == 1
        [ativo] = associados
        assert e["job_id"] == ativo["pixellab_job"] == chave + ":sync"
        assert ativo["status"] in {"rejeitado", "candidato"}
        png = ROOT / ativo["file"]
        assert png.parent.parent.name in {"art_candidatos", "art_rejeitados"}
        assert sha256(png.read_bytes()).hexdigest() == ativo["sha256"]
        assert ativo["sha256"] not in hashes
        hashes.add(ativo["sha256"])
        original = Image.open(BytesIO(base64.b64decode(resposta["image"]["base64"]))).convert("RGBA")
        assert original.size == dimensoes
        recorte = original.crop(original.getbbox())
        assert recorte.size == (ativo["w"], ativo["h"])
        assert Image.open(png).convert("RGBA").tobytes() == recorte.tobytes(), chave
        custo[e["lot"]] += e["actual"]
        por_sala[chave.split("_")[2]] += 1
    assert not pedidos and anterior >= ledger["reserve"]
    print("OFICIOS_OK", len(hashes), "PNGs", dict(por_sala), dict(custo), "saldo após lote", round(anterior, 1))


if __name__ == "__main__":
    verificar()
