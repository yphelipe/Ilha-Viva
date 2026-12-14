"""Uma peça por execução, prévia local por padrão. Não altera a configuração de autenticação."""
import argparse
import hashlib
import json
import math
import os
from pathlib import Path
from PIL import Image, ImageDraw
import pl
import pl_fluxo as fluxo
import pl_metodo as metodo
from pixellab_saldo import consultar

LOTE = Path("ledger/tinturaria_cabo.json")
DESTINO = "art_candidatos/tinturaria"
CASA = "godot/art/sprites/interior_casa_d.png"
FACHADA = "fachada_casad_tinturaria_cabo"


def guia(nome, tamanho, formas):
    # Apenas gabarito de massa para init_image, nunca textura do jogo.
    im = Image.new("RGBA", tamanho)
    d = ImageDraw.Draw(im)
    for cor, caixa in formas:
        if len(caixa)==4:
            d.rectangle(caixa, fill=cor)
        else:
            d.polygon(caixa, fill=cor)
    arquivo=Path("tools/guias")/(nome+".png")
    if arquivo.exists():
        if Image.open(arquivo).convert("RGBA").tobytes()!=im.tobytes():
            raise ValueError("Gabarito divergente")
    else:
        im.save(arquivo)
    return str(arquivo)


MOVEIS={
    "tear": (48,54,"One small hand weaving loom, two dark chestnut uprights on the same baseline joined by horizontal beams. Vertical cream warp threads on the large loom frame, lower section holds a striped blue and orange woven lamba. Symmetrical front elevation, no side plane."),
    "canteiro": (64,46,"One low wide rectangular wooden planting bed, dark damp soil visible from above, two broad horizontal planks, iron corner pegs. Thin fresh green seedlings along the top of the soil, no fruit. Exact frontal view, flat front edge."),
    "cuba": (32,34,"A round wide open wooden vat of deep indigo blue liquid for dyeing yarn. Dark teak staves, two copper bands, light reflection along elliptical rim. Simple bold outline. Not a closed barrel."),
    "novelos": (32,32,"A small open shallow reed basket full of neatly wound skeins of dyed wool in indigo and saffron and unbleached ivory, visible woven handle."),
}


def gerar(nome):
    if nome=="mostruario":
        rid="mostruario_tinturaria_cabo"
        f=[("#583435",(0,1,45,4)),("#83402d",(1,6,44,31))]
        for x,col,b in [(3,"#a24338",26),(16,"#445678",31),(30,"#c58d42",28)]:
            f.extend([(col,(x,3,x+11,b)),("#f5cf8d",(x,b-8,x+11,b-7)),
                      ("#613438",(x,b-5,x+11,b-5)),("#e9bb77",(x,b-3,x+11,b-3))])
        g=guia(rid,(46,34),f)
        return fluxo.sprite(rid,46,34,"objeto","arquitetura",
            "Display rail with three distinct colored handwoven cotton lamba shawls hanging vertically on a single wooden pole. One rust, one indigo blue and one gold, warm contrasting woven bands, thin fringe at the bottom, bright top-left glints on folds. Front elevation.",
            lot="H3",seed=7685,init_ref=g,init_strength=88,mobiliario_vila=True,
            paleta=["tools/paletas/arquitetura_autoral_v1.png"],destino=DESTINO,shading="detailed shading",detail="highly detailed")
    if nome=="sementeira":
        rid="sementeira_tinturaria_cabo"
        f=[("#523334",(2,6,61,43)),("#915134",(3,7,60,41)),("#d69a52",(4,7,59,9)),
           ("#452d32",(6,10,57,30)),("#a9653c",(2,30,61,42)),("#dd9c62",(2,30,61,32)),
           ("#5c3930",(2,35,61,36))]
        for x in [3,54]:
            f.extend([("#664035",(x,6,x+6,44)),("#c68849",(x+1,7,x+4,42)),
                      ("#4d3438",(x+1,33,x+3,35))])
        for y in [13,19,25]:
            f.append(("#663b37",(11,y,52,y+1)))
        g=guia(rid,(64,46),f)
        return fluxo.sprite(rid,64,46,"objeto","arquitetura",
            "A single raised rectangular wooden planting bed indoors. Open top showing fresh dark earth in three short rows, pegged posts, worn planks and brass nailheads along front. No plants, flowers, ground or background.",
            lot="H3",init_ref=g,init_strength=75,seed=6248,mobiliario_vila=True,
            paleta=["tools/paletas/arquitetura_autoral_v1.png"],destino=DESTINO,shading="detailed shading",detail="highly detailed")
    if nome=="beiral":
        rid="beiral_tinturaria_cabo"
        # Duas águas com calha, testeira sombreada e viga apoiada sobre o anexo.
        f=[("#392932",(48,19,119,27,121,48,54,48)),("#995842",(52,20,117,28,120,42,52,42)),
           ("#d29051",(61,41,120,41,120,43,61,43)),("#433035",(0,48,35,0,72,48)),
           ("#4e5a62",(3,45,35,3,68,45)),("#935534",(4,43,67,46))]
        for y in range(9,44,5):
            a=int((y-3)*0.75)
            f.append(("#313543",(35-a,y,35+a,y+1)))
            for x in range(35-a+3,35+a-1,8):
                f.append(("#677477",(x,y-3,x+1,y-1)))
        f.extend([("#402d30",(25,35,35,17,45,35)),("#b7784c",(28,33,35,21,42,33)),
            ("#462e32",(30,34,40,41)),("#97b5bf",(32,35,38,40))])
        g=guia(rid,(122,50),f)
        return fluxo.sprite(rid,122,50,"objeto","arquitetura",
            "Architectural trim, single steep slate shingled gable and adjoining lower terracotta awning to the right. A tiny attic dormer with glints of sky. Crisp hand carved wood beams along the eaves, shadow underneath, light catching individual slate shingles. Roof only. No walls or ground.",
            lot="H3",init_ref=g,init_strength=72,seed=5292,mobiliario_vila=True,
            paleta=["tools/paletas/arquitetura_autoral_v1.png"],destino=DESTINO,shading="detailed shading",detail="highly detailed")
    if nome=="urdidura":
        rid="urdidura_tinturaria_cabo"
        f=[("#53322c",(2,4,7,53)),("#573128",(40,4,45,53)),("#af734e",(3,5,5,52)),("#d08549",(41,5,43,52)),
           ("#794732",(0,6,47,10)),("#db9b54",(0,6,47,7))]
        for x in range(8,40,2): f.append(("#ecdcc0",(x,11,x,38)))
        f.extend([("#b77746",(1,24,46,26)),("#465b78",(8,29,39,48)),("#c67038",(8,32,39,33)),
           ("#d59956",(8,35,39,36)),("#ddddac",(8,40,39,41)),("#5e3736",(0,46,47,49)),
           ("#c78344",(2,45,45,46))])
        g=guia(rid,(48,56),f)
        return fluxo.sprite(rid,48,56,"objeto","arquitetura",
            "Vertical hand loom. Level wooden beams with copper nails, many fine vertical taut linen threads, striped indigo rug in progress on front roller. Straight front, two feet on same baseline, no side view.",
            lot="H3",seed=9759,destino=DESTINO,init_ref=g,init_strength=110,mobiliario_vila=True,
            paleta=["tools/paletas/arquitetura_autoral_v1.png"],shading="detailed shading",detail="highly detailed")
    if nome=="passo":
        return fluxo.animar("kanto_lenco_tinturaria_cabo","walk",["east"],lot="H4",modo="v3")
    if nome=="direcoes":
        return fluxo.personagem("ref","kanto_lenco_tinturaria_cabo",["art_candidatos/tinturaria/referencia_kanto_32.png",
            "Adult Malagasy dyer Kanto with a gold headband tied around her high black hair bun, ivory sleeves and indigo apron with saffron trim. Keep original height and warm walnut outlines.", 6321],lot="H4")
    if nome=="tecido":
        return fluxo.sprite("tecido_tinturaria_cabo",42,36,"objeto","arquitetura",
            "A single suspended woven Malagasy ceremonial lamba textile displayed flat from a horizontal bamboo rod. Deep indigo fabric with traditional narrow red and gold horizontal stripes, fine cream tassels along lower edge. Front elevation. No wall or floor.",
            lot="H3",seed=7634,destino=DESTINO,paleta=["tools/paletas/arquitetura_autoral_v1.png"],
            mobiliario_vila=True,shading="detailed shading",detail="highly detailed")
    if nome=="hibisco":
        return fluxo.sprite("hibisco_tinturaria_cabo",52,32,"objeto","vegetacao_terreno",
            "A single low wide cluster of leafy green hibiscus plants in full bloom. Four large coral red five-petal flowers with yellow centers, dark green pointed leaves. Outdoor flower bed. No earth, no flowerpots, no container, no grass.",
            lot="H3",seed=5703,destino=DESTINO,shading="detailed shading",detail="highly detailed")
    if nome=="assoalho":
        os.environ["MANTER_FUNDO"]="1"
        return fluxo.sprite("assoalho_tinturaria_cabo",96,80,"objeto","arquitetura",
            "Seamless texture of a flat reclaimed hardwood floor, warm muted light chestnut, entire image covered in horizontal rows of fitted thin boards. Subtle original wood grain, old nailheads, occasional short vertical joins, washed by salt air. Straight overhead view. No walls, objects or border.",
            lot="H3",seed=31495,destino=DESTINO,paleta=["tools/paletas/arquitetura_autoral_v1.png"],shading="detailed shading",detail="highly detailed")
    if nome=="portico":
        return fluxo.sprite("portico_tinturaria_cabo",32,42,"objeto","arquitetura",
            "Single rustic closed arched wooden entry door set in carved dark wood frame, straight-on view, vertical golden planks, iron hinges, small bright brass handle on right, flat stone doorstep at bottom. No walls, no ground or scene.",
            lot="H3",seed=925,destino=DESTINO,paleta=["tools/paletas/arquitetura_autoral_v1.png"],mobiliario_vila=True,
            shading="detailed shading",detail="highly detailed")
    if nome=="lenco":
        rid="lenco_kanto_tinturaria_cabo"
        g=guia(rid,(32,32),[
            ("#473538",(11,2,19,6)),("#3c3235",(9,6,22,14)),("#d69134",(10,6,21,7)),
            ("#bd753f",(11,9,20,15)),("#432d2f",(12,11,13,12)),("#432d2f",(18,11,19,12)),
            ("#b2663a",(9,17,22,21)),("#eee3b7",(9,16,22,19)),("#454b79",(12,17,19,21)),
            ("#434774",(10,21,21,25)),("#db9440",(10,24,21,24)),
            ("#56332e",(11,26,14,29)),("#56332e",(17,26,20,29))])
        return fluxo.sprite(rid,32,32,"personagem","personagens",
            "Adult Malagasy woman textile artisan, warm brown face, high dark curly hair bun with golden head wrap, indigo woven apron with saffron stripe over cream blouse. Friendly dark eyes. Chibi figure centered facing viewer, feet apart, small boots. No tools.",
            lot="H3",seed=11026,destino=DESTINO,init_ref=g,init_strength=76)
    if nome=="fiandeira":
        return fluxo.sprite("fiandeira_kanto_tinturaria_cabo",28,28,"personagem","personagens",
            "Adult Malagasy dyer, chibi proportions. Dark brown skin, round smiling face. High dark curly bun bound with a gold scarf, cream blouse, indigo wrap apron over short leggings and leather boots. Standing centered, facing viewer, full body, empty hands. Soft walnut contour.",
            lot="H3",motor="pixen",seed=6575,destino=DESTINO)
    if nome=="retrato":
        return fluxo.sprite("retrato_kanto_tinturaria_cabo",64,64,"retrato","personagens",
            "Portrait of Kanto, adult Malagasy dyer with warm dark brown skin, high curly hair bun tied in ochre headband, small brass earrings and dark almond eyes. Friendly broad face with warm smile. Indigo apron over cream cotton blouse. No lettering, no frame.",
            lot="H3",seed=577,destino=DESTINO,detail="highly detailed")
    if nome=="empena":
        rid=FACHADA+"_empena"
        formas=[("#503538",(8,44,119,91)),("#b07852",(62,50,116,86)),("#563636",(65,57,111,87)),
            ("#e2ad71",(11,44,64,86)),("#714437",(10,54,13,86)),("#814738",(59,54,63,86)),
            ("#3e3135",(25,51,48,88)),("#854830",(28,54,45,87)),("#c7834b",(30,56,43,83)),
            ("#483036",(39,69,41,71)),("#ba8b68",(23,88,50,92)),
            ("#553c3d",(60,46,60,25,122,38,122,55)),("#5f696f",(62,43,62,26,121,38,121,49)),
            ("#36303d",(2,51,36,3,72,51)),("#5a707a",(6,48,36,7,68,48)),
            ("#513738",(31,2,41,5)),("#543335",(30,25,42,41)),("#bbd2ce",(32,27,40,38)),
            ("#684338",(36,27,36,38))]
        for y in range(14,48,6):
            w=int((y-6)*.72)
            formas.append(("#3e515e",(36-w,y,36+w,y+1)))
        for x,col,yy in [(69,"#a84b39",78),(83,"#424f6a",84),(97,"#daa156",80)]:
            formas.extend([(col,(x,56,x+11,yy)),("#e0b678",(x,yy-6,x+11,yy-5))])
        g=guia(rid,(124,96),formas)
        return fluxo.sprite(rid,124,96,"construcao","arquitetura",
            "A small dye house of warm timber and cream adobe with a steep triangular blue slate gable and a lower right lean-to with striped textiles drying under the rafters. Carved door below the little attic window. Wooden beams, individual weathered shingles, stone base, warm highlights. No ground or landscape.",
            lot="H3",seed=7892,init_ref=g,init_strength=90,destino=DESTINO,shading="detailed shading",detail="highly detailed")
    if nome=="fachada":
        g=guia(FACHADA,(124,94),[
            ("#6a3f36",(8,36,115,91)),("#c98e62",(13,47,110,86)),
            ("#474368",(2,40,20,5,103,5,121,40,121,46,2,46)),
            ("#85605a",(20,4,103,7)),("#573531",(25,52,50,91)),
            ("#966048",(29,56,46,90)),("#3b3641",(60,55,101,78)),
            ("#d4934a",(63,56,72,80)),("#515185",(75,56,85,84)),
            ("#bd6052",(88,56,98,75))])
        return fluxo.sprite(FACHADA,124,94,"construcao","arquitetura",
            "One small Malagasy coastal textile dye workshop. Weathered indigo shingle hip roof with thick eaves and one louvered dormer. Warm clay plaster, dark timber posts, stone footing. Tall closed plank door with latch at left third. Open wooden showroom at right draped with three handwoven striped lamba cloths, ochre, indigo and rust. Empty outside, no people or lettering.",
            lot="H3",paleta=[CASA],init_ref=g,init_strength=78,seed=14236,
            destino=DESTINO,outline=metodo.OUTLINE_CONSTRUCAO,shading="detailed shading",detail="highly detailed")
    if nome=="ateliê":
        return fluxo.sprite(FACHADA+"_tear",126,96,"construcao","arquitetura",
            "Small Malagasy weaving house seen straight from the front. Deep indigo blue tiled pitched roof, thick carved wood eaves, ochre stucco walls, stone foundation, tall plank door on left, three narrow striped red and ochre woven textiles hanging from the veranda at right. Rural artisan dye works. No people. No lettering.",
            lot="H3",motor="bitforge",paleta=[CASA],
            seed=5278,destino=DESTINO,outline=metodo.OUTLINE_CONSTRUCAO,shading="detailed shading",detail="highly detailed")
    if nome=="kanto":
        return fluxo.personagem("scratch","kanto_tinturaria_cabo",["Malagasy adult woman dyer. Deep brown skin, round face, black curls in a high bun tied by saffron headband, dark indigo work apron over short ochre sleeves, bare brown arms, ivory trousers and dark leather slippers. Standing straight, hands empty at sides, full body.", 4936],lot="H3")
    if nome=="varanda":
        return fluxo.sprite(FACHADA+"_varanda",128,100,"construcao","arquitetura",
            "A single wide Malagasy seaside dyer's workshop. Tall teal blue shingle roof with carved gable and projecting eaves. One tall closed wood door on left of cream plaster frontage, covered open porch at right displaying striped woven cloths in indigo, ivory and red. Strong vertical posts on stone base, short steps. Straight horizontal roof ridge. No plants, scenery, people or writing.",
            lot="H3",seed=9437,destino=DESTINO,shading="detailed shading",detail="highly detailed")
    if nome=="artesa":
        return fluxo.sprite("artesa_kanto_tinturaria_cabo",32,32,"personagem","personagens",
            "One adult Malagasy woman dyer. Warm deep brown skin, dark hair tied in a high curly puff with an ochre headband. Cream blouse under indigo apron, short brown boots. Standing still looking south, hands empty at sides, round friendly face, full body.",
            lot="H3",seed=6213,destino=DESTINO)
    if nome=="bancadas":
        rid="bancadas_tinturaria_cabo"
        g=guia(rid,(248,64),[
            ("#693e34",(3,17,62,59)),("#945835",(6,21,59,56)),("#573234",(7,24,58,39)),
            ("#c9905c",(4,17,61,20)),("#be824e",(3,39,62,44)),("#593632",(6,49,59,51)),
            ("#934c34",(76,30,106,30,105,56,101,59,81,59,77,55)),("#d29a55",(75,29,107,38)),
            ("#534478",(77,28,105,35)),("#472d30",(76,49,105,52)),
            ("#704335",(120,9,125,60)),("#704335",(159,9,164,60)),("#b67c4c",(119,12,165,16)),
            ("#ede1b2",(126,17,158,35)),("#575187",(126,36,158,52)),("#c98146",(126,45,158,47)),
            ("#a75e38",(119,53,165,55)),("#784639",(177,12,188,59)),("#c28751",(176,16,189,21)),
            ("#a36e42",(176,38,189,42)),("#cd9553",(176,53,189,57)),
            ("#996842",(201,45,231,45,229,59,205,59)),("#e5b864",(200,44,232,47)),
            ("#484975",(204,36,212,43)),("#db9440",(213,34,222,43)),("#ecd3aa",(222,37,228,43))])
        return fluxo.sprite(rid,248,64,"objeto","arquitetura",
            "Furniture sprite sheet. Five separate workshop items in a horizontal row with transparent gaps. A rectangular wooden planter filled with soil, open copper vat of indigo, upright wooden loom weaving cream threads and indigo stripes, narrow shelf, wicker basket of colorful skeins. All face forward with horizontal front edge. Rich carved wood and metal details.",
            lot="H3",init_ref=g,init_strength=94,mobiliario_vila=True,seed=3116,
            paleta=["tools/paletas/arquitetura_autoral_v1.png"],destino=DESTINO,
            shading="detailed shading",detail="highly detailed")
    if nome=="sala":
        # Uma só cena opaca, nunca uma coleção de kits ou uma fachada.
        os.environ["MANTER_FUNDO"]="1"
        rid="interior_tinturaria_cabo"
        g=guia(rid,(304,160),[
            ("#312029",(0,0,303,159)),("#ad795e",(11,9,207,143)),("#bba16f",(224,9,292,143)),
            ("#865245",(11,8,207,62)),("#714c3a",(224,8,292,62)),
            ("#624033",(9,57,207,64)),("#59382b",(224,57,293,64)),
            ("#624339",(22,15,73,51)),("#82b2b7",(26,18,69,46)),("#583639",(46,16,49,49)),
            ("#694231",(127,10,196,55)),("#bd7855",(135,16,188,50)),
            ("#ae553d",(141,20,150,52)),("#3e5571",(156,20,167,50)),("#dab163",(173,20,181,46)),
            ("#ad805e",(96,141,127,159)),("#ad805e",(207,128,224,143)),
            ("#664635",(209,16,220,125)),("#4f3440",(10,62,206,64)),
            ("#3f4b68",(232,12,242,52)),("#d09e54",(245,12,259,47)),("#974843",(262,12,283,54))])
        return fluxo.sprite(rid,304,160,"objeto","arquitetura",
            "Full rectangular indoor room backdrop, a small coastal textile atelier in Madagascar. Fixed straight-on cutaway, orthogonal floor plan. Two adjoining rooms, large west hall and small east drying room separated by dark timber wall. Top third back wall only has a sunny blue window and racks of indigo, saffron and red woven cloths. Lower two thirds completely clear weathered wood board floor. Heavy dark wall border, doorway gap at bottom. Pixel clusters, lighting from upper left. No people, no furniture on floor.",
            lot="H3",paleta=["tools/paletas/arquitetura_autoral_v1.png"],init_ref=g,init_strength=85,
            seed=14491,destino=DESTINO,shading="detailed shading",detail="highly detailed")
    if nome in MOVEIS:
        w,h,desc=MOVEIS[nome]
        return fluxo.sprite(nome+"_tinturaria_cabo",w,h,"objeto","arquitetura",desc,lot="H3",
            paleta=["tools/paletas/arquitetura_autoral_v1.png"],mobiliario_vila=True,
            destino=DESTINO,seed=2016+len(nome),shading="detailed shading",detail="highly detailed")
    raise ValueError("Peça desconhecida")


def main():
    p=argparse.ArgumentParser()
    p.add_argument("peca")
    p.add_argument("--executar",action="store_true")
    a=p.parse_args()
    # O segredo HTTP fica no processo do proxy. Só selecionar o nome local.
    if not os.getenv(pl.TOKEN_ENV) and os.getenv("PIXELLAB_HTTP_TOKEN"):
        pl.TOKEN_ENV="PIXELLAB_HTTP_TOKEN"
    os.environ["PL_GO"]="0"
    if not gerar(a.peca).get("dry_run"):
        raise SystemExit("Prévia recusada")
    if not a.executar:
        return
    lote=json.loads(LOTE.read_text())
    d=pl.load_ledger()
    if any("tinturaria_cabo" in e["id"] and e["id"] not in lote["recibos"] for e in d["entries"]):
        raise SystemExit("Registrar e inspecionar o último original primeiro")
    if any(v["peca"]==a.peca for v in lote["recibos"].values()):
        raise SystemExit("Peça já pedida")
    status, msg=consultar()
    print(msg,flush=True)
    if status or d.get("bloqueio_financeiro"):
        raise SystemExit("Conciliar antes de continuar")
    os.environ["PL_GO"]="1"
    res=gerar(a.peca)
    if not res.get("ok"):
        raise SystemExit("Parar e conferir recibo. Não repetir.")

if __name__=="__main__":
    main()
