"""Triagem local, somente leitura. Nunca aprova arte ou chama o PixelLab."""
import argparse
import json
from html import escape
from pathlib import Path

from PIL import Image

from pl_metodo import perfil

ROOT = Path(__file__).resolve().parents[1]
SPRITES = ROOT / "godot/art/sprites"
MADURO = SPRITES / "cultura_tomate_3.png"
ATORES = ("fazendeira_b", "fazendeiro_b")
ACOES = ("walk", "hoe_v2", "water_v2", "harvest_v2", "chop_v2", "mine_v2", "scythe_v2")
DIRECOES = ("south", "west", "north", "east")


def planta(im):
    """Coordenadas inteiras com origem no centro inferior do recorte opaco."""
    if max(im.size) > 128:
        raise ValueError("canvas maior que 128 px")
    rgba = im.convert("RGBA")
    opacos = {(x, y): (r, g, b) for y in range(im.height) for x in range(im.width)
              for r, g, b, a in [rgba.getpixel((x, y))] if a > 25}
    if not opacos:
        raise ValueError("imagem vazia")
    xs, ys = zip(*opacos)
    w, h = max(xs) - min(xs) + 1, max(ys) - min(ys) + 1
    origem, fundo = min(xs) + w // 2, max(ys)
    forma = {(x - origem, y - fundo): cor for (x, y), cor in opacos.items()}
    base = [x for x, y in forma if y == 0]
    # Ignora o solo e caule na base. Uma flor ou folha quente pode dar falso positivo.
    vermelhos = sum(y <= -5 and r > 1.3 * g and r > 1.2 * b
                    for (_, y), (r, g, b) in forma.items())
    return w, h, set(forma), sum(base) / len(base), vermelhos


def triagem(amostra):
    with Image.open(MADURO) as ref:
        _, _, original, centro, _ = planta(ref)
    w, h, mascara, base, vermelhos = planta(amostra)
    iou = len(mascara & original) / len(mascara | original)
    alertas = []
    if not (17 <= w <= 20 and 18 <= h <= 22):
        alertas.append("porte")
    if abs(base - centro) > 1:
        alertas.append("base")
    if iou < 0.65:
        alertas.append("silhueta")
    if vermelhos:
        alertas.append("possível fruto")
    return dict(largura=w, altura=h, iou=round(iou, 3), deslocamento_base=base - centro,
                pixels_vermelhos=vermelhos, alertas=alertas)


def quadros():
    assets = json.loads((ROOT / "godot/art/MANIFEST.json").read_text(encoding="utf-8"))["assets"]
    atores = json.loads((ROOT / "godot/data/catalogo_animacoes.json").read_text(encoding="utf-8"))["atores"]
    for acao in ("idle", *ACOES):
        for direcao in sorted(atores[ATORES[0]]["idle"]) if acao == "idle" else DIRECOES:
            for nome in ATORES:
                ator = atores[nome]
                ids = ([ator["idle"][direcao]] if acao == "idle"
                       else ator["clips"][acao]["direcoes"][direcao])
                linha = []
                for chave in ids:
                    path = ROOT / assets[chave]["file"]
                    with Image.open(path) as im:
                        p = perfil(im)
                    if not p:
                        raise ValueError(f"quadro vazio {chave}")
                    linha.append((path, p))
                yield acao, direcao, nome, linha


def painel():
    """HTML local sem rede. As imagens originais são apenas referenciadas."""
    yield """<!doctype html><html lang="pt-BR"><meta charset="utf-8"><title>MM23 • Rigs</title>
<style>body{background:#243442;color:white;font:14px sans-serif}
img{image-rendering:pixelated;display:block;margin:auto}
figure{display:inline-block;text-align:center;margin:4px;font:12px monospace}
input:checked ~ section img{width:128px;height:auto}
h2{border-top:1px solid #abc;padding-top:12px}</style>
<h1>Rigs • MM23</h1><p>Quadro, largura × altura útil, última linha opaca e porcentagem
de borda preta. A ferramenta pode ocupar a última linha. Confira os pés em cena.</p>
<input type="checkbox" id="zoom"><label for="zoom">Ampliar para 128 px na tela</label>"""
    for acao, direcao, nome, linha in quadros():
        if nome == ATORES[0]:
            yield f"<h2>{escape(acao)} • {escape(direcao)}</h2>"
        yield f"<section><strong>{nome}</strong><br>"
        for i, (path, p) in enumerate(linha):
            yield (f'<figure><img src="{escape(path.as_uri())}" alt="{escape(path.stem)}">'
                   f'<figcaption>#{i:02d} {p["largura"]}×{p["altura"]}<br>'
                   f'y{p["pe_y"]} {p["borda_preta"]:.0%}</figcaption></figure>')
        yield "</section>"
    yield "</html>"


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    grupo = parser.add_mutually_exclusive_group()
    grupo.add_argument("--painel", action="store_true", help="HTML local em stdout")
    grupo.add_argument("--tomate", type=Path, help="PNG adulto sem frutos")
    args = parser.parse_args()
    if args.tomate:
        with Image.open(args.tomate) as im:
            resultado = triagem(im)
        print(json.dumps(resultado, ensure_ascii=False))
        return int(bool(resultado["alertas"]))
    if args.painel:
        for item in painel():
            print(item)
        return 0
    for acao, direcao, nome, linha in quadros():
        faixas = []
        for campo in ("largura", "altura", "pe_y", "borda_preta"):
            valores = [p[campo] for _, p in linha]
            faixas.append(f"{campo}={min(valores)}..{max(valores)}")
        print(acao, direcao, nome, len(linha), *faixas)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
