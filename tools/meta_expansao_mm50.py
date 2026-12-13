"""Compara um APK de teste ARM64 do Ilha Viva com a MM48 assinada.

python tools/meta_expansao_mm50.py candidato.apk --base ../Fazenda.apk
Saída JSON. Código 0 para meta física e útil, 1 para meta pendente, 2 para erro.
A aprovação de tamanho não comprova uso em jogo, assinatura ou qualidade.
"""
import argparse
import hashlib
import json
from pathlib import Path
import sys
import zipfile
import zlib

BASE_BYTES = 40_660_407
BASE_SHA = "331b943f2b63d18c4ca02c8b8eac5d97004d1b417a4db31c1bfa793dd5fe15dc"
META = 20_000_000
TIPOS = ("scripts", "dados", "ctex", "arte", "cenas")


def grupo(nome):
    if nome.startswith("assets/scripts/") and nome.endswith((".gd", ".gdc")):
        return "scripts"
    if nome.startswith("assets/data/") and nome.endswith((".json", ".csv", ".tres", ".res")):
        return "dados"
    if nome.startswith(("assets/.godot/imported/", "assets/art/")) and nome.endswith(".ctex"):
        return "ctex"
    if nome.startswith("assets/art/") and nome.endswith((".png", ".webp", ".jpg", ".jpeg", ".svg")):
        return "arte"
    if nome.startswith(("assets/scenes/", "assets/.godot/exported/")) and nome.endswith((".tscn", ".scn")):
        return "cenas"
    return None


def medir(caminho, base=False):
    bruto = Path(caminho)
    tamanho = bruto.stat().st_size
    with bruto.open("rb") as fluxo:
        sha = hashlib.sha256()
        for parte in iter(lambda: fluxo.read(1048576), b""):
            sha.update(parte)
    digest = sha.hexdigest()
    if base and (tamanho != BASE_BYTES or digest != BASE_SHA):
        raise ValueError("A base precisa corresponder ao APK MM48 do cais (tamanho e SHA-256).")
    unicos, copias = {}, []
    with zipfile.ZipFile(bruto) as apk:
        nomes = set(apk.namelist())
        if len(nomes) != len(apk.infolist()):
            raise ValueError("Nomes repetidos no ZIP.")
        abis = {n.split("/")[1] for n in nomes if n.startswith("lib/") and n.endswith(".so")}
        if abis != {"arm64-v8a"} or not {"AndroidManifest.xml", "lib/arm64-v8a/libgodot_android.so"} <= nomes:
            raise ValueError("Esperado APK Godot exclusivo ARM64.")
        for item in sorted(apk.infolist(), key=lambda x: x.filename):
            nome = item.filename
            tipo = grupo(nome)
            if not tipo or item.is_dir() or ".." in nome.split("/"):
                continue
            dados = apk.read(item)
            chave = hashlib.sha256(dados).digest()
            if chave in unicos:
                copias.append([nome, unicos[chave][0]])
                continue
            # DEFLATE cru idêntico nas duas versões, com fallback sem compressão.
            compressor = zlib.compressobj(9, zlib.DEFLATED, -15)
            padrao = min(len(dados), len(compressor.compress(dados)) + len(compressor.flush()))
            unicos[chave] = (nome, tipo, item.compress_size, padrao)
    return {"arquivo": str(bruto), "bytes": tamanho, "sha256": digest, "copias": copias,
            "unicos": unicos}


def comparar(a, b):
    # Ignora mudança de pasta, nome ou método ZIP de conteúdo idêntico.
    novos = b["unicos"].keys() - a["unicos"].keys()
    removidos = a["unicos"].keys() - b["unicos"].keys()
    tipos = {t: {"delta_zip": 0, "delta_padrao": 0} for t in TIPOS}
    for medicao, chaves, sinal in ((b, novos, 1), (a, removidos, -1)):
        for chave in chaves:
            _, tipo, zipado, padrao = medicao["unicos"][chave]
            tipos[tipo]["delta_zip"] += sinal * zipado
            tipos[tipo]["delta_padrao"] += sinal * padrao
    fisico = b["bytes"] - a["bytes"]
    util = min(sum(v[k] for v in tipos.values()) for k in ("delta_zip", "delta_padrao"))
    def resumo(m):
        return {k: v for k, v in m.items() if k != "unicos"}
    return {"base": resumo(a), "candidato": resumo(b), "meta_bytes": META,
            "minimo_apk_bytes": a["bytes"] + META, "delta_apk": fisico, "delta_util": util,
            "faltam_apk": max(0, META - fisico), "faltam_util": max(0, META - util),
            "por_tipo": tipos, "novos_unicos": len(novos), "removidos_unicos": len(removidos),
            "meta_atingida": min(fisico, util) >= META,
            "qa_manual": "Confirmar uso real em jogo, conteúdo distinto, ausência de enchimento, assinatura e funcionamento no Android."}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("candidato", type=Path)
    parser.add_argument("--base", type=Path, default=Path("../Fazenda.apk"))
    args = parser.parse_args()
    try:
        resultado = comparar(medir(args.base, base=True), medir(args.candidato))
    except (ValueError, OSError, RuntimeError, zipfile.BadZipFile, zlib.error) as erro:
        print(str(erro), file=sys.stderr)
        return 2
    print(json.dumps(resultado, indent=2, ensure_ascii=False))
    return 0 if resultado["meta_atingida"] else 1


if __name__ == "__main__":
    sys.exit(main())
