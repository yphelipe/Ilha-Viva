"""Reconcilia débitos, fontes, instâncias em tela e texturas importadas no APK."""
import hashlib
import json
import sys
from pathlib import Path
from zipfile import ZipFile

from auditar_tinturaria_apk import resolver
from meta_expansao_mm50 import medir, comparar

BASE = "8c9c2ba4db7307701a76dbdabccd3fa7cf333bd347dc9fce0533d7bc78031f36"


def sha(p):
    return hashlib.sha256(p.read_bytes()).hexdigest()


def conferir(pasta, avatar):
    log = (pasta / (avatar+".log")).read_text()
    assert "FIBRAS_OK "+avatar+" 4 3" in log and "ERROR:" not in log
    vistas = {}
    for linha in log.splitlines():
        if linha.startswith("FIBRAS_VISTA "):
            _, nome, dados = linha.split(" ", 2)
            vistas[nome] = json.loads(dados)
            for n in (1, 2):
                p = pasta/avatar/f"{nome}_{n}x.png"
                assert p.is_file() and p.stat().st_size > 0
    man = json.loads(Path("godot/art/MANIFEST.json").read_text())["assets"]
    extrato = json.loads(Path("ledger/pixellab_ledger.json").read_text())
    pedidos = [e for e in extrato["entries"] if "enseada_fibras" in e["id"]]
    assert len(pedidos) == len({e["job_id"] for e in pedidos}) == 21
    atuais = "PISO_EM_CENA trancado piso " in log
    substituidos = {"bancada","faixa","molho","saleta","tendal","ventilado"}
    locais = {p for grupo in vistas.values() for p in grupo if "/r92_" in p}
    if locais:
        assert atuais
        substituidos.update({"galpao","alpendre","veneziana","trancaria","cobertura","cessia","palhoca"})
    fontes = {}
    originais = set()
    saldo = 747.6
    for e in pedidos:
        assert e["status"] == "settled" and e["actual"] == e["estimate"]
        assert saldo == round(e["balance_before"],3)
        saldo = round(saldo-e["actual"],3)
        assert saldo == round(e["balance_after"],3)
        arquivos = [a for a in man.values() if a.get("ledger_id") == e["id"]]
        assert arquivos
        for a in arquivos:
            p = Path(a["file"])
            assert sha(p) == a["sha256"] and a["pixellab_job"] == e["job_id"]
            if not a["file"].startswith("godot/art/"):
                continue
            assert a["status"] != "rejeitado" and p.suffix == ".png"
            res = "res://"+p.relative_to("godot").as_posix()
            originais.add(a["sha256"])
            if atuais and p.stem.removesuffix("_enseada_fibras") in substituidos:
                continue
            cenas = [k for k,v in vistas.items() if res in v]
            assert cenas, res
            fontes[res] = dict(job=e["job_id"],sha256=a["sha256"],cenas=cenas)
    assert len(originais) == 26
    if locais:
        desenhos = json.loads(Path("ledger/arte_local.json").read_text())["assets"]
        esperados = {f"res://art/{k}.png" for k in desenhos if k.startswith(
            ("sprites/r92_trancado_", "sprites/r92_secagem_")) or k in {"sprites/r92_varanda_bako","sprites/r92_brisa"}}
        assert locais == esperados and len(locais)==18 and len(fontes)==13
        for res in sorted(locais):
            k=res.removeprefix("res://art/").removesuffix(".png")
            reg=desenhos[k]
            assert sha(Path(man[k]["file"]))==man[k]["sha256"]==reg["sha256"]
            fontes[res]=dict(geracao=reg["geracao"],sha256=reg["sha256"],
                             cenas=[k for k,v in vistas.items() if res in v])
    elif atuais:
        from auditar_oficios import em_cena
        assert len(fontes) == 20
        fontes.update(em_cena(man, vistas, {"trancado":8, "secagem":7}))
    assert set(fontes)=={p for grupo in vistas.values() for p in grupo}
    assert len(fontes)==len({f["sha256"] for f in fontes.values()})==(31 if locais else 35 if atuais else 26)
    return dict(avatar=avatar, saldo=saldo, debito=round(747.6-saldo,3), pedidos=len(pedidos),fontes=fontes)


def apk(rel, arquivo, base):
    anterior, novo = medir(base), medir(arquivo)
    assert anterior["sha256"] == BASE
    delta = comparar(anterior,novo)
    hashes = set()
    zipado = 0
    with ZipFile(arquivo) as z:
        layout=json.loads(z.read("assets/data/farm_layout.json"))
        assert all(k in layout["salas"] for k in ["trancado","secagem","tinturaria"])
        destinos=layout["mundo"]["destinos"]
        assert {"mangue","salina","cume","colmeias","apiario","orquideas","cura","terreiro_cura"}<=destinos.keys()
        assert len(destinos.keys()-{"padaria","moinho","mangue","salina","cume","colmeias","apiario","orquideas","cura","terreiro_cura","estufim","entreposto"})==38
        assert len(destinos)==50
        assert destinos["padaria"]==[58,28] and destinos["moinho"]==[75,8]
        for res, item in rel["fontes"].items():
            item["ctex"]=resolver(z,res)
            for nome,h in item["ctex"].items():
                assert h not in hashes and h==sha(Path("godot")/nome.removeprefix("assets/")), nome
                hashes.add(h)
                zipado+=z.getinfo(nome).compress_size
    print(f"::notice title=Enseada das Fibras::{len(hashes)} CTEX, {zipado} bytes ZIP. "
          f"APK {anterior['bytes']} -> {novo['bytes']}, delta {delta['delta_apk']}, "
          f"úteis {delta['delta_util']}, SHA-256 {novo['sha256']}")
    rel.update(zip_ctex=zipado,delta=delta)


if __name__ == "__main__":
    pasta = Path(sys.argv[1])
    avatar = sys.argv[2]
    rel = conferir(pasta,avatar)
    if len(sys.argv)>3:
        apk(rel,Path(sys.argv[3]),Path(sys.argv[4]))
    (pasta/f"{avatar}-texturas.json").write_text(json.dumps(rel,indent=2,ensure_ascii=False)+"\n")
    print("FIBRAS_TEXTURAS_OK", avatar, len(rel["fontes"]), rel["saldo"])
