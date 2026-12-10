"""MM17-INT | Extrai COMPONENTES independentes de godot/art/sprites/interior_casa_d.png (padrao visual definitivo escolhido pelo Yan),
SEM gerar nada (custo 0) e SEM alterar o original: so recorte por coordenadas fixas + remocao do fundo por preenchimento a partir da borda,
barrado pelo contorno escuro (nao escala, nao recolore, nao espelha, nao redesenha). Pecas montadas (rosto, portas) = colagem de recortes.
Saida: godot/art/sprites/kit_casad_*.png e mov_casad_*.png (status candidato; procedencia = ledger A_interior_casa_d).
python tools/extrair_casa_d.py [--preview DIR]"""
import hashlib, json, sys
from collections import deque
from pathlib import Path
from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
SRC = ROOT / "godot/art/sprites/interior_casa_d.png"
SHA_ESPERADO = "64bc2b94b449d0502f5dcc1d21575128d8c117ab874e7c3057045ee62ac717f1"
LED_ID = "A_interior_casa_d"
PASSOS_ANEL = 1
BARREIRA_LUMA = 52     # contorno seletivo da arte: luma abaixo disso e fronteira (nunca atravessada pelo preenchimento do fundo)

# nome -> (x, y, w, h) em px da arte 256x192. Moveis/objetos com contorno proprio (fundo removido por preenchimento a partir da borda do retangulo).
MOVEIS = {
    "cama": (21, 38, 71, 58), "mesa_lampada": (19, 95, 31, 66), "banqueta_a": (53, 121, 20, 21), "banqueta_b": (53, 141, 20, 22),
    "barril_agua": (165, 55, 22, 26), "lareira": (188, 50, 36, 41), "prateleira_potes": (170, 10, 54, 25),
    "bancada_pedra": (205, 128, 32, 38), "janela": (108, 13, 41, 37), "quadro": (44, 13, 31, 27),
}
LADOS = {}
# pecas do kit (32x32 ou 32x16): recortes planos de regioes limpas (ver docs)
KIT = {
    "pisoA": ("recorte", (112, 112, 32, 32)),
    "pisoB": ("recorte", (172, 98, 32, 32)),
}


def luma(p):
    return 0.299 * p[0] + 0.587 * p[1] + 0.114 * p[2]


def sem_fundo(im, box, lados="LRBT"):
    """Fundo = regiao conexa (4-viz) a partir da borda do retangulo, barrada pelo contorno escuro DILATADO em 1 px (fecha frestas de 1 px do
    contorno); o anel de 1 px que a dilatacao protegeu e devolvido ao fundo em UM passo (nao vaza para dentro). Depois so a maior componente
    (8-viz) fica: some risco de rachadura do piso/sombra vizinha. Nenhum pixel e alterado, so tornado transparente."""
    x, y, w, h = box
    c = im.crop((x, y, x + w, y + h)).convert("RGBA")
    px = c.load()
    escuro = [[luma(px[xx, yy]) < BARREIRA_LUMA for xx in range(w)] for yy in range(h)]
    N8 = [(dx, dy) for dx in (-1, 0, 1) for dy in (-1, 0, 1) if dx or dy]
    barr = [[escuro[yy][xx] or any(0 <= xx + dx < w and 0 <= yy + dy < h and escuro[yy + dy][xx + dx] for dx, dy in N8) for xx in range(w)] for yy in range(h)]
    vis = [[False] * w for _ in range(h)]
    fila = deque()
    if "T" in lados: fila.extend((xx, 0) for xx in range(w))
    if "B" in lados: fila.extend((xx, h - 1) for xx in range(w))
    if "L" in lados: fila.extend((0, yy) for yy in range(h))
    if "R" in lados: fila.extend((w - 1, yy) for yy in range(h))
    while fila:
        xx, yy = fila.popleft()
        if not (0 <= xx < w and 0 <= yy < h) or vis[yy][xx]:
            continue
        if barr[yy][xx] and not escuro[yy][xx] and False:
            continue
        if barr[yy][xx]:
            continue
        vis[yy][xx] = True
        for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            fila.append((xx + dx, yy + dy))
    # um passo: celulas claras do anel de dilatacao coladas ao fundo (8-viz) voltam ao fundo
    for _passo in range(PASSOS_ANEL):
        novos = []
        for yy in range(h):
            for xx in range(w):
                if not vis[yy][xx] and not escuro[yy][xx] and any(0 <= xx + dx < w and 0 <= yy + dy < h and vis[yy + dy][xx + dx] for dx, dy in N8):
                    novos.append((xx, yy))
        for xx, yy in novos:
            vis[yy][xx] = True
    # fundo = transparente; maior componente 8-viz do que sobrou
    frente = {(xx, yy) for yy in range(h) for xx in range(w) if not vis[yy][xx]}
    melhor, resto = set(), set(frente)
    while resto:
        ini = next(iter(resto)); comp = {ini}; f = [ini]; resto.discard(ini)
        while f:
            a, b = f.pop()
            for dx, dy in N8:
                q = (a + dx, b + dy)
                if q in resto:
                    resto.discard(q); comp.add(q); f.append(q)
        if len(comp) > len(melhor):
            melhor = comp
    for _ in range(3):      # rebarbas: pixel claro de 1 px de espessura preso so por 1 vizinho (4-viz) e removido
        rebarba = [(a, b) for (a, b) in melhor if luma(px[a, b]) >= BARREIRA_LUMA and sum(((a + dx, b + dy) in melhor) for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1))) <= 1]
        melhor -= set(rebarba)
    # linhas soltas (rachadura/sombra do piso coladas ao contorno): so ficam pixels que pertencem a algum bloco 2x2 totalmente opaco
    # (o contorno legitimo de 1 px sempre tem vizinho de preenchimento ao lado; uma linha avulsa nao)
    solido = {(a, b) for (a, b) in melhor if any(all((a + i, b + j) in melhor for i in (0, 1) for j in (0, 1)) or
                                                  all((a + i + di, b + j + dj) in melhor for i in (0, 1) for j in (0, 1)) for di in (-1, 0) for dj in (-1, 0))}
    melhor, resto = set(), set(solido)
    while resto:
        ini = next(iter(resto)); comp = {ini}; f = [ini]; resto.discard(ini)
        while f:
            a, b = f.pop()
            for dx, dy in N8:
                q = (a + dx, b + dy)
                if q in resto:
                    resto.discard(q); comp.add(q); f.append(q)
        if len(comp) > len(melhor):
            melhor = comp
    for yy in range(h):
        for xx in range(w):
            if (xx, yy) not in melhor:
                px[xx, yy] = (0, 0, 0, 0)
    bb = c.getchannel("A").getbbox()
    return c.crop(bb), (x + bb[0], y + bb[1])


def main():
    im = Image.open(SRC).convert("RGBA")
    assert hashlib.sha256(SRC.read_bytes()).hexdigest() == SHA_ESPERADO, "interior_casa_d.png foi alterado: abortar"
    prev = Path(sys.argv[sys.argv.index("--preview") + 1]) if "--preview" in sys.argv else None
    if prev:
        prev.mkdir(parents=True, exist_ok=True)
    saidas = {}
    for nome, box in MOVEIS.items():
        c, pos = sem_fundo(im, box, LADOS.get(nome, "LRBT"))
        saidas[f"mov_casad_{nome}"] = (c, f"recorte {box} do interior_casa_d (fundo removido a partir da borda, barrado pelo contorno); origem util em {pos}")
    for nome, (tipo, box) in KIT.items():
        x, y, w, h = box
        saidas[f"kit_casad_{nome}"] = (im.crop((x, y, x + w, y + h)), f"recorte plano {box} do interior_casa_d")
    # rosto 32x32 = viga do topo (8 px) + reboco (13 px; duas fatias de 16 px de regioes limpas) + rodape de madeira (11 px)
    rosto = Image.new("RGBA", (32, 32), (0, 0, 0, 0))
    rosto.paste(im.crop((104, 0, 136, 8)), (0, 0))
    rosto.paste(im.crop((26, 8, 42, 21)), (0, 8))
    rosto.paste(im.crop((75, 8, 91, 21)), (16, 8))
    rosto.paste(im.crop((108, 53, 140, 64)), (0, 21))
    saidas["kit_casad_rosto"] = (rosto, "montagem de recortes: viga (104,0,32,8) + reboco (26,8,16,13)+(75,8,16,13) + rodape (108,53,32,11)")
    # porta interna = viga-padieira (8 px) + faixa de sombra do reboco (3 px); o resto fica transparente (o piso do comodo vizinho aparece)
    porta = Image.new("RGBA", (32, 32), (0, 0, 0, 0))
    porta.paste(im.crop((104, 0, 136, 8)), (0, 0))
    porta.paste(im.crop((104, 8, 136, 11)), (0, 8))
    saidas["kit_casad_porta"] = (porta, "montagem de recortes: viga-padieira (104,0,32,8) + sombra (104,8,32,3); vao transparente")
    # lateral 32x32 (paredes de empena/divisoria vistas de lado): duas colunas de 16 px com a viga vertical e reboco ao redor
    lat = Image.new("RGBA", (32, 32), (0, 0, 0, 0))
    lat.paste(im.crop((89, 16, 105, 48)), (0, 0))
    lat.paste(im.crop((150, 16, 166, 48)), (16, 0))
    saidas["kit_casad_lateral"] = (lat, "montagem de recortes: viga vertical esquerda (89,16,16,32) + direita (150,16,16,32)")
    saidas["kit_casad_soleira"] = (im.crop((112, 176, 144, 192)), "recorte plano (112,176,32,16): capacho de entrada")
    for nome, (c, _) in saidas.items():
        if prev:
            c.resize((c.width * 6, c.height * 6), Image.NEAREST).save(prev / f"{nome}.png")
    return saidas


def gravar(saidas):
    led = {e["id"]: e for e in json.loads((ROOT / "ledger/pixellab_ledger.json").read_text())["entries"]}
    man_p = ROOT / "godot/art/MANIFEST.json"
    man = json.loads(man_p.read_text())
    for nome, (c, nota) in saidas.items():
        p = ROOT / f"godot/art/sprites/{nome}.png"
        c.save(p)
        man["assets"][f"sprites/{nome}"] = {
            "file": str(p.relative_to(ROOT)), "w": c.width, "h": c.height, "sha256": hashlib.sha256(p.read_bytes()).hexdigest(),
            "pixellab_job": led[LED_ID]["job_id"], "ledger_id": LED_ID, "cost": 0.0,
            "source": f"{nota}; custo registrado na origem (A_interior_casa_d); tools/extrair_casa_d.py",
            "status": "candidato",
            "note": "MM17-INT padrao definitivo: componente extraido do interior_casa_d (acabamento escolhido pelo Yan) para o motor modular; recorte/montagem sem escalar, recolorir ou espelhar; original intacto. NAO aprovado: aceite visual e do Yan."}
    man_p.write_text(json.dumps(man, indent=1, ensure_ascii=False) + "\n")
    # regua de escala: toda peca candidata precisa de classe (gate check_escala); classes de kit/movel ja existem em regua_escala.json
    reg_p = ROOT / "godot/data/regua_escala.json"
    reg = json.loads(reg_p.read_text())
    reg["classes"].setdefault("kit_padieira", {"h": [8, 32], "w": [32, 32], "exemplo": "viga-padieira de porta interna (32x11); CANDIDATA"})
    for nome in saidas:
        reg["ativos"][f"sprites/{nome}"] = ("interior_movel" if nome.startswith("mov_") else "kit_soleira" if nome.endswith("_soleira")
                                           else "kit_padieira" if nome.endswith("_porta") else "kit_modulo_32")
    reg_p.write_text(json.dumps(reg, indent=1, ensure_ascii=False) + "\n")
    print("gravados", len(saidas))


if __name__ == "__main__":
    out = main()
    if "--gravar" in sys.argv:
        gravar(out)
