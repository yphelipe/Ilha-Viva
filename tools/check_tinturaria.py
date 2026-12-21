"""Confere a produção da enseada sem rede, inclusive os quadros fora do APK."""
import hashlib
import subprocess
import json
from collections import Counter
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parents[1]


def ler(nome):
    return json.loads((ROOT / nome).read_text())


ARTE = "ea306a4d9dd6b6c0f598fb066581f3a42e6f457e"

def original(nome):
    return subprocess.check_output(["git","show",ARTE+":"+nome], cwd=ROOT)


def conferir():
    lote = ler("ledger/tinturaria_cabo.json")
    regua = ler("godot/data/regua_escala.json")
    entradas = {e["id"]: e for e in ler("ledger/pixellab_ledger.json")["entries"]}
    ativos = ler("godot/art/MANIFEST.json")["assets"]
    origem = json.loads(original("godot/art/MANIFEST.json"))["assets"]
    saldo = lote["saldo_inicial"]
    totais = Counter()
    for chave, recibo in lote["recibos"].items():
        pedido = entradas[chave]
        assert pedido["status"] == "settled" and pedido["job_id"] == recibo["job_id"], chave
        assert saldo == round(pedido["balance_before"], 3)
        assert recibo["actual"] == pedido["actual"] == pedido["estimate"]
        saldo = round(saldo - recibo["actual"], 3)
        assert saldo == round(pedido["balance_after"], 3) == round(recibo["balance_after"], 3)
        fotos = {k: v for k, v in origem.items() if v.get("ledger_id") == chave}
        assert sorted(a["sha256"] for a in fotos.values()) == sorted(recibo["sha256"])
        for k, a in fotos.items():
            p = ROOT / a["file"]
            if a["file"].startswith("godot/"):
                assert ativos[k] == a
                dados = p.read_bytes()
            else:
                # Conferir o arquivo na origem, sem incorporá-lo à integração.
                assert k not in ativos and not p.exists(), k
                dados = original(a["file"])
            assert hashlib.sha256(dados).hexdigest() == a["sha256"]
            if recibo["estado"] == "rejeitado":
                assert a["file"].startswith("art_rejeitados/"), k
                totais["rejeitados"] += 1
            elif a["file"].startswith("art_candidatos/"):
                totais["externos"] += 1
            else:
                assert a["file"].startswith("godot/art/sprites/") and k in regua["ativos"], k
                assert a["status"] != "rejeitado"
                totais["jogo"] += 1
                with Image.open(p) as img:
                    x, y, x1, y1 = img.convert("RGBA").getbbox()
                assert [x1-x, y1-y, y1-1] == lote["medidas"][k], k
                if regua["ativos"][k] == "morador_adulto":
                    assert 26 <= y1-y <= 30 and 10 <= x1-x <= 24
    assert round(lote["saldo_inicial"]-saldo, 3) == lote["debito"]
    assert saldo == lote["saldo_final"] and totais == {"jogo":25,"externos":5,"rejeitados":14}
    assert set(lote["medidas"]) == {"sprites/"+p.stem for p in (ROOT/"godot/art/sprites").glob("*tinturaria_cabo*.png")}
    print("TINTURARIA_ARTE_OK", dict(totais), "saldo", saldo)


if __name__ == "__main__":
    conferir()
