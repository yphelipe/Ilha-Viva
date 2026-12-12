"""Monta cenários apenas para inspeção externa com os recortes PixelLab existentes."""
import json
from pathlib import Path
import plantas_producao as plantas
from salas_producao import grade, mascara, bloqueia

RAIZ = Path(__file__).resolve().parents[1]
MOBILIA = {
    "oficina": dict(balcao="mov_oficina_bancada", bancada="mov_oficina_mesa_trabalho",
                    torno="mov_oficina_bancada", ferramentas="mov_oficina_painel_ferramentas",
                    madeira="lenha_f1", mesa="mov_oficina_escrivaninha"),
    "cozinha_comunitaria": dict(balcao="teo_int_mesa", fogao="mov_casa_fogao",
                                preparo="mov_casad_bancada_pedra", prateleira="mov_casad_prateleira_potes",
                                caixas="mov_loja_caixas", mesa_janela="mov_casa_mesa",
                                mesa_sul="teo_int_mesa", mesa_entrada="mov_naval_mesa")
}


def montar(p):
    # Cada parede de fundo tem 64 px. Remapear todos os acessos junto com os móveis.
    esp = plantas.espessar(p, 4)
    def y(linha):
        return esp["mapa"][linha][0]
    def ponto(xy):
        return [xy[0], y(xy[1])]
    g = grade(dict(w=p["w"], h=esp["h"], rows=esp["rows"]))
    def kit(chave):
        return {letra: "sprites/kit_casad_"+chave for letra in "abcd"}
    pisos = kit("pisoA")
    pisos.update(b="sprites/kit_casad_pisoB", d="sprites/kit_casad_pisoB")
    mod = dict(grade=g, pisos=pisos, paredes=kit("rosto"), portas=kit("porta"),
               laterais=kit("lateral"), altura_parede=4, soleira="sprites/kit_casad_soleira")
    vis, objetos, postos = [], [], {}
    for m in p["moveis"]:
        nome = m["id"]
        x0, y0, x1, y1 = m["rect"]
        arte = MOBILIA[p["id"]][nome]
        vis.append(dict(id=nome, sprite="sprites/"+arte, x=x0, y=y(y0), w=x1-x0+1, h=y(y1)-y(y0)+1))
        objetos.append(dict(id=nome, x=0, y=0, bloqueia=bloqueia([x0,y(y0),x1,y(y1)])))
        postos[nome] = ponto(m["acessos"][-1])
        # Ao engrossar paredes mistas, o posto precisa continuar junto à peça.
        if y0+1 == m["acessos"][-1][1] and y0 == y1:
            postos[nome][1] = y(y1)+1
    def parede(arte, x, base, largura):
        vis.append(dict(id=f"parede_{x}_{base}", sprite="sprites/mov_"+arte,
                        x=x, y=base-1, w=largura, h=1, dy=-6))
    if p["id"] == "oficina":
        parede("oficina_painel_serra",1,4,3)
        parede("casad_janela",6,4,3)
        parede("oficina_prateleira",10,4,3)
        parede("casad_janela",17,8,3)
        parede("casad_quadro",6,19,2)
        parede("casad_janela",14,19,3)
    else:
        parede("casad_janela",6,4,3)
        # Duas mesas juntas formam o balcão de quatro células. Não ampliar os sprites.
        mesa = next(v for v in vis if v["id"] == "balcao")
        mesa.update(w=2)
        vis.append(dict(mesa, id="balcao_direita", x=mesa["x"]+2))
        parede("casad_quadro",1,13,2)
        parede("casad_prateleira_potes",6,13,3)
        parede("casad_janela",12,13,3)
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
