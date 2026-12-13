"""Prova offline dos sete pedidos originais da MM58. Não dá aceite artístico."""
import base64
import hashlib
import io
import json

from PIL import Image
import mm58_pixellab_produzir as mm

CLASSES = ("placa", "arvore_pequena", None, "banco", "pedra_grande", "rack_peixe", "junco")


def conferir():
    fila, ledger = mm.dados()
    assert not mm.validar(fila, ledger)
    ids = mm.PILOTOS[:1] + mm.ENSAIOS
    assert tuple(i["id"] for i in fila["items"]) == ids
    assets = json.loads((mm.ROOT / "godot/art/MANIFEST.json").read_text())["assets"]
    regua = json.loads((mm.ROOT / "godot/data/regua_escala.json").read_text())["classes"]
    registros = [e for e in ledger["entries"] if e["id"].endswith("_mm58")]
    assert len(registros) == len(set(e["job_id"] for e in registros)) == 7
    saldo = 783.6
    for item, e, classe in zip(fila["items"], registros, CLASSES):
        rid = item["id"]
        assert e["id"] == item["lot"] + "_" + rid
        assert mm.amostra_externa(item, ledger, assets)
        assert mm.validar(fila, ledger, rid) and mm.validar(fila, ledger, rid, True)
        assert abs(e["balance_before"] - saldo) < 0.0001
        saldo = round(saldo - e["actual"], 1)
        assert saldo >= 300 and abs(e["balance_after"] - saldo) < 0.0001
        recibo = "godot/art/_respostas/" + e["id"] + ".json"
        resp = json.loads((mm.ROOT / recibo).read_text())
        png = base64.b64decode(resp["image"]["base64"], validate=True)
        original = Image.open(io.BytesIO(png))
        assert original.format == "PNG" and list(original.size) == item["size"]
        src = original.convert("RGBA")
        ativo, = [a for a in assets.values() if a.get("ledger_id") == e["id"]]
        assert ativo["cost"] == e["actual"] == resp["usage"]["generations"] == 1
        img = Image.open(mm.ROOT / ativo["file"]).convert("RGBA")
        corte = src.crop(src.getchannel("A").getbbox())
        assert corte.size == img.size == (ativo["w"], ativo["h"])
        assert corte.tobytes() == img.tobytes()
        hist = img.getchannel("A").histogram()
        assert hist[0] and hist[-1]
        faixa = regua[classe] if classe else {"w":[1,64], "h":[1,64]}
        cabe = all(faixa[k][0] <= n <= faixa[k][1] for k,n in zip("wh", img.size))
        if ativo["status"] == "candidato":
            assert cabe and not sum(hist[1:-1])
        yield dict(id=rid, job=e["job_id"], custo=e["actual"], saldo=saldo,
                   resposta=recibo, hash_original=hashlib.sha256(png).hexdigest(),
                   arquivo=ativo["file"], hash_recorte=ativo["sha256"],
                   opacos=hist[-1], transparentes=hist[0], parciais=sum(hist[1:-1]),
                   classe=classe or "quadro_64", medida=img.size, escala=cabe, estado=ativo["status"])


if __name__ == "__main__":
    print(json.dumps(list(conferir()), indent=2, ensure_ascii=False))
