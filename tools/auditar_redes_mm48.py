"""Confere as entregas PixelLab da Casa das Redes na origem e no APK Godot."""
import argparse
import base64
import hashlib
import json
from pathlib import Path
from zipfile import ZipFile

RAIZ = Path(__file__).resolve().parents[1]
ATIVOS = {"cofo_redes_mm48", "malha_pendente_mm48", "fibra_redes_mm48",
          "moita_salina_mm48", "moirao_amarra_mm48"}


def sha(dados):
    return hashlib.sha256(dados).hexdigest()


def conferir(apk=None):
    ledger = json.loads((RAIZ / "ledger/pixellab_ledger.json").read_text())
    manifesto = json.loads((RAIZ / "godot/art/MANIFEST.json").read_text())["assets"]
    plano = json.loads((RAIZ / "ledger/redes_mm48.json").read_text())
    linhas = []
    liberados = set()
    for nome, pedido in plano.items():
        ident = pedido[0] + "_" + nome + "_mm48"
        e, = [entrada for entrada in ledger["entries"] if entrada["id"] == ident]
        assert e["status"] == "settled" and e["actual"] == 1 and e["category"] == pedido[1]
        assert abs(e["balance_before"] - e["balance_after"] - e["actual"]) < 1e-6
        recibo = RAIZ / "godot/art/_respostas" / (ident + ".json")
        bruto = base64.b64decode(json.loads(recibo.read_text())["image"]["base64"], validate=True)
        ativos = [a for a in manifesto.values() if a.get("ledger_id") == ident]
        assert sum(a["cost"] for a in ativos) == e["actual"]
        for a in ativos:
            arquivo = Path(a["file"])
            assert sha((RAIZ / arquivo).read_bytes()) == a["sha256"]
            assert a["pixellab_job"] == e["job_id"]
            if arquivo.parts[0] == "godot":
                assert a["status"] == "aprovado_em_cena"
                liberados.add(arquivo.stem)
            linhas.append(dict(id=e["job_id"], custo=a["cost"], saldo=round(e["balance_after"], 1),
                               original=sha(bruto), arquivo=str(arquivo), sha256=a["sha256"], estado=a["status"]))
    assert len(plano) == 11 and liberados == ATIVOS
    if apk:
        with ZipFile(apk) as z:
            nomes = z.namelist()
            for a in linhas:
                nome = Path(a["arquivo"]).stem
                embalado = any("/" + nome + ".png" in p for p in nomes)
                assert embalado == (nome in ATIVOS), nome
    return linhas


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("--apk", type=Path)
    parser.add_argument("--registro", action="store_true")
    op = parser.parse_args()
    resultado = conferir(op.apk)
    if op.registro:
        print(json.dumps(resultado, indent=2, ensure_ascii=False))
    else:
        assert resultado == json.loads((RAIZ / "ledger/redes_mm48_resultados.json").read_text())
        print("REDES_ARTE_OK", "APK" if op.apk else "origens", sorted(ATIVOS))
