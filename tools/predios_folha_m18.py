"""Issue #3: folha de todas as fachadas/estados lado a lado com o heroi (36 px), na MESMA escala do jogo (2x nearest so para leitura).
  python tools/predios_folha_m18.py <saida.png> [rotulo]
Le as artes efetivamente usadas: construcoes por estado (godot/art_pixellab/construcoes) e povoado/abrigo/poco (godot/data/world_art/x_*.png)."""
import sys, glob, os
from pathlib import Path
from PIL import Image, ImageDraw
ROOT = Path(__file__).resolve().parents[1]
H = 36
Z = 2

def hero():
    im = Image.open(ROOT / "godot/art_pixellab/hero/base_masc_a/south.png").convert("RGBA")
    bb = im.getchannel("A").getbbox()
    im = im.crop(bb)
    k = H / im.height
    return im.resize((max(1, round(im.width * k)), H), Image.NEAREST)

def entradas():
    out = []
    for cid in ("casa", "celeiro", "galinheiro", "deposito"):
        for p in sorted((ROOT / "godot/art_pixellab/construcoes" / cid).glob("*.png")):
            if p.stem.endswith(("_a", "_b", "_c")) or p.stem.startswith("base") or p.stem == "original":
                continue
            out.append((f"{cid}:{p.stem}", p))
    for n in ("comercio_helena", "casa_vizinha", "oficina_tobias", "mercado_comunitario", "abrigo_pasto", "poco_pedra"):
        p = ROOT / "godot/data/world_art" / f"x_{n}.png"
        if p.exists():
            out.append((n, p))
    return out

def main():
    saida = Path(sys.argv[1]); rot = sys.argv[2] if len(sys.argv) > 2 else ""
    es = entradas(); hh = hero()
    col_w = 520; lin_h = 330; ncol = 4
    nlin = (len(es) + ncol - 1) // ncol
    sheet = Image.new("RGBA", (ncol * col_w, nlin * lin_h + 24), (120, 150, 90, 255))
    d = ImageDraw.Draw(sheet)
    d.text((6, 4), f"Issue #3 - fachadas na escala do jogo (heroi = {H} px, ampliado {Z}x) {rot}", fill=(0, 0, 0, 255))
    for i, (nome, p) in enumerate(es):
        im = Image.open(p).convert("RGBA"); bb = im.getchannel("A").getbbox(); im = im.crop(bb)
        x0 = (i % ncol) * col_w + 8; y0 = 24 + (i // ncol) * lin_h
        big = im.resize((im.width * Z, im.height * Z), Image.NEAREST)
        yb = y0 + lin_h - 22
        sheet.alpha_composite(big, (x0, yb - big.height))
        hb = hh.resize((hh.width * Z, hh.height * Z), Image.NEAREST)
        sheet.alpha_composite(hb, (x0 + big.width + 4 if x0 + big.width + hb.width + 8 < (i % ncol + 1) * col_w else x0, yb - hb.height))
        d.text((x0, yb + 4), f"{nome}  {im.width}x{im.height}  ({im.width / H:.1f}H x {im.height / H:.1f}H)", fill=(0, 0, 0, 255))
    saida.parent.mkdir(parents=True, exist_ok=True)
    sheet.convert("RGB").save(saida)
    print("salvo", saida, len(es), "entradas")

if __name__ == "__main__":
    main()
