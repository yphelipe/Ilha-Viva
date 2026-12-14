"""Peças do Caminho dos Pescadores. Sem --executar só valida o corpo."""
import argparse
import os
from arte_fibras import guia, PALETA
from pixellab_saldo import consultar
import pl
import pl_fluxo as fluxo

def gerar(peca):
    nome=peca+"_pescadores"
    def painel(w,h,formas,desc,seed,peso=78,fundo=False):
        if fundo:
            os.environ["MANTER_FUNDO"]="1"
        return fluxo.sprite(nome,w,h,"objeto","arquitetura",desc,lot="H3",
            init_ref=guia(nome,(w,h),formas),init_strength=peso,seed=seed,
            paleta=PALETA,destino="art_candidatos/pescadores",
            mobiliario_vila=not fundo,shading="detailed shading",detail="highly detailed")
    if peca=="carta":
        formas=[("#532c26",(2,6,51,6,55,26,0,26)),("#e1b977",(4,5,50,5,53,24,2,24)),
            ("#a6c1b5",(8,7,47,22)),("#e5c185",(8,8,23,8,20,12,28,16,15,21,8,22)),
            ("#a27745",(8,12,20,14,17,18,8,20)),("#f1cd89",(38,13,42,17)),
            ("#73452c",(1,3,6,27)),("#ffdf96",(2,4,5,24)),("#673d30",(48,3,54,26)),("#ffdda1",(49,4,53,24))]
        return painel(56,32,formas,"Only a small nautical chart unrolled flat across a tabletop, seen from high above. Horizontal aged parchment with curled ends on both sides. Pale blue sea, ink coastline of an ochre island and a tiny compass rose. Isolated paper only, no writing, no furniture.",5733,74)
    if peca=="vigia":
        f=[("#402832",(2,2,44,34)),("#96623e",(4,4,42,32)),("#7cc3d0",(7,6,39,30)),("#45889e",(7,19,39,30)),("#e7e4c5",(13,14,19,17)),("#654034",(22,5,24,32)),("#9f603c",(0,31,46,35))]
        return painel(48,38,f,"Framed wooden cabin window. Through two clear panes a tiny view of turquoise ocean meeting the bright morning sky, one white cloud. Mahogany casement, thick sunlit windowsill, flush frontal alignment.",9227,80)
    if peca=="banco":
        f=[("#4c292a",(6,14,11,28)),("#512e2a",(40,14,45,28)),("#553326",(2,15,49,20)),("#d69555",(2,14,5,7,46,7,49,14)),("#91503a",(4,10,47,10))]
        return painel(52,32,f,"Low narrow backless wooden bench with a plank seat, two squat straight feet. Honey teak grain, worn dark red ends and two iron pegs. Horizontal front apron in shadow. No backrest.",1234,84)
    if peca=="abrigo":
        f=[("#281d25",(0,0,239,159)),("#806e5c",(15,59,224,143)),("#37545d",(12,8,227,61)),("#613828",(13,57,226,64)),("#b98451",(112,141,127,159))]
        for y in range(73,143,12): f.append(("#5a4b43",(16,y,223,y)))
        for x in (14,68,169,221): f.extend([("#402628",(x,7,x+6,62)),("#956344",(x+1,8,x+3,61))])
        for x in (28,179):
            for y in range(16,46,6): f.append(("#8a9e99",(x,y,x+31,y+2)))
        f.extend([("#412c28",(12,5,226,12)),("#b4743c",(73,19,169,23))])
        return painel(240,160,f,"Full rectangular cutaway interior background of a Malagasy fisherman's boat shed, front 3/4. Blue painted salt weathered vertical boards, thick dark rafters and two horizontal louver vents at far sides of the rear wall, pegs across center. Empty worn grey hardwood plank floor covering lower two thirds, amber stripes of sunlight, deep dark perimeter shadow. Opening at bottom center. No objects on floor, no people.",9785,81,True)
    if peca=="remendo":
        f=[("#592d29",(2,14,90,23)),("#b27a4e",(2,14,7,4,84,4,90,14)),("#69382c",(6,21,12,36)),("#643528",(79,21,86,36)),("#ae8152",(9,29,85,31)),("#556e66",(27,7,68,7,64,27,33,27))]
        for x in range(31,63,6): f.append(("#bcad77",(x,9,x+4,26)))
        return painel(94,40,f,"One wide straight teak net mending workbench. Coarse open knotted fishing net draped over the middle of the horizontal front. A wood netting shuttle and spool of twine on the right. Strong two square legs and lower cross brace. No chair.",4365,75)
    if peca=="boias":
        f=[("#5c4239",(1,4,71,7))]
        for x,y in [(10,29),(33,24),(56,32)]:
            f.extend([("#ebbe80",(x,6,x+2,y)),("#8f3428",(x-7,y-11,x+8,y+5)),("#e56935",(x-5,y-10,x+6,y+3)),("#ede0ac",(x-5,y-4,x+6,y-1))])
        return painel(74,40,f,"Three distinct red clay and ivory striped round fishing net floats hanging on short cords from one slim horizontal teak wall rail, uneven lengths, small glints, dark knots and warm rope loops.",9347,67)
    raise ValueError(peca)

def rodar(peca,pagar):
    pl.TOKEN_ENV="PIXELLAB_HTTP_TOKEN"
    os.environ["PL_GO"]="0"
    if not gerar(peca).get("dry_run"):
        raise SystemExit("Prévia recusada")
    if not pagar:
        return
    d=pl.load_ledger()
    if any(e["id"].endswith(peca+"_pescadores") for e in d["entries"]):
        raise SystemExit("Pedido já registrado")
    codigo,msg=consultar()
    print(msg,flush=True)
    if codigo or d.get("bloqueio_financeiro"):
        raise SystemExit("Conciliar")
    os.environ["PL_GO"]="1"
    res=gerar(peca)
    e=pl.load_ledger()["entries"][-1]
    print(e.get("job_id"),e.get("actual"),e.get("balance_after"))
    if not res.get("ok") or e["status"]!="settled" or e["actual"]!=e["estimate"] or consultar()[0]:
        raise SystemExit("Conferir sem repetir.")

if __name__=="__main__":
    a=argparse.ArgumentParser()
    a.add_argument("peca")
    a.add_argument("--executar",action="store_true")
    args=a.parse_args()
    rodar(args.peca,args.executar)
