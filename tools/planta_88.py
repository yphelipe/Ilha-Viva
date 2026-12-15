"""Restaura a planta anterior à fornada, somente para as provas históricas."""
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
assert hashlib.sha256(txt.encode()).hexdigest()=='67e21e9154d48e3ee5e1aac2145c7aee5be89c33ad9344f5ab72873e442d1364'
Path(sys.argv[1]).write_text(json.dumps(d))
