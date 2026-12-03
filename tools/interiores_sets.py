"""Interior M06: converte o layout em metros (godot/design/interiores_m06.json) para px de mundo pela geometria real do piso,
gera os sprites de mobília na escala (redução por caixa + paleta) e escreve godot/data/interior_layout.json
(sprite, posição, âncora, polígono de colisão por footprint, ponto de acordar, porta)."""
import json, shutil, sys
from pathlib import Path
from PIL import Image
sys.path.insert(0, str(Path(__file__).parent))
import pixellab_post as post

ROOT = Path(__file__).resolve().parents[1]
DATA = ROOT / "godot/data"
ART = ROOT / "godot/art_pixellab/furniture"


def sprite_item(rid, it, k):
    """Gera o sprite de mobília na escala (redução por caixa + paleta) e grava em godot/data/interior/. Devolve (imagem recortada, id do arquivo)."""
    src = Image.open(ART / it["arte"]).convert("RGBA")
    ys, xs = [v for v in zip(*[(y, x) for y in range(src.height) for x in range(src.width) if src.getpixel((x, y))[3] > 127])]
    pal = post._palette([ART / it["arte"]], 40)
    kk = k
    if it.get("auto_escala"):
        # M12: escala pela régua (largura projetada ~ razão x (w+d) x px/m), não por fator global; sem ampliar (pixel art)
        crop_w = src.getchannel("A").getbbox()[2] - src.getchannel("A").getbbox()[0]
        kk = min(1.0, float(it["auto_escala"]) * (it["w"] + it["d"]) * 20.6 / float(crop_w))
    if it.get("escala_id"):
        # M15: alvo da régua universal (escala_ativos_m15.json), nunca ampliando; mede a área opaca
        import escala_m15 as ESC
        sp_ = ESC.A[it["escala_id"]]; bb0 = src.getchannel("A").getbbox()
        cur_ = (bb0[2] - bb0[0]) if sp_["eixo"] == "w" else (bb0[3] - bb0[1])
        kk = min(1.0, float(sp_["alvo_px"]) / float(cur_))
    im = post._shrink(src, kk, pal) if kk != 1.0 else src
    if it.get("flip"):
        im = im.transpose(Image.FLIP_LEFT_RIGHT)
    bb = im.getchannel("A").getbbox()
    im = im.crop(bb)
    fid = f"interior/{rid}_{it['id']}.png"
    im.save(DATA / fid)
    return im, fid


def build():
    lay = json.loads((ROOT / "godot/design/interiores_m06.json").read_text())
    field = json.loads((DATA / "field.json").read_text())
    out = {"schema": 1, "rooms": {}}
    dest = DATA / "interior"
    if dest.exists():
        shutil.rmtree(dest)
    dest.mkdir(parents=True)
    k = lay["escala_sprites"]
    for rid, r in lay["cômodos"].items():
        b = next(x for x in field["buildings"] if x["id"] == rid)
        A, B, C, D = [tuple(p) for p in b["corners"]]      # A oeste, B sul, C leste, D norte
        e1 = ((B[0] - A[0]) / r["largura_m"], (B[1] - A[1]) / r["largura_m"])          # px por metro ao longo da frente
        e2 = ((D[0] - A[0]) / r["profundidade_m"], (D[1] - A[1]) / r["profundidade_m"])  # px por metro ao longo da parede oeste

        def P(s, t):
            return [round(A[0] + s * e1[0] + t * e2[0], 2), round(A[1] + s * e1[1] + t * e2[1], 2)]
        items = []
        for it in r["itens"]:
            im, fid = sprite_item(rid, it, k)
            chao = bool(it.get("chao"))
            poly = [P(it["s"], it["t"]), P(it["s"] + it["w"], it["t"]), P(it["s"] + it["w"], it["t"] + it["d"]), P(it["s"], it["t"] + it["d"])]
            cx = sum(p[0] for p in poly) / 4.0
            cy = sum(p[1] for p in poly) / 4.0
            ysort = max(p[1] for p in poly)           # ponto mais próximo da câmera ordena a profundidade
            if chao:
                ysort = min(q[1] for q in (A, B, C, D)) - 8.0      # tapete: decoração de chão, sempre desenhado abaixo de quem anda
            # âncora: centro do footprint cai em (largura/2, altura*ancora_y) do sprite
            left = cx - im.width / 2.0
            top = cy - im.height * it["ancora_y"]
            items.append({"id": it["id"], "tipo": it["tipo"], "file": fid, "w": im.width, "h": im.height, "x": round(cx, 2), "y": round(ysort, 2),
                          "left": round(left, 2), "top": round(top, 2), "polygon": [] if chao else poly, "interacao": it.get("interacao", "")})
        wake = P(r["acordar"]["s"], r["acordar"]["t"])
        door = {"a": P(r["porta"]["s0"], 0.0), "b": P(r["porta"]["s1"], 0.0)}
        out["rooms"][rid] = {"items": items, "wake": wake, "door": door, "floor": [list(A), list(B), list(C), list(D)], "folga_porta_px": r["porta"]["folga_min_px"]}
        # M18: paredes de corte (textura de parede PixelLab fatiada sobre as arestas do piso); sem textura gerada para o cômodo, não há paredes
        import interiores_paredes_m18 as PAR
        comp = PAR.compor(rid, b["corners"], door)
        if comp is not None:
            wfun, wfre, (wl, wt) = comp
            wfun.save(DATA / f"interior/{rid}_paredes_fundo.png")
            wfre.save(DATA / f"interior/{rid}_paredes_frente.png")
            out["rooms"][rid]["paredes"] = {"fundo": f"interior/{rid}_paredes_fundo.png", "frente": f"interior/{rid}_paredes_frente.png", "left": wl, "top": wt, "w": wfun.width, "h": wfun.height}
    import interiores_povoado_m18 as POV
    POV.build(out)
    (DATA / "interior_layout.json").write_text(json.dumps(out))
    print("interior_layout:", {rid: [(i["id"], i["w"], i["h"]) for i in v["items"]] for rid, v in out["rooms"].items()})


if __name__ == "__main__":
    build()
