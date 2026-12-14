"""Cruza o checkout, as capturas da carreira e os membros reais de dois APKs ARM64."""
import argparse
import hashlib
import json
import re
import subprocess
from pathlib import Path
from zipfile import ZipFile

RAIZ = Path(__file__).resolve().parents[1]
BASE = "a13931d1286d6f4127c70c7d6cf4c760561ab53d"
QA = "a30563ec4a542fcf0620cb01ff7e9fc4cdc21ee3"
REFERENCIA = "83c8c260ca43166cfd18008a786fbb0477a81bcabb8a35fb39af45e424cf20c6"
FOTOS = {"fachada","fase0","muda","fase2","fase3","fase4","fase5","noite","kanto5","kanto6"}


def git(*args):
    return subprocess.check_output(["git", *args], cwd=RAIZ, text=True).strip()


def sha(dados):
    return hashlib.sha256(dados).hexdigest()


def exigir(ok, msg):
    if not ok:
        raise ValueError(msg)


def fontes(arte):
    def delta(a, b):
        return git("diff", "--name-only", a, b, "--", "godot/").splitlines()
    novos = delta(BASE, arte)
    diferentes = set(novos) & set(delta(arte,"HEAD"))
    conciliados = {"godot/scripts/world/world_view.gd","godot/scripts/tests/mata_baobas_tests.gd","godot/scripts/main.gd","godot/scripts/ui/menu_jogo.gd","godot/art/MANIFEST.json"}
    return dict(conciliados=sorted(diferentes & conciliados), arte=git("rev-parse", arte), arvore_arte=git("rev-parse", arte+":godot"),
                arvore_atual=git("rev-parse","HEAD:godot"), desde_base=novos,
                sobreposicao=sorted(set(novos) & set(delta(BASE,QA))),
                desde_qa=delta(QA,"HEAD"), pendentes=sorted(diferentes - conciliados))


def capturas(pasta):
    quadros = {}
    log = (pasta/"tinturaria_feminino.log").read_text()
    exigir("TINTURA_OK feminino 4 " in log and "ERROR:" not in log, "Carreira incompleta")
    for linha in log.splitlines():
        if not linha.startswith("TEXTURAS_CABO "):
            continue
        _, nome, dados = linha.split(" ", 2)
        texturas = json.loads(dados)
        exigir(texturas and nome not in quadros, nome)
        imagens = {}
        for escala in [1, 2]:
            arquivo = f"{nome}_{escala}x.png"
            im = (pasta/"tinturaria_feminino"/arquivo).read_bytes()
            exigir(im.startswith(b"\x89PNG\r\n\x1a\n") and int.from_bytes(im[16:20],"big")==576*escala
                   and int.from_bytes(im[20:24],"big")==270*escala, arquivo)
            imagens[arquivo] = sha(im)
        quadros[nome] = dict(texturas=texturas, imagens=imagens)
    exigir(quadros.keys()==FOTOS, "Capturas ausentes")
    return quadros


def resolver(z, recurso):
    exigir(recurso.startswith("res://art/") and ".." not in recurso, recurso)
    caminho = "assets/"+recurso.removeprefix("res://")
    imp = caminho+".import"
    destinos = re.findall(rb'(?m)^path(?:\.[^=]+)?="res://([^"]+)"', z.read(imp))
    exigir(destinos, "Sem remapeamento "+imp)
    saida = {}
    for d in destinos:
        nome = "assets/"+d.decode()
        exigir(nome.startswith("assets/.godot/imported/") and nome.endswith(".ctex"), nome)
        dados = z.read(nome)
        exigir(dados.startswith(b"GST2"), "Textura inválida "+nome)
        saida[nome] = sha(dados)
    return saida


def medir(apk, recursos):
    with ZipFile(apk) as z:
        nomes = z.namelist()
        exigir(len(nomes)==len(set(nomes)), "Caminhos duplicados")
        exigir({p.split("/")[1] for p in nomes if p.startswith("lib/") and p.endswith(".so")}=={"arm64-v8a"}
               and "lib/arm64-v8a/libgodot_android.so" in nomes, "ABI")
        proibidos = ("obsidian/", "piloto_cabo", "plana.png", "obliqua.png", "piloto_1x.png", "piloto_2x.png")
        exigir(not any(t in n.lower() for n in nomes for t in proibidos), "Piloto externo no pacote")
        layout = z.read("assets/data/farm_layout.json")
        exigir("tinturaria" in json.loads(layout)["salas"], "Sala ausente")
        scripts = []
        for stem in (["sim/kanto"] if recursos else []) + ["sim/tinturaria","world/tinturaria_view","world/world_view","ui/menu_jogo","main"]:
            opcoes = ["assets/scripts/"+stem+suf for suf in [".gd",".gdc",".gde"]]
            scripts.append(next(n for n in opcoes if n in nomes and z.getinfo(n).file_size))
        resumo = dict(bytes=apk.stat().st_size, sha256=sha(apk.read_bytes()), layout=sha(layout),
                       scripts=scripts, texturas={r:resolver(z,r) for r in recursos},
                       kanto=[n for n in nomes if "kanto" in n.lower()])
        return resumo, {n:sha(z.read(n)) for n in nomes if n.startswith("assets/") and not n.endswith("/")}


def main():
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument("--arte", required=True)
    cli.add_argument("--cena", type=Path, required=True)
    cli.add_argument("--anterior", type=Path, required=True)
    cli.add_argument("--apk", type=Path, required=True)
    cli.add_argument("--saida", type=Path, required=True)
    a = cli.parse_args()
    origem = fontes(a.arte)
    quadros = capturas(a.cena)
    ativos = sorted({r for q in quadros.values() for r in q["texturas"]})
    fontes_png = sorted(p for p in origem["desde_base"] if p.endswith(".png"))
    todos = ["res://"+p.removeprefix("godot/") for p in fontes_png]
    exigir(len(todos)==25, "Inventário da integração mudou")
    anterior, antes = medir(a.anterior, [])
    exigir(anterior["sha256"]==REFERENCIA and anterior["bytes"]==40946735, "APK de referência incorreto")
    novo, depois = medir(a.apk, sorted(set(ativos) | set(todos)))
    exigir(novo["layout"]==sha((RAIZ/"godot/data/farm_layout.json").read_bytes()), "Mapa divergente")
    mudancas = sorted(n for n in antes.keys() | depois.keys() if antes.get(n)!=depois.get(n))
    ctex = {dest for r in todos for dest in novo["texturas"][r]}
    exigir(len(ctex)==25 and not ctex.intersection(antes), "CTEX ausente ou já existente")
    exigir(not anterior["kanto"] and novo["kanto"], "Kanto")
    exigir(any("retrato_kanto" in r for r in quadros["kanto5"]["texturas"]), "Retrato")
    exigir(any("fachada_casad_tinturaria_cabo_empena" in r for r in quadros["fachada"]["texturas"]), "Fachada")
    exigir(any("interior_tinturaria_cabo" in r for r in quadros["fase5"]["texturas"]), "Interior")
    visiveis = {dest for r in set(todos) & set(ativos) for dest in novo["texturas"][r]}
    with ZipFile(a.apk) as z:
        existentes = set(antes.values())
        novos_em_cena = {n for n in visiveis if depois[n] not in existentes}
        bytes_cena = sum(z.getinfo(n).compress_size for n in novos_em_cena)
        novo["fora_das_capturas"] = sorted(set(todos) - set(ativos))
        novo["bytes_ctex_em_cena"] = bytes_cena
        print(f"::notice title=Texturas observadas::{len(novos_em_cena)}/25 CTEX novos em cena, {bytes_cena} bytes ZIP. Fora das capturas: {novo['fora_das_capturas']}")
        extras = {r for r in todos if r.endswith(("/mostruario_tinturaria_cabo.png","/sementeira_tinturaria_cabo.png"))}
        exigir(len(extras)==2 and extras <= set(ativos), "Mostruário ou sementeira ausente em cena")
        acrescimo = sum(z.getinfo(n).compress_size for r in extras for n in novo["texturas"][r])
        piloto = sum(z.getinfo(n).compress_size for n in ctex) - acrescimo
        novo["lotes_zip"] = {"primeiras_23": piloto, "mostruario_sementeira": acrescimo}
        print(f"::notice title=Lotes do Cabo::23 CTEX {piloto} bytes, duas peças {acrescimo} bytes")
    delta = novo["bytes"]-anterior["bytes"]
    a.saida.write_text(json.dumps(dict(fontes=origem, quadros=quadros, anterior=anterior, atual=novo,
                                      delta_bytes=delta, caminhos_alterados=mudancas), indent=2, ensure_ascii=False))
    print(f"::notice title=Comparação ARM64::{novo['bytes']} bytes, delta {delta:+}, {len(mudancas)} diferenças em assets/, {len(ativos)} texturas em cena. SHA-256 {novo['sha256']}")
    print("::notice title=Recursos do Cabo::"+", ".join(ativos))
    exigir(not origem["pendentes"], "Mudanças artísticas a conciliar: "+str(origem["pendentes"]))
    if not origem["desde_qa"]:
        exigir(not [n for n in mudancas if n.endswith(".ctex") or n.startswith("assets/art/")],
               "Mudança de arte sem alteração da fonte")


if __name__=="__main__":
    main()
