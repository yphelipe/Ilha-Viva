"""MM14-V: auditoria de transicoes Wang e composicao de cena.
Nao gera/modifica arte do jogo. Diagnostico offline dos PNG PixelLab existentes.
Avisos de canto/contraste precisam de inspecao em cena; nao sao aceite artistico.
"""
import json
from collections import Counter
from itertools import product
from pathlib import Path
from PIL import Image
ROOT=Path(__file__).resolve().parents[1]
CHAVES=["".join(v) for v in product("lu",repeat=4)]
def mascara(im,base):
    im=im.convert("RGBA")
    return [[im.getpixel((x,y))[3]>0 and im.getpixel((x,y)) not in base for x in range(16)] for y in range(16)]
def cantos(m):
    # Janela interior de 4x4 em cada canto; evita concluir pela cor de 1 pixel.
    return [sum(m[y][x] for y in range(oy,oy+4) for x in range(ox,ox+4))/16 for ox,oy in [(0,0),(12,0),(0,12),(12,12)]]
def diagnostico(imgs):
    base=set(imgs["llll"].convert("RGBA").getdata())
    topo=set(imgs["uuuu"].convert("RGBA").getdata())
    masks={k:mascara(imgs[k],base) for k in CHAVES}
    out={"avisos_cantos":[],"pixels_fora_paleta":{},"cobertura":{}}
    for k,m in masks.items():
        c=cantos(m)
        out["cobertura"][k]=[round(v,2) for v in c]
        for i,v in enumerate(c):
            # Canto quase inteiro do lado contrario e forte indicio de rotulo trocado.
            if (k[i]=="u" and v<=.125) or (k[i]=="l" and v>=.875):
                out["avisos_cantos"].append({"tile":k,"canto":["NW","NE","SW","SE"][i],"fracao_superior":round(v,2)})
        outras=set(imgs[k].convert("RGBA").getdata())-(base|topo)
        if outras:
            out["pixels_fora_paleta"][k]=sum(p in outras for p in imgs[k].convert("RGBA").getdata())
    def lum(cores):
        pesos=Counter(cores)
        n=sum(pesos.values())
        return sum((.2126*p[0]+.7152*p[1]+.0722*p[2])*q for p,q in pesos.items())/max(n,1)
    a=imgs["llll"].convert("RGBA").getdata()
    b=imgs["uuuu"].convert("RGBA").getdata()
    out["delta_luminancia_media"]=round(abs(lum(a)-lum(b)),1)
    return out
def fixture():
    imgs={}
    for k in CHAVES:
        im=Image.new("RGBA",(16,16))
        for y in range(16):
            for x in range(16):
                q=(2 if y>=8 else 0)+(1 if x>=8 else 0)
                im.putpixel((x,y),(80,110,50,255) if k[q]=="l" else (150,140,130,255))
        imgs[k]=im
    assert not diagnostico(imgs)["avisos_cantos"]
    # Gate antigo aceitaria: ambos materiais presentes, mas os cantos invertidos.
    ruim={**imgs,"lllu":imgs["ulll"]}
    assert len(diagnostico(ruim)["avisos_cantos"])==2
def main():
    fixture()
    d=json.loads((ROOT/"godot/data/farm_layout.json").read_text())
    cfg=json.loads((ROOT/"godot/data/materiais_terreno.json").read_text())
    result={"praca_celulas":len(d["superficies"]["praca"]),"familias":{},"observacao":"Sem diagnostico de arte pendente; revisar escala de pedra, acabamento e contraste em cena."}
    for nome,spec in cfg["familias"].items():
        if spec["status"]!="candidato_em_cena":
            continue
        pasta=ROOT/"godot/art/terrain"/spec["tileset"]
        imgs={k:Image.open(pasta/(k+".png")) for k in CHAVES}
        if any(im.size!=(16,16) for im in imgs.values()):
            raise ValueError("Tile fora de 16px: "+nome)
        result["familias"][nome]=diagnostico(imgs)
    print("AUDITORIA_TRANSICOES_VISUAIS",json.dumps(result,ensure_ascii=False))
    print("AUDITORIA_TRANSICOES_FIXTURE_OK")
if __name__=="__main__":
    main()
