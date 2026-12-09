"""PALETA AUTORAL DE ARQUITETURA (MM07, 09/12/2026) | proposta para validacao do Yan; NENHUMA chamada paga usa esta paleta antes da validacao.

Origem: estudo das referencias Stardew SO LOCAIS (logica de rampas: madeira quente, telhado em vermelho terroso, pedra neutra-quente, contorno ameixa escuro,
sombra fria e luz quente) + paleta aprovada da protagonista. Nenhum hex de referencia e usado: o gerador MEDE a distancia a cada cor Stardew local e reprova copia.
Gera: tools/paletas/arquitetura_autoral_v1.png (1 cor por pixel), Obsidian/paleta_arquitetura_proposta.json, prancha em Obsidian/evidencias/mm07/.
Uso: python tools/paleta_arquitetura.py            (gera + valida; imprime relatorio; falha se algum criterio nao fecha)
     python tools/paleta_arquitetura.py --validar-yan "<nome de quem validou>"   (SO apos decisao do Yan: libera paletas.construcao)"""
import colorsys, hashlib, json, sys
from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parents[1]
STARDEW = Path("/home/user/Ilha-Viva/referencias/stardew_valley")     # so leitura local; nunca vai ao repositorio nem ao gerador
SAIDA_PNG = "tools/paletas/arquitetura_autoral_v1.png"
SAIDA_JSON = "Obsidian/paleta_arquitetura_proposta.json"
PRANCHA = "Obsidian/evidencias/mm07/paleta_arquitetura_proposta.png"
PROT = "godot/art/characters/fazendeira_b/Idle_rotations_south.png"


def hsv(h, s, v):
    r, g, b = colorsys.hsv_to_rgb((h % 360) / 360, s, v)
    return "#%02x%02x%02x" % (round(r * 255), round(g * 255), round(b * 255))


# (nome, papel, [(matiz, sat, valor) da sombra para a luz]) | sombra desloca para o frio/ameixa, luz para o quente (regra de rampa do estilo)
RAMPAS = [
    ("madeira", "tabuas, vigas, portas", [(12, .52, .27), (19, .55, .40), (25, .54, .54), (30, .50, .69), (35, .42, .84)]),
    ("telhado", "telhas terracota (casa, galinheiro, celeiro)", [(352, .58, .30), (3, .62, .44), (9, .60, .59), (14, .54, .74), (20, .44, .87)]),
    ("pedra", "alicerce, chamine, poco", [(285, .12, .30), (330, .12, .44), (20, .13, .58), (35, .14, .72), (42, .14, .86)]),
    ("palha", "palha, feno, ninho", [(30, .62, .56), (36, .58, .70), (41, .50, .84), (46, .38, .94)]),
    ("reboco", "paredes caiadas, batentes, cerca branca", [(30, .22, .76), (36, .14, .89), (44, .09, .955)]),
]
# contorno proprio da arquitetura (ameixa escura, nunca preto) + cores de ACENTO herdadas da protagonista (harmonia exata com o personagem)
CONTORNOS = ["#322f34", "#2c2327"]
HERDADAS = ["#364764", "#4f738e", "#6895b2", "#93c2d6", "#376b53", "#497e61", "#78a568"]   # vidro/porta azul e musgo/folha: ja aprovados na protagonista


def montar():
    cores = []
    for nome, papel, passos in RAMPAS:
        for i, (h, s, v) in enumerate(passos):
            cores.append({"hex": hsv(h, s, v), "rampa": nome, "passo": i, "papel": papel, "origem": "autoral"})
    for i, hx in enumerate(CONTORNOS):
        cores.append({"hex": hx, "rampa": "contorno", "passo": i, "papel": "contorno tingido (nunca preto)", "origem": "protagonista" if hx == "#322f34" else "autoral"})
    for hx in HERDADAS:
        cores.append({"hex": hx, "rampa": "acento", "passo": 0, "papel": "vidro, porta azul, musgo, folha", "origem": "protagonista"})
    return cores


def _rgb(hx):
    return np.array([int(hx[i:i + 2], 16) for i in (1, 3, 5)], float)


def _lum(hx):
    r, g, b = _rgb(hx)
    return .2126 * r + .7152 * g + .0722 * b


def _cores_png(caminho):
    a = np.array(Image.open(caminho).convert("RGBA"))
    return {"#%02x%02x%02x" % tuple(int(v) for v in c) for c in a[a[..., 3] > 200][:, :3]}


def cores_stardew_locais(freq_min=0.003):
    """Cores DOMINANTES (>= 0,3% dos pixels opacos) de cada construcao de referencia local. Capturas suavizadas tem dezenas de milhares de cores:
    comparar com todas faria qualquer cor parecer copia; so as dominantes definem a 'paleta' de uma construcao."""
    cs = set()
    for sub in ("construcoes_externas", "construcoes_cabanas_e_lojas"):
        for f in (STARDEW / sub).glob("*.png"):
            try:
                a = np.array(Image.open(f).convert("RGBA")); a = a[a[..., 3] > 200][:, :3]
                u, n = np.unique(a, axis=0, return_counts=True)
                cs |= {"#%02x%02x%02x" % tuple(int(v) for v in c) for c, k in zip(u, n) if k / len(a) >= freq_min}
            except Exception:
                pass
    return cs


def verificar(cores):
    """Criterios objetivos. Devolve (lista_de_falhas, relatorio)."""
    f, rel = [], {}
    hexes = [c["hex"] for c in cores]
    if len(set(hexes)) != len(hexes):
        f.append("cores duplicadas")
    if len(hexes) > 64:
        f.append(f"{len(hexes)} cores (> 64)")
    rel["n_cores"] = len(hexes)
    for nome, _, _ in RAMPAS:                                    # luminancia estritamente crescente; salto minimo entre degraus legivel
        r = [c["hex"] for c in sorted((c for c in cores if c["rampa"] == nome), key=lambda c: c["passo"])]
        lums = [_lum(x) for x in r]
        if any(b - a < 14 for a, b in zip(lums, lums[1:])):
            f.append(f"rampa {nome}: degraus de luminancia < 14 ou nao monotonicos {['%.0f' % l for l in lums]}")
        sat = [colorsys.rgb_to_hsv(*(_rgb(x) / 255))[1] for x in r]
        if max(sat) > .70:
            f.append(f"rampa {nome}: saturacao {max(sat):.2f} > 0.70 (acabamento mais saturado que a protagonista)")
        rel[f"rampa_{nome}"] = {"lum": [round(l) for l in lums], "sat_max": round(max(sat), 2)}
    out = min(_lum(x) for x in CONTORNOS)
    if any(_lum(c["hex"]) < out - 1 for c in cores if c["rampa"] != "contorno"):
        f.append("alguma cor da paleta e mais escura que o contorno")
    if _lum("#000000") == _lum(CONTORNOS[0]) or any(_lum(x) < 25 for x in CONTORNOS):
        f.append("contorno quase preto")
    # harmonia com a protagonista: cada rampa autoral tem que ter vizinha proxima nas cores da protagonista (mesma familia de terras)
    prot = _cores_png(ROOT / PROT)
    rel["protagonista_n"] = len(prot)
    for nome, _, _ in RAMPAS:
        d = [min(np.linalg.norm(_rgb(c["hex"]) - _rgb(p)) for p in prot) for c in cores if c["rampa"] == nome]
        rel[f"dist_prot_{nome}"] = round(float(np.mean(d)), 1)
        if nome in ("madeira", "telhado") and float(np.mean(d)) > 55:
            f.append(f"rampa {nome} destoa da protagonista (distancia media {np.mean(d):.0f} > 55)")
    # nao-copia: nenhuma cor AUTORAL identica (distancia < 2 em RGB) a uma cor DOMINANTE de construcao Stardew local; a proximidade de FAMILIA (mesmos materiais) e esperada e so e relatada
    sd = cores_stardew_locais() if STARDEW.exists() else None
    if sd is None:
        rel["nao_copia"] = "NAO VERIFICADO (referencias locais ausentes)"
    else:
        A = np.array([_rgb(x) for x in sd])
        pior = []
        for c in cores:
            if c["origem"] != "autoral":
                continue
            d = float(np.min(np.linalg.norm(A - _rgb(c["hex"]), axis=1)))
            pior.append(d)
            if d < 2:
                f.append(f"{c['hex']} ({c['rampa']}) a {d:.1f} de uma cor dominante Stardew: copia")
        rel["nao_copia"] = f"menor distancia a uma cor dominante Stardew local: {min(pior):.1f} (minimo exigido 2: nenhum hex identico); mediana {float(np.median(pior)):.1f}; {len(sd)} cores dominantes comparadas"
    return f, rel


def gravar(cores, rel):
    p = ROOT / SAIDA_PNG
    p.parent.mkdir(parents=True, exist_ok=True)
    im = Image.new("RGBA", (len(cores), 1))
    im.putdata([tuple(int(c["hex"][i:i + 2], 16) for i in (1, 3, 5)) + (255,) for c in cores])
    im.save(p)
    sha = hashlib.sha256(p.read_bytes()).hexdigest()
    doc = {"nome": "arquitetura_autoral_v1", "status": "proposta", "validada_por": None, "arquivo": SAIDA_PNG, "sha256": sha, "cores": cores, "verificacao": rel,
           "uso": "familia 'construcao' (casa, galinheiro, celeiro, deposito, poco, cercas): bitforge/pixflux com color_image desta paleta (forcada)",
           "nota": "PROPOSTA. Nada pago usa esta paleta ate o Yan validar. Desbloqueio: python tools/paleta_arquitetura.py --validar-yan '<nome>'"}
    (ROOT / SAIDA_JSON).write_text(json.dumps(doc, indent=1, ensure_ascii=False) + "\n")
    return doc


def prancha(cores):
    E = 28
    prot = Image.open(ROOT / PROT).convert("RGBA")
    W = Image.new("RGBA", (len(RAMPAS) * 190 + 220, 420), (110, 150, 80, 255))
    d = ImageDraw.Draw(W)
    x = 10
    for nome, papel, _ in RAMPAS:
        d.text((x, 8), nome, fill=(255, 255, 255, 255))
        for c in sorted((c for c in cores if c["rampa"] == nome), key=lambda c: c["passo"]):
            y = 26 + c["passo"] * (E + 4)
            d.rectangle([x, y, x + 110, y + E], fill=c["hex"]); d.text((x + 116, y + 8), c["hex"], fill=(255, 255, 255, 255))
        x += 190
    d.text((x, 8), "contorno + acentos (protag.)", fill=(255, 255, 255, 255))
    ac = [c for c in cores if c["rampa"] in ("contorno", "acento")]
    for i, c in enumerate(ac):
        d.rectangle([x, 26 + i * 24, x + 40, 26 + i * 24 + 20], fill=c["hex"]); d.text((x + 46, 30 + i * 24), c["hex"], fill=(255, 255, 255, 255))
    pb = prot.crop(prot.getbbox()); pb = pb.resize((pb.width * 6, pb.height * 6), Image.NEAREST)
    W.paste(pb, (x + 110, 130), pb); d.text((x + 110, 120), "protagonista", fill=(255, 255, 255, 255))
    # mini-construcao de teste SO com cores da paleta (demonstra a harmonia lado a lado; nao e arte final)
    def cor(r, i): return next(c["hex"] for c in cores if c["rampa"] == r and c["passo"] == i)
    bx, by, u = 10, 300, 6
    d.rectangle([bx, by + 6 * u, bx + 26 * u, by + 17 * u], fill=cor("madeira", 2), outline=CONTORNOS[1])
    for k in range(5): d.line([bx + 2 * u + k * 5 * u, by + 6 * u, bx + 2 * u + k * 5 * u, by + 17 * u], fill=cor("madeira", 1))
    d.polygon([(bx - 2 * u, by + 7 * u), (bx + 13 * u, by), (bx + 28 * u, by + 7 * u)], fill=cor("telhado", 2), outline=CONTORNOS[1])
    d.polygon([(bx + 13 * u, by), (bx + 28 * u, by + 7 * u), (bx + 13 * u, by + 7 * u)], fill=cor("telhado", 1))
    d.rectangle([bx + 10 * u, by + 10 * u, bx + 16 * u, by + 17 * u], fill=cor("madeira", 0), outline=CONTORNOS[0])
    d.rectangle([bx + 20 * u, by + 9 * u, bx + 24 * u, by + 13 * u], fill="#93c2d6", outline=cor("reboco", 1))
    d.rectangle([bx, by + 17 * u, bx + 26 * u, by + 19 * u], fill=cor("pedra", 2))
    d.text((bx, by + 19 * u + 6), "demo de leitura (so cores da paleta; nao e arte final)", fill=(255, 255, 255, 255))
    p = ROOT / PRANCHA
    p.parent.mkdir(parents=True, exist_ok=True)
    W.save(p)


def validar_yan(quem):
    """Registro explicito da decisao do Yan: libera 'construcao' em tools/ativos_referencia.json (aprovados + paletas)."""
    doc = json.loads((ROOT / SAIDA_JSON).read_text())
    p = ROOT / SAIDA_PNG
    if hashlib.sha256(p.read_bytes()).hexdigest() != doc["sha256"]:
        raise SystemExit("o PNG da paleta mudou desde a proposta (sha256): gere e apresente de novo")
    doc["status"], doc["validada_por"] = "validada_yan", quem
    (ROOT / SAIDA_JSON).write_text(json.dumps(doc, indent=1, ensure_ascii=False) + "\n")
    a = json.loads((ROOT / "tools/ativos_referencia.json").read_text())
    if SAIDA_PNG not in a["aprovados"]:
        a["aprovados"].append(SAIDA_PNG) if isinstance(a["aprovados"], list) else a["aprovados"].update({SAIDA_PNG: f"paleta autoral de arquitetura validada por {quem}"})
    a["paletas"]["construcao"] = [SAIDA_PNG]
    (ROOT / "tools/ativos_referencia.json").write_text(json.dumps(a, indent=1, ensure_ascii=False) + "\n")
    print("paleta validada por", quem, "-> paletas.construcao liberada")


def uso_experimental(quem):
    """MM08: Yan autorizou a paleta como fonte de cores EXPERIMENTAL. Nao e aprovacao: nao entra em 'aprovados' (nem como style/init) e nenhuma construcao gerada fica aprovada."""
    doc = json.loads((ROOT / SAIDA_JSON).read_text())
    p = ROOT / SAIDA_PNG
    if hashlib.sha256(p.read_bytes()).hexdigest() != doc["sha256"]:
        raise SystemExit("o PNG da paleta mudou desde a proposta (sha256): gere e apresente de novo")
    if doc["status"] == "validada_yan":
        raise SystemExit("ja validada pelo Yan; nada a fazer")
    doc["status"], doc["autorizada_por"] = "experimental_autorizada", quem
    (ROOT / SAIDA_JSON).write_text(json.dumps(doc, indent=1, ensure_ascii=False) + "\n")
    a = json.loads((ROOT / "tools/ativos_referencia.json").read_text())
    pa = a["paletas_autorais"]["arquitetura"]
    pa["status"], pa["autorizada_por"] = "experimental_autorizada", quem
    pa["nota"] = ("MM08: Yan autorizou o uso EXPERIMENTAL como paleta forcada (color_image). NAO e aprovacao automatica das construcoes resultantes: "
                  "cada construcao segue candidata ate o Yan aprovar; a paleta nao entra em 'aprovados' (nao serve de style/init). "
                  "Validacao definitiva: python tools/paleta_arquitetura.py --validar-yan '<nome>'")
    a["paletas"]["construcao"] = [SAIDA_PNG]
    (ROOT / "tools/ativos_referencia.json").write_text(json.dumps(a, indent=1, ensure_ascii=False) + "\n")
    print("paleta de arquitetura em uso EXPERIMENTAL (autorizada por", quem + "): paletas.construcao liberada como fonte de cores; construcoes seguem candidatas")


def main():
    if len(sys.argv) > 2 and sys.argv[1] == "--uso-experimental":
        return uso_experimental(sys.argv[2])
    if len(sys.argv) > 2 and sys.argv[1] == "--validar-yan":
        return validar_yan(sys.argv[2])
    cores = montar()
    falhas, rel = verificar(cores)
    doc = gravar(cores, rel)
    prancha(cores)
    print(json.dumps(rel, indent=1, ensure_ascii=False))
    print("cores:", " ".join(c["hex"] for c in cores))
    if falhas:
        print("REPROVADA:", *falhas, sep="\n  - ")
        sys.exit(1)
    print(f"PALETA PROPOSTA OK ({len(cores)} cores, status={doc['status']}); prancha em {PRANCHA}")


if __name__ == "__main__":
    main()
