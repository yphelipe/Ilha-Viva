"""Prancheta Ilha Viva. Desenha novos planos de pixels, sem ler imagens.
Execute na raiz com Pillow. Os únicos insumos são coordenadas e cores abaixo.
"""
from pathlib import Path
from random import Random
import json
import hashlib
from PIL import Image, ImageDraw

P = Path("godot/art")
M = P / "MANIFEST.json"
R = Path("godot/data/regua_escala.json")
L = Path("ledger/arte_local.json")
man, ruler, ledger = [json.loads(f.read_text()) for f in (M,R,L)]
src = "Ilha Viva • desenho em pixels por coordenadas (Pillow)"
base = "99a52ea338b76806053305fa061336f7b41cdf2f"
ink, deep, umber, cedar, oak, pine, straw, sun = [
    "#"+c for c in "1a1116 35202a 562b20 783c27 a5582a d98340 f3b55b ffe298".split()]
iron, slate, zinc, pearl = ["#"+c for c in "252239 44405a 726377 cdb69a".split()]
leaf = ["#"+c for c in "14272a 245041 50873c 98bd36 dde465".split()]
sea = ["#"+c for c in "182036 233f52 34717a 68a6a3 b4dfcb".split()]
clay = ["#"+c for c in "441e23 742723 a64023 d46229 ffaa4d".split()]
rng = Random(2112)


def start(w,h):
    global im,d
    im=Image.new("RGBA",(w,h))
    d=ImageDraw.Draw(im)


def save(name,usage):
    key="sprites/r21_"+name
    path=P/(key+".png")
    im.save(path)
    w,h=im.size
    a,b,c,e=im.getbbox()
    size=dict(w=w,h=h,sha256=hashlib.sha256(path.read_bytes()).hexdigest())
    man["assets"][key]=dict(file=str(path),**size,source=src,cost=0,status="pendente_em_cena",note=usage)
    ruler["classes"]["r21_"+name]={"w":[c-a]*2,"h":[e-b]*2,"nota":usage}
    ruler["ativos"][key]="r21_"+name
    ledger["assets"][key]=dict(**size,base=base,originais=["tools/desenho_2112.py"],
        geracao="tools/desenho_2112.py::"+name,fonte_sha256=hashlib.sha256(Path(__file__).read_bytes()).hexdigest())


def dot(x,y,c): d.point((x,y),c)
def box(x,y,u,v,c): d.rectangle((x,y,u,v),c)
def line(x,y,u,v,c): d.line((x,y,u,v),c)
def oval(x,y,u,v,c,b=ink): d.ellipse((x,y,u,v),c,b)


def wood(x,y,u,v,vertical=False):
    box(x,y,u,v,ink)
    box(x+1,y+1,u-1,v-1,cedar)
    if vertical:
        box(x+1,y+1,x+1,v-1,pine)
        for t in range(y+2,v,7):
            line(x+2,t,x+2,min(t+3,v-1),rng.choice([oak,umber]))
    else:
        box(x+1,y+1,u-1,y+1,pine)
        for t in range(x+2,u,6):
            line(t,y+2,min(t+3,u-1),y+2,rng.choice([oak,umber]))
    dot(x+1,y+1,straw)


def beam(x,y,u,v):
    for i,c in enumerate([ink,straw,oak,umber,ink]):
        line(x,y+i,u,v+i,c)


def tiles(x,y,u,n,dx,du,pal):
    for row in range(n):
        a,b=x+row*dx,u+row*du
        t=y+4*row
        box(a,t,b,t+4,ink)
        for k in range(a-4*(row%2),b-1,8):
            left,right=max(a+1,k+1),min(b-1,k+7)
            if left>=right:continue
            box(left,t+1,right,t+3,pal[1])
            box(left,t+1,right-1,t+2,rng.choice([pal[2],pal[2],pal[3]]))
            line(left,t+1,min(left+3,right),t+1,pal[3])
            dot(left,t+2,rng.choice(pal[3:]))
            dot(right,t+3,ink)
            dot(right,t+2,pal[0])


def boards(x,y,u,v,step=7):
    for a in range(x,u-3,step):
        end=min(a+step,u)
        wood(a,y,end,v,True)
        if end-a>4:
            box(a+2,y+2,end-2,v-2,rng.choice([oak,cedar]))
            for k in range(y+4,v-1,7):
                line(a+3,k,a+3,min(k+3,v-2),rng.choice([cedar,pine,umber]))


def sides():
    for right in (False,True):
        start(96,68)
        x,u=(55,91) if right else (4,35)
        # Espigas para encaixe. Travessa alta, pés ao lado dos vãos.
        for a in [x,u-4]:
            wood(a,15,a+4,65,True)
            for t in (21,34,59):
                box(a-1,t,a+5,t+3,deep)
                line(a,t+1,a+4,t+1,straw)
                dot(a+1,t+2,oak)
        if right:
            beam(x+3,17,u-2,32)
            wood(x-2,30,u+1,34)
            for y in (25,28):wood(x+9,y,u-5,y+3)
            # Peças empilhadas à direita da portinhola
            for y in [54,58,62]:wood(78,y,95,y+4)
        else:
            beam(x+2,32,u-2,15)
            wood(x-1,31,u+3,35)
            for t in [25,28]:wood(x+3,t,u-5,t+3)
            line(12,31,12,44,ink)
            oval(8,42,15,48,slate)
            line(10,44,13,44,pearl)
        save("estaleiro" if right else "escora","Obra do alpendre" if right else "Obra do ninho")


def loft():
    start(144,88)
    tiles(22,28,55,5,-3,-3,clay)
    wood(8,48,44,52)
    # Embricamento do frontão, respiro de tábuas e roldana
    for n in range(6):
        l=7*n
        wood(81-l,10+n*6,84+l,16+n*6)
    wood(44,43,119,48)
    boards(63,18,99,44,6)
    box(69,21,93,41,ink)
    for y in range(22,37,4):
        for x in (70,82):wood(x,y,x+10,y+3)
    for x in range(70,93):
        line(x,40,x,36+rng.randrange(-2,4),rng.choice([straw,oak,pine]))
    for dy in [3,0]:
        beam(34,46+dy,81,1+dy)
        beam(81,1+dy,131,46+dy)
    for x in [46,112]:
        wood(x,49,x+6,85,True)
        for y in (51,77):
            box(x,y,x+6,y+3,iron)
            line(x+1,y+1,x+5,y+1,zinc)
            dot(x+2,y+1,pearl)
    for x in (55,81):
        boards(x,50,x+25,85,5)
        beam(x+1,79 if x==55 else 53,x+24,53 if x==55 else 79)
        wood(x,49,x+25,53)
        wood(x,81,x+25,85)
        for y in [55,76]:
            k=x if x==55 else x+16
            box(k,y,k+9,y+2,ink)
            line(k+1,y+1,k+8,y+1,slate)
            dot(k+4,y+1,pearl)
    for x in [76,83]:
        oval(x,64,x+3,69,iron)
        dot(x+1,65,sun)
    oval(77,41,85,49,umber)
    oval(79,43,83,47,straw)
    save("sotao_feno","Celeiro, portas de correr, roldana, venezianas e meia-água. Fazenda e Lúcia")


def pot(x,y):
    oval(x-5,y-4,x+6,y+1,deep,deep)
    box(x-4,y-6,x+4,y-1,ink)
    box(x-3,y-5,x+3,y-2,clay[1])
    box(x-2,y-5,x,y-2,pine)
    box(x-5,y-8,x+5,y-5,ink)
    line(x-4,y-7,x+4,y-7,clay[3])
    line(x-3,y-6,x+2,y-6,clay[2])


def sprig(x,y,k=0):
    line(x,y-9,x,y,leaf[0])
    for i in range(4):
        a=x+(3 if i%2 else -3)
        b=y-2*i-5
        oval(a-2,b-2,a+2,b+2,leaf[1],leaf[0])
        line(a-1,b-1,a+1,b,leaf[2])
        dot(a-1,b-1,leaf[3])
    if k:
        oval(x-2,y-14,x+2,y-10,clay[2])
        dot(x-1,y-13,sun)


def panes(x,y,u,v):
    box(x,y,u,v,ink)
    box(x+1,y+1,u-1,v-1,sea[1])
    box(x+2,y+3,u-2,v-2,sea[2])
    for i in range(3,v-y-1):
        for j in range(2,u-x-1):
            if (i+j)%27 in (3,4,8): dot(x+j,y+i,sea[3])
    line(x+2,v-2,u-2,v-2,sea[3])


def greenhouse():
    start(90,68)
    # Três águas de vidro, base de tijolo, pórtico independente.
    box(6,30,83,66,ink)
    for y in (56,61):
        for x in range(7,78,11):
            box(x,y,x+9,y+3,clay[1])
            line(x+1,y,x+7,y,pine)
    for x in range(7,82,13):panes(x,30,x+12,55)
    for x in [6,19,70,80]:wood(x,30,x+4,65,True)
    for x in [14,33,52]:
        for y in range(18):
            j=x-y//2
            box(j,11+y,j+19,11+y,ink)
            if y in (0,17):continue
            line(j+2,11+y,j+18,11+y,sea[3] if y<8 else sea[2])
            line(j+4,11+y,j+6,11+y,sea[4] if y<8 else sea[3])
        line(x+1,12,x-7,27,pine)
    d.polygon([(70,11),(83,28),(62,28)],sea[1],ink)
    beam(70,10,84,28)
    wood(3,27,86,31)
    wood(13,9,71,12)
    d.polygon([(23,28),(44,2),(66,28)],sea[1],ink)
    for x in [26,59]:wood(x,27,x+5,65,True)
    beam(21,26,44,1)
    beam(44,1,68,26)
    for i in range(3):
        wood(38-i*4,14+i*4,51+i*4,18+i*4)
    wood(24,27,65,31)
    for x in [32,45]:
        boards(x,32,x+13,63,6)
        for y in [33,43]:panes(x+1,y,x+11,y+9)
    dot(42,55,sun)
    wood(29,62,60,66)
    for x in [13,24,68,78]:
        pot(x,66)
        sprig(x,58,x in (13,68))
    save("vidraria","Estufa, coberturas de vidro e base de tijolos, porta dupla central")


def village():
    start(108,71)
    # Casa de despacho. Telhas curtas e frechal sob a claraboia existente.
    tiles(16,0,90,10,0,0,["#35171b","#632821","#873922","#aa4d27","#d57c42"])
    wood(13,39,93,43)
    for x in [7,39,67,96]:
        wood(x,45,x+4,69,True)
        for y in [49,64]:dot(x+2,y,pearl)
    for x in [16,70]:
        panes(x,47,x+20,59)
        wood(x+8,47,x+11,59,True)
        wood(x-2,59,x+22,62)
    wood(40,43,68,47)
    for x in [43,61]:wood(x,47,x+3,66,True)
    wood(42,67,65,70)
    save("casa_despacho","Entreposto, telhas sobrepostas, esquadrias e guichês de despacho")
    start(108,76)
    tiles(24,5,41,10,-2,-2,[ink,sea[0],sea[1],"#375771","#6895ab"])
    beam(18,44,43,4)
    beam(43,4,64,44)
    wood(2,43,19,46)
    for x in (20,56):wood(x,46,x+4,72,True)
    for i in range(4):
        beam(59+i,32+i*2,104,43+i*2)
    wood(103,46,106,74,True)
    wood(24,43,52,47)
    wood(25,71,51,74)
    save("telha_mare","Teo, telhas de ardósia, caibros e beiral da baia")
    start(108,76)
    # Plaina e cunhas sobre lintel. O eixo dos portões fica preservado.
    for x in (55,80):
        for y in (49,64):
            box(x,y,x+20,y+3,ink)
            line(x+1,y+1,x+19,y+1,slate)
            for k in [3,16]:dot(x+k,y+1,pearl)
    wood(48,36,104,42)
    for x in (52,96):
        box(x,37,x+4,41,iron)
        dot(x+2,38,pearl)
    box(37,27,53,37,ink)
    box(38,28,52,36,sea[1])
    line(39,29,51,29,sea[3])
    line(41,34,49,34,straw)
    line(43,34,47,30,sun)
    line(41,31,43,34,pine)
    save("ferros_bento","Bento, ferragens de correr, trave e placa da plaina")


def barrel(x,y,bucket=False):
    h=13 if bucket else 23
    oval(x-11,y-3,x+11,y+1,deep,deep)
    for j in range(-9,10):
        off=abs(j)//4
        line(x+j,y-h,x+j,y-off,ink if abs(j)==9 else (umber,oak,pine,oak,cedar)[(j+10)%5])
        for t in (5,h-4):
            line(x+j,y-off-t,x+j,y-off-t+2,iron)
            dot(x+j,y-off-t,zinc if j<3 else slate)
    oval(x-9,y-h-4,x+9,y-h+2,pine)
    oval(x-7,y-h-3,x+7,y-h+1,sea[2] if bucket else umber,deep)
    line(x-4,y-h-2,x+2,y-h-2,sea[4] if bucket else straw)


def room(glass):
    w=224 if glass else 240
    start(w,160)
    box(0,0,w-1,159,ink)
    box(6,6,w-7,145,deep)
    for y in range(62,144,9):
        for x in range(-rng.randrange(18),w,22 if glass else 45):
            a,b=max(8,x),min(x+(20 if glass else 43),w-9)
            if b<=a:continue
            if glass:
                stone=rng.choice(["#88726b","#856969","#92766b"])
                box(a,y,b,y+7,stone)
                line(a,y,b-1,y,"#ac9075")
                dot(a,y+1,"#ccab8b")
                dot(b-1,y+6,zinc)
            else:
                box(a,y,b,y+7,rng.choice(["#98603e","#a5683d","#975739"]))
                line(a,y,b,y,"#c28451")
                line(a+1,y+2,min(b,a+6),y+2,"#b47443")
                dot(b-1,y+4,umber)
    for x in (2,w-10):wood(x,2,x+7,153,True)
    for x in range(10,w-12,17 if glass else 12):
        if glass:
            panes(x,7,x+16,60)
        else:
            wood(x,7,x+12,60,True)
    wood(3,2,w-4,9)
    wood(8,58,w-9,64)
    for x in range(13,w-21,64):wood(x,7,x+6,63,True)
    for x,u in ((10,46),(w-49,w-12)):
        beam(x,10,u,33) if x==10 else beam(x,33,u,10)
    # Batente e soleira seguem as duas células de saída da planta.
    j=96 if glass else 112
    wood(3,144,j,153)
    wood(j+31,144,w-4,153)
    for t in (144,151,158):wood(j-1,t,j+32,t+7)
    if glass:
        wood(15,32,82,37)
        for x in (24,43,62):
            pot(x,32)
            sprig(x,24,x==43)
        wood(17,66,77,77)
        for x in range(25,74,14):pot(x,65)
        barrel(95,89,True)
        for x in (17,145):
            box(x-1,85,x+62,129,deep)
            box(x,80,x+60,125,ink)
            box(x+3,83,x+57,120,"#4c2921")
            for i in range(96):
                a,b=x+rng.randrange(4,56),rng.randrange(84,120)
                line(a,b,a+1,b,rng.choice(["#774029","#8a5036","#382026"]))
            for k in [x,x+56]:wood(k,80,k+5,125,True)
            wood(x,79,x+61,83)
            wood(x,120,x+61,126)
            for k in range(x+5,x+56,16):line(k,85,k+1,90,straw)
        for x,y in [(130,39),(167,46),(196,39)]:
            for j in (-4,4):line(x,9,x+j,y-6,umber)
            pot(x,y)
            sprig(x,y-8,x==167)
        save("viveiro_vidro","Estufa. Bancada de cerâmica, cestos suspensos, seis pontos de plantio e dois leitos")
    else:
        for x in (99,120):
            for y in (14,30):panes(x,y,x+20,y+15)
        wood(94,46,144,51)
        # Ganchos, arreios e corda trançada.
        wood(151,18,211,23)
        for x in (164,179,196):
            oval(x-6,23,x+5,44,ink)
            oval(x-4,25,x+3,42,cedar,straw)
            oval(x-3,27,x+2,39,umber)
            box(x-1,19,x+1,26,iron)
            dot(x,20,pearl)
        boards(16,49,47,94)
        beam(17,83,45,51)
        wood(14,47,49,53)
        wood(15,87,47,93)
        for y in (91,74):
            oval(47,y-21,64,y,oak)
            oval(48,y-20,62,y-4,straw,oak)
            line(52,y-16,52,y-8,sun)
            line(48,y-2,60,y-3,umber)
        for x,y in [(162,74),(189,74),(162,94),(189,94),(176,57)]:
            box(x,y-20,x+28,y,ink)
            box(x+1,y-19,x+27,y-2,oak)
            for i in range(80):
                a,b=x+rng.randrange(1,26),y-rng.randrange(3,19)
                line(a,b,a+1,b+1,rng.choice([pine,straw,oak,sun if b<y-14 else cedar]))
            for j in (6,22):box(x+j,y-19,x+j+1,y-2,umber)
        barrel(76,93,True)
        barrel(151,93)
        barrel(215,140)
        box(14,101,63,113,deep)
        boards(16,98,61,110,9)
        box(16,96,61,103,ink)
        for i in range(17,61):
            line(i,102,i,rng.randrange(97,102),rng.choice([pine,oak,straw]))
        wood(14,102,63,106)
        for _ in range(28):
            x,y=rng.randrange(162,203),rng.randrange(96,114)
            line(x,y,x+3,y-1,straw)
        save("sala_feno","Celeiro. Cocho, arreios, sacaria, palha atada, balde e soleira")


def coop():
    start(96,70)
    # Aberturas nos mesmos eixos da simulação. Madeira chanfrada e vãos independentes.
    for x in [15,29]:wood(x,40,x+3,65,True)
    boards(18,42,29,65,5)
    wood(15,38,32,42)
    wood(16,63,31,66)
    box(20,44,27,51,ink)
    for x in [21,24,26]:line(x,45,x,50,oak)
    for y in (52,59):
        line(18,y,22,y,deep)
        dot(19,y,pearl)
    dot(26,56,sun)
    # Parede abaixo da janela, a parte de trás do comedouro.
    for y in [49,54,59]:wood(32,y,63,y+5)
    wood(61,46,78,50)
    boards(63,50,76,61,7)
    wood(61,49,64,62,True)
    wood(76,49,79,62,True)
    for x in [64,72]:
        line(x,52,x+3,52,ink)
        dot(x,52,pearl)
    # Degraus abaixo da portinhola, sem avançar nos pés em y=142.
    for i in range(3):
        wood(63-i,59+3*i,76+i,63+3*i)
    save("acessos","Galinheiro, entrada em 18,7 e rampa em 21,7. Comedouro livre no centro")
    start(11,9)
    box(0,0,10,8,ink)
    box(1,4,9,8,deep)
    line(1,7,7,7,umber)
    for x in [1,2,6,8]:dot(x,8,pine)
    save("portinhola","Vão das aves quando a simulação libera o terreiro")


def habitat():
    # Cada grupo tem uma pegada baixa entre solo e primeiro plano.
    start(36,22)
    for a in [4,19,29]:
        oval(a-4,18,a+5,20,"#59432c","#57422e")
        for u in [-5,4,-2,2]:
            t=rng.randrange(5,14)
            line(a,18,a+u,t,leaf[0])
            line(a+1,18,a+u+1,t+1,leaf[2])
            dot(a+u,t,leaf[3])
        x=a+1
        for t in range(3,9,2):
            oval(x-2,t-1,x+1,t+2,clay[3])
            dot(x-1,t,sun)
            x+=1
    save("aloes","Fazenda, aloés entre o muro e o caminho")
    start(54,22)
    for a,b in [(2,10),(11,15),(20,17),(29,17),(38,15),(46,10),(5,2),(43,2)]:
        oval(a,b,a+7,b+4,"#b88151","#795341")
        line(a+2,b+1,a+5,b+1,"#eaba73")
        dot(a+3,b+3,"#96633a")
    save("arco_poco","Vila, calçamento meia-lua junto ao poço")
    start(38,29)
    for x in [7,14,24,29]:
        y=rng.randrange(3,13)
        line(x,22,x-2,y,leaf[1])
        for i in range(4):
            v=1 if i%2 else -1
            line(x,23,x+v*(3+i),13+i,leaf[0])
            line(x,22,x+v*(3+i),12+i,leaf[2])
        oval(x-4,y,x-1,y+7,umber)
        line(x-3,y+1,x-3,y+4,pine)
        line(x-5,25,x+5,25,sea[2])
        line(x-3,25,x+1,25,sea[4])
    save("espigas","Nascente, espigas e ondas baixas na enseada do moinho")
    start(35,34)
    for x in (7,21,27):
        for j in range(7):
            u=x+rng.randrange(-9,9)
            t=rng.randrange(13,27)
            d.polygon([(x,32),(u-2,t+3),(u,t),(u+2,t+3)],leaf[1],leaf[0])
            line(x,31,u,t+2,leaf[2])
        y=rng.randrange(3,13)
        line(x,25,x,y,leaf[1])
        for k in range(4):
            a=x+(2 if k%2 else -2)
            oval(a-2,y+k*3,a+2,y+k*3+4,"#9c375b")
            line(a-1,y+k*3+1,a,y+k*3+1,"#ff9487")
            dot(x,y+k*3+2,straw)
    save("orquideas","Mata, orquídeas na sombra do baobá")
    start(43,22)
    for a,b in [(1,13),(13,6),(23,10),(31,13)]:
        d.polygon([(a,b+6),(a+3,b),(a+8,b-2),(a+12,b+3),(a+10,b+7)],slate,ink)
        line(a+2,b+4,a+5,b,zinc)
        line(a+5,b,a+8,b-1,pearl)
        for x in range(3,9):
            line(a+x,b-1,a+x,b+rng.randrange(1,4),leaf[1])
            dot(a+x,b-1,rng.choice([leaf[2],leaf[3]]))
    save("liquens","Serra, lajes fraturadas e líquens no sopé")
    start(46,16)
    for x in range(5,43,2):
        y=rng.randrange(2,12)
        line(x,14,x-3,y,leaf[1])
        line(x+1,14,x-2,y,leaf[3])
        if x%6==1:
            oval(x-5,y-1,x-2,y+2,straw,oak)
            dot(x-4,y,sun)
    save("capim","Vale, capim de semente no pasto")
    start(47,20)
    for x in [4,11,15,27,34,39]:
        y=rng.randrange(1,11)
        d.polygon([(x-2,16),(x,y),(x+2,16)],cedar,deep)
        line(x,13,x,y+1,pine)
        line(x-4,16,x+4,16,sea[1])
        line(x-3,16,x,16,sea[3])
    save("raizes","Manguezal, raízes respiratórias no lodo")
    start(42,20)
    for a,b in [(3,8),(10,3),(32,10),(22,14),(15,9)]:
        oval(a,b,a+5,b+4,"#dc9260",cedar)
        line(a+1,b+1,a+3,b+1,"#fff2be")
        dot(a+3,b+3,clay[1])
        dot(a-1,b+4,"#c7814a")
    save("conchas","Litoral, linha de conchas após a maré")
    start(64,16)
    for j in range(4):
        x=j*16+7
        y=[9,8,9,8][j]
        for k in (-1,1):
            u=x+5*k
            for i in range(2):
                line(u,y+i,u+k*(1+j%2),y+3+i,ink)
            line(x+4*k,y,u+k,5,clay[2])
            t=4 if (j==1 and k==1) or (j==3 and k==-1) else 6
            oval(u-2,t-2,u+2,t+1,clay[3])
            dot(u,t-1,sun)
        oval(x-5,y-3,x+5,y+3,clay[2])
        line(x-2,y-2,x+3,y-2,clay[3])
        for k in (-2,2):
            box(x+k-1,y-4,x+k,y-2,ink)
            dot(x+k,y-3,sun)
    save("chama_mare","Caranguejo do mangue, marcha lateral e aceno, quatro fases")


def trades():
    for name in ["teo","bento","lucia"]:
        start(16,16)
        if name=="teo":
            d.polygon([(0,4),(5,7),(12,4),(15,7),(14,11),(8,12),(5,10),(1,13)],sea[2],ink)
            line(5,8,12,5,sea[4])
            line(6,10,11,11,pearl)
            dot(12,7,ink)
        elif name=="bento":
            line(3,14,11,4,ink)
            line(1,13,10,4,ink)
            line(2,13,10,4,pine)
            line(3,13,10,5,oak)
            d.polygon([(6,2),(9,0),(15,6),(12,9)],slate,ink)
            line(8,2,12,6,pearl)
        else:
            box(3,3,12,13,ink)
            box(4,5,11,12,clay[1])
            box(5,6,10,11,clay[3])
            box(6,7,10,9,sun)
            box(2,2,13,4,deep)
            line(3,3,12,3,leaf[3])
            dot(4,6,sun)
        save("oficio_"+name,"Amigos, símbolo do ofício de "+name)


def publish():
    for p,db,indent in [(R,ruler,1),(M,man,1),(L,ledger,2)]:
        p.write_text(json.dumps(db,ensure_ascii=False,indent=indent)+"\n")


if __name__=="__main__":
    sides()
    loft()
    greenhouse()
    village()
    room(False)
    room(True)
    coop()
    habitat()
    trades()
    publish()
