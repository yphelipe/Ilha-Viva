"""Casa das Poedeiras | PixelLab PURO no acabamento da casa_d (15/12/2026).
Sem init_image/gabarito desenhado por codigo (regra de origem 100% PixelLab). Usa os parametros documentados que
reproduzem o acabamento da casa_d (METODO_GERACAO_PIXELLAB.md linha 8): contorno preto unico, sombreado e detalhe altos.
python tools/arte_galinheiro_puro.py <variante> [--executar]"""
import argparse, os
from arte_fibras import PALETA
from pixellab_saldo import consultar
import pl
import pl_fluxo as fluxo

W, H = 100, 84
BASE = ("small rustic wooden hen house, long wall facing the viewer straight on in orthographic front elevation, "
        "roof ridge running horizontally, ")
PECAS = {
 "p1": (8801, BASE + "roof of individually outlined overlapping wooden shingles with lighter top edges, a small gabled hay hatch in the roof, "
        "weathered horizontal plank walls with visible board lines and nails, a human plank door with a dark frame at the left, "
        "a low chicken hatch with a short plank ramp at the right, one shuttered window, stone foundation"),
 "p2": (8802, BASE + "roof of dark outlined slate shingles in staggered rows, a stone chimney vent, honey colored plank walls with nailed battens, "
        "plank door at the left, chicken pop-hole with ramp at the right, shuttered window, fieldstone base"),
 "p3": (8803, BASE + "teal green shingle roof with layered rows and a small dormer vent, vertical plank walls with dark battens, "
        "plank door at the left, hen hatch with plank ramp at the right, round window, stone base"),
}

def gerar(v):
    seed, desc = PECAS[v]
    return fluxo.sprite(f"galinheiro_puro_{v}", W, H, "construcao", "arquitetura", desc, lot="H3", seed=seed, paleta=PALETA,
        destino="art_candidatos/galinheiro_puro", outline="single color black outline", shading="detailed shading", detail="highly detailed")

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
