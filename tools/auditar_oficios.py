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
            pedidos[chave] = ((w, h), sala.get("categorias", {}).get(nome, "arquitetura"))
    entradas = [e for e in ledger["entries"] if "_oficio_" in e["id"]]
    assert len(entradas) == len(pedidos)
    por_sala = Counter()
    hashes = set()
    custo = Counter()
    anterior = 720.6
    for e in entradas:
        chave = e["id"]
        dimensoes, categoria = pedidos.pop(chave)
        resposta = ler(RECIBOS / (chave + ".json"))
        assert math.isclose(anterior, e["balance_before"])
        anterior = e["balance_after"]
        assert math.isclose(e["balance_before"] - anterior, e["actual"])
        associados = [v for v in manifesto.values() if v.get("ledger_id") == chave]
        if e["status"] == "failed":
            assert not associados and e["actual"] == 0 and anterior == e["balance_before"]
            if chave in ("H3_oficio_rota_saibro","H3_oficio_rota_parque"):
                assert e["job_id"]==chave+":http502" and resposta==json.loads(e["error"])
                assert "You were not charged." in resposta["detail"]
            else:
                assert chave in ("H3_oficio_remendos_piso","H3_oficio_pesqueiro_piso") and e["job_id"]==chave+":http500" and resposta=={"raw":"Internal Server Error"}
            continue
        assert e["status"] == "settled" and e["category"] == categoria
        assert resposta["usage"]["generations"] == e["actual"] == 1
        [ativo] = associados
        assert e["job_id"] == ativo["pixellab_job"] == chave + ":sync"
        png = ROOT / ativo["file"]
        if ativo["status"] == "aprovado_em_cena":
            assert png.parent == ROOT / "godot/art/sprites"
            assert ativo["comparacao_stardew"]["veredito"] == "comparavel"
        else:
            diretorio = {"rejeitado": "art_rejeitados", "candidato": "art_candidatos"}[ativo["status"]]
            assert png.parent == ROOT / diretorio / "oficios_exclusivos"
        assert png.stem == chave.split("_", 1)[1]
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


def em_cena(manifesto, vistas, ambientes):
    fontes = {}
    for sala, total in ambientes.items():
        prefixo = "sprites/oficio_" + sala + "_"
        ativos = [a for k, a in manifesto.items() if k.startswith(prefixo)]
        assert len(ativos) == total, sala
        for a in ativos:
            p = ROOT / a["file"]
            res = "res://" + p.relative_to(ROOT / "godot").as_posix()
            cenas = [k for k, v in vistas.items() if res in v]
            assert cenas and sha256(p.read_bytes()).hexdigest() == a["sha256"], res
            assert a["status"] == "aprovado_em_cena"
            fontes[res] = dict(job=a["pixellab_job"], sha256=a["sha256"], cenas=cenas)
    return fontes


def pacote(arquivo):
    from zipfile import ZipFile
    from auditar_tinturaria_apk import resolver
    m = ler(ROOT / "godot/art/MANIFEST.json")["assets"]
    fontes = {"res://art/"+k+".png" for k, a in m.items()
              if k.startswith("sprites/oficio_") and "_oficio_" in a["ledger_id"]}
    assert len(fontes) == 202
    resumo = {}
    with ZipFile(arquivo) as z:
        imports = {"res://" + k[7:-7] for k in z.namelist()
                   if k.startswith("assets/art/sprites/oficio_") and k.endswith(".png.import")}
        assert imports == fontes, imports ^ fontes
        for res in sorted(fontes):
            for nome, digest in resolver(z, res).items():
                assert digest not in resumo
                assert sha256((ROOT/"godot"/nome[7:]).read_bytes()).hexdigest() == digest
                resumo[digest] = (res, z.getinfo(nome).compress_size)
    print("OFICIOS_APK", len(fontes), "texturas", sum(x[1] for x in resumo.values()), "bytes ZIP")
    rota = [n for res, n in resumo.values() if "/oficio_rota_" in res]
    assert len(rota) == 21
    print("OFICIOS_ROTA", len(rota), "texturas", sum(rota), "bytes ZIP")
    pesqueiro = [n for res, n in resumo.values() if "/oficio_pesqueiro_" in res]
    assert len(pesqueiro) == 20
    print("OFICIOS_PESQUEIRO", len(pesqueiro), "texturas", sum(pesqueiro), "bytes ZIP")
    return resumo


if __name__ == "__main__":
    import sys
    verificar()
    if len(sys.argv) == 2:
        print(json.dumps(pacote(sys.argv[1]), indent=1))
