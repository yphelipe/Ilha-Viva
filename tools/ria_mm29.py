"""Simula Ria em uma cópia temporária. Sem promoção nem mudança do catálogo instalado."""
import json
import os
import shutil
import subprocess
import tempfile
from pathlib import Path
from catalogo_animacoes import gerar, CARD, ROOT

def agenda(*paradas):
    return [dict(de=hora, cell=xy) for hora,xy in paradas]

ria = dict(nome="Ria", descricao="Botânica da foz, investiga a recuperação dos juncos.",
           entrada=[60,11], aniversario=[2,8], gosta=["flor","tomate"], adora=["flor"],
           nao_gosta=["pedra"],
           rotina=dict(util=agenda((360,None),(440,[64,11]),(750,[57,21]),(940,[30,19]),(1090,None)),
                       fim=agenda((360,None),(520,[57,21]),(960,[20,19]),(1080,None)),
                       abrigo=agenda((360,None),(560,[59,12]),(700,None))),
           falas=dict(desconhecido=["Sou Ria. Guardo uma folha de cada margem. Quer ver a de hoje?"],
                      conhecido=["Aquele teu tomate virou uma página inteira no meu caderno."],
                      amigo=["Teo ri quando digo que o junco pesca antes dele. Já viu quantos ovos ficam presos no talo?"],
                      proximo=["Minha avó secava folhas entre as páginas. Ainda acho uma ou outra quando volto pra casa."]),
           falas_clima=dict(chuva=["As gotas ficam na ponta da folha por um segundo. Olha!"],
                            sol=["Vou secar umas amostras antes que o vento mude."],
                            neve=["O gelo esconde a margem. Hoje vou desenhar de memória."]),
           reacao_presente=dict(adora="Posso prensar e escrever seu nome ao lado?", gosta="Que cor linda!", neutro="Obrigada!", nao_gosta="Já tenho uma coleção dessas."))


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
    chave = "const DADOS := {"
    estacoes = '{0:["Primeira folha da primavera!"],1:["Uma tarde quente pede uma sombra larga."],2:["As folhas caem, mas o solo guarda a cor."],3:["No frio acompanho as águas abertas."]}'
    ficha = json.dumps(ria,ensure_ascii=False)[:-1]+',"falas_estacao":'+estacoes+'}'
    substituir(projeto/"scripts/sim/moradores.gd",chave,chave+'\n	"ria":'+ficha+',')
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
