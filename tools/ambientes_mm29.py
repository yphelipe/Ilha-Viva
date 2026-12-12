"""Plantas externas. A mesma ocupação alimenta render, colisão e teste de percurso."""
import json
from ambientes_mm28 import RAIZ, montar, plantas, bloqueia


def equipar(planta):
    p = montar(planta)
    ocupadas = {tuple(c) for o in p["objetos"] for c in o["bloqueia"]}
    livres = {tuple(c) for c in [*p["postos"].values(), p["cliente"], p["spawn"], *p["saida"]]}
    def mov(nome, sprite, x, y, w=1, posto=None):
        cells = bloqueia([x,y,x+w-1,y])
        for a,b in cells:
            assert p["rows"][b][a]=="f" and (a,b) not in ocupadas | livres, nome
            ocupadas.add((a,b))
        p["moveis"].append(dict(id=nome,sprite="sprites/mov_"+sprite,x=x,y=y,w=w,h=1))
        p["objetos"].append(dict(id=nome,x=0,y=0,bloqueia=cells))
        if posto:
            assert posto not in ocupadas and p["rows"][posto[1]][posto[0]]=="f"
            assert min(abs(posto[0]-a)+abs(posto[1]-b) for a,b in cells)==1
            livres.add(posto)
            p["postos"][nome]=posto
    if p["id"]=="oficina":
        mov("prensa","benef_prensa",10,4,3,(11,5))
        mov("apoio","rural_cavalete",1,9,2,(3,9))
        mov("banco","benef_banco",6,13,2)
        mov("ferragens","loja_caixas",1,14,2,(2,13))
        mov("morsa","oficina_mesa_trabalho",10,14,3,(11,13))
        mov("estoque","loja_estantes",15,13,3,(16,12))
        mov("resina","benef_barril",19,13,2)
        mov("arquivo","casa_armario",15,22,2,(14,22))
        mov("espera","benef_banco",6,21,2)
        mov("lampiao","casad_mesa_lampada",1,19,1)
        p["luzes"]=["lampiao","prensa"]
    else:
        mov("agua","casad_barril_agua",1,8,2,(2,7))
        mov("farinha","loja_sacos",12,8,2,(12,7))
        mov("forno","naval_fogao",9,4,2,(9,5))
        mov("louca","casa_armario",1,13,2,(2,14))
        mov("servir","benef_bancada_balanca",10,14,2,(10,15))
        mov("planta","casa_planta",1,17)
        for i,(x,y) in enumerate([(12,14),(16,14),(12,16),(16,16),(2,15),(4,15)]):
            mov(f"assento{i}","casad_banqueta_"+("a" if i%2 else "b"),x,y)
        mov("lamparina","casad_mesa_lampada",10,17)
        p["luzes"]=["fogao","lamparina"]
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
