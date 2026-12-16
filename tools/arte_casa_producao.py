"""Casa do jogador (cabana de toras) | fachada de producao no mesmo padrao de traco do galinheiro novo (15/12/2026).
Motivo: casa_d tem 32% de pixels quase pretos e 90 cores (contorno pesado, detalhe miudo) frente a ~20 cores/0% nos demais predios.
Gabarito de massa em tools/guias (apenas init_image). Sem --executar so valida o corpo (dry-run, nada e pago).
python tools/arte_casa_producao.py <variante a|b|c> [--executar]"""
import argparse, os
from arte_fibras import guia, PALETA
from pixellab_saldo import consultar
import pl
import pl_fluxo as fluxo

W, H = 128, 104   # mesma area da casa_d (8 x 6,5 celulas): colisao, gatilho e porta preservados

def telhas(f):
    for i, y in enumerate(range(20, 52, 6)):
        f.append(("#7a3b2a", (12, y + 5, 116, y + 5)))
        for x in range(12 + (4 if i % 2 else 0), 116, 8):
            f.append(("#7a3b2a", (x, y, x, y + 5)))
            f.append(("#c47a48", (x + 1, y, x + 4, y)))

def formas(rows=False):
    f = [("#3a2a26", (13, 52, 115, 92))]                          # silhueta = contorno unico castanho escuro
    f += [("#a8744a", (16, 53, 112, 88))]                         # paredes de toras
    for y in range(58, 88, 6):
        f.append(("#7d5233", (16, y, 112, y)))                    # juntas horizontais das toras
    f.append(("#8c8176", (14, 85, 114, 92)))                      # embasamento de pedra
    f.append(("#3a2a26", (10, 15, 118, 54)))                      # contorno do telhado
    f.append(("#b0643b", (12, 17, 116, 52)))                      # agua do telhado em telha terracota
    f.append(("#8c4a2f", (12, 44, 116, 52)))                      # faixa baixa
    if rows:
        telhas(f)
    f.append(("#3a2a26", (24, 4, 40, 26)))                        # chamine de pedra
    f.append(("#9c9488", (26, 6, 38, 24))); f.append(("#6f6860", (26, 20, 38, 24)))
    f.append(("#3a2a26", (42, 12, 84, 54)))                       # empena central
    f.append(("#a8744a", (45, 20, 81, 52)))
    f.append(("#b0643b", (45, 15, 81, 22)))
    f.append(("#3a2a26", (55, 24, 71, 42))); f.append(("#6895b2", (57, 26, 69, 40)))   # janela da empena
    f.append(("#3a2a26", (28, 57, 48, 80))); f.append(("#6895b2", (31, 60, 45, 77)))  # janela esquerda
    f.append(("#6b5b4a", (24, 57, 29, 80))); f.append(("#6b5b4a", (47, 57, 52, 80)))  # venezianas
    f.append(("#3a2a26", (86, 57, 106, 80))); f.append(("#6895b2", (89, 60, 103, 77)))# janela direita
    f.append(("#6b5b4a", (82, 57, 87, 80))); f.append(("#6b5b4a", (105, 57, 110, 80)))
    f.append(("#3a2a26", (53, 55, 75, 90)))                       # batente
    f.append(("#8a5e3f", (56, 58, 72, 90)))                       # porta
    f.append(("#c08a5a", (46, 57, 52, 90))); f.append(("#c08a5a", (76, 57, 82, 90)))  # prumadas do alpendre
    f.append(("#a8744a", (54, 90, 74, 94)))                       # degrau
    f.append(("#8a5e3f", (84, 88, 108, 93))); f.append(("#c24a4a", (87, 85, 105, 88)))# jardineira
    return f

PECAS = {
 "a": (8801, "Cozy log cabin, front elevation. Steep roof of terracotta brown shingles in clearly separated overlapping staggered rows, a central gabled dormer with a small glass window, a round stone chimney at the left of the roof. Warm chestnut horizontal log walls, two shuttered windows with blue glass, a plank front door between two timber porch posts with wooden steps, a small flower box with red flowers at the right, stone plinth. One clean warm dark brown outline, soft sunlit shading, medium detail, no ground, no shadow."),
 "b": (8802, "Cosy timber farmhouse, front elevation. Warm orange-brown clay shingle roof, broad readable shingle rows with light top edges, central dormer with window, stone chimney. Honey brown log walls with visible round log ends, shuttered windows, chestnut plank door framed by porch posts with steps, red flower box, rough stone foundation. Single warm brown outline (not black), clear mid tones, balanced detail, no ground, no shadow."),
 "c": (8803, "Rustic log cabin with a central gable dormer, terracotta shingle roof drawn as bold staggered rows, mossy stone chimney, honey log walls, two shutters windows with blue glass, wooden door with porch posts and steps, red flowers in a window box, stone base. Crisp warm dark brown outline, soft sunlit shading, no ground, no shadow."),
}

def gerar(v):
    seed, desc = PECAS[v]
    nome = f"casa_producao_{v}"
    return fluxo.sprite(nome, W, H, "construcao", "arquitetura", desc, lot="H3", init_ref=guia(nome, (W, H), formas(True)),
        init_strength=int(os.environ.get("PESO", "80")), seed=seed, paleta=PALETA, destino="art_candidatos/casa_producao",
        outline="selective outline", shading="detailed shading", detail="medium detail")

if __name__ == "__main__":
    ap = argparse.ArgumentParser(); ap.add_argument("v"); ap.add_argument("--executar", action="store_true"); a = ap.parse_args()
    pl.TOKEN_ENV = "PIXELLAB_HTTP_TOKEN"
    os.environ["PL_GO"] = "0"
    r = gerar(a.v)
    print("dry:", {k: r[k] for k in r if k in ("ok", "dry_run", "bloqueado", "motivo")})
    if not a.executar:
        raise SystemExit(0)
    if not r.get("dry_run"):
        raise SystemExit("Previa recusada")
    cod, msg = consultar(); print(msg, flush=True)
    if cod:
        raise SystemExit("Conciliar antes de pagar")
    os.environ["PL_GO"] = "1"
    r = gerar(a.v)
    e = pl.load_ledger()["entries"][-1]
    print(e.get("job_id"), e.get("actual"), e.get("balance_after"), r.get("arquivos"))
