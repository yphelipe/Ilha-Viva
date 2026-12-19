"""Prova offline dos nove recibos locais que explicam CONC_001."""
import base64
from datetime import datetime
from decimal import Decimal
from hashlib import sha256
from io import BytesIO
import json
from pathlib import Path

from PIL import Image

BASE = Path(__file__).resolve().parent


def ler(arquivo):
    return json.loads(arquivo.read_bytes(), parse_float=Decimal)


def verificar():
    inventario = ler(BASE / "inventario.json")
    producao = ler(BASE.parent / "pixellab_ledger.json")["entries"]
    chave = inventario["conciliacao"]
    assert chave == "CONC_001"
    [pos] = [i for i, e in enumerate(producao) if e["id"] == chave]
    ajuste = producao[pos]
    assert ajuste["status"] == "settled" and ajuste["category"] == "conciliacao"
    saldo = producao[pos - 1]["balance_after"]
    assert saldo == ajuste["balance_before"]
    hora = datetime.fromisoformat(producao[pos - 1]["created"])
    hashes = {e.get("request_sha256") for e in producao}
    ids = {e["id"] for e in producao}
    originais = set()
    for item in inventario["pedidos"]:
        e = item["ledger_local"]
        pedido = e["id"]
        assert pedido.startswith("H3_oficio_rocal_") and pedido not in ids
        assert e["request_sha256"] not in hashes
        ids.add(pedido)
        hashes.add(e["request_sha256"])
        assert e["status"] == "settled" and e["job_id"] == pedido + ":sync"
        assert hora < datetime.fromisoformat(e["created"])
        hora = datetime.fromisoformat(e["created"])
        assert e["balance_before"] == saldo
        assert e["balance_after"] == saldo - e["actual"]
        saldo = e["balance_after"]
        arquivo = BASE / "recibos" / (pedido + ".json")
        assert sha256(arquivo.read_bytes()).hexdigest() == item["recibo_sha256"]
        recibo = ler(arquivo)
        assert recibo["usage"]["generations"] == e["actual"] == 1
        bruto = base64.b64decode(recibo["image"]["base64"], validate=True)
        digest = sha256(bruto).hexdigest()
        assert digest == item["original_sha256"] and digest not in originais
        originais.add(digest)
        imagem = Image.open(BytesIO(bruto)).convert("RGBA")
        assert list(imagem.size) == item["original"]
        png = BASE / "png" / (pedido.removeprefix("H3_") + ".png")
        assert sha256(png.read_bytes()).hexdigest() == item["recorte_sha256"]
        recorte = imagem.crop(imagem.getbbox())
        salvo = Image.open(png).convert("RGBA")
        assert recorte.size == salvo.size and list(salvo.size) == item["recorte"]
        assert recorte.tobytes() == salvo.tobytes()
    assert hora < datetime.fromisoformat(ajuste["created"])
    assert len(originais) == ajuste["actual"] == 9
    assert saldo == ajuste["balance_after"] == producao[pos + 1]["balance_before"]
    print(f"ROCAL_OK CONC_001 {len(originais)} recibos, {ajuste['balance_before']:.1f} -> {saldo:.1f}")


if __name__ == "__main__":
    verificar()
