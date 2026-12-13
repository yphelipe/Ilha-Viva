#!/usr/bin/env python3
"""Mede os bytes físicos do APK assinado, sem instalar ou modificar o arquivo."""
import argparse
import hashlib
import json
import re
import os
from pathlib import Path
import shutil
import subprocess
import sys
from zipfile import ZipFile

from auditar_conteudo_mm38 import auditar, grupo, variacao

META = 400_000_000

# APKs ARM64 assinados efetivamente testados. Runs 49120687640 e 49125841324.
VALIDADOS = {
    "MM47": (40_626_033, "671d59e0be1dfdd91670929d61eb5c765054fa1ef816669c112551a03557e202"),
    "MM48": (40_660_407, "331b943f2b63d18c4ca02c8b8eac5d97004d1b417a4db31c1bfa793dd5fe15dc"),
}


GANHO_MM49 = 20_000_000
META_MM49 = VALIDADOS["MM48"][0] + GANHO_MM49


def teto_jogo(z):
    """Teto provisório. Importação não prova uso efetivo em partida."""
    importados = set()
    for n in z.namelist():
        if n.startswith("assets/art/") and n.endswith(".import"):
            for destino in re.findall(rb'(?m)^path(?:\.[^=]+)?="res://([^"]+)"', z.read(n)):
                importados.add("assets/" + destino.decode())
    distintos = {}
    for membro in z.infolist():
        n = membro.filename
        if any(p in n.split("/") for p in ("tests", "testes", "pilotos", "referencias")):
            continue
        if n.endswith(("MANIFEST.json", ".remap", ".import")):
            continue
        g = grupo(n)
        if not ((g == "scripts" and n.startswith("assets/scripts/"))
                or (g == "dados" and n.endswith(".json"))
                or (g == "arte" and n in importados)):
            continue
        digest = hashlib.sha256(z.read(membro)).digest()
        tamanho = membro.compress_size
        distintos[digest] = min(distintos.get(digest, tamanho), tamanho)
    return sum(distintos.values())


def alvo_mm49(atual, anterior):
    aviso = (f" alvo49={META_MM49} faltam49_fisicos={max(0, META_MM49 - atual['bytes'])}"
             " uso_em_jogo=não_certificado")
    if not anterior or any("teto_jogo_bytes" not in d for d in (atual, anterior)):
        return aviso + " teto_provisorio=indisponível lacuna_util=indeterminada"
    delta = atual["teto_jogo_bytes"] - anterior["teto_jogo_bytes"]
    return (aviso + f" delta_teto_provisorio={delta:+d}"
            f" lacuna_util_minima={max(0, GANHO_MM49 - delta)}")


def conferir_historico(dados, rotulo):
    if rotulo in VALIDADOS and (dados["bytes"], dados["sha256"]) != VALIDADOS[rotulo]:
        raise ValueError(f"Tamanho ou SHA-256 divergente do APK validado em {rotulo}")


def comparar_mm48(atual, anterior):
    """Variação real, com referência fixa explícita se o artefato expirar."""
    if atual["permissao_internet"] is not False:
        raise ValueError("A entrega offline requer confirmação de ausência de INTERNET")
    if anterior is None:
        return "referência fixa bafea32, APK anterior indisponível. " + variacao(
            atual, {"bytes": VALIDADOS["MM48"][0]}) + alvo_mm49(atual, None)
    conferir_historico(anterior, "MM48")
    if (atual["musicas"] != anterior["musicas"]
            or atual["cancoes_mm46_sha256"] != anterior["cancoes_mm46_sha256"]):
        raise ValueError("A MM49 precisa manter a trilha da MM48")
    mudancas = []
    for nome in ("arte", "audio", "dados", "scripts"):
        delta = atual["grupos"][nome]["bytes"] - anterior["grupos"][nome]["bytes"]
        mudancas.append(f"{nome}={delta:+d}")
    return (variacao(atual, anterior)
            + f" destinos={anterior['destinos_layout']}→{atual['destinos_layout']} "
            + " ".join(mudancas) + alvo_mm49(atual, anterior))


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
        teto = teto_jogo(z)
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
        "teto_jogo_bytes": teto, "meta_mm49_bytes": META_MM49,
        "faltam_mm49_fisicos": max(0, META_MM49 - total),
        "faltam_40_bytes": max(0, 40_000_000 - total),
        "catalogos": {k: len(v) for k, v in inv.get("catalogos", {}).items()},
        "musicas": inv["temas_segundos"],
        "cancoes_mm46_sha256": inv["cancoes_mm46_sha256"],
        "bytes": total, "meta_bytes": META, "faltam_bytes": max(0, META - total),
        "sha256": rel["sha256"], "abis": sorted(abis), "permissao_internet": internet(apk),
        "indevidos": indevidos, "grupos": rel["grupos"], "midia_sha256": rel["midia_sha256"],
        "mapa": [inv["largura"], inv["altura"]], "destinos_layout": len(inv["destinos_layout"]),
        "destinos_guia": len(rel["codigo"]["destinos_guia"]) if codigo else None,
        "codigo": rel["codigo"]["commit"] if codigo else None,
    }


# Valores do aviso APK atual nos check-runs 151091276897 e 151091964765.
EXPORTACOES = {
    "MM46-ROCA": (40_604_885, "ef0ff7cb4dd0c26437d566c199e52abf4cc47c5ced01610e1f7c21e20ed65820"),
    "MM45": (34_561_808, "02204d864fdc4344e4222d1b3f7438686be11041a76ec9e4c90995648b951344"),
    "MM46": (40_604_885, "fc13abf6be6687bbac976632b8558e40df7a2b227e702db53ca65086aff4aebd"),
}


def evidencia(caminho, rotulo):
    dados = json.loads(caminho.read_text(encoding="utf-8"))
    if rotulo not in EXPORTACOES or (dados["bytes"], dados["sha256"]) != EXPORTACOES[rotulo]:
        raise ValueError("Relatório histórico diverge da exportação identificada no GitHub")
    if sum(g["bytes"] for g in dados["grupos"].values()) != dados["bytes"]:
        raise ValueError("Categorias da exportação histórica não reconciliam")
    dados["boot_validado"] = False
    return dados


def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("apk", type=Path)
    p.add_argument("--codigo", help="Conferir os dados do APK com essa revisão local")
    p.add_argument("--aviso", action="store_true", help="Publicar medida no resumo do job")
    p.add_argument("--rotulo", default="atual", choices=["atual", "MM42", "MM43", "MM44", "MM44R", "MM45", "MM46", "MM46-ROCA", *VALIDADOS])
    p.add_argument("--evidencia", action="store_true", help="Ler medidas.json dos boots interrompidos MM45/46")
    args = p.parse_args()
    if args.evidencia:
        d = evidencia(args.apk, args.rotulo)
        print(json.dumps(d, ensure_ascii=False, indent=2))
        if args.aviso:
            print(f"::notice title=Exportação {args.rotulo}::bytes={d['bytes']} "
                  f"sha256={d['sha256']} boot_validado=False", file=sys.stderr)
        return
    d = medir(args.apk, args.codigo)
    conferir_historico(d, args.rotulo)
    print(json.dumps(d, ensure_ascii=False, indent=2))
    if args.aviso:
        print(f"::notice title=APK {args.rotulo}::bytes={d['bytes']} faltam={d['faltam_bytes']} "
              f"destinos={d['destinos_layout']} guia={d['destinos_guia']} "
              f"pedidos={d['catalogos'].get('pedidos')} tecnicas={d['catalogos'].get('tecnicas')} "
              f"cancoes46={len(d['cancoes_mm46_sha256'])} faltam40={d['faltam_40_bytes']} "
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
