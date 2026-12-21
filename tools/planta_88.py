"""Restaura a planta anterior à fornada, somente para as provas históricas."""
import hashlib
import json
from pathlib import Path
import sys
import arquitetura_vila
import padaria_moinho
import rota_mudas
import vila21
import rotas_natureza

d=json.loads(Path('godot/data/farm_layout.json').read_text())
# Reconstituir apenas os nomes das duas telas anteriores a 21/12. Geometria,
# saídas e objetos continuam participando do mesmo hash histórico abaixo.
for sala, arte in [("celeiro","r21_sala_feno"),("estufa","r21_viveiro_vidro")]:
    assert d["salas"][sala]["arte"] == "sprites/" + arte
    d["salas"][sala]["arte"] = f"sprites/interior_{sala}_f1"
# F-L20-1 (lote 20): desfazer o unico deslocamento posterior (pedra vruped 42,10 -> 47,10) antes da cadeia historica.
_v=[o for o in d["objects"] if o.get("id")=="vruped"]
assert len(_v)==1 and (_v[0]["x"],_v[0]["y"])==(42,10)
_v[0]["x"],_v[0]["y"]=47,10
import oito_ilha
oito_ilha.desfazer(d)
vila21.desfazer(d)   # lote 21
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
assert hashlib.sha256(txt.encode()).hexdigest()=='1e3c371fd2ba6db139478a1e6e5d33d05e246f41017e5ae7af162f70c2c4e3ec'
Path(sys.argv[1]).write_text(json.dumps(d))
