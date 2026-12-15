"""Casa das Poedeiras no traco da casa_d: bitforge com style_image = casa_d (referencia de traco, Yan 15/12/2026) + gabarito de massa.
Canvas 128x104 (igual ao da casa_d: exigencia da API); a saida e recortada pela caixa util (~96x80).
python tools/arte_galinheiro_bitforge.py <variante a|b|c> [--executar]"""
import argparse, os
from arte_fibras import guia, PALETA
from pixellab_saldo import consultar
import pl
import pl_fluxo as fluxo
import arte_galinheiro_producao as base

DX, DY = 16, 14

def formas():
    out = []
    for cor, r in base.formas(True):
        out.append((cor, (r[0] + DX, r[1] + DY, r[2] + DX, r[3] + DY)))
    return out

PECAS = {
 "a": (9201, 400, "small rustic wooden hen house, long wall facing the viewer straight on in orthographic front elevation, roof ridge running horizontally, steep roof of individually outlined overlapping slate shingles, a small gabled hay hatch in the middle of the roof, cream plastered walls with dark timber frame and visible board lines, a human plank door with a dark frame at the left, a small low hen hatch with a plank ramp at the right, a small window with blue glass, stone foundation"),
 "b": (9202, 250, "small rustic wooden hen house, long wall facing the viewer straight on in orthographic front elevation, roof ridge running horizontally, steep roof of individually outlined overlapping slate shingles, a small gabled hay hatch in the middle of the roof, cream plastered walls with dark timber frame and visible board lines, a human plank door with a dark frame at the left, a small low hen hatch with a plank ramp at the right, a small window with blue glass, stone foundation"),
}

def gerar(v):
    seed, ini, desc = PECAS[v]
    nome = f"galinheiro_bitforge_{v}"
    return fluxo.sprite(nome, 128, 104, "construcao", "arquitetura", desc, lot="H3", seed=seed, paleta=PALETA, motor="bitforge",
        style_ref="godot/art/sprites/casa_d.png", style_strength=int(os.environ.get("ESTILO", "70")),
        init_ref=guia(nome, (128, 104), formas()), init_strength=ini, destino="art_candidatos/galinheiro_bitforge")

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
