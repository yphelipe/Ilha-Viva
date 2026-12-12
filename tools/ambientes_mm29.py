"""Plantas externas. A mesma ocupação alimenta render, colisão e teste de percurso."""
import json
from identidade_mm30 import FAMILIAS, iluminar
from ambientes_mm28 import RAIZ, montar, plantas, bloqueia


def equipar(planta):
    p = montar(planta)
    ocupadas = {tuple(c) for o in p["objetos"] for c in o["bloqueia"]}
    livres = {tuple(c) for c in [*p["postos"].values(), p["cliente"], p["spawn"], *p["saida"]]}
    def mov(nome, x, y, w=1, posto=None):
        sprite = FAMILIAS[p["id"]]["moveis"][nome]
        cells = bloqueia([x,y,x+w-1,y])
        for a,b in cells:
            assert p["rows"][b][a]=="f" and (a,b) not in ocupadas | livres, nome
            ocupadas.add((a,b))
        p["moveis"].append(dict(id=nome,sprite="sprites/"+sprite,x=x,y=y,w=w,h=1))
        p["objetos"].append(dict(id=nome,x=0,y=0,bloqueia=cells))
        if posto:
            assert posto not in ocupadas and p["rows"][posto[1]][posto[0]]=="f"
            assert min(abs(posto[0]-a)+abs(posto[1]-b) for a,b in cells)==1
            livres.add(posto)
            p["postos"][nome]=posto
    if p["id"]=="oficina":
        mov("prensa",10,4,3,(11,5))
        mov("apoio",1,9,2,(3,9))
        mov("banco",6,13,2)
        mov("ferragens",1,14,2,(2,13))
        mov("morsa",10,14,3,(11,13))
        mov("estoque",15,13,3,(16,12))
        mov("resina",19,13,2)
        mov("arquivo",15,22,2,(14,22))
        mov("espera",6,21,2)
        mov("lampiao",1,19,1)
    else:
        mov("agua",1,8,2,(2,7))
        mov("farinha",12,8,2,(12,7))
        mov("forno",9,4,2,(9,5))
        mov("louca",1,13,2,(2,14))
        mov("servir",10,14,2,(10,15))
        mov("planta",1,17)
        for i,(x,y) in enumerate([(12,14),(16,14),(12,16),(16,16),(2,15),(4,15)]):
            mov(f"assento{i}",x,y)
        mov("lamparina",10,17)
    p["luzes"] = iluminar(p)
    bancada = next(o["bloqueia"] for o in p["objetos"] if o["id"]=="balcao")
    p.update(abre=420 if p["id"]=="oficina" else 480, fecha=1080,
             migracoes_planta={"1":{"fallback":p["spawn"],"zonas":[
                 {"rect":[1,1,8,7],"destino":p["cliente"]}]}})
    if p["id"]=="oficina":
        p["encomendas"]=bancada
    else:
        p["gatilhos"]=[dict(tipo="mesa_praca",cells=bancada)]
    return p


if __name__ == "__main__":
    cozinha = json.loads((RAIZ/"Obsidian/plantas/MM27_COZINHA.json").read_text())
    print(json.dumps([equipar(plantas._carregar()["oficina"]), equipar(cozinha)]))
