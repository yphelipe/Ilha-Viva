"""Monta cenários apenas para inspeção externa com os recortes PixelLab existentes."""
import json
from pathlib import Path
from identidade_mm30 import FAMILIAS, resolver
import plantas_producao as plantas
from salas_producao import grade, mascara, bloqueia

RAIZ = Path(__file__).resolve().parents[1]


def montar(p):
    # Cada parede de fundo tem 64 px. Remapear todos os acessos junto com os móveis.
    esp = plantas.espessar(p, 4)
    def y(linha):
        return esp["mapa"][linha][0]
    def ponto(xy):
        return [xy[0], y(xy[1])]
    g = grade(dict(w=p["w"], h=esp["h"], rows=esp["rows"]))
    familia = FAMILIAS[p["id"]]
    mod = resolver(p["id"], g)
    vis, objetos, postos = [], [], {}
    for m in p["moveis"]:
        nome = m["id"]
        x0, y0, x1, y1 = m["rect"]
        arte = familia["moveis"][nome]
        vis.append(dict(id=nome, sprite="sprites/"+arte, x=x0, y=y(y0), w=x1-x0+1, h=y(y1)-y(y0)+1))
        objetos.append(dict(id=nome, x=0, y=0, bloqueia=bloqueia([x0,y(y0),x1,y(y1)])))
        postos[nome] = ponto(m["acessos"][-1])
        # Ao engrossar paredes mistas, o posto precisa continuar junto à peça.
        if y0+1 == m["acessos"][-1][1] and y0 == y1:
            postos[nome][1] = y(y1)+1
    def parede(arte, x, base, largura):
        vis.append(dict(id=f"parede_{x}_{base}", sprite="sprites/mov_"+arte,
                        x=x, y=base-1, w=largura, h=1, dy=-6))
    def janela(x, base):
        zona = g[base][x]
        arte = familia["zonas"][zona]["janela"]
        parede(arte.removeprefix("mov_"), x, base, 3)
    if p["id"] == "oficina":
        parede("oficina_painel_serra",1,4,3)
        janela(6,4)
        parede("oficina_prateleira",10,4,3)
        janela(17,8)
        parede("oficina_prateleira",6,19,3)
        janela(14,19)
    else:
        janela(6,4)
        # Balcão de três células e um vaso de ervas na mesma pegada física.
        mesa = next(v for v in vis if v["id"] == "balcao")
        mesa.update(w=3)
        vis.append(dict(mesa, id="erva", sprite="sprites/"+familia["moveis"]["erva"], x=mesa["x"]+3, w=1))
        parede("casad_quadro",1,13,2)
        parede("casad_prateleira_potes",6,13,3)
        janela(12,13)
    portas = []
    for porta in p["portas"]:
        for x, linha in porta["cells"]:
            for dx, dy in [(0,1),(1,0),(-1,0),(0,-1)]:
                if p["rows"][linha+dy][x+dx] == "b":
                    portas.append(dict(acesso="servico", frente=ponto([x+dx,linha+dy]),
                                       cells=[[x,yy] for yy in esp["mapa"][linha]]))
    return dict(id=p["id"], w=p["w"], h=esp["h"], rows=mascara(g), modular=mod, moveis=vis,
                objetos=objetos, saida=list(map(ponto,p["saida"])), spawn=ponto(p["spawn"]),
                cliente=ponto(p["moveis"][0]["acessos"][0]), postos=postos,
                estrutura=dict(portas_internas=portas), arte="")


if __name__ == "__main__":
    cozinha = json.loads((RAIZ/"Obsidian/plantas/MM27_COZINHA.json").read_text())
    print(json.dumps([montar(plantas._carregar()["oficina"]), montar(cozinha)]))
