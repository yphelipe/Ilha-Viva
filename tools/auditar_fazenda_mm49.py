"""Concilia os recibos da MM49, os cortes do manifesto e a exportação. Sem rede."""
import argparse
import base64
import hashlib
import json
from pathlib import Path
import struct
from zipfile import ZipFile

RAIZ = Path(__file__).resolve().parents[1]
PLANO = "ledger/fazenda_mm49.json"
RESULTADOS = "ledger/fazenda_mm49_resultados.json"
PILOTOS = Path("Obsidian/evidencias/mm49/pilotos")
# Registrar aqui somente os nomes de peças com aceite expresso para o jogo.
ATIVOS = {"capim_limao_mm49", "estandarte_colheita_mm49", "respiga_seca_mm49",
          "calibrador_mm49", "servico_cafe_mm49", "bomba_gotejo_mm49"}
SALDO_INICIAL = 811.6
TETO = 30


def ler(nome):
    return json.loads((RAIZ / nome).read_text(encoding="utf-8"))


def exigir(condicao, origem):
    if not condicao:
        raise ValueError(f"MM49 divergente em {origem}")


def png(dados, tamanho, origem):
    exigir(dados[:8] == b"\x89PNG\r\n\x1a\n" and dados[12:16] == b"IHDR"
           and dados[-8:] == b"IEND\xaeB`\x82", origem)
    exigir(struct.unpack(">II", dados[16:24]) == tamanho, origem)
    return hashlib.sha256(dados).hexdigest()


def conferir_apk(apk, nomes):
    with ZipFile(apk) as z:
        arquivos = z.namelist()
        for nome in nomes:
            presente = any("/" + nome + ".png" in p for p in arquivos)
            exigir(presente == (nome in ATIVOS), nome + " no APK")


def conferir(apk=None):
    plano = ler(PLANO)
    manifesto = ler("godot/art/MANIFEST.json")["assets"]
    pedidos = [e for e in ler("ledger/pixellab_ledger.json")["entries"]
               if e["id"].lower().endswith("_mm49")]
    ids = [spec[0] + "_" + chave + "_mm49" for chave, spec in plano.items()]
    exigir(ids and ids == [e["id"] for e in pedidos], "ordem ou cobertura do ledger")
    exigir(len(set(ids)) == len(ids) and len(set(e["job_id"] for e in pedidos)) == len(ids),
           "IDs não exclusivos")
    resultados = []
    saldo = SALDO_INICIAL
    gasto = 0
    liberados = set()
    nomes = set()
    for (chave, spec), e in zip(plano.items(), pedidos):
        lote, categoria, w, h, _, _, opcoes = spec
        ident = e["id"]
        nome = chave + "_mm49"
        nomes.add(nome)
        exigir(lote in ("H2", "H3") and e["lot"] == lote and e["category"] == categoria, ident)
        exigir(e["endpoint"] == "/create-image-pixflux" and e["estimate"] == 1, ident)
        exigir(abs(e["balance_before"] - saldo) < 1e-6 and gasto + 1 <= TETO, ident)
        falhou = e["status"] == "failed"
        exigir(falhou or e["status"] == "settled", ident + " sem conciliação")
        exigir(e["actual"] == (0 if falhou else 1), ident)
        saldo = round(saldo - e["actual"], 1)
        gasto += e["actual"]
        exigir(gasto <= TETO and saldo >= 300 and abs(e["balance_after"] - saldo) < 1e-6, ident)
        linha = dict(id=e["job_id"], ledger_id=ident, categoria=categoria, status=e["status"],
                     custo=e["actual"], saldo=saldo)
        if "init_ref" in opcoes:
            guia = Path(opcoes["init_ref"])
            exigir(guia.parent == Path("tools/guias"), guia)
            linha["guia_sha256"] = png((RAIZ / guia).read_bytes(), (w, h), guia)
        recibo = ler("godot/art/_respostas/" + ident + ".json")
        ativos = [a for a in manifesto.values() if a.get("ledger_id") == ident]
        if falhou:
            exigir(e["job_id"] == ident + ":http422"
                   and json.loads(e["error"]) == recibo and "image" not in recibo and not ativos, ident)
            linha.update(http=422, erro=recibo["detail"], original=None, arquivo=None, sha256=None)
        else:
            exigir(e["job_id"] == ident + ":sync" and len(ativos) == 1, ident)
            a = ativos[0]
            caminho = Path(a["file"])
            exigir(caminho.stem == nome and caminho.suffix == ".png", caminho)
            exigir(a["pixellab_job"] == e["job_id"] and a["cost"] == e["actual"], ident)
            if nome in ATIVOS:
                exigir(caminho.parent == Path("godot/art/sprites")
                       and a["status"] == "aprovado_em_cena", caminho)
                liberados.add(nome)
            else:
                pasta = {"candidato": "art_candidatos/mm49", "rejeitado": "art_rejeitados/mm49"}
                exigir(str(caminho.parent) == pasta.get(a["status"]), caminho)
            bruto = base64.b64decode(recibo["image"]["base64"], validate=True)
            exigir(png((RAIZ / caminho).read_bytes(), (a["w"], a["h"]), caminho) == a["sha256"], caminho)
            linha.update(original=png(bruto, (w, h), ident), arquivo=a["file"],
                         sha256=a["sha256"], estado=a["status"])
            for zoom in (1, 2):
                foto = PILOTOS / f"{nome}_{zoom}x.png"
                linha[f"piloto_{zoom}x"] = png((RAIZ / foto).read_bytes(), (576*zoom, 324*zoom), foto)
        resultados.append(linha)
    exigir(liberados == ATIVOS, "aprovações")
    if apk:
        conferir_apk(apk, nomes)
    return resultados


if __name__ == "__main__":
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("--registro", action="store_true")
    p.add_argument("--apk", type=Path)
    args = p.parse_args()
    dados = conferir(args.apk)
    if args.registro:
        print(json.dumps(dados, ensure_ascii=False, indent=2))
    else:
        exigir(dados == ler(RESULTADOS), RESULTADOS)
        print("FAZENDA_ARTE_MM49_OK", "APK" if args.apk else "origens",
              "pedidos", len(dados), "gasto", sum(x["custo"] for x in dados),
              "saldo", dados[-1]["saldo"], "ativas", sorted(ATIVOS))
