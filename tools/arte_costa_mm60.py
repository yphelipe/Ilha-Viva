"""Um único ensaio autorizado por ID. Não repete nem promove saídas."""
import argparse
import os
from pathlib import Path
from PIL import Image, ImageDraw
from guias_cafe_mm49 import CORES
import pl
from pl_fluxo import sprite
from pixellab_saldo import consultar

def preparar(rid):
    # Massas de construção na escala do mundo. Jamais exportadas.
    if rid=="veludo_praia_mm60":
        im=Image.new("RGBA",(36,36))
        d=ImageDraw.Draw(im)
        for x,y,r,k in [(17,22,8,1),(11,18,6,3),(24,18,6,4),(18,12,7,5)]:
            d.ellipse((x-r,y-r,x+r,y+r),fill=CORES["vegetacao"][k])
        for x,y in [(10,17),(18,10),(22,14),(26,19)]:
            d.ellipse((x-1,y-1,x+1,y+1),fill=CORES["palha_luz"][4])
        return im,"vegetacao_terreno",False,("One compact windswept Madagascar beach naupaka shrub, asymmetrical mound with rounded thick broad leaves in distinct clusters, dark blue-green shade at base, pale olive sunlit tips, a few tiny white fan flowers. Short low plant firmly rooted, no visible soil, no sand, no pot, transparent outside foliage, viewed slightly from above, native farm RPG scale.")
    if rid=="vigia_mare_mm60":
        im=Image.new("RGBA",(64,48))
        d=ImageDraw.Draw(im)
        m=CORES["madeira"]
        for x in (12,48):
            d.rectangle((x,7,x+3,39),fill=m[4])
        d.rectangle((15,23,48,27),fill=m[6])
        d.rectangle((15,28,48,31),fill=m[4])
        d.rectangle((28,17,42,22),fill=CORES["palha_luz"][2])
        d.rectangle((13,9,22,14),fill=CORES["acentos"][4])
        return im,"objetos_ui",True,("Single small fishing lookout workbench at eye level from a slightly elevated front view. Two thick vertical timber bollards, a narrow red wind pennant tied to the left post, a level weathered teak worktop with a small open logbook resting on it. Broad visible front fascia, short feet on same baseline. Washed wood, muted cream paper, dark braided bindings. No ground, no words, no backdrop.")
    if rid=="graminea_duna_mm60":
        im=Image.new("RGBA",(36,36))
        d=ImageDraw.Draw(im)
        for i,(x,y) in enumerate([(4,20),(6,13),(12,7),(15,14),(21,6),(28,10),(30,17),(31,21)]):
            d.polygon([(x,y),(21+i-4,28),(13+i,28),(x+1,y+5)],fill=CORES["vegetacao"][2+i%4])
        for x,y in [(11,6),(20,4),(27,9)]:
            d.line((17,27,x,y),fill=CORES["palha_luz"][2])
            d.line((x+1,y+4,x-1,y),width=2,fill=CORES["palha_luz"][4])
        return im,"vegetacao_terreno",False,("One loose tuft of coastal Indian Ocean dune grass, slender swept olive and cool green blades in a fan bending left, three small oat straw seed heads blown by salt wind, dark short stem bases meeting flat baseline, open gaps between clusters. Transparent to roots, no patch of soil, no shadow, no flowers, no rock. Slightly elevated frontal view.")
    if rid=="tamanu_mm60":
        im=Image.new("RGBA",(64,76))
        d=ImageDraw.Draw(im)
        d.polygon([(26,67),(31,59),(28,30),(39,26),(35,54),(39,67)],fill=CORES["madeira"][3])
        for x,y,r,k in [(34,33,17,1),(20,31,12,2),(46,29,10,2),(41,22,13,4),(22,22,12,4),(30,17,12,5)]:
            d.ellipse((x-r,y-r,x+r,y+r),fill=CORES["vegetacao"][k])
        return im,"vegetacao_terreno",False,("Single mature evergreen tamanu tree of Madagascar's coastal forest. Broad dome of glossy rounded deep jade leaves on layered irregular branches. Compact golden olive highlights at upper left, shadowed blue green lower boughs. A single short exposed sturdy warm brown trunk ending exactly at bottom center, narrow root flare, tree standing upright. No visible soil or ground, no grass, no shadow, no fruit. Full silhouette, cozy life sim town scale, viewed slightly from above.")
    raise ValueError(rid)

if __name__=="__main__":
    ap=argparse.ArgumentParser()
    ap.add_argument("id",choices=["tamanu_mm60","graminea_duna_mm60","veludo_praia_mm60","vigia_mare_mm60"])
    ap.add_argument("--executar",action="store_true")
    args=ap.parse_args()
    rid=args.id
    im,cat,frente,desc=preparar(rid)
    guia=Path("tools/guias")/(rid+".png")
    if not guia.exists():
        im.save(guia)
    if Image.open(guia).convert("RGBA").tobytes()!=im.tobytes():
        raise ValueError("máscara alterada")
    if args.executar:
        if any(e["id"].endswith("_"+rid) for e in pl.load_ledger()["entries"]):
            raise SystemExit("Recibo já registrado")
        if consultar()[0]!=0:
            raise SystemExit("Concilie a conta")
    os.environ["PL_GO"]="1" if args.executar else "0"
    res=sprite(rid,*im.size,"objeto",cat,desc,lot="H3",init_ref=str(guia),
               init_strength=95,motor="pixflux",destino="art_candidatos/mm60",
               view="side",mobiliario_vila=frente,outline="selective outline",
               shading="detailed shading",detail="highly detailed")
    raise SystemExit(0 if res.get("ok") or res.get("dry_run") else 2)
