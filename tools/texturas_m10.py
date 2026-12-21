"""Confere a arte M10 no APK já assinado. O uso em cena tem prova separada no emulador."""
from hashlib import sha256
from io import BytesIO
import json
from pathlib import Path
import re
import sys
from zipfile import ZipFile

from PIL import Image

PROJETO = Path(__file__).resolve().parents[1] / "godot"
CELEIRO = "res://art/sprites/celeiro_m10.png"
FENO = "res://art/sprites/feno_baia_m10.png"
ZEBU = tuple(f"res://art/animals/zebu_m10/Idle_rotations_{rumo}.png"
             for rumo in ("east", "north", "south"))
# Check-run 154548872201, ARM64 offline do boot 50120414129.
BASE = {"commit": "2dd63507", "bytes": 41_810_600,
        "sha256": "42d01d9db8e154a618a1a815aa8b31971d99d220dfff3a3b621847116859f0df"}


def destinos_remap(texto):
    return re.findall(r'(?m)^path(?:\.[^=\n]+)?="res://([^"]+)"', texto)


def importar(z, recurso, projeto, manifesto):
    """Lê o destino real do remap exportado e compara a imagem visível ao PNG da missão."""
    origem = recurso.removeprefix("res://")
    ficha = manifesto[origem.removeprefix("art/").removesuffix(".png")]
    png = (projeto / origem).read_bytes()
    if ficha["file"] != "godot/" + origem or ficha["sha256"] != sha256(png).hexdigest():
        raise ValueError("PNG divergente do manifesto " + recurso)
    remap = "assets/" + origem + ".import"
    destinos = destinos_remap(z.read(remap).decode())
    if len(destinos) != 1 or not re.fullmatch(r"\.godot/imported/[^/]+\.ctex", destinos[0]):
        raise ValueError(f"Remap inválido {remap} {destinos}")
    arquivo = "assets/" + destinos[0]
    ctex = z.read(arquivo)
    if ctex != (projeto / destinos[0]).read_bytes() or not ctex.startswith(b"GST2"):
        raise ValueError("Textura diferente da importação Godot " + arquivo)
    # Godot 4.6, compressão 2D sem perdas, imagem PNG ou WebP após o cabeçalho.
    # O importador corrige o RGB oculto dos pixels transparentes. Comparar com alfa.
    with Image.open(BytesIO(ctex[56:])) as imagem, Image.open(BytesIO(png)) as fonte:
        if (imagem.size != fonte.size or imagem.size != (ficha["w"], ficha["h"])
                or imagem.convert("RGBA").convert("RGBa").tobytes()
                != fonte.convert("RGBA").convert("RGBa").tobytes()):
            raise ValueError("Dimensão ou pixel visível divergente " + recurso)
    local = ficha.get("cost") == 0 and not ficha.get("ledger_id")
    if local and projeto == PROJETO:
        registro = json.loads((PROJETO.parent / "ledger/arte_local.json").read_text())["assets"]
        chave = origem.removeprefix("art/").removesuffix(".png")
        if registro[chave]["sha256"] != ficha["sha256"] or ficha["cost"] != 0 or ficha.get("pixellab_job"):
            raise ValueError("Origem local divergente " + recurso)
    return dict(recurso=recurso, arquivo=arquivo, png_sha256=ficha["sha256"],
                pixellab_job=None if local else ficha["pixellab_job"], remap=remap,
                ctex_sha256=sha256(ctex).hexdigest(), bytes_zip=z.getinfo(arquivo).compress_size)


def conferir(z, projeto, manifesto):
    antigos = [n for n in z.namelist() if n.startswith((
        "assets/art/sprites/celeiro_f3.png", "assets/art/animals/zebu_f1/"))]
    # Rejeitar também CTEX órfã, mesmo sem o .import correspondente no pacote.
    antigos_locais = [projeto / "art/sprites/celeiro_f3.png.import",
                      *(projeto / "art/animals/zebu_f1").rglob("*.png.import")]
    for remap in antigos_locais:
        if remap.is_file():
            antigos.extend("assets/" + p for p in destinos_remap(remap.read_text())
                           if "assets/" + p in z.NameToInfo)
    if antigos:
        raise ValueError(f"A revisão anterior continuou no APK {antigos}")
    return [importar(z, recurso, projeto, manifesto) for recurso in (CELEIRO, FENO, *ZEBU)]


def auditar(apk, saida):
    manifesto = json.loads((PROJETO / "art/MANIFEST.json").read_text())["assets"]
    with ZipFile(apk) as z:
        linhas = conferir(z, PROJETO, manifesto)
        registro = json.loads((PROJETO.parent / "ledger/arte_local.json").read_text())["assets"]
        locais = [importar(z, "res://art/" + k + ".png", PROJETO, manifesto)
                  for k in registro if k != "sprites/celeiro_m10"]
        if len(locais) < 26 or len({r["ctex_sha256"] for r in locais}) != len(locais):
            raise ValueError("Lote de 21/12 incompleto ou repetido")
        for item in ("galinheiro_casa_amp_obra1", "galinheiro_casa_amp_obra2", "interior_estufa_f1"):
            if "assets/art/sprites/" + item + ".png.import" in z.NameToInfo:
                raise ValueError("Arte inativa no APK " + item)
        print(f"::notice title=Redesenho 2112::{len(locais)} CTEX locais verificadas, "
              f"{sum(r['bytes_zip'] for r in locais)} bytes comprimidos")
    tamanhos = {}
    for t in linhas:
        chave = t["ctex_sha256"]
        tamanhos[chave] = min(tamanhos.get(chave, t["bytes_zip"]), t["bytes_zip"])
    if len(tamanhos) != len(linhas):
        raise ValueError("CTEX repetida nas texturas da revisão")
    total = apk.stat().st_size
    delta = total - BASE["bytes"]
    dados = dict(base=BASE, bytes=total, sha256=sha256(apk.read_bytes()).hexdigest(),
                 delta_fisico=delta, bytes_ctex_distintos=sum(tamanhos.values()), recursos=linhas, locais_2112=locais)
    saida.write_text(json.dumps(dados, ensure_ascii=False, indent=2) + "\n")
    print(f"::notice title=M10 vs 2dd63507::APK assinado {BASE['bytes']} → {total} bytes "
          f"({delta/1e6:+.6f} MB, {100*delta/BASE['bytes']:+.4f}%)")
    print(f"::notice title=M10 CTEX::{len(linhas)} remaps, {len(tamanhos)} texturas distintas, "
          f"{sum(tamanhos.values())} bytes comprimidos, sem remaps anteriores. Relatório em {saida}")
    for t in linhas:
        print(f"::notice title=M10 arte::{t['recurso']} PNG {t['png_sha256']} "
              f"CTEX {t['ctex_sha256']} bytes_zip={t['bytes_zip']}")


if __name__ == "__main__":
    auditar(Path(sys.argv[1]), Path(sys.argv[2]))
