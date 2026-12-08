"""PERSONAGEM (metodo MM06). DRY-RUN por padrao: valida o corpo e mostra o custo; so chama a API com PL_GO=1 (somente apos autorizacao do Yan). Logica em tools/pl_fluxo.py.
  python tools/gen_char.py ref     <id> <sul_32x32.png> "<descricao>" [seed]   modo REFERENCIA (custo ceil(32*32*8/65536)=1): escala = a do quadro enviado; a referencia tem de ser ativo APROVADO.
  python tools/gen_char.py state   <id> <id_base_local> "<edicao>" [nome]      /create-character-state: edita o personagem aprovado, paleta da familia forcada (custo NAO verificado).
  python tools/gen_char.py scratch <id> "<descricao>" [seed]                   do zero, SO 32x32, contorno 'selective outline' explicito (1 pixen + 1 rotacao = 2).
Pos-geracao: o zip e baixado para staging, CADA imagem e verificada (contorno, altura util vs protagonista, cores, paleta); reprovou = conjunto inteiro em art_rejeitados/ (pasta ativa
intacta); aprovou = pasta publicada de uma vez, sem sobrescrever (se godot/art/characters/<id> ja existe, vai para <id>__<ledger_id>); todos os quadros no manifesto."""
import os, sys
sys.path.insert(0, "tools")
import pl_fluxo
if len(sys.argv) < 4 or sys.argv[1] not in ("ref", "state", "scratch"):
    sys.exit(__doc__)
res = pl_fluxo.personagem(sys.argv[1], sys.argv[2], sys.argv[3:], lot=os.environ.get("LOT", "B"))
sys.exit(0 if res.get("ok") or res.get("dry_run") else 2)
