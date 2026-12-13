#!/usr/bin/env python3
"""Mede os bytes físicos do APK assinado, sem instalar ou modificar o arquivo."""
import argparse
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys
from zipfile import ZipFile

from auditar_conteudo_mm38 import auditar

META = 400_000_000


def internet(apk):
    """Sem SDK o resultado é desconhecido. O XML binário pode conter strings não usadas."""
    aapt = shutil.which("aapt")
    if not aapt and os.getenv("ANDROID_HOME"):
        candidato = Path(os.environ["ANDROID_HOME"]) / "build-tools/35.0.0/aapt"
        if candidato.is_file():
            aapt = str(candidato)
    if not aapt:
        return None
    permissoes = subprocess.check_output([aapt, "dump", "permissions", str(apk)], text=True)
    return "android.permission.INTERNET" in permissoes


def medir(apk, codigo=None):
    rel = auditar(apk, codigo)
    with ZipFile(apk) as z:
        abis = {n.split("/")[1] for n in z.namelist()
                if n.startswith("lib/") and n.endswith(".so")}
        indevidos = sorted(n for n in z.namelist() if n.startswith((
            "assets/scripts/tests/", "assets/art/_respostas/", "assets/art_candidatos/",
            "assets/art_rejeitados/", "assets/referencias/", "assets/Obsidian/"))
            and not n.endswith("/"))
    total = rel["bytes"]
    if total != apk.stat().st_size or total != sum(g["bytes"] for g in rel["grupos"].values()):
        raise ValueError("A soma das categorias diverge do tamanho do APK")
    inv = rel["inventario"]
    return {
        "bytes": total, "meta_bytes": META, "faltam_bytes": max(0, META - total),
        "sha256": rel["sha256"], "abis": sorted(abis), "permissao_internet": internet(apk),
        "indevidos": indevidos, "grupos": rel["grupos"], "midia_sha256": rel["midia_sha256"],
        "mapa": [inv["largura"], inv["altura"]], "destinos_layout": len(inv["destinos_layout"]),
        "destinos_guia": len(rel["codigo"]["destinos_guia"]) if codigo else None,
        "codigo": rel["codigo"]["commit"] if codigo else None,
    }


def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("apk", type=Path)
    p.add_argument("--codigo", help="Conferir os dados do APK com essa revisão local")
    p.add_argument("--aviso", action="store_true", help="Publicar medida no resumo do job")
    p.add_argument("--rotulo", default="atual", choices=["atual", "MM42", "MM43", "MM44", "MM44R"])
    args = p.parse_args()
    d = medir(args.apk, args.codigo)
    print(json.dumps(d, ensure_ascii=False, indent=2))
    if args.aviso:
        print(f"::notice title=APK {args.rotulo}::bytes={d['bytes']} faltam={d['faltam_bytes']} "
              f"destinos={d['destinos_layout']} guia={d['destinos_guia']} "
              f"internet={d['permissao_internet']} sha256={d['sha256']} "
              f"arte={d['grupos']['arte']['bytes']} audio={d['grupos']['audio']['bytes']} "
              f"dados={d['grupos']['dados']['bytes']} scripts={d['grupos']['scripts']['bytes']} "
              f"arte_sha={d['midia_sha256']['arte']} audio_sha={d['midia_sha256']['audio']}",
              file=sys.stderr)
    if d["abis"] != ["arm64-v8a"] or d["indevidos"]:
        raise SystemExit("ABI ou arquivos incompatíveis com a entrega ARM64")
    if d["permissao_internet"] is True:
        print("::warning::O manifesto solicita INTERNET. Verifique o uso offline.", file=sys.stderr)


if __name__ == "__main__":
    main()
