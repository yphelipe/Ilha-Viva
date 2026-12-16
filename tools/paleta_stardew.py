"""Paleta MEDIDA nas 83 capturas de referencia de Stardew Valley que o Yan forneceu (ZIP na Biblioteca de arquivos).
Uso: somente MEDICAO de cores (HEX por material, sombra/base/luz + acentos). Nenhum pixel das capturas vai ao gerador nem ao jogo (PASTAS_PROIBIDAS segue valendo):
os valores HEX orientam descricoes de prompt da PixelLab e a conferencia das nossas artes.
Metodo
  1. so cenario: HUD (relogio, barra de ferramentas, energia), texto, caixas de dialogo, bordas, fundo preto/branco e sprites soltos ficam FORA das caixas de amostra;
  2. cada amostra e uma CAIXA (fracoes da imagem) marcada por inspecao visual sobre uma grade sobreposta (ver *_caixas.png); materiais ambiguos por matiz (solo x madeira x telha)
     so sao medidos dentro de caixas; folhagem, agua e neve tambem por regra HSV na cena inteira recortada sem HUD;
  3. por material e contexto (exterior/interior x dia, entardecer, noite, outono, inverno): sombra = mediana dos pixels P5-P25 de luminancia (OKLab L), base = P40-P60, luz = P80-P97;
     acentos = cores de alto croma, afastadas de sombra/base/luz, fora de 'mais frequentes': agrupadas em 5 bits/canal, >= 0,25 % dos pixels do material.
Saidas: Obsidian/paleta_stardew_medida.json, Obsidian/producao/paleta_stardew/prancha_paleta.png e *_caixas.png (auditoria das caixas).
  python tools/paleta_stardew.py [<pasta das imagens>]
"""
import colorsys, json, os, sys
from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parents[1]
PASTA = Path(sys.argv[1]) if len(sys.argv) > 1 else Path("/tmp/zipref/imagens stardew")
ARQ = sorted(os.listdir(PASTA))

# indice -> (tipo, estacao, luz). tipo: ext/int. Imagens fora desta tabela (sprites de personagem, retratos, menus, mapas-resumo, anuncios) NAO sao amostradas.
CENAS = {2: ("ext", "primavera_verao", "dia"), 6: ("ext", "primavera", "dia"), 82: ("ext", "outono", "dia"), 62: ("ext", "primavera_verao", "entardecer"),
         17: ("ext", "primavera_verao", "dia"), 15: ("ext", "verao", "dia"), 69: ("ext", "primavera_verao", "dia"), 76: ("ext", "primavera", "dia"),
         9: ("ext", "verao", "dia"), 30: ("ext", "primavera_verao", "dia"), 35: ("ext", "verao", "dia"), 45: ("ext", "primavera", "dia"), 49: ("ext", "primavera", "dia"),
         61: ("ext", "primavera_verao", "dia"), 63: ("ext", "primavera_verao", "dia"), 64: ("ext", "primavera", "dia"), 68: ("ext", "primavera_verao", "dia"),
         71: ("ext", "primavera_verao", "dia"), 75: ("ext", "outono", "dia"), 11: ("ext", "primavera_verao", "noite"), 21: ("ext", "outono", "noite"),
         73: ("ext", "primavera_verao", "noite"), 26: ("ext", "primavera_verao", "noite"), 55: ("ext", "inverno", "dia"),
         31: ("int", "-", "dia"), 40: ("int", "-", "dia"), 28: ("int", "-", "dia"), 37: ("int", "-", "noite")}
# recorte livre de HUD/texto (x0,y0,x1,y1 em fracao) para a regra da cena inteira (folhagem, agua)
HUD_PADRAO = (0.02, 0.14, 0.78, 0.80)   # imagens com relogio no canto e barra de ferramentas: so a faixa central-esquerda
CENA_UTIL = {9: HUD_PADRAO, 30: (0, 0, 1, 0.9), 35: HUD_PADRAO, 45: (0, 0, 1, 1), 49: (0, 0, 1, 1), 61: (0, 0, 1, 1), 63: HUD_PADRAO, 64: HUD_PADRAO, 68: HUD_PADRAO, 71: (0, 0, 1, 1),
             75: HUD_PADRAO, 11: (0, 0, 1, 1), 21: (0, 0, 1, 1), 73: (0, 0.1, 1, 1), 26: HUD_PADRAO, 55: (0, 0, 1, 1), 2: (0, 0, 1, 1), 6: (0, 0, 1, 1), 82: (0, 0, 0.5, 0.45), 62: (0, 0, 0.8, 0.8), 17: (0, 0.0, 0.8, 0.8), 15: (0, 0.0, 0.8, 0.8), 69: (0, 0, 0.82, 0.82), 76: (0, 0, 0.93, 0.95),
             31: (0, 0, 1, 1), 40: (0, 0, 1, 1), 28: (0, 0, 1, 1), 37: (0, 0, 1, 1)}
# (indice, material, caixa fracao, nota). Marcadas por inspecao visual sobre a grade.
CAIXAS = [
 (2, "solo_terra", (0.20, 0.44, 0.38, 0.57), "terreno seco dourado do terreiro"),
 (2, "solo_arado", (0.53, 0.82, 0.78, 0.88), "terra arada escura entre fileiras"),
 (2, "telha", (0.63, 0.10, 0.75, 0.25), "telhado vermelho da casa"),
 (2, "telha", (0.29, 0.10, 0.38, 0.22), "telhado de tijolo do galpao"),
 (2, "grama", (0.84, 0.10, 0.89, 0.28), "gramado claro ao sol"),
 (6, "telha", (0.25, 0.02, 0.36, 0.14), "telhado vermelho"),
 (6, "parede_madeira", (0.27, 0.15, 0.38, 0.22), "tabuas verde-escuras da parede"),
 (6, "piso_tijolo", (0.40, 0.68, 0.55, 0.76), "varanda de tijolo rosado"),
 (6, "tecido_flor_acento", (0.07, 0.72, 0.17, 0.90), "canteiro magenta e rosa"),
 (6, "telha", (0.80, 0.12, 0.97, 0.20), "casinha de cachorro"),
 (82, "telha", (0.78, 0.28, 0.90, 0.40), "empena vermelha"),
 (82, "pedra", (0.78, 0.03, 0.85, 0.20), "chamine de pedra"),
 (82, "parede_madeira", (0.74, 0.40, 0.81, 0.62), "tabuado vertical dourado"),
 (82, "piso_madeira", (0.24, 0.80, 0.50, 0.88), "deck da varanda"),
 (82, "lenha", (0.22, 0.52, 0.45, 0.72), "pilha de lenha"),
 (82, "folhagem_outono", (0.03, 0.15, 0.22, 0.50), "copa de outono"),
 (62, "agua", (0.45, 0.0, 0.70, 0.2), "lago fundo ao entardecer"),
 (62, "agua", (0.52, 0.55, 0.62, 0.70), "cachoeira"),
 (62, "barranco", (0.05, 0.55, 0.35, 0.85), "barranco de rocha e terra"),
 (62, "grama", (0.05, 0.35, 0.30, 0.50), "campo ao entardecer"),
 (17, "barranco_musgo", (0.15, 0.22, 0.45, 0.33), "paredao coberto de musgo"),
 (17, "solo_terra", (0.15, 0.72, 0.35, 0.85), "trilha de seixos"),
 (15, "solo_terra", (0.20, 0.45, 0.40, 0.60), "terra seca"),
 (69, "agua", (0.15, 0.45, 0.35, 0.75), "lago claro"),
 (69, "solo_terra", (0.02, 0.30, 0.10, 0.60), "areia da margem"),
 (69, "madeira", (0.43, 0.10, 0.52, 0.45), "pier"),
 (76, "asfalto", (0.15, 0.22, 0.27, 0.34), "asfalto da estrada"),
 (76, "solo_terra", (0.43, 0.70, 0.50, 0.90), "trilha de terra"),
 (76, "folhagem_acento", (0.05, 0.12, 0.15, 0.25), "cerejeira"),
 (31, "piso_ceramico", (0.30, 0.37, 0.38, 0.48), "ladrilho terracota"),
 (31, "tecido_sofa", (0.28, 0.60, 0.36, 0.72), "sofa verde"),
 (31, "movel_madeira", (0.08, 0.26, 0.20, 0.34), "estante escura"),
 (31, "parede_tijolo", (0.07, 0.12, 0.20, 0.17), "tijolo claro"),
 (40, "piso_madeira", (0.38, 0.28, 0.50, 0.40), "tabuas do assoalho"),
 (40, "tecido_tapete", (0.12, 0.50, 0.17, 0.62), "tapete verde"),
 (40, "movel_madeira", (0.58, 0.37, 0.68, 0.46), "sofa marrom"),
 (40, "parede_papel", (0.53, 0.01, 0.86, 0.06), "papel verde-xadrez"),
 (28, "piso_ceramico", (0.50, 0.45, 0.58, 0.60), "tijolo laranja"),
 (28, "parede_papel", (0.50, 0.07, 0.80, 0.15), "papel vermelho-escuro"),
 (37, "piso_ceramico", (0.14, 0.42, 0.30, 0.54), "piso azul-petroleo a noite"),
 (37, "tecido_sofa", (0.48, 0.56, 0.62, 0.64), "sofa verde a noite"),
 (37, "parede_papel", (0.10, 0.04, 0.55, 0.12), "parede verde-agua a noite"),
]


def oklab(rgb):
    c = rgb / 255.0
    c = np.where(c <= 0.04045, c / 12.92, ((c + 0.055) / 1.055) ** 2.4)
    l = 0.4122214708 * c[:, 0] + 0.5363325363 * c[:, 1] + 0.0514459929 * c[:, 2]
    m = 0.2119034982 * c[:, 0] + 0.6806995451 * c[:, 1] + 0.1073969566 * c[:, 2]
    s = 0.0883024619 * c[:, 0] + 0.2817188376 * c[:, 1] + 0.6299787005 * c[:, 2]
    l, m, s = np.cbrt(l), np.cbrt(m), np.cbrt(s)
    return np.stack([0.2104542553 * l + 0.7936177850 * m - 0.0040720468 * s, 1.9779984951 * l - 2.4285922050 * m + 0.4505937099 * s, 0.0259040371 * l + 0.7827717662 * m - 0.8086757660 * s], 1)


def hexc(c):
    return "#%02x%02x%02x" % tuple(int(round(v)) for v in c)


def pixels(i, caixa):
    im = Image.open(PASTA / ARQ[i]).convert("RGB"); w, h = im.size
    x0, y0, x1, y1 = caixa
    a = np.array(im.crop((int(x0 * w), int(y0 * h), int(x1 * w), int(y1 * h)))).reshape(-1, 3).astype(float)
    hsv = np.array([colorsys.rgb_to_hsv(*(p / 255.0)) for p in a[:: max(1, len(a) // 20000)]]) if False else None
    mx, mn = a.max(1), a.min(1)
    ok = (mx > 22) & ~((mn > 245))          # fora: preto de moldura e branco de fundo
    return a[ok]


def regra_cena(i, tipo):
    """Folhagem / agua / neve por regra HSV na cena util (sem HUD)."""
    im = Image.open(PASTA / ARQ[i]).convert("RGB"); w, h = im.size
    x0, y0, x1, y1 = CENA_UTIL[i]
    a = np.array(im.crop((int(x0 * w), int(y0 * h), int(x1 * w), int(y1 * h)))).reshape(-1, 3).astype(float) / 255.0
    mx, mn = a.max(1), a.min(1); d = mx - mn + 1e-9
    r, g, b = a[:, 0], a[:, 1], a[:, 2]
    hh = np.where(mx == r, ((g - b) / d) % 6, np.where(mx == g, (b - r) / d + 2, (r - g) / d + 4)) / 6.0
    s = d / (mx + 1e-9)
    ok = mx > 0.10
    fol = ok & (hh > 0.19) & (hh < 0.45) & (s > 0.28)
    agua = ok & (hh > 0.50) & (hh < 0.64) & (s > 0.35)
    neve = ok & (s < 0.22) & (mx > 0.72)
    if tipo == "int":
        return {}
    r = {"folhagem": a[fol] * 255, "agua": a[agua] * 255}
    if i == 55:
        r["neve"] = a[neve] * 255
    return r


def faixas(px):
    L = oklab(px)[:, 0]
    q = np.quantile(L, [0.05, 0.25, 0.40, 0.60, 0.80, 0.97])
    def med(lo, hi):
        sel = px[(L >= lo) & (L <= hi)]
        return np.median(sel, 0) if len(sel) else np.median(px, 0)
    return {"sombra": hexc(med(q[0], q[1])), "base": hexc(med(q[2], q[3])), "luz": hexc(med(q[4], q[5]))}


def acentos(px, ref_hex, n=3):
    lab = oklab(px); chroma = np.hypot(lab[:, 1], lab[:, 2])
    refs = oklab(np.array([[int(h[i:i + 2], 16) for i in (1, 3, 5)] for h in ref_hex], float))
    alto = chroma >= np.quantile(chroma, 0.90)
    cand = px[alto]; cl = lab[alto]
    longe = np.min(np.linalg.norm(cl[:, None, :] - refs[None], axis=2), 1) > 0.10
    cand = cand[longe]
    if len(cand) == 0:
        return []
    q = (cand // 8).astype(int)
    chaves, cont = np.unique(q, axis=0, return_counts=True)
    ordem = np.argsort(-cont)
    out = []
    for k in ordem:
        if cont[k] < max(3, 0.0025 * len(px)):
            break
        sel = cand[(q == chaves[k]).all(1)]
        hx = hexc(np.median(sel, 0))
        if all(np.linalg.norm(oklab(np.array([[int(hx[j:j + 2], 16) for j in (1, 3, 5)]], float)) - oklab(np.array([[int(o[j:j + 2], 16) for j in (1, 3, 5)]], float))) > 0.06 for o in out):
            out.append(hx)
        if len(out) >= n:
            break
    return out


NAO_CENARIO = {0: "sprite de estufa isolado", 3: "folha de sprites de personagem (mod)", 20: "diagrama de upgrades", 27: "folha de sprites", 36: "retratos e sprites",
               47: "folha de animais", 53: "anuncio com faixa de texto", 59: "evento com faixa de anuncio", 60: "menu de personagem", 66: "anuncio", 77: "folha de sprites",
               78: "retrato ampliado"}
MAPA_RESUMO = {1, 4, 7, 10, 13, 19, 22, 25, 32, 34, 43, 50, 74, 12, 18, 33, 38, 39, 41, 48, 52, 54, 56, 81, 23, 24, 14, 29}
OUTROS_PENDENTES = {5: "exterior modificado (jardim)", 8: "exterior modificado (bosque)", 16: "exterior outono/estufa - caixas por material pendentes", 42: "mina (caverna)",
                    44: "exterior com marcacao vermelha sobreposta", 46: "exterior - caixas pendentes", 51: "fazenda no outono - caixas pendentes", 57: "menu de habilidades sobre a cena",
                    58: "interior noturno do bar - caixas pendentes", 65: "estacao de trem", 67: "centro comunitario interior - caixas pendentes", 70: "praia", 72: "dialogo sobre a cena",
                    79: "dialogo sobre a cena", 80: "visao isometrica de mod", 82: "(amostrada)"}


def escrever_md(saida):
    L = ["# Paleta medida nas referencias (Stardew Valley) | 16/12/2026", "",
         "Diretriz permanente de Yan. Medicao por `tools/paleta_stardew.py`; dados completos em `paleta_stardew_medida.json`; prancha em `producao/paleta_stardew/prancha_paleta.png`; caixas de auditoria (recortes das referencias com as caixas marcadas) ficam so no ambiente local, nao versionadas, para nao carregar pixels de terceiros no repositorio: `python3 tools/paleta_stardew.py` as regera.", "",
         "**Uso:** orientar as artes originais PixelLab (HEX nas descricoes), conferir as artes existentes (`tools/auditar_paleta_jogo.py`) e os proximos lotes. Nenhum pixel de Stardew vai ao gerador nem ao jogo, nenhum filtro global.", "",
         "## Metodo e limites", "- Fonte: ZIP `imagens stardew` com 83 imagens (Biblioteca de arquivos de Yan), extraido em pasta temporaria.",
         "- HUD, relogio, barra de ferramentas, energia, textos, dialogos, bordas, fundo preto/branco: fora das amostras (caixas marcadas a olho sobre grade; recorte util por imagem).",
         "- Por material: **sombra** = mediana P5-P25, **base** = P40-P60, **luz** = P80-P97 da luminancia OKLab; **acentos** = cores de alto croma afastadas das tres faixas (>= 0,25 % dos pixels), nao as mais frequentes.",
         "- Folhagem, agua e neve: regra de matiz (HSV) na cena util. Solo, madeira, telha, pedra, piso, parede, tecido, movel: dentro de caixas marcadas por inspecao visual (o agente marcou; Yan pode revisar nas imagens de caixas).",
         "- **Lacunas honestas:** so %d das 83 imagens foram amostradas; as demais sao sprites, retratos, menus, anuncios, mapas-resumo em escala reduzida ou ainda sem caixas por material (lista abaixo). Estacoes: sem amostra de primavera pura de interior, inverno so neve (sem telhas/solo de inverno), noite sem materiais de madeira/telha. Nada foi inventado para cobrir essas lacunas." % len(CENAS), "",
         "## Paleta (HEX)", "", "| Material | Contexto | Sombra | Base | Luz | Acentos | Pixels | Imagens de origem |", "|---|---|---|---|---|---|---|---|"]
    for l in saida:
        ctx = f"{l['tipo']} {l['estacao']} {l['luz']}".replace(" - ", " ")
        L.append(f"| {l['material']} | {ctx} | `{l['sombra']}` | `{l['base']}` | `{l['luz']}` | {' '.join('`'+a+'`' for a in l['acentos']) or '-'} | {l['pixels']} | {', '.join(sorted({f['imagem'] for f in l['fontes']}))} |")
    L += ["", "## Ruidos conhecidos (nao usar sem revisar)",
          "- `piso_ceramico int #5986af` (sombra/base azul-marinho `#030641`/`#02046d`): a caixa pegou fundo do recorte; descartar ate remarcar.",
          "- `solo_terra` com sombra verde (`#62a427`, `#44881d`): caixas pegaram grama na borda; valem luz/base dourada, nao a sombra.",
          "- `parede_tijolo` acentos roxo/azul (`#4c236a`, `#125d93`): objetos de prateleira, nao parede.",
          "- `neve` base `#c7e7e9` / luz `#c9fbfb` e sombra mais clara que a base por saturacao de cena de inverno; usar so como faixa clara.",
          "- `lenha`, `folhagem_outono`, `parede_madeira ext outono`, `piso_madeira ext outono`, `pedra`, `telha outono` vem de UMA imagem (`images.png`): cobertura minima, tratar como amostra unica.",
          "- Percentis medem imagem JPEG reduzida (artefatos de compressao); a paleta e orientacao de matiz/valor, nao tabela exata de pixels.", ""]
    L += ["", "## Catalogo das 83 imagens", "", "| # | Arquivo | Estado |", "|---|---|---|"]
    for i, f in enumerate(ARQ):
        if i in CENAS: est = "amostrada: %s %s %s" % CENAS[i]
        elif i in NAO_CENARIO: est = "fora: " + NAO_CENARIO[i]
        elif i in MAPA_RESUMO: est = "pendente: mapa-resumo/interior em escala reduzida (caixas por material ainda nao marcadas)"
        elif i in OUTROS_PENDENTES: est = "pendente: " + OUTROS_PENDENTES[i]
        else: est = "pendente: nao classificada"
        L.append(f"| {i} | {f} | {est} |")
    (ROOT / "Obsidian/PALETA_STARDEW_MEDIDA.md").write_text("\n".join(L) + "\n")


def main():
    grupos = {}   # (material, tipo, estacao, luz) -> lista de arrays + fontes
    for i, mat, caixa, nota in CAIXAS:
        tipo, est, luz = CENAS[i]
        px = pixels(i, caixa)
        g = grupos.setdefault((mat, tipo, est if tipo == "ext" else "-", luz), {"px": [], "fontes": []})
        g["px"].append(px); g["fontes"].append({"imagem": ARQ[i], "indice": i, "caixa": caixa, "nota": nota, "pixels": int(len(px))})
    for i, (tipo, est, luz) in CENAS.items():
        for mat, px in regra_cena(i, tipo).items():
            if len(px) < 500:
                continue
            g = grupos.setdefault((mat, tipo, est if tipo == "ext" else "-", luz), {"px": [], "fontes": []})
            g["px"].append(px); g["fontes"].append({"imagem": ARQ[i], "indice": i, "regra": "HSV na cena util sem HUD", "pixels": int(len(px))})
    saida = []
    for (mat, tipo, est, luz), g in sorted(grupos.items()):
        px = np.concatenate(g["px"])
        if len(px) < 300:
            continue
        f = faixas(px)
        saida.append({"material": mat, "tipo": tipo, "estacao": est, "luz": luz, **f, "acentos": acentos(px, [f["sombra"], f["base"], f["luz"]]), "pixels": int(len(px)), "fontes": g["fontes"]})
    out = ROOT / "Obsidian/paleta_stardew_medida.json"
    out.write_text(json.dumps({"versao": 1, "data": "16/12/2026", "metodo": __doc__, "total_imagens_catalogo": len(ARQ), "imagens_amostradas": sorted(ARQ[i] for i in CENAS),
                               "lacunas": "ver Obsidian/PALETA_STARDEW_MEDIDA.md", "paleta": saida}, ensure_ascii=False, indent=1))
    # caixas de auditoria
    pasta = ROOT / "Obsidian/producao/paleta_stardew"; pasta.mkdir(parents=True, exist_ok=True)
    for i in CENAS:
        im = Image.open(PASTA / ARQ[i]).convert("RGB"); w, h = im.size; s = max(1, 700 // w); im = im.resize((w * s, h * s), Image.NEAREST); d = ImageDraw.Draw(im)
        x0, y0, x1, y1 = CENA_UTIL[i]; d.rectangle([x0 * im.width, y0 * im.height, x1 * im.width - 1, y1 * im.height - 1], outline=(255, 255, 0))
        for j, mat, c, nota in CAIXAS:
            if j == i:
                d.rectangle([c[0] * im.width, c[1] * im.height, c[2] * im.width, c[3] * im.height], outline=(255, 0, 255), width=2); d.text((c[0] * im.width + 2, c[1] * im.height + 2), mat, fill=(255, 255, 255))
        im.save(pasta / f"caixas_{i:02d}.png")
    # prancha
    linhas = saida; W = 1500; lh = 40
    prancha = Image.new("RGB", (W, 40 + lh * len(linhas)), (24, 24, 28)); d = ImageDraw.Draw(prancha)
    d.text((8, 8), "Paleta medida nas capturas de referencia (Stardew) - sombra | base | luz | acentos  (HEX no JSON)", fill=(255, 255, 255))
    for k, l in enumerate(linhas):
        y = 36 + k * lh
        d.text((8, y + 12), f"{l['material']} / {l['tipo']} {l['estacao']} {l['luz']}", fill=(220, 220, 220))
        x = 330
        for nome in ("sombra", "base", "luz"):
            d.rectangle([x, y + 4, x + 70, y + 34], fill=l[nome]); d.text((x + 2, y + 36 - 12), l[nome], fill=(255, 255, 255)); x += 78
        x += 16
        for a in l["acentos"]:
            d.rectangle([x, y + 4, x + 50, y + 34], fill=a); d.text((x + 2, y + 24), a, fill=(255, 255, 255)); x += 58
        d.text((900, y + 12), " | ".join(sorted({f['imagem'] for f in l['fontes']}))[:90], fill=(160, 160, 170))
    prancha.save(pasta / "prancha_paleta.png")
    escrever_md(saida)
    print("PALETA_STARDEW", len(saida), "grupos", sum(l["pixels"] for l in saida), "pixels")


if __name__ == "__main__":
    main()
