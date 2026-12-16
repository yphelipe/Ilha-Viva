"""Casa das Poedeiras (galinheiro) | fachada de producao, substitui a capoeira reprovada pela direcao (15/12/2026).
Gabarito de massa em tools/guias (apenas init_image, nunca textura). Sem --executar so valida o corpo (dry-run, nada e pago).
python tools/arte_galinheiro_producao.py <variante a|b|c> [--executar]"""
import argparse, os
from arte_fibras import guia, PALETA
from pixellab_saldo import consultar
import pl
import pl_fluxo as fluxo

W, H = 96, 80   # mesma largura da capoeira anterior (6 celulas); porta na faixa x 14..32 = celula-gatilho dx=1

def telhas():
    """Fileiras de telhas escamadas no gabarito: linhas escuras e emendas alternadas a cada 6 px (so massa; o PixelLab desenha a textura)."""
    t = []
    for i, y in enumerate(range(15, 37, 4)):
        t.append(("#364764", (4, y + 3, 92, y + 3)))
        for x in range(4 + (3 if i % 2 else 0), 92, 6):
            t.append(("#364764", (x, y, x, y + 3)))
            t.append(("#6895b2", (x + 1, y, x + 2, y)))
    return t

def formas(rows=False):
    f = [("#322f34", (3, 40, 93, 78))]                          # silhueta escura = contorno unico
    f += [("#e3d6c3", (6, 41, 90, 74)), ("#c2ac97", (6, 41, 90, 45))]   # reboco claro, friso de sombra sob o beiral
    for x in (6, 28, 62, 88):                                    # prumadas de madeira (enxaimel)
        f.append(("#8a5e3f", (x, 41, x + 3, 74)))
    f.append(("#66402e", (6, 55, 90, 57)))                       # travessa horizontal
    f.append(("#948781", (3, 73, 93, 79)))                       # embasamento de pedra
    f.append(("#452821", (13, 46, 33, 74)))                      # batente
    f.append(("#8a5e3f", (15, 48, 31, 74)))                      # porta humana
    f.append(("#322f34", (60, 65, 76, 74)))                      # portinhola das aves
    f.append(("#b08458", (62, 67, 74, 74)))
    f.append(("#452821", (40, 47, 54, 63)))                      # janela
    f.append(("#6895b2", (42, 49, 52, 61)))
    f.append(("#322f34", (1, 8, 95, 40)))                        # contorno do telhado
    f.append(("#4f738e", (4, 12, 92, 37)))                       # agua do telhado em ardosia azulada
    f.append(("#364764", (4, 30, 92, 37)))                       # faixa baixa mais escura
    f.append(("#6895b2", (4, 12, 92, 15)))                       # cumeeira clara
    if rows:
        f += telhas()
    f.append(("#322f34", (8, 5, 88, 12)))                        # cumeeira
    f.append(("#8a5e3f", (10, 6, 86, 10)))
    f.append(("#322f34", (38, 16, 58, 36)))                      # lucarna (silo de feno)
    f.append(("#e3d6c3", (40, 20, 56, 36)))
    f.append(("#452821", (44, 24, 52, 33)))
    return f

PECAS = {
 "a": (7701, "A small hen house with a broad steep roof of blue grey slate shingles in clearly separated overlapping rows, dark ridge beam, a tiny gabled hay loft hatch in the middle of the roof. Warm cream plastered walls framed by chestnut timber posts and a cross beam, a human sized plank door with dark frame at the left, a small low hen hatch with a little ramp at the right, one small square window with blue glass, stone foundation. One clean dark outline, soft sunlit shading, no ground."),
 "b": (7702, "Cozy farmyard hen house, front elevation. Deep teal green shingle roof with mossy patches and layered rows of round shingles, chestnut ridge board, small dormer with a round vent. Honey colored vertical plank walls with darker battens, wooden door left, hen pop hole right with a plank ramp, little shuttered window, rough stone plinth. Strong single dark outline, readable materials, no ground, no shadow."),
 "d": (7711, "Cozy farmyard hen house, front elevation. Roof of blue slate shingles drawn as many small overlapping rounded scales in staggered rows, each scale with a lighter top edge and a dark lower edge, chestnut ridge board, small dormer with a round vent. Honey colored vertical plank walls with darker battens, wooden door at left, hen pop hole at right with a plank ramp, little shuttered window, rough stone plinth. Strong single dark outline, readable materials, no ground, no shadow."),
 "e": (7712, "Small hen house, front elevation. Steep roof covered in clearly visible individual overlapping slate shingles in staggered brick-like rows, blue grey with a few mossy green shingles, dark ridge beam, tiny gabled hay hatch. Cream plastered walls with chestnut timber frame, plank door at left, low hen hatch with ramp at right, small blue glass window, stone foundation. One clean dark outline, detailed shading, no ground."),
 "c": (7703, "Rustic poultry house with a high steep roof of warm grey slate tiles and a stone chimney-like vent, cream limewash walls with exposed dark timber frame, arched human door at left, small arched hatch for chickens at right, round loft window in the gable, stone base. Crisp single dark outline, detailed shading, no ground."),
}

def gerar(v):
    seed, desc = PECAS[v]
    nome = f"galinheiro_producao_{v}"
    return fluxo.sprite(nome, W, H, "construcao", "arquitetura", desc, lot="H3", init_ref=guia(nome, (W, H), formas(v in 'de')),
        init_strength=int(os.environ.get("PESO", "80")), seed=seed, paleta=PALETA, destino="art_candidatos/galinheiro_producao",
        outline="selective outline", shading="detailed shading", detail="highly detailed")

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
