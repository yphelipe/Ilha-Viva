"""Gate de acabamento por finalidade. Nenhuma chamada API; nenhum PNG produzido."""
import hashlib
import itertools
import json
from collections import deque
from pathlib import Path
from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
CHAVES = {"".join(k) for k in itertools.product("lu", repeat=4)}
CLASSES = {"praca", "servico"}
def paleta(im):
    return set(im.convert("RGBA").getdata())
def validar_imagens(imgs):
    assert set(imgs)==CHAVES, "familia incompleta"
    assert all(i.size==(16,16) for i in imgs.values()), "tile fora de 16px"
    baixo=paleta(imgs["llll"])
    alto=paleta(imgs["uuuu"])
    assert baixo and alto and not (baixo & alto), "paletas base/acabamento ambiguas"
    assert all(px[3]==255 for px in baixo|alto), "bases devem ser opacas"
    for k,im in imgs.items():
        cores=list(im.convert("RGBA").getdata())
        n=sum(p not in baixo and p[3]>0 for p in cores)
        if k=="llll":
            assert n==0
        elif k=="uuuu":
            assert n==256
        else:
            assert 0<n<256, f"transicao sem dois materiais: {k}"
def testar_validador():
    # Imagens sinteticas exclusivamente em memoria para testar o gate.
    imgs={}
    for k in CHAVES:
        im=Image.new("RGBA",(16,16))
        for y in range(16):
            for x in range(16):
                q=(2 if y>=8 else 0)+(1 if x>=8 else 0)
                im.putpixel((x,y),(100,140,60,255) if k[q]=="l" else (170,160,150,255))
        imgs[k]=im
    validar_imagens(imgs)
    for ruim in ({k:v for k,v in imgs.items() if k!="lllu"}, {**imgs,"uuuu":imgs["llll"]}, {**imgs,"lllu":imgs["uuuu"]}):
        try:
            validar_imagens(ruim)
        except AssertionError:
            continue
        raise AssertionError("gate aceitou familia defeituosa")
def main():
    d=json.loads((ROOT/"godot/data/farm_layout.json").read_text())
    cfg=json.loads((ROOT/"godot/data/materiais_terreno.json").read_text())
    assert cfg["schema"]==1 and set(cfg["familias"])==CLASSES
    assert set(d["superficies"])==CLASSES
    total=set()
    zonas={}
    for nome,coords in d["superficies"].items():
        cells={tuple(c) for c in coords}
        assert cells and len(cells)==len(coords) and not total&cells, nome
        for x,y in cells:
            assert 0<=x<d["w"] and 0<=y<d["h"] and d["rows"][y][x]=="p"
            assert all(d["rows"][yy][xx] not in "fw" for yy in range(max(0,y-1),min(d["h"],y+2)) for xx in range(max(0,x-1),min(d["w"],x+2)))
        start=next(iter(cells)); seen={start}; q=deque([start])
        while q:
            x,y=q.popleft()
            for dx,dy in [(1,0),(-1,0),(0,1),(0,-1)]:
                c=(x+dx,y+dy)
                if c in cells and c not in seen:
                    seen.add(c);q.append(c)
        assert seen==cells, "zona desconectada: "+nome
        total|=cells;zonas[nome]=cells
    assert (57,21) in zonas["praca"] and (75,16) in zonas["servico"]
    assert all((x+dx,y+dy) not in zonas["servico"] for x,y in zonas["praca"] for dx in [-1,0,1] for dy in [-1,0,1]), "acabamentos se sobrepoem na transicao"
    man=json.loads((ROOT/"godot/art/MANIFEST.json").read_text())["assets"]
    ledger=json.loads((ROOT/"ledger/pixellab_ledger.json").read_text())
    ativos=[]
    for nome,spec in cfg["familias"].items():
        rid=spec["tileset"]
        assert rid.isidentifier() and rid.startswith(nome+"_")
        if spec["status"]=="pendente":
            continue
        assert spec["status"]=="candidato_em_cena"
        pasta=ROOT/"godot/art/terrain"/rid
        assert {p.stem for p in pasta.glob("*.png")}==CHAVES
        imgs={};origens=set()
        for k in CHAVES:
            p=pasta/(k+".png");a=man["terrain/"+rid+"/"+k]
            assert a["file"]==str(p.relative_to(ROOT)) and a["sha256"]==hashlib.sha256(p.read_bytes()).hexdigest()
            assert "PixelLab /create-tileset" in a["source"] and a["status"] in ("candidato","em_revisao_diretriz","aprovado_em_cena")
            origens.add(a["ledger_id"])
            imgs[k]=Image.open(p).convert("RGBA")
        assert len(origens)==1
        assert any(e["id"] in origens and e["status"]=="settled" and e["endpoint"]=="/create-tileset" and float(e.get("actual",0))>0 and e["category"] in ("vegetacao_terreno","vegetacao","terreno") for e in ledger["entries"]), "origem nao autorizada/liquidada"
        validar_imagens(imgs); ativos.append(nome)
    testar_validador()
    print("MATERIAIS_TERRENO_OK", {k:len(v) for k,v in zonas.items()}, "ativos:",ativos,"3 mutacoes detectadas")
if __name__=="__main__":
    main()
