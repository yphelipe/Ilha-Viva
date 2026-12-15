"""Restaura a planta anterior à fornada, somente para as provas históricas. Hash atualizado em 15/12/2026: a pegada do galinheiro passou a bloquear dy=-4 (Casa das Poedeiras)."""
import hashlib
import json
from pathlib import Path
import sys
import arquitetura_vila
import padaria_moinho
import rota_mudas
import rotas_natureza

d=json.loads(Path('godot/data/farm_layout.json').read_text())
rota_mudas.desfazer(d)
rotas_natureza.desfazer(d)
arquitetura_vila.desfazer(d['salas'])
padaria_moinho.desfazer(d)
import enseada_fibras, caminho_pescadores
d=json.loads(json.dumps(d))
del d["salas"]["remendos"]
enseada_fibras.desfazer(d)
enseada_fibras.montar(d)
caminho_pescadores.montar(d)
txt=json.dumps(d,sort_keys=True,separators=(',',':'))
assert hashlib.sha256(txt.encode()).hexdigest()=='cb7f25ad1c06d818bb538b170c8585d7906ee813966b3de27b099c673b6ce1fd'
Path(sys.argv[1]).write_text(json.dumps(d))
