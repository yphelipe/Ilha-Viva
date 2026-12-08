"""Normaliza as chaves dos tiles de um tileset PixelLab para a convencao do projeto: 'l' = terreno BASE (o mais verde: grama), 'u' = terreno ESPECIAL.
A API nao e estavel quanto a qual dos dois rotulos (lower/upper) fica com a 1a descricao -> decidimos por conteudo (cor media de llll vs uuuu), nunca por rotulo.
python tools/norm_tileset.py <pasta>   (idempotente; atualiza o manifesto)"""
import json, os, sys
from pathlib import Path
from PIL import Image
ROOT = Path(__file__).resolve().parents[1]

def verdura(p: Path) -> float:
    im = Image.open(p).convert("RGB"); px = list(im.get_flattened_data() if hasattr(im, "get_flattened_data") else im.getdata()); n = len(px)
    r = sum(a for a, b, c in px) / n; g = sum(b for a, b, c in px) / n; b_ = sum(c for a, b, c in px) / n
    return g - max(r, b_)

def normalizar(d: Path) -> str:
    a, b = verdura(d / "llll.png"), verdura(d / "uuuu.png")
    if a >= b:
        return "ok"
    sw = lambda k: k.translate(str.maketrans("lu", "ul"))
    names = [p.stem for p in d.glob("????.png")]
    for k in names:
        os.rename(d / f"{k}.png", d / f"{k}.png.x")
    for k in names:
        os.rename(d / f"{k}.png.x", d / f"{sw(k)}.png")
    mp = ROOT / "godot/art/MANIFEST.json"
    if mp.exists():
        m = json.loads(mp.read_text()); A = m["assets"]; novo = {}
        pre = f"terrain/{d.name}/"
        for k, v in A.items():
            if k.startswith(pre):
                nk = pre + sw(k[len(pre):]); v = dict(v); v["file"] = str((d.resolve() / f"{sw(k[len(pre):])}.png").relative_to(ROOT)); novo[nk] = v
            else:
                novo[k] = v
        m["assets"] = novo; mp.write_text(json.dumps(m, indent=1))
    return "trocado"

if __name__ == "__main__":
    for arg in sys.argv[1:]:
        print(arg, normalizar(Path(arg)))
