"""Mede os quadros originais no limiar de Apoio.linha. Nenhuma edição de arte."""
import json
from pathlib import Path
from PIL import Image
from pl_metodo import perfil

ROOT = Path(__file__).resolve().parents[1]


def medir(path):
    with Image.open(path) as im:
        acabamento = perfil(im)
        alfa = im.convert("RGBA").getchannel("A").point(lambda a: 255 if a > 25 else 0)
    caixa = alfa.getbbox()
    if not caixa:
        raise ValueError(f"quadro vazio: {path}")
    x, y, fim, base = caixa
    pes = [i for i in range(x, fim) if alfa.getpixel((i, base-1))]
    return dict(w=fim-x, h=base-y, area=alfa.histogram()[255], base=base,
                apoio_x=[pes[0], pes[-1]], contato=len(pes),
                cores=acabamento["cores"], borda_preta=acabamento["borda_preta"])


def auditar():
    assets = json.loads((ROOT / "godot/art/MANIFEST.json").read_text())["assets"]
    classes = json.loads((ROOT / "godot/data/regua_escala.json").read_text())["classes"]
    dados = {}
    bloqueados = {a["sha256"] for k, a in assets.items() if k.endswith("_mm34")}
    if len(bloqueados) != 16:
        raise ValueError("lote MM34 fechado, confira os originais")
    for k, a in assets.items():
        if a["sha256"] in bloqueados and (a.get("status") != "rejeitado" or
                                          not a["file"].startswith("art_rejeitados/")):
            raise ValueError(f"{k} contém um piloto incompatível da MM34")
    for k, a in sorted(assets.items()):
        zebu = k.startswith("animals/zebu_f1/")
        ave = k == "sprites/galinha_b"
        rig = k.startswith(("characters/", "candidatos/ria_mm29/", "candidatos/soa_mm31/"))
        corpo = rig and ("/anim_walk/" in k or "/Idle_rotations_" in k)
        if not (ave or zebu or k.endswith("_mm34") or corpo):
            continue
        m = medir(ROOT / a["file"])
        if ave or zebu:
            classe = classes["galinha" if ave else "bovino_zebu"]
            for eixo in ("w", "h"):
                lo, hi = classe[eixo]
                if not lo <= m[eixo] <= hi:
                    raise ValueError(f"{k} fora da régua: {m}")
        dados[k] = m
    for familia in ["animals/zebu_f1", "candidatos/ria_mm29", "candidatos/soa_mm31"]:
        for lado in ("east", "west", "north", "south"):
            for i in range(8):
                if f"{familia}/anim_walk/{lado}_{i:02}" not in dados:
                    raise ValueError(f"{familia} sem passo {lado} {i}")
    if "sprites/galinha_b" not in dados:
        raise ValueError("galinha ausente")
    return dados


if __name__ == "__main__":
    print(json.dumps(auditar(), ensure_ascii=False, indent=1))
