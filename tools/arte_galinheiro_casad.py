"""Casa das Poedeiras no TRACO da casa_d (referencia de traco do jogo, decisao do Yan 15/12/2026).
A casa_d foi gerada com /create-image-pixen (contorno escuro externo, linhas internas por telha/tabua, volume por luz/sombra).
O galinheiro anterior (pixflux + gabarito + 'selective outline') ficou liso e frio: divergencia de TRACO, nao de paleta.
python tools/arte_galinheiro_casad.py <variante a|b|c> [--executar]"""
import argparse, os
from arte_fibras import PALETA
from pixellab_saldo import consultar
import pl
import pl_fluxo as fluxo

PECAS = {
 "a": (9101, "small rustic wooden hen house, long wall facing the viewer straight on in orthographic front elevation, roof ridge running horizontally, steep roof of individually outlined overlapping wooden shingles, a small gabled hay hatch in the middle of the roof, a stone chimney vent, weathered horizontal plank walls with visible board lines, a human plank door with a dark frame at the left, a small low hen hatch with a plank ramp at the right, a small shuttered window, stone foundation, crisp dark outline, warm sunlit shading, hand drawn pixel art"),
 "b": (9102, "small rustic wooden chicken coop barn, long wall facing the viewer straight on in orthographic front elevation, roof ridge running horizontally, roof of dark outlined shingles with lighter top edges, horizontal wooden plank walls with nails and board seams, a plank door at the left, a chicken pop-hole with ramp at the right, one shuttered window with blue glass, small dormer vent in the roof, stone base, crisp dark outline, soft light and shadow volume"),

 "c": (9103, "small rustic wooden hen house, FRONT FACADE facing the viewer straight on (not rotated, not isometric, orthographic front elevation, only the front wall and the sloped front roof are visible, no side wall), roof ridge running horizontally across the full width, roof of individually outlined overlapping shingles, small central dormer window in the roof, weathered horizontal plank walls with board lines, plank door at the left, a small low hen hatch with a plank ramp at the right, one shuttered window, stone foundation, crisp dark outline, warm sunlit shading"),
 "d": (9104, "small rustic wooden poultry barn, long wall facing the viewer straight on in orthographic front elevation, roof ridge running horizontally, whole building seen from the front like a flat 2D elevation drawing, steep roof of dark outlined shingles with lighter top edges, hay loft hatch in the roof, horizontal plank walls with nails, a plank door at the left, a low chicken hatch with ramp at the right, a window with shutters, stone base and grass tufts, crisp dark outline"),
 "e": (9105, "small rustic wooden hen house, long wall facing the viewer straight on in orthographic front elevation, roof ridge running horizontally, flat front view like a 16-bit farm game building, roof of individually outlined overlapping reddish shingles, stone chimney, small gabled dormer window, honey-colored horizontal log walls, plank door, low hen hatch with plank ramp, shuttered window with flower box, stone foundation, crisp dark outline"),
}

def gerar(v):
    seed, desc = PECAS[v]
    nome = f"galinheiro_casad_{v}"
    return fluxo.sprite(nome, 128, 128, "construcao", "arquitetura", desc, lot="H3", seed=seed, paleta=PALETA, motor="pixen",
        destino="art_candidatos/galinheiro_casad")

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
