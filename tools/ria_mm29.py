"""Simula Ria em uma cópia temporária. Sem promoção nem mudança do catálogo instalado."""
import json
import os
import shutil
import subprocess
import tempfile
from pathlib import Path
from catalogo_animacoes import gerar, CARD, ROOT

def substituir(p, chave, novo):
    texto = p.read_text()
    assert texto.count(chave) == 1, chave
    p.write_text(texto.replace(chave, novo))


def ensaio(projeto):
    shutil.copytree(ROOT/"godot", projeto, ignore=shutil.ignore_patterns(".godot"))
    dados = projeto/"data/catalogo_animacoes.json"
    cat = json.loads(dados.read_text())
    retratos = projeto/"data/retratos.json"
    fichas = json.loads(retratos.read_text())
    fichas["atores"]["ria"] = {"neutro":"sprites/retrato_ria_mm29"}
    retratos.write_text(json.dumps(fichas))
    shutil.copy(ROOT/"art_candidatos/mm29/retrato_ria_mm29.png",projeto/"art/sprites")
    alvo = projeto/"art/characters/ria"
    shutil.copytree(ROOT/"art_candidatos/ria_mm29", alvo)
    manifesto = json.loads((projeto/"art/MANIFEST.json").read_text())["assets"]
    origens = {k.replace("candidatos/ria_mm29/","characters/ria/"):v for k,v in manifesto.items()
               if k.startswith("candidatos/ria_mm29/")}
    ator = gerar(origens)["atores"]["ria"]
    assert len(ator["idle"]) == 8
    for lado in CARD:
        assert len(ator["clips"]["walk"]["direcoes"][lado]) >= 4
    cat["atores"]["ria"] = ator
    dados.write_text(json.dumps(cat))
    substituir(projeto/"scripts/sim/moradores.gd","const RIA_EM_CENA := false","const RIA_EM_CENA := true")
    chave = 'const ARTE_PROPRIA: Array = ['
    substituir(projeto/"scripts/world/world_view.gd",chave,chave+'"ria", ')
    def executar(*args):
        subprocess.run(["godot","--path",str(projeto),*args],check=True,timeout=180)
    executar("--headless","--import")
    executar("--rendering-driver","opengl3","--audio-driver","Dummy","-s",str(ROOT/"tools/ria_mm29.gd"))


if __name__ == "__main__":
    Path(os.environ["MM29_OUT"]).mkdir(exist_ok=True,parents=True)
    with tempfile.TemporaryDirectory() as pasta:
        ensaio(Path(pasta)/"projeto")
