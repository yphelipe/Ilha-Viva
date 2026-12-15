"""Cruza os seis recibos com instâncias em quadro e recursos no pacote assinado."""
import json
import sys
from pathlib import Path
from zipfile import ZipFile
from auditar_fibras import resolver, medir, comparar, sha

BASE = "0330bfa64af29422d5e1861fce5225896a27cfa44a82ad1d73e8e90626db984a"
PECAS = {"sala": ("banco", "carta", "vigia"), "galpao": ("boias", "remendo", "abrigo")}


def conferir(pasta, avatar):
    log = (pasta / (avatar+".log")).read_text()
    assert "PESCADORES_OK "+avatar+" 45" in log and "ERROR:" not in log
    vistas = {}
    for linha in log.splitlines():
        if linha.startswith("PESCADORES_VISTA "):
            _, nome, dados = linha.split(" ", 2)
            vistas[nome] = json.loads(dados)
            for n in (1, 2):
                assert (pasta/avatar/f"{nome}_{n}x.png").stat().st_size > 0
    assert {"via_93","fala_0","fala_5","sala","galpao"} <= vistas.keys()
    man = json.loads(Path("godot/art/MANIFEST.json").read_text())["assets"]
    extrato = json.loads(Path("ledger/pixellab_ledger.json").read_text())
    pedidos = [e for e in extrato["entries"] if e["id"].endswith("_pescadores")]
    assert len(pedidos) == len({e["job_id"] for e in pedidos}) == 6
    atuais = "PISO_EM_CENA teo piso " in log
    fontes = {}
    saldo = 726.6
    for e in pedidos:
        assert e["status"] == "settled" and e["actual"] == e["estimate"] == 1
        assert saldo == round(e["balance_before"],3)
        saldo = round(saldo-e["actual"],3)
        assert saldo == round(e["balance_after"],3)
        nome = e["id"].removeprefix("H3_")
        cena, = [k for k,v in PECAS.items() if nome.removesuffix("_pescadores") in v]
        a = man["sprites/"+nome]
        p = Path(a["file"])
        assert a["ledger_id"] == e["id"] and sha(p) == a["sha256"]
        assert a["pixellab_job"] == e["job_id"] and a["status"] != "rejeitado"
        res = "res://"+p.relative_to("godot").as_posix()
        if not atuais: assert res in vistas[cena]
        fontes[res] = dict(job=e["job_id"],sha256=a["sha256"],cena=cena)
    assert len({f["sha256"] for f in fontes.values()}) == 6
    if atuais:
        from auditar_oficios import em_cena
        fontes = em_cena(man, vistas, {"teo":10, "remendos":8})
        assert len({f["sha256"] for f in fontes.values()}) == 18
        assert all(res in vistas["sala" if "/oficio_teo_" in res else "galpao"] for res in fontes)
    return dict(avatar=avatar, saldo=saldo, debito=6, fontes=fontes)

def apk(rel, arquivo, base):
    anterior, novo = medir(base), medir(arquivo)
    assert anterior["sha256"] == BASE
    delta = comparar(anterior,novo)
    hashes = set()
    zipado = 0
    with ZipFile(arquivo) as z:
        layout=json.loads(z.read("assets/data/farm_layout.json"))
        assert all(k in layout["salas"] for k in ["trancado","secagem","tinturaria","teo","remendos"])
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
    print(f"::notice title=Pescadores::{len(hashes)} CTEX, {zipado} bytes ZIP. "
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
    print("PESCADORES_TEXTURAS_OK", avatar, len(rel["fontes"]), rel["saldo"])
