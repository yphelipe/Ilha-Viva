"""Casa das Poedeiras derivada do TRACO da casa_d via pixflux init_image=casa_d (aprovada como referencia de traco, Yan 15/12/2026).
O init preserva contorno, telha e tabua; a descricao muda arquitetura (estrutura de poedeiras: ripas, alcapao de feno, rampa).
python tools/arte_galinheiro_deriva.py <a|b> [--executar]"""
import argparse, os
from arte_fibras import PALETA
from pixellab_saldo import consultar
import pl
import pl_fluxo as fluxo

PECAS = {
 "a": (9301, 330, "small hen house with a wide low gabled roof of dark outlined slate blue shingles, a hay loft hatch with a pulley in the middle of the roof, weathered vertical plank walls with board lines, a plank door at the left, a low chicken hatch with a plank ramp at the right, a small window with blue glass, stone foundation, front elevation"),
 "b": (9302, 220, "small hen house with a wide low gabled roof of dark outlined slate blue shingles, a hay loft hatch in the middle of the roof, weathered vertical plank walls with board lines, a plank door at the left, a low chicken hatch with a plank ramp at the right, a small window with blue glass, stone foundation, front elevation"),
}

def gerar(v):
    seed, ini, desc = PECAS[v]
    nome = f"galinheiro_deriva_{v}"
    return fluxo.sprite(nome, 128, 104, "construcao", "arquitetura", desc, lot="H3", seed=seed, paleta=PALETA, motor="pixflux",
        init_ref="godot/art/sprites/casa_d.png", init_strength=ini, destino="art_candidatos/galinheiro_deriva",
        outline="single color black outline", shading="highly detailed shading", detail="highly detailed")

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
