"""Uma peça por execução, prévia local por padrão. Não altera a configuração de autenticação."""
import argparse
import os
from pathlib import Path
from PIL import Image, ImageDraw
import pl
import pl_fluxo as fluxo
from pixellab_saldo import consultar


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

PALETA=["tools/paletas/arquitetura_autoral_v1.png"]
DESTINO="art_candidatos/enseada_fibras"

def gerar(nome):
    rid=nome+"_enseada_fibras"
    def madeira(w,h,formas,desc,seed,peso=80,fam="objeto"):
        return fluxo.sprite(rid,w,h,fam,"arquitetura",desc,
            lot="H3",init_ref=guia(rid,(w,h),formas),init_strength=peso,
            seed=seed,mobiliario_vila=True,paleta=PALETA,destino=DESTINO,
            shading="detailed shading",detail="highly detailed")
    if nome=="direcoes":
        return fluxo.personagem("ref","bako_enseada_fibras",["art_candidatos/enseada_fibras/referencia_bako_32.png",
            "Malagasy basket maker Bako. Preserve the broad striped golden straw brim, visible eyes under hat and short black beard, sea green shirt, ochre belt and a little coil of golden fiber in one hand. Preserve the original body and boot size.", 8723],lot="H4")
    if nome=="marcha":
        return fluxo.animar("bako_enseada_fibras","walk",["east"],lot="H4",modo="v3")
    if nome=="volta":
        return fluxo.animar("bako_enseada_fibras","walk",["west"],lot="H4",modo="v3",
            acao_txt="Side view walk cycle facing left. Small steady alternating strides with two dark boots visibly touching the ground. Both elbows bent, hands high at belt level holding a small golden raffia bundle against chest. Stable head, broad striped straw brim, green shirt, dark trousers. Feet fully inside frame, only the shoes reach the baseline.")
    if nome=="tendal":
        f=[("#402932",(4,4,10,42)),("#402932",(61,4,67,42)),("#9c5934",(1,6,70,10)),("#c48747",(3,29,68,33))]
        for x in (10,24,38,52):
            f.extend([("#e6b858",(x,4,x+10,27)),("#fff0b5",(x+2,6,x+3,24)),("#924d36",(x,12,x+10,14))])
        return madeira(72,44,f,"Broad wooden drying rack. Four hanging bunches of drying golden raffia leaves with long thin fibrous ends tied by rust cords over one straight horizontal pole. Two vertical chestnut uprights, pegged feet, light from upper left. Front elevation, level base, no ground.",7811)

    if nome=="ponte":
        f=[("#453235",(1,16,126,55)),("#714131",(2,14,125,52))]
        for x in range(2,126,8):
            f.extend([("#b07644",(x,14,x+6,49)),("#d6a16a",(x,14,x+1,48))])
        for y in (4,44):
            f.extend([("#432d2d",(0,y+3,127,y+7)),("#bd7c42",(0,y+2,127,y+4))])
            for x in (1,34,88,120):
                f.extend([("#613b2c",(x,y,x+6,y+15)),("#e2ae71",(x,y,x+6,y+3)),("#d4a253",(x,y+6,x+6,y+7))])
        return madeira(128,64,f,"One straight long wooden footbridge spanning from left to right. Seen from above looking south. Walkway of vertical planks of warm weathered teak. Parallel horizontal rope handrails along north and south edges, upright low posts wrapped in straw rope, strong shaded underside. Both short ends open for foot traffic. No water, ground, banks, steps or people.",8853,110)
    if nome=="trancaria":
        f=[("#613636",(8,39,116,89)),("#dfab6e",(11,45,113,84)),
           ("#804236",(2,46,18,6,91,6,121,46,121,51,2,51)),("#ae6736",(3,41,20,3,93,3,120,41)),
           ("#503236",(32,52,55,88)),("#945534",(35,55,52,87)),("#58332c",(65,55,107,78)),("#517273",(68,57,104,75))]
        for x in (10,57,110): f.append(("#744033",(x,48,x+4,85)))
        for x in (69,83,97): f.extend([("#bb7836",(x,65,x+9,78)),("#f1c575",(x-1,65,x+10,68))])
        return madeira(124,92,f,"Malagasy basket weavers cottage. Wide thick hip roof of layered straw thatch with carved ridge finials, bright individual straw clusters and deep shade beneath eaves. Honey plaster walls with timber bracing. Tall teak doorway on left. Veranda on right showing woven baskets. Stone foundations, no terrain.",7287,75,"construcao")
    if nome=="bako":
        f=[("#352931",(10,6,21,14)),("#9e5338",(11,9,20,16)),("#3e302b",(12,15,19,17)),
           ("#793931",(7,7,24,8)),("#cb8844",(10,3,21,7)),("#eac17a",(8,6,23,7)),
           ("#27535a",(10,18,21,25)),("#b76437",(8,19,10,24)),("#a85631",(21,19,23,24)),
           ("#e7b362",(10,23,21,24)),("#4c3630",(11,26,14,30)),("#4c3630",(17,26,20,30))]
        return fluxo.sprite(rid,32,32,"personagem","personagens",
            "Adult Malagasy male basket maker Bako. Broad straw sunhat with rust ribbon, dark brown skin, little black beard, dark eyes. Sea green short sleeved shirt, ochre woven belt, dark trousers, brown leather sandals. Standing still facing south in chibi proportions, empty hands.",
            lot="H4",seed=8461,destino=DESTINO,init_ref=guia(rid,(32,32),f),init_strength=77)
    if nome=="galpao":
        f=[("#392525",(7,38,117,78)),("#483739",(13,43,112,76)),
           ("#4a585a",(0,37,17,8,107,8,123,37,123,44,0,44)),("#8f9b84",(16,7,108,10))]
        for x in (8,42,78,110): f.extend([("#804b34",(x,40,x+5,80)),("#c07f4a",(x,43,x+2,77))])
        for x in (18,29,87,98): f.extend([("#ce8e4a",(x,45,x+7,67)),("#ffdb9d",(x+2,46,x+4,65))])
        return madeira(124,84,f,"Open wood drying barn with a broad sea green patinated metal roof, thick timber beams. Wide dark open central bay for entry with a threshold. Two side bays shaded under roof with golden bundles of raffia leaves hanging from rafters. Salt stained wood, rafters under shadowed eaves, vertical braces. No ground.",8573,82,"construcao")
    if nome=="junco":
        return fluxo.sprite(rid,40,44,"objeto","vegetacao_terreno",
           "One compact tussock of Malagasy mat sedge, many slender arching green blades of leaves with warm yellow green tips, three tall golden brown umbrella seed heads. Narrow dark base. No dirt, no rocks, no flowers.",
           seed=7251,lot="H3",destino=DESTINO)
    if nome in ("saleta","ventilado"):
        casa=nome=="saleta"
        os.environ["MANTER_FUNDO"]="1"
        f=[("#30222a",(0,0,239,159)),("#c69764" if casa else "#8e7463",(15,59,224,143)),("#be7542" if casa else "#54433e",(12,8,227,61)),("#73422d",(13,57,226,64)),("#b98451",(112,141,127,159))]
        for y in range(73,143,12):f.append(("#ab794f" if casa else "#705647",(16,y,223,y)))
        for x in ([31,148] if casa else [21,96,169]):
            f.extend([("#583635",(x,12,x+46,51)),("#89b8bb",(x+4,15,x+42,46))])
            if casa:f.extend([("#714932",(x+21,14,x+24,49)),("#714932",(x+2,31,x+44,33))])
            else:
                for y in range(17,48,7): f.append(("#976447",(x,y,x+46,y+3)))
        if casa:f.append(("#995735",(82,14,141,50)))
        return fluxo.sprite(rid,240,160,"objeto","arquitetura",
            "Full rectangular indoor cutaway room background, orthogonal. "+("Warm Malagasy basket weaving workshop. Bright turquoise sky through two wood framed windows, woven round wall baskets in between, warm red plaster on top third of picture. Honey colored hardwood floor." if casa else "Old coastal drying shed. Three broad louvered windows with slanted wooden shutters let light into the dark timber back wall. Grey weathered plank floor with dramatic pools of sunlight.")+" Empty flat floor completely covering lower two thirds, dark thick perimeter. Bottom center doorway. No furniture on floor or people.",
            lot="H3",paleta=PALETA,init_ref=guia(rid,(240,160),f),init_strength=80,
            seed=9173 if casa else 519,destino=DESTINO,shading="detailed shading",detail="highly detailed")
    if nome=="rosto":
        return fluxo.sprite(rid,64,64,"retrato","personagens",
            "Portrait of Bako, a middle aged Malagasy basket maker, deep brown skin, kind dark eyes, short curly black beard, broad brimmed golden straw hat with a red band, sea green work shirt. Smile lines, warm smile, rounded nose. No lettering, no frame.",
            lot="H4",seed=742,destino=DESTINO,detail="highly detailed")
    if nome=="bancada":
        f=[("#683735",(4,16,75,31)),("#d69e5e",(5,13,74,23)),("#553337",(4,23,75,25)),
           ("#79462c",(6,25,12,39)),("#843d2f",(67,25,73,39)),("#efc874",(19,10,54,34))]
        for x in range(21,55,5):f.append(("#c07b39",(x,12,x+2,34)))
        for y in (15,23,28):f.append(("#8d4b2b",(20,y,54,y+2)))
        f.extend([("#855434",(57,8,71,15)),("#ca8e4c",(59,5,69,14))])
        return madeira(80,42,f,"Hand weaving workbench. Wide flat wooden table, thick level front edge, two squat legs. A partially woven raffia strap draped over its center with cream and rust diamond patterns and a fringe. Small coil of fiber and wooden shuttle on tabletop.",6704,65)
    if nome=="molho":
        return fluxo.sprite(rid,48,34,"objeto","vegetacao_terreno",
           "Four compact green bundles of freshly cut wet long narrow reeds tied with brown string at the top hanging straight down side by side like tassels, dark green with light mint highlights. No frame or pot.",seed=6302,lot="H3",destino=DESTINO)
    if nome=="cessia":
        return fluxo.sprite(rid,52,38,"objeto","arquitetura",
           "Display of three nested oval woven raffia baskets with terracotta red zigzag patterns. Dark opening visible from above, two high curved loop handles. Set on the ground together, no floor or shelf.",seed=8441,lot="H3",destino=DESTINO,paleta=PALETA,mobiliario_vila=True)
    if nome=="broto":
        return fluxo.sprite(rid,32,32,"objeto","vegetacao_terreno",
           "A very low wide cut clump of wetland sedge. Short yellow cut reed stubble in the middle, several fresh green leaf shoots arching out of the sides, flat base, no soil or flowers.",seed=4521,lot="H3",destino=DESTINO)
    if nome=="veneziana":
        f=[("#4c2f2e",(1,1,32,32)),("#30242a",(3,4,29,29))]
        for y in range(5,29,5): f.extend([("#ad683c",(4,y,29,y+2)),("#edb570",(5,y,28,y))])
        return madeira(34,34,f,"One rectangular teak louvered shutter. Straight horizontal slats with dark gaps. Chunky square wooden frame, bright wood grain and corner bolts. Front elevation.",6576,80)
    if nome=="cobertura":
        f=[("#382734",(1,41,118,47)),("#385359",(0,38,16,5,102,5,119,38,119,42,0,42))]
        for x in range(3,119,7):
            f.append(("#69867d",(16+(x-3)*86//116,6,x,40,x+2,40,18+(x-3)*86//116,6)))
        f.extend([("#927153",(13,3,105,7)),("#cb9861",(1,39,118,40)),
            ("#483133",(43,28,60,9,77,28,77,39,43,39)),("#a47045",(48,24,71,36))])
        for y in (25,29,33): f.append(("#493335",(49,y,70,y+2)))
        return madeira(120,48,f,"Isolated broad roof of tropical coastal drying shed with central triangular louvered dormer. Weathered muted turquoise metal standing seams, individually highlighted ridges vertical down slope, rusty spots. Deep carved wooden fascia, pegged rafters. Sunlit ridgepoles. Roof only.",3564,61)
    if nome=="palhoca":
        f=[("#45262b",(0,43,119,50)),("#99603c",(0,44,13,5,105,5,119,44))]
        for y in (9,17,26,35,43):
            w=int(y*.31)
            f.extend([("#c48543",(15-w,y,104+w,y+2)),("#f4b86a",(17-w,y,99+w,y))])
        f.extend([("#78422d",(13,4,104,7)),("#ddad6d",(12,4,102,5))])
        return madeira(120,52,f,"Just one thick woven golden thatched roof of a tropical artisan cottage. Five layered overlapping rows of short textured raffia straw bundles, frayed ends shading each row. Ridge capped with a bamboo log tied with rope. Deeply shaded timber rafters under eaves, angled hips, rich warm texture, no walls.",7114,56)
    if nome=="faixa":
        return fluxo.sprite(rid,36,32,"objeto","arquitetura","Handcrafted woven raffia sash rolled into a spiral on the left and draped down on the right. Ivory and burnt red chevron weave, saffron fringe on one end.",lot="H3",seed=7993,destino=DESTINO,paleta=PALETA)
    if nome=="alpendre":
        f=[("#784131",(1,9,115,14)),("#a96840",(4,2,110,3,117,10,1,10))]
        for x in (3,54,111):
            f.extend([("#582f29",(x,8,x+4,44)),("#bb7341",(x,12,x+2,41))])
        return madeira(118,46,f,"An open carved veranda frame. Three slim timber posts holding up a very shallow brown shingled awning at the top. Dark shade beneath awning. Two large fully transparent openings to see through it. No floor, doors, walls or handrails.",8934,85)
    raise ValueError(nome)


def executar(peca,pago):
    pl.TOKEN_ENV="PIXELLAB_HTTP_TOKEN"
    os.environ["PL_GO"]="0"
    if not gerar(peca).get("dry_run"):
        raise SystemExit("Prévia recusada")
    if not pago:
        return
    d=pl.load_ledger()
    id_peca={"volta":"H4_anim_bako_enseada_fibras_walk_west","direcoes":"H4_char_bako_enseada_fibras","marcha":"H4_anim_bako_enseada_fibras_walk_east"}.get(peca)
    if any(e["id"]==id_peca if id_peca else e["id"].endswith("_"+peca+"_enseada_fibras") for e in d["entries"]):
        raise SystemExit("Pedido repetido")
    status,msg=consultar()
    print(msg,flush=True)
    if status or d.get("bloqueio_financeiro"):
        raise SystemExit("Conciliar")
    os.environ["PL_GO"]="1"
    res=gerar(peca)
    e=pl.load_ledger()["entries"][-1]
    print(e.get("job_id"),e.get("actual"),e.get("balance_after"))
    if not res.get("ok") or e["status"]!="settled" or e["actual"]!=e["estimate"] or consultar()[0]:
        raise SystemExit("Parar e conferir. Não repetir.")


if __name__=="__main__":
    parser=argparse.ArgumentParser()
    parser.add_argument("peca")
    parser.add_argument("--executar",action="store_true")
    args=parser.parse_args()
    executar(args.peca,args.executar)
