"""Compara as fachadas dos APKs ARM64. Presença no pacote não atesta uso em cena."""
from hashlib import sha256
import json
from math import isclose
from pathlib import Path
import sys
from zipfile import ZipFile

from perf_android_m09 import REFERENCIAS
from progressao_mm45j import catalogos, perdas
from texturas_m10 import PROJETO, destinos_remap, importar

BASE = "f97adef9"
ANTIGAS = ("oficio_rua_pao_quente", "oficio_rua_ceramica", "oficio_rua_pedra", "oficio_serra_melaria")
PRESERVADAS = ("venda_verde_1712", "celeiro_m10")
SPRITES = "assets/art/sprites/"


def catalogo_apk(z):
    abis = {n.split("/")[1] for n in z.namelist() if n.startswith("lib/") and n.endswith(".so")}
    if abis != {"arm64-v8a"}:
        raise ValueError(f"Perfil diferente de ARM64 {abis}")
    return catalogos(lambda k: json.loads(z.read(f"assets/data/{k}.json")))


def anteriores(base, atual):
    """Não exigir recursos de 18/12 no pacote antigo nem contá-los duas vezes."""
    linhas = []
    for nome in ANTIGAS + PRESERVADAS:
        remap = SPRITES + nome + ".png.import"
        destino, = destinos_remap(base.read(remap).decode())
        ctex = "assets/" + destino
        digest = sha256(base.read(ctex)).hexdigest()
        mantida = remap in atual.NameToInfo
        if mantida:
            if (destinos_remap(atual.read(remap).decode()) != [destino]
                    or sha256(atual.read(ctex)).hexdigest() != digest):
                raise ValueError(f"Textura alterada sem novo ID {nome}")
        elif nome in PRESERVADAS or ctex in atual.NameToInfo:
            raise ValueError(f"Remap obrigatório ausente ou CTEX órfã {nome}")
        linhas.append(dict(nome=nome, arquivo=ctex, ctex_sha256=digest, mantida=mantida,
                           bytes_base=base.getinfo(ctex).compress_size,
                           bytes_atual=atual.getinfo(ctex).compress_size if mantida else 0))
    return linhas


def novas(z, projeto):
    raiz = projeto.parent
    manifesto = json.loads((projeto / "art/MANIFEST.json").read_text())["assets"]
    ledger = json.loads((raiz / "ledger/pixellab_ledger.json").read_text())["entries"]
    pngs = sorted((projeto / "art/sprites").glob("*_1812.png"))
    remaps = sorted(n for n in z.namelist() if n.startswith(SPRITES) and n.endswith("_1812.png.import"))
    if not pngs or remaps != [SPRITES + p.name + ".import" for p in pngs]:
        raise ValueError(f"Fachadas de 18/12 ausentes ou inesperadas {remaps}")
    ativos = []
    for png in pngs:
        ficha = manifesto["sprites/" + png.stem]
        pedido, = [e for e in ledger if e["id"] == ficha["ledger_id"]]
        if (ficha["status"] not in {"integrado", "aprovado_em_cena"}
                or pedido["status"] != "settled" or not pedido["job_id"]
                or pedido["job_id"] != ficha["pixellab_job"]
                or pedido["actual"] <= 0 or pedido["actual"] != ficha["cost"]
                or not isclose(pedido["balance_before"] - pedido["balance_after"],
                               pedido["actual"], abs_tol=1e-6)):
            raise ValueError(f"Manifesto ou débito divergente {png.name}")
        original = raiz / "art_candidatos/fachadas1812" / png.name
        origem = manifesto["fachadas1812/original/" + png.stem]
        if (origem["file"] != original.relative_to(raiz).as_posix()
                or not origem["source"].startswith("PixelLab ")
                or any(origem[c] != ficha[c] for c in ("sha256", "pixellab_job", "ledger_id", "cost", "w", "h"))
                or original.read_bytes() != png.read_bytes()):
            raise ValueError(f"Original diferente de {png.name}")
        item = importar(z, "res://art/sprites/" + png.name, projeto, manifesto)
        ativos.append(dict(item, original=original.relative_to(raiz).as_posix(),
                           ledger_id=pedido["id"], custo=pedido["actual"]))
    for campo in ("pixellab_job", "ctex_sha256"):
        if len({a[campo] for a in ativos}) != len(ativos):
            raise ValueError(f"Fachada duplicada {campo}")
    return ativos


def conferir(base, atual, projeto=PROJETO):
    ids = catalogo_apk(atual)
    erros = perdas(catalogo_apk(base), ids)
    if erros:
        raise ValueError("Perda de identificadores " + ", ".join(erros))
    antes = anteriores(base, atual)
    ativos = novas(atual, projeto)
    hashes = {sha256(base.read(n)).hexdigest() for n in base.namelist() if n.endswith(".ctex")}
    if any(a["ctex_sha256"] in hashes for a in ativos):
        raise ValueError("Textura repetida da base")
    total = sum(a["bytes_zip"] for a in ativos)
    return dict(identificadores={k: len(v) for k, v in ids.items()}, anteriores=antes,
                recursos=ativos, bytes_ctex_novas=total,
                delta_ctex=total + sum(a["bytes_atual"] - a["bytes_base"] for a in antes))


def auditar(base, atual):
    run, digest, tamanho = REFERENCIAS[BASE]
    if base.stat().st_size != tamanho or sha256(base.read_bytes()).hexdigest() != digest:
        raise ValueError("APK de referência diferente de " + BASE)
    with ZipFile(base) as a, ZipFile(atual) as b:
        dados = conferir(a, b)
        encaixes = "data/encaixes_fachadas.json"
        if b.read("assets/" + encaixes) != (PROJETO / encaixes).read_bytes():
            raise ValueError("Encaixes da chaminé e do lanternim divergentes")
        if any(x["mantida"] for x in dados["anteriores"] if x["nome"] in ANTIGAS):
            raise ValueError("Textura histórica empacotada")
        if len(dados["recursos"]) != 3:
            raise ValueError("Faltou uma das três fachadas")
    total = atual.stat().st_size
    return dict(dados, base=dict(commit=BASE, run=run, sha256=digest, bytes=tamanho),
                bytes=total, sha256=sha256(atual.read_bytes()).hexdigest(), delta_fisico=total - tamanho)


if __name__ == "__main__":
    d = auditar(Path(sys.argv[1]), Path(sys.argv[2]))
    Path(sys.argv[3]).write_text(json.dumps(d, ensure_ascii=False, indent=2) + "\n")
    print(f"::notice title=Fachadas vs {BASE}::APK {d['base']['bytes']} → {d['bytes']} bytes "
          f"({d['delta_fisico']/1e6:+.6f} MB), CTEX novas {d['bytes_ctex_novas']} bytes, "
          f"variação CTEX {d['delta_ctex']:+d}, IDs {d['identificadores']}")
    for r in d["recursos"]:
        print(f"::notice title=Fachada CTEX::{r['recurso']} job {r['pixellab_job']} "
              f"PNG {r['png_sha256']} CTEX {r['ctex_sha256']} bytes_zip={r['bytes_zip']}")
