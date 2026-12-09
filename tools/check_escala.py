"""Teste automatico da REGUA DE ESCALA (godot/data/regua_escala.json): toda arte listada precisa estar na faixa da sua classe; todo sprite/ui do manifesto
precisa ter classe (ativo sem classe = defeito: ninguem integra arte sem medir). Sai 1 com qualquer violacao. python tools/check_escala.py"""
import json, sys
from pathlib import Path
from PIL import Image
ROOT = Path(__file__).resolve().parents[1]
R = json.loads((ROOT / "godot/data/regua_escala.json").read_text())
man = json.loads((ROOT / "godot/art/MANIFEST.json").read_text())["assets"]
erros = []
for k, cls in R["ativos"].items():
    if k not in man:
        erros.append(f"{k}: na regua mas ausente do manifesto"); continue
    im = Image.open(ROOT / man[k]["file"]).convert("RGBA"); bb = im.getbbox()
    w, h = (bb[2] - bb[0], bb[3] - bb[1]) if bb else (0, 0)
    c = R["classes"][cls]
    ok = c["h"][0] <= h <= c["h"][1] and c["w"][0] <= w <= c["w"][1]
    print(("OK   " if ok else "FORA ") + f"{k:28s} {w:3d}x{h:3d} classe {cls} h{c['h']} w{c['w']}")
    if not ok:
        erros.append(f"{k}: {w}x{h} fora da classe {cls} (h {c['h']}, w {c['w']})")
for grupo in R.get("regras", {}).get("crescimento_monotonico", []) and [R["regras"]["crescimento_monotonico"]]:
    areas = []
    for k in grupo:
        bb = Image.open(ROOT / man[k]["file"]).convert("RGBA").getbbox(); areas.append((bb[2] - bb[0]) * (bb[3] - bb[1]))
    if any(b <= a for a, b in zip(areas, areas[1:])):
        erros.append(f"estagios de crescimento nao crescem: areas {areas}")
    print("estagios (areas):", areas)
for k in man:
    if k.startswith(("sprites/", "ui/")) and k not in R["ativos"] and man[k].get("status") != "rejeitado":   # rejeitado nao entra no jogo
        erros.append(f"{k}: sem classe na regua de escala")
# ---- quadros de personagens/NPCs/animais: altura util dos pixels opacos de TODOS os quadros (parado, caminhada, acao) contra a classe e contra a protagonista
def caixa(path):
    im = Image.open(path).convert("RGBA"); a = im.getchannel("A").point(lambda v: 255 if v > 8 else 0)
    bb = a.getbbox()
    return (bb[2] - bb[0], bb[3] - bb[1], im.size[1] - bb[3]) if bb else (0, 0, 0)    # w, h, folga abaixo dos pes
QR = R["regras"]["quadros"]
medianas = {}
for raiz in ("characters", "animals"):
    base = ROOT / "godot/art" / raiz
    if not base.exists():
        continue
    for d in sorted(x for x in base.iterdir() if x.is_dir()):
        cls = R["personagens"].get(d.name)
        if cls is None:
            erros.append(f"{raiz}/{d.name}: personagem/NPC/animal sem classe em regua_escala.json (personagens)"); continue
        c = R["classes"][cls]
        loco, grupos = [], {}
        for f in sorted(d.rglob("*.png")):
            w, h, folga = caixa(f)
            acao = f.parent.name.startswith("anim_") and not f.parent.name.startswith("anim_walk")
            faixa = QR["acao_h"] if acao else [c["h"][0] - QR["locomocao_h_margem"], c["h"][1] + QR["locomocao_h_margem"]]
            if not (faixa[0] <= h <= faixa[1]) or not (c["w"][0] <= w <= c["w"][1] + (14 if acao else 0)):
                erros.append(f"{raiz}/{d.name}/{f.relative_to(d)}: {w}x{h} fora da faixa (h {faixa}, w {c['w']}) - altura util, nao o PNG")
            if not acao:
                loco.append(h)
                grupos.setdefault(f.parent.name + "/" + f.stem.split("_")[0], []).append(folga)
        if loco:
            medianas[d.name] = sorted(loco)[len(loco) // 2]
            lim_var = c.get("variacao_h", QR["variacao_altura_locomocao_max"])      # quadrupede: a altura projetada muda legitimamente entre vistas (N/S x lado); a classe declara o limite
            if max(loco) - min(loco) > lim_var:
                erros.append(f"{raiz}/{d.name}: altura util varia {min(loco)}-{max(loco)} entre quadros parado/caminhada (max {lim_var})")
        for g, v in grupos.items():
            if max(v) - min(v) > QR["variacao_pe_max"]:
                erros.append(f"{raiz}/{d.name}/{g}: pes oscilam {max(v) - min(v)} px entre quadros (max {QR['variacao_pe_max']}): posicao dos pes inconsistente")
        print(f"quadros {raiz}/{d.name:14s} classe {cls:16s} {len(list(d.rglob('*.png')))} PNGs, altura util parado/caminhada {min(loco) if loco else '-'}-{max(loco) if loco else '-'}")
ref = medianas.get("fazendeira_b")
if ref:
    for n, m in medianas.items():
        if abs(m - ref) > QR["mediana_parado_vs_protagonista_px"] and R["personagens"][n] in ("protagonista", "morador_adulto"):
            erros.append(f"{n}: altura util mediana {m} px difere da protagonista ({ref} px) em mais de {QR['mediana_parado_vs_protagonista_px']} px")
print("ESCALA_OK" if not erros else f"ESCALA_FALHA {len(erros)}")
for e in erros: print("DEFEITO", e)
sys.exit(1 if erros else 0)
