"""CONSTRUCAO/OBJETO (metodo MM06). DRY-RUN por padrao (PL_GO=1 so apos autorizacao do Yan). Logica em tools/pl_fluxo.py (testada com API simulada).
python tools/gen_sprite.py <id> <w> <h> <familia:construcao|objeto> <categoria_ledger> "<descricao>" [seed]
Motor padrao = pixflux (custo OBSERVADO 1.0; color_image = paleta forcada; init_image aprovado). MOTOR=bitforge (1.0 observado em D_galinheiro_f5 96x104; confirmar teto/dimensoes no ledger). Variaveis:
  STYLE_REF=<png>  INIT_REF=<png> INIT_STRENGTH=300   ativos aprovados ou excecoes restritas por finalidade/hash (apenas STYLE_REF, nunca INIT_REF para excecoes MM17). Arte reprovada e Stardew barrados.
  PALETA="a.png,b.png" fontes autorizadas. Padrao = paletas[familia] do registro, vazio bloqueia o pedido.
  Construcoes e objetos de vila (poco_*, mesa_feira_*, banco_*, placa_* etc.) usam VIEW=side, OBLIQUE=1 e fundo transparente.
  MOBILIARIO_VILA=1 aplica a mesma regra a outro ID da familia objeto. Nunca desativa a regra pelos IDs conhecidos.
  OUTLINE/SHADING/DETAIL/NEGATIVO = acabamento (enums da API); construcoes seguem a casa_d: OUTLINE="single color black outline" SHADING="detailed shading" DETAIL="highly detailed"
  Pixen nao aceita NEGATIVO ou SHADING: pedido explicito bloqueado antes de pagar.\n  VIEW=side|low top-down|high top-down  (side = fachada frontal)  OBLIQUE=1       oblique_projection (3/4 frontal ortogonal); isometric fica SEMPRE false
Saida: verificada (contorno, cores, PALETA REAL com tolerancia PALETA_GUIA), tudo-ou-nada em staging, nunca sobrescreve, registrada no manifesto (candidato ou rejeitado)."""
import os, sys
sys.path.insert(0, "tools")
import pl_fluxo
if len(sys.argv) < 7:
    sys.exit(__doc__)
rid, w, h, fam, cat, desc = sys.argv[1], int(sys.argv[2]), int(sys.argv[3]), sys.argv[4], sys.argv[5], sys.argv[6]
# MM17-INT: trava de decisao do Yan (parar novas geracoes de interiores ate corrigir a identidade grafica). Vale tambem no dry-run.
import json as _json
from pathlib import Path as _P
_b = _json.loads((_P(__file__).resolve().parent / "bloqueio_interiores.json").read_text())
if _b.get("ativo") and any(rid.startswith(p) for p in _b["prefixos_bloqueados"]):
    sys.exit("BLOQUEADO (tools/bloqueio_interiores.json): " + _b["decisao"] + " Liberar quando: " + _b["liberar_quando"])
seed = int(sys.argv[7]) if len(sys.argv) > 7 else None
res = pl_fluxo.sprite(rid, w, h, fam, cat, desc, seed, lot=os.environ.get("LOT", "B"), style_ref=os.environ.get("STYLE_REF"), init_ref=os.environ.get("INIT_REF"),
                      paleta=[p for p in os.environ.get("PALETA", "").split(",") if p] or None, obliquo=os.environ.get("OBLIQUE", "1") == "1",
                      style_strength=int(os.environ.get("STYLE_STRENGTH", "60")), init_strength=int(os.environ.get("INIT_STRENGTH", "300")), motor=os.environ.get("MOTOR", "pixflux"),
                      destino=os.environ.get("DESTINO", "godot/art/sprites"), view=os.environ.get("VIEW") or None,
                      mobiliario_vila=os.environ.get("MOBILIARIO_VILA") == "1",
                      outline=os.environ.get("OUTLINE") or None, shading=os.environ.get("SHADING") or None, detail=os.environ.get("DETAIL") or None, negativo=os.environ.get("NEGATIVO") or None)
sys.exit(0 if res.get("ok") or res.get("dry_run") else 2)
