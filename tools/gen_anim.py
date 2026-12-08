"""python tools/gen_anim.py <char_id> <acao> <dir> [dir...]   -> POST /characters/animations, UMA chamada por direcao. DRY-RUN sem PL_GO=1 (nenhum gasto).
Logica em tools/pl_fluxo.py (testada com API simulada). Publicacao TUDO-OU-NADA: quadros em staging -> verificador (contorno, ALTURA UTIL, pe, canvas, paleta, por quadro,
com faixas calibradas nos quadros aprovados da protagonista) -> so entao a pasta godot/art/characters/<id>/anim_<acao><SUF>/ e criada. Reprovou: conjunto inteiro em
art_rejeitados/ e as direcoes seguintes NAO sao pagas. Nunca sobrescreve (se o destino existe, vai para <destino>__<ledger_id>). Todo quadro entra no manifesto.
Caminhada: mode v3 + template_action='walking' (enum oficial). ANIM_MODE=template exige template_animation_id CONFIRMADO em tools/ativos_referencia.json.
Variaveis: LOT (B), SUF (ex. _v2), ANIM_MODE (v3|template|skeleton-v3|pixminimax), TEMPLATE, ACT_TXT, ENHANCE=1, DESC."""
import os, sys
sys.path.insert(0, "tools")
import pl_fluxo
cid, act, dirs = sys.argv[1], sys.argv[2], sys.argv[3:]
if not dirs:
    sys.exit(__doc__)
res = pl_fluxo.animar(cid, act, dirs, lot=os.environ.get("LOT", "B"), suf=os.environ.get("SUF", ""), modo=os.environ.get("ANIM_MODE"), template=os.environ.get("TEMPLATE"),
                      acao_txt=os.environ.get("ACT_TXT"), enhance=bool(os.environ.get("ENHANCE")), descricao=os.environ.get("DESC"))
sys.exit(0 if res.get("ok") or res.get("dry_run") else 2)
