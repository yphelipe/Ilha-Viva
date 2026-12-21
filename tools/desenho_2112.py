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
    start(116,77)
    # Lanternim de ventilação acima da baia de serra. Venezianas e vidro
    # voltados para a bancada, em água baixa sob o cumeeiro da oficina.
    for x in (9,30):
        box(x,15,x+4,38-x//2,ink)
        line(x+1,16,x+1,37-x//2,pine)
        line(x+2,16,x+2,37-x//2,cedar)
    d.polygon([(8,13),(36,12),(36,24),(8,37)],ink)
    d.polygon([(10,18),(34,18),(34,23),(10,34)],umber)
    for x in range(12,34,4):
        line(x,20,x,37-x//2,cedar)
    for x in (8,16,24):
        box(x,12,x+8,23,ink)
        box(x+1,13,x+7,21,cedar)
        box(x+2,14,x+6,20,sea[1])
        line(x+2,16,x+6,16,sea[2])
        line(x+2,18,x+6,18,sea[3])
        line(x+2,20,x+6,20,sea[2])
        dot(x+2,17,sea[4])
    for y in range(4):
        line(6,22+y,34,22+y,[ink,pine,cedar,ink][y])
    for j in range(3):
        y=6+j*3
        a,b=10-2*j,32+2*j
        box(a,y,b,y+3,ink)
        for x in range(a+1,b,5):
            box(x,y+1,min(x+3,b-1),y+2,clay[1])
            line(x,y+1,min(x+3,b-1),y+1,clay[3])
            dot(x,y+1,pine)
    beam(5,14,37,14)
    beam(13,34,40,20)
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
    save("ferros_bento","Bento, lanternim, ferragens de correr, trave e placa da plaina")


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


def vidro_vivo(x):
    # Fundo em planos de luz, vegetação distante vista através da vidraça.
    for y,c in [(10,"#8cd4cd"),(21,"#73bdbe"),(32,"#65aeb3"),(44,"#579b9c")]:
        box(x+2,y,x+15,57,c)
    r=Random(280+x)
    for a in range(x+2,x+16):
        h=48+int(4*((a//9)%3))-r.randrange(5)
        line(a,h,a,57,"#4c9690")
        line(a,h+5,a,57,"#39777a")
        dot(a,h,"#86c6a0")
    for t in (0,4,5):
        line(x+3,26+t,x+14,15+t,"#aaead8")
    line(x+2,10,x+2,57,"#326270")
    line(x+3,10,x+15,10,sea[1])
    line(x+3,11,x+15,11,sea[3])
    line(x+3,56,x+15,56,sea[3])


def cisterna():
    # Base de pedra dentro das quatro células ocupadas (80..111,64..95).
    box(80,70,111,95,deep)
    for y in (71,83):
        for x in (81,96):
            box(x,y,x+13,y+10,"#756064")
            line(x,y,x+13,y,"#c99a70")
            line(x,y+1,x,y+9,"#98756b")
    oval(82,82,110,94,deep)
    oval(82,77,109,92,umber)
    box(82,61,109,85,ink)
    for i,c in enumerate((oak,pine,oak,cedar,cedar,umber)):
        x=84+i*4
        box(x,63,x+2,86,c)
        line(x,78,x,83,straw if i<2 else oak)
    for y in (68,81):
        for i,c in enumerate((ink,zinc,slate,ink)):
            line(82,y+i,88,y+i+3,c)
            line(88,y+i+3,103,y+i+3,c)
            line(103,y+i+3,109,y+i,c)
        line(88,y+4,93,y+4,pearl)
        dot(99,y+5,pearl)
    oval(82,54,109,68,pine)
    oval(84,56,107,66,umber)
    oval(85,58,106,66,"#267481")
    line(88,62,103,62,"#3eb3b5")
    line(90,61,93,61,"#bdebd6")
    line(96,64,101,64,sea[3])


def folhagem(x,y,n):
    r=Random(x)
    for i in range(n):
        a=x+r.randrange(-9,10)
        b=y+r.randrange(-9,4)
        line(x,y+3,a,b,leaf[1])
        oval(a-2,b-2,a+2,b+2,leaf[1+i%2],leaf[0])
        line(a-1,b-1,a,b-1,leaf[3])
        dot(a-1,b,leaf[2])
    for a,b in ((x-5,y-3),(x+3,y-7),(x+6,y)):
        oval(a-2,b-2,a+2,b+2,"#ff8950","#9b3832")
        dot(a,b,sun)
        dot(a-1,b-1,"#ffeaae")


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
            vidro_vivo(x)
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
        cisterna()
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
        for x,y in ((130,30),(167,37),(196,30),(43,23)):
            folhagem(x,y,14)
        for x in (25,39,53,67):
            sprig(x,58)
        for x in (17,145):
            for a in (x+2,x+58):
                for b in (81,122):
                    box(a-1,b-1,a+1,b+1,umber)
                    dot(a,b,pearl)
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


def blade(x,y,u,v,tone=leaf):
    side=1 if u>=x else -1
    m=(x+u)//2
    n=(y+v)//2
    d.polygon([(x-side*2,y),(m-2*side,n),(u,v),(m+side,n),(x+side,y)],tone[2],tone[0])
    line(x,y-1,m,n,tone[1])
    line(m,n,u,v,tone[3])
    dot(u,v,tone[4])


def habitat():
    # Coordenadas locais fixas. Nada depende da ordem das outras famílias.
    start(36,22)
    for a,t in [(5,6),(18,1),(29,4)]:
        oval(a-5,17,a+5,20,"#66432c","#503529")
        for dx,h in [(-5,5),(5,7),(-3,9),(2,11),(0,6)]:
            blade(a,18,a+dx,18-h)
        line(a,14,a,t,leaf[1])
        for i in range(4):
            u=a+(-1 if i%2 else 1)
            b=t+i*2
            line(a,b,u*2-a,b+1,clay[1])
            line(a,b,u,b,clay[3])
            dot(u,b+1,straw)
        dot(a,t,sun)
    save("aloes","Fazenda, aloés entre o muro e o caminho")
    start(54,22)
    for a,b,w in [(1,9,8),(10,14,7),(19,16,8),(29,15,8),(39,13,6),(46,8,7),(5,1,7),(42,2,8)]:
        d.polygon([(a,b+2),(a+2,b),(a+w-2,b),(a+w,b+2),(a+w-1,b+5),(a+1,b+5)],"#885039","#613c34")
        box(a+1,b+2,a+w-1,b+3,"#c48b65")
        line(a+2,b+1,a+w-2,b+1,"#f2bd80")
        dot(a+1,b+2,sun)
        dot(a+w-2,b+3,"#a2684b")
    save("arco_poco","Vila, calçamento meia-lua junto ao poço")
    start(38,29)
    for x,y in [(6,5),(13,1),(23,9),(30,3)]:
        for u,h in [(-5,9),(4,7),(2,12)]:
            blade(x,23,x+u,23-h)
        line(x,22,x-1,y+2,leaf[1])
        oval(x-3,y+1,x+1,y+9,cedar,deep)
        line(x-2,y+3,x-2,y+6,pine)
        dot(x-1,y+2,straw)
        dot(x-1,y,umber)
        line(x-5,24,x+3,24,sea[2])
        line(x-3,24,x,24,sea[4])
        line(x+1,26,x+5,26,sea[3])
    save("espigas","Nascente, espigas e ondas baixas na enseada do moinho")
    start(35,34)
    for x,y in [(8,7),(19,2),(27,12)]:
        for u,h in [(-7,9),(5,13),(-3,15),(7,6),(0,9)]:
            blade(x,31,x+u,31-h)
        line(x,28,x-2,y+3,leaf[0])
        for a,b in [(x-3,y+3),(x+1,y+8),(x-2,y+13)]:
            for dx,dy in [(-2,0),(2,0),(0,-2),(0,2)]:
                oval(a+dx-1,b+dy-1,a+dx+1,b+dy+1,"#fc97ad","#952f62")
            dot(a,b,sun)
            dot(a,b+1,clay[3])
    save("orquideas","Mata, orquídeas na sombra do baobá")
    start(43,22)
    for a,b in [(0,13),(12,5),(22,10),(30,13)]:
        d.polygon([(a,b+6),(a+3,b),(a+8,b-2),(a+12,b+3),(a+10,b+7)],slate,ink)
        d.polygon([(a+1,b+5),(a+4,b),(a+8,b-1),(a+6,b+4)],zinc)
        line(a+2,b+3,a+4,b,pearl)
        line(a+7,b+4,a+10,b+2,iron)
        for dx,dy in [(4,0),(6,-1),(8,0),(7,1),(9,2),(4,2)]:
            line(a+dx,b+dy,a+dx+1,b+dy+1,leaf[1])
            dot(a+dx,b+dy,leaf[3] if dx%2==0 else leaf[2])
    save("liquens","Serra, lajes fraturadas e líquens no sopé")
    start(46,16)
    for x,t in [(5,4),(12,1),(21,6),(28,2),(39,4)]:
        for dx,h in [(-4,5),(5,7),(-2,9),(2,5)]:
            blade(x,14,x+dx,14-h)
        line(x,13,x-2,t,oak)
        for i in range(5):
            a=x-2+(i%2)*2-1
            line(a,t+i,a+1,t+i+1,oak)
            dot(a,t+i,sun if i<3 else straw)
    save("capim","Vale, capim de semente no pasto")
    start(47,20)
    for x,y in [(5,6),(12,1),(18,8),(29,4),(35,9),(41,2)]:
        d.polygon([(x-4,15),(x-1,y+2),(x+1,y),(x+2,12),(x+4,16)],cedar,deep)
        line(x-2,13,x+1,y+1,pine)
        line(x,13,x+1,10,umber)
        line(x-4,16,x+4,16,sea[1])
        line(x-3,16,x,16,sea[3])
        line(x+1,18,x+3,18,sea[2])
    save("raizes","Manguezal, raízes respiratórias no lodo")
    start(42,20)
    for a,b,c in [(2,7,"#ffb68c"),(11,1,"#f7d7ab"),(31,9,"#ffc6aa"),(22,12,"#f4c27f"),(15,7,"#ff9b84")]:
        d.polygon([(a,b+3),(a+2,b),(a+6,b),(a+8,b+3),(a+5,b+6),(a+3,b+6)],c,"#965344")
        for j in (2,4,6):
            line(a+j,b+2,a+4,b+5,"#d77754")
            dot(a+j,b+2,"#fffbcd")
        dot(a+1,b+6,"#ca8b58")
    save("conchas","Litoral, linha de conchas após a maré")
    start(64,16)
    for j in range(4):
        x=j*16+7
        y=9-j%2
        for k in (-1,1):
            for leg in range(2):
                a=x+k*(4+2*leg)
                line(x+k*3,y+1,a,y+2,deep)
                line(a,y+2,a+k*((j+leg)%2),y+4,ink)
                dot(a,y+2,clay[3])
        oval(x-5,y-3,x+5,y+3,clay[2])
        line(x-3,y+1,x+3,y+1,clay[3])
        line(x-2,y+2,x+2,y+2,straw)
        for k in (-2,2):
            box(x+k-1,y-5,x+k+1,y-3,ink)
            dot(x+k,y-4,sun)
        t=[5,2,4,6][j]
        line(x+4,y,x+6,t+1,clay[1])
        oval(x+3,t,x+8,t+4,clay[3])
        line(x+4,t+1,x+6,t+1,sun)
        line(x+6,t+2,x+8,t+2,deep)
        oval(x-7,y-2,x-4,y+1,clay[3])
        dot(x-6,y-1,straw)
    save("chama_mare","Caranguejo do mangue, marcha lateral e aceno, quatro fases")


def trades():
    for name in ["teo","bento","lucia"]:
        start(16,16)
        if name=="teo":
            d.polygon([(0,4),(5,7),(12,4),(15,7),(14,11),(8,12),(5,10),(1,13)],sea[2],ink)
            line(5,8,12,5,sea[4])
            line(6,10,11,11,pearl)
            dot(12,7,ink)
            line(7,6,9,3,sea[1])
            line(8,7,10,6,sea[3])
            line(7,10,11,10,sea[4])
            dot(13,8,sun)
            dot(3,8,sea[3])
        elif name=="bento":
            line(3,14,11,4,ink)
            line(1,13,10,4,ink)
            line(2,13,10,4,pine)
            line(3,13,10,5,oak)
            d.polygon([(6,2),(9,0),(15,6),(12,9)],slate,ink)
            line(8,2,12,6,pearl)
            line(9,1,14,6,zinc)
            line(12,8,14,6,pearl)
            line(3,11,5,13,umber)
            dot(4,12,straw)
        else:
            box(3,3,12,13,ink)
            box(4,5,11,12,clay[1])
            box(5,6,10,11,clay[3])
            box(6,7,10,9,sun)
            box(2,2,13,4,deep)
            line(3,3,12,3,leaf[3])
            dot(4,6,sun)
            line(5,7,5,10,straw)
            line(6,11,9,11,clay[2])
            line(4,4,11,4,leaf[2])
            box(6,7,10,10,pearl)
            line(7,9,9,8,leaf[1])
            dot(8,8,leaf[2])
        save("oficio_"+name,"Amigos, símbolo do ofício de "+name)


def bread():
    # Broa redonda de milho, corte em cruz, migalhas e sombra curta.
    start(24,20)
    oval(2,10,21,17,deep)
    oval(1,3,22,16,oak)
    oval(2,3,21,14,pine,cedar)
    oval(3,1,20,12,straw,deep)
    oval(4,2,19,11,"#ffcd66",pine)
    d.polygon([(6,4),(10,6),(16,3),(13,7),(17,10),(11,8),(7,10),(9,7)],oak)
    line(6,4,10,6,sun)
    line(13,6,16,4,sun)
    line(9,9,11,8,sun)
    line(4,9,8,11,straw)
    for x,y in [(6,6),(5,7),(8,3),(13,3),(18,6),(12,11),(5,13),(8,13),(15,12),(1,16),(19,17)]:
        dot(x,y,sun)
        dot(x+1,y+1,oak)
    for a,b in [(4,6),(9,4),(12,3),(18,7),(8,12),(14,11),(5,10)]:
        dot(a,b,pine)
        dot(a-1,b-1,sun)
    line(6,14,14,15,cedar)
    line(15,14,18,13,cedar)
    save("broa","Broa de milho na mochila, despensa e venda")


def quintais_da_praca():
    rng.seed(2188)
    start(32,40)
    # Sombras coloridas e juntas irregulares no corpo cilíndrico.
    ink,deep,umber,cedar,oak,pine,straw,sun = ("#381c2c","#502438","#69332a","#924225","#b95a29","#e8853f","#ffbd61","#ffe39d")
    def madeira(x,y,u,v,vertical=False):
        box(x,y,u,v,ink)
        box(x+1,y+1,u-1,v-1,cedar)
        if vertical:
            line(x+1,y+1,x+1,v-2,pine)
            line(u-1,y+2,u-1,v-1,umber)
            for a in range(y+2,v-2,5):
                line(x+2,a,x+2,a+2,oak)
            dot(x+1,y+1,straw)
        else:
            line(x+1,y+1,u-1,y+1,pine)
            line(x+2,v-1,u-1,v-1,umber)
            for a in range(x+2,u-3,6):
                line(a,y+2,a+2,y+2,oak)
                dot(a,y+1,straw)
    # Cinta de pedra com juntas alternadas. A manivela fica à direita do balde.
    oval(2,19,29,39,"#674338",deep)
    box(2,22,29,33,deep)
    for row in range(3):
        for a in range(3-row%2*3,29,6):
            left,right=max(3,a),min(a+4,28)
            if left>right: continue
            b=24+row*4+round(4-abs(a+2-16)**2/50)
            tone=("#98644c","#b47d58","#c99871","#aa7658")[(a+row)%4]
            box(left,b,right,b+2,tone)
            line(left,b,right-1,b,"#e6b989")
            dot(right,b+2,"#7f5342")
            dot(left,b+1,"#d4a377")
    oval(1,16,30,29,"#b28365",ink)
    oval(4,18,27,26,"#523439","#784937")
    oval(7,21,24,26,sea[1],deep)
    for a in (4,8,13,18,23,27):
        b=27-round((a-15)**2/35)
        line(a,b,min(29,a+1),b+1,"#745041")
        line(a+1,b,min(29,a+3),b-1,"#f4c593")
    line(10,24,22,24,sea[2])
    line(12,24,15,24,sea[4])
    for x in [5,23]:
        madeira(x,7,x+3,24,True)
    madeira(4,14,28,17)
    for x in [13,15,17]:
        line(x,14,x,17,straw)
    line(16,17,16,25,umber)
    line(15,18,15,24,pine)
    line(28,16,28,20,iron)
    line(27,20,30,20,oak)
    for row in range(3):
        y=1+row*3
        a=6-2*row
        box(a,y,31-a,y+5,deep)
        for x in range(a+1,30-a,4):
            box(x,y+1,min(x+2,30-a),y+3,clay[2])
            line(x,y+1,x,y+3,clay[3])
            dot(x,y+1,clay[4])
            dot(x+1,y+2,pine)
            line(x,y+4,x+2,y+4,umber)
    line(6,1,25,1,pine)
    save("poco_barro","Praça, poço com telha de barro, corda e manivela")

    start(37,27)
    for x in (4,28):
        madeira(x,2,x+4,25,True)
        box(x,22,x+4,24,iron)
        dot(x+2,23,zinc)
    for y in (3,9):
        madeira(2,y,34,y+5)
        for x in (6,30):
            dot(x,y+2,iron)
    for y in (15,18):
        madeira(1,y,35,y+3)
        line(4,y+1,15,y+1,straw)
    for x in (2,31):
        madeira(x,12,x+3,17,True)
    save("banco_ipe","Banco de tábuas com sapatas de ferro")

    start(28,23)
    for i in range(3):
        for j in range(3-i):
            x=4+i*4+j*8
            y=18-i*6
            for k in range(5,-1,-1):
                oval(x-4+k,y-4-k,x+4+k,y+4-k,cedar if k%2 else oak,umber)
            oval(x-4,y-4,x+4,y+4,straw,deep)
            oval(x-2,y-2,x+2,y+2,pine,oak)
            dot(x,y,umber)
            line(x-2,y-2,x,y-3,sun)
            line(x+2,y-4,x+4,y-6,pine)
            dot(x+2,y,cedar)
    save("toras","Lenha empilhada com anéis de crescimento")

    start(48,37)
    for x in (2,42):
        madeira(x,2,x+4,36,True)
        box(x,7,x+4,8,straw)
        dot(x+2,3,sun)
    line(6,7,24,11,deep)
    line(24,11,42,7,deep)
    for x,y,w,h,c1,c2 in [(8,8,12,11,pearl,"#fff2cb"),(22,11,8,13,sea[2],sea[3]),(32,9,7,9,clay[2],"#ff9362")]:
        box(x,y,x+w,y+h,deep)
        box(x+1,y+1,x+w-1,y+h-1,c1)
        box(x+2,y+1,x+w-3,y+h-2,c2)
        line(x+1,y+h-3,x+w-1,y+h-3,c1)
        line(x+3,y+2,x+3,y+h-4,c1)
        line(x+w-2,y+1,x+w-2,y+h-3,c1)
        dot(x+2,y+1,sun)
        for u in [x+1,x+w-1]:
            line(u,y-1,u,y+1,oak)
            dot(u,y-1,straw)
    save("varal_brisa","Varal com corda tensionada e três tecidos")

    start(26,23)
    box(1,9,24,21,deep)
    for x,y,c in [(6,10,leaf),(12,8,clay),(19,10,leaf)]:
        oval(x-4,y-4,x+4,y+4,c[2],c[0])
        oval(x-2,y-2,x+2,y+2,c[3],c[1])
        dot(x-1,y-1,c[4])
        line(x,y-3,x+1,y-6,leaf[1])
    for y in [12,17]:
        madeira(1,y,24,y+5)
    for x in [1,21]:
        madeira(x,10,x+3,22,True)
    save("caixa_feira","Caixote de hortaliças da venda")

    start(25,28)
    oval(2,17,22,27,umber)
    box(2,5,22,23,ink)
    for x in range(3,22,3):
        box(x,6,x+1,23,oak if x<13 else cedar)
    for y in (9,19):
        for j,c in enumerate((ink,zinc,slate,ink)):
            line(2,y+j,8,y+j+2,c)
            line(8,y+j+2,16,y+j+2,c)
            line(16,y+j+2,22,y+j,c)
        dot(9,y+3,pearl)
    oval(1,1,23,10,pine)
    oval(3,2,21,8,sea[2],umber)
    line(6,5,18,5,sea[3])
    line(7,5,10,5,sea[4])
    line(4,18,4,22,straw)
    line(2,21,5,21,oak)
    save("tonel","Tonel aberto com duas cintas e bica")

    start(42,27)
    for x,h in [(4,4),(33,1)]:
        madeira(x,h,x+5,25,True)
        box(x+1,h+1,x+4,h+2,straw)
    for a,b,u,v in [(9,9,20,13),(24,9,33,7),(9,17,18,19),(22,23,33,16)]:
        beam(a,b,u,v)
        dot(a,b,slate)
    for x in (2,12,23,35):
        blade(x,25,x-2,21)
        blade(x,25,x+4,20)
    save("divisa_caida","Divisa antiga da cabana, vão e madeira partida")


    start(12,14)
    for x in (1,10):
        line(x,6,x,3,iron)
    line(2,2,3,1,iron)
    line(8,1,9,2,iron)
    line(4,1,7,1,zinc)
    d.polygon([(0,5),(11,5),(9,13),(2,13)],cedar,deep)
    for x in (2,4,6):
        line(x,7,x+1,11,pine if x==2 else oak)
    oval(0,4,11,8,sea[1],ink)
    line(3,6,8,6,sea[3])
    dot(4,6,sea[4])
    line(2,11,9,11,slate)
    line(3,11,5,11,pearl)
    line(3,9,4,9,straw)
    dot(8,9,oak)
    save("balde_praca","Balde com aro e alça para o poço, varal e tonel")

# Cada par usa a mesma base e escala. Varia a silhueta e o ritmo das folhas.
MARGENS = {
    "capim_alto": (29,27),
    "flor": (10,14),
    "flor2": (10,12),
    "samambaia": (30,29),
    "pervinca": (25,27),
    "junco": (26,26),
    "taboa": (26,28),
    "aloe": (22,30),
    "hibisco": (27,27),
    "cafeeiro": (24,29),
    "girassol": (22,44),
    "salina": (32,28),
    "duna": (30,28),
    "arbusto": (22,20),
    "pedra": (26,16),
}


def relva(nome, w, h, variante):
    start(w,h)
    r=Random(nome+str(variante))
    x,y=w//2,h-2
    pal=["#102d30","#105637","#25852d","#65bf2c","#b5f351"]
    if nome in ("salina","junco","taboa"):
        pal=["#19333a","#256051","#408858","#90bd65","#cadd84"]
    if nome=="duna":
        pal=["#40372d","#776031","#aa933d","#d5bc65","#ffdb85"]
    if nome=="cafeeiro":
        pal=["#162a31","#115942","#15863e","#35bc45","#a5e857"]
    if nome=="salina":
        pal=["#1c3541","#195950","#399374","#7ac78a","#b6ec96"]
    def folha(a,b,sign):
        for j in range(4):
            u=a+j*sign
            line(u,b-j-1,u,b-j+1,pal[0])
            line(u,b-j,u,b-j+1,pal[2])
            dot(u,b-j,pal[3] if j<3 else pal[4])
    def flor(a,b,cores):
        for u,v in [(0,-2),(-2,0),(2,0),(-1,2),(1,2)]:
            oval(a+u-1,b+v-1,a+u+1,b+v+1,cores[1],cores[0])
            dot(a+u,b+v-1,cores[2])
        dot(a,b,sun)
        dot(a,b+1,oak)
    if nome=="pedra":
        for a,b,wid,alt in [(1,14,16,12),(14,15,10,7)]:
            t=a+wid//2+variante*2
            d.polygon([(a,b-4),(t-3,b-alt),(t+2,b-alt),(a+wid,b-5),(a+wid-1,b-1),(a+3,b)],slate,iron)
            d.polygon([(a+1,b-4),(t-3,b-alt+1),(t+1,b-alt+1),(t+2,b-6),(a+4,b-2)],zinc)
            line(a+2,b-5,t-3,b-alt+1,pearl)
            line(t-3,b-alt+1,t,b-alt+1,"#e5cf9f")
            line(t+2,b-6,t+1,b-3,iron)
            for j in range(5):
                dot(a+3+r.randrange(4),b-3+r.randrange(2),leaf[r.randrange(1,4)])
            line(a+4,b-3,t,b-5,"#ae9689")
            dot(t+1,b-alt+2,"#f8cf92")
            dot(t+3,b-4,"#826c74")
    elif nome in ("flor","flor2","girassol"):
        a=x+variante-1
        b=9 if nome=="girassol" else 3
        line(x,y,a,b,leaf[0])
        line(x+1,y,a+1,b,leaf[2])
        for offset in range(0,y-b-3,6):
            folha(x,y-offset,1 if offset%12 else -1)
        if nome=="girassol":
            for u,v in [(0,6),(0,-6),(4,4),(-4,4),(4,-4),(-4,-4),(6,0),(-6,0)]:
                oval(a+u-2,b+v-2,a+u+2,b+v+2,"#ffbf23","#b96419")
                dot(a+u,b+v-1,sun)
            oval(a-4,b-4,a+4,b+4,umber,deep)
            for j in range(7): dot(a+r.randrange(-2,3),b+r.randrange(-2,3),oak)
        else:
            flor(a,b,["#863854","#fc8377","#ffddb0"] if nome=="flor" else ["#775796","#cbb0ed","#ffefee"])
        folha(x,y-1,1)
    elif nome=="samambaia":
        for k in range(-7,8,2):
            blade(x,y,x+k,y-10+abs(k)//2,pal)
        for k in (-1,1):
            for i in range(3):
                for j in range(11):
                    a=x+k*round(j*(1.15-.31*i))
                    b=y-round(j*(2+i*.6)-j*j*.105)+variante*k
                    line(a,b,a+k,b+2,pal[0])
                    if j%2:
                        line(a-k,b,a+2*k,b+1,pal[2])
                        dot(a+2*k,b+1,pal[3])
                    dot(a,b,pal[3] if j>6 else pal[1])
    elif nome in ("arbusto","pervinca","salina","hibisco","cafeeiro"):
        # Uneven leaf clusters, dark underneath, small sunlit tips above.
        oval(2,5,w-3,y,pal[1],pal[0])
        for i in range(5):
            edge=[5,3,2,3,6][i]
            for a in range(edge,w-edge,4):
                b=y-3-round(i*(h-9)/4)+r.randrange(-1,2)
                a+=r.randrange(-1,2)
                sign=-1 if a<x else 1
                tip=a+sign*2
                d.polygon([(a-2*sign,b),(a,b-2),(a+2*sign,b-2),(tip,b+2),(a,b+3)],pal[1],pal[0])
                line(a-sign,b,a+sign,b+1,pal[2])
                line(a,b-1,a+sign,b,pal[3] if i>0 else pal[2])
                if i>1 and r.randrange(3):
                    dot(a,b-1,pal[4])
                    dot(a+sign,b-1,pal[3])
                    dot(a,b,pal[3])
        if nome in ("pervinca","hibisco"):
            for a,b in [(6,12+variante*3),(x+variante,6),(w-7,14-variante*3)]:
                flor(a,b,["#86233a","#f24e3e","#ff9e69"] if nome=="hibisco" else ["#654581","#c898e8","#ffe5ed"])
        if nome=="cafeeiro":
            for a,b in [(5,12),(12,17),(16,7),(18,20)]:
                oval(a-1,b-1,a+2,b+2,"#bb3021","#52192c")
                dot(a,b,"#ff8865")
    else:
        for i in range(16):
            a=r.randrange(2,w-2)
            blade(x+r.randrange(-4,5),y,a,r.randrange(5 if nome=="capim_alto" else 9,y-2),pal)
        for i in range(7):
            a=x+r.randrange(-6,7)
            blade(a,y,a+r.randrange(-4,5),y-r.randrange(4,10),pal)
        for j in range(3):
            a=x+(j-1)*(w//4)+variante
            b=r.randrange(2,9)
            line(a,b+3,a-2,y-3,pal[1])
            line(a+1,b+4,a-1,y-4,pal[3])
            if nome in ("taboa","aloe"):
                oval(a-1,b,a+2,b+7,clay[3] if nome=="aloe" else cedar,deep)
                line(a,b+1,a,b+4,straw if nome=="aloe" else pine)
            else:
                for t in range(5):
                    dot(a+t%2,b+t,pal[4] if t%2 else pal[3])
    save("ilha_"+nome+"_"+str(variante),"Ilha, "+nome+" em escala nativa, variante "+str(variante))


def paisagens_ilha():
    for nome,(w,h) in MARGENS.items():
        for v in (0,1):
            relva(nome,w,h,v)


# Referências de técnica, sem importar imagens: TerrainFeatures/tree1_spring,
# tree2_spring, tree3_spring, tree8_spring, tree_palm, tree_palm2,
# tree1_fall e tree2_summer. Mapas: Maps/spring_outdoorsTileSheet.
COPAS = dict(arvore=(48,64),pinheiro=(35,65),baoba=(44,56),mangueira=(42,54),
    tamarindo=(43,58),acacia=(43,50),ravenala=(44,52),coqueiro=(36,56),
    jacaranda=(41,58),palmeira_rafia=(38,51),bananeira=(36,49),
    flamboyant=(49,55),bambu=(32,52),pandano=(30,49),frangipani=(40,51))


def copas():
    import math
    def cores(s):
        return ["#"+i for i in s.split()]
    verde=cores("17212a 143732 1c5840 388136 78ae32 b4d941 e3ea74")
    azul=cores("151d2b 163236 175043 217357 439553 86c454 c5de73")
    oliva=cores("271e26 2a3725 445220 637b24 97ad2c cad643 f7e178")
    lenho=cores("261725 502435 793829 a95930 d78945 f3bc67")
    for k,(w,h) in COPAS.items():
        for v in range(3):
            r=Random('ilha.v1.'+k+str(v))
            start(w,h)
            x=w//2
            pal=azul if k in ('ravenala','pinheiro','tamarindo','pandano') else oliva if k in ('acacia','baoba','coqueiro') else verde
            def galho(path,n):
                for off,t,c in [(0,n+2,0),(0,n,1),(-1,max(1,n-2),2),(-n//3,1,4)]:
                    d.line([(a+off,b) for a,b in path],lenho[c],t)
            def folha(a,b,t,p=pal):
                z=r.choice([-1,1])
                d.line((a-z,b-1,a+z,b+2),p[max(t-1,1)],2)
                line(a-z,b-2,a+z,b+1,p[t])
                line(a-z-1,b-1,a,b,p[t-1])
                dot(a-z,b-2,p[min(t+1,6)])
            def ramo(a,b,rx,ry,luz=0,p=pal):
                oval(a-rx,b-ry,a+rx,b+ry,p[1],p[0])
                for j in range(ry-1,-ry,-2):
                    m=int(rx*math.sqrt(1-(j/ry)**2))
                    for i in range(-m+r.randrange(3),m+1,3):
                        t=round(3.75-j*1.4/ry-i*.6/rx)+luz+r.choice([0,0,-1,0])
                        folha(a+i,b+j,max(2,min(5,t)),p)
            c=x+(-2,2,0)[v]
            alto=round(h*(.40,.46,.42)[v])
            grosso=11 if k=='baoba' else 4 if k in ('coqueiro','ravenala','bananeira','palmeira_rafia','pandano') else 6
            if k!='bambu':
                for dx in (-1,1):
                    galho([(x,h-10),(x+dx*(grosso//2),h-4),(x+dx*(grosso+2),h-2)],3)
                galho([(x,h-2),(x+(v-1)*2,h-13),(c,alto)],grosso)
                for j in range(alto+3,h-5,4):
                    a=round(c+(x-c)*(j-alto)/(h-alto))
                    line(a-1,j,a+1,j-1,lenho[1])
                    dot(a,j+1,lenho[3])
            if k=='pinheiro':
                # Galhos em leques sobrepostos, com sombra fria sob cada andar.
                p=cores('16172a 112634 124039 1a6244 349647 77bc42 b9dc52')
                for j in reversed(range(7)):
                    y=2+j*6
                    a=x+round((v-1)*(6-j)*.38)
                    for side in [-1,1]:
                        n=4+j*2-r.randrange(2)
                        for i in range(4):
                            b=a+side*round(n*i/4)
                            u=y+4+i+r.randrange(2)
                            e=b+side*(2+i//2)
                            f=u+5+r.randrange(3)
                            d.polygon([(a,y),(b+side*2,u-2),(e,f),(b-side*3,f-3),(a,y+8)],p[1],p[0])
                            d.line([(a,y+1),(b,u-1),(e-side,f-2)],p[4+(side<0)],2)
                            line(b,u,b-side,u+3,p[2])
                            line(a,y+1,b,u-2,p[4+(side<0)])
                            dot(b,u-1,p[5])
                for j in reversed(range(7)):
                    y=3+j*6
                    a=x+round((v-1)*(6-j)*.38)
                    for side in (-1,1):
                        for t in range(1,4):
                            u=a+side*round((3+1.55*j)*t/4)
                            b=y+t+2+r.randrange(2)
                            d.line([(a,y),(u,b),(u+side,b+3)],p[3+(side<0)],2)
                            line(u-side,b-1,u,b+1,p[4+(side<0)])
                            dot(u-side,b-1,p[5])
                line(c,1,c,6,p[4])
            elif k in ('bananeira','coqueiro'):
                banana=k=='bananeira'
                p=verde if banana else azul
                for i in range(9):
                    side=(-1)**i
                    tier=i//2
                    reach=[6,13,16,12,5][tier]+r.randint(-1,1)
                    end=[-13,-5,4,11,15][tier]+r.randint(-2,2)
                    vein=[]
                    for j in range(19):
                        q=j/18
                        u=round(c+side*reach*math.sin(q*1.51))
                        y=round(alto-3+end*q-(5 if banana else 8)*math.sin(q*math.pi))
                        vein.append((u,y))
                    d.line(vein,p[0],3)
                    for j,(u,y) in enumerate(vein):
                        n=round(math.sin(j*math.pi/18)*(6 if banana else 4))
                        if not banana and j%4==2: n=max(0,n-2)
                        if banana and j in [7+v,14]:n=1
                        t=4+(side<0)
                        line(u,y,u-side*n,y+n+1,p[0])
                        d.line((u,y,u-side*n,y+n),p[t-2],3 if banana else 2)
                        line(u,y,u+side*round(n*.6),y-n//2,p[t-1])
                        if j%3==0:line(u,y,u-side*(n//2),y+n//2,p[t])
                    d.line(vein,p[4+(side<0)])
                    d.line(vein[4:9],p[5+(side<0)])
                if banana:
                    for j in range(3):
                        for i in range(3):
                            u=c-6+i*2+j%2
                            y=alto+j*3
                            d.line([(u,y),(u,y+2),(u+1,y+3)],deep,3)
                            line(u,y,u,y+2,straw)
                            dot(u+1,y+2,pine)
                else:
                    for u,y in [(c-3,alto),(c+1,alto-1),(c,alto+2)]:
                        oval(u-2,y-2,u+2,y+2,cedar,deep)
                        line(u-1,y,u,y-1,pine)
            elif k=='bambu':
                for i in range(-2,3):
                    a=x+i*3
                    b=a+r.randint(-4,4)
                    y=r.randint(4,18)
                    for dx,t in [(-2,0),(1,0),(0,2),(-1,4)]:
                        line(a+dx,h-2,b+dx,y,pal[t])
                    for j in range(y+3,h-3,8):
                        u=round(b+(a-b)*(j-y)/(h-y))
                        line(u-2,j,u+1,j,pal[1])
                        line(u-1,j+1,u,j+1,pal[5])
                        s=r.choice([-1,1])
                        for f in range(3):
                            line(u,j,u+s*(4+f*2),j-6+f*3,pal[1])
                            folha(u+s*(4+f),j-6+f*3,r.randint(2,5))
            elif k in ('ravenala','palmeira_rafia','pandano'):
                fan=k=='ravenala'
                if k=='pandano':
                    for off in [-8,-5,5,8]:galho([(x,h-15),(x+off,h-2)],1)
                for i in range(13):
                    s=(-1)**i
                    a=i//2
                    top=alto-3
                    end=(x-3)*s*math.sin(.29+a*.37)
                    down=(a*5-17 if fan else a*5-12)+r.randint(-2,2)
                    arcos=[]
                    for j in range(17):
                        q=j/16
                        u=round(c+end*(q if fan else math.sin(q*1.52)))
                        y=round(top+down*q-(3 if fan else 8)*math.sin(q*math.pi))
                        size=round((4 if k in ('bananeira','ravenala') else 2)*math.sin(q*math.pi))
                        t=4+(i%3==0)+(s<0)
                        arcos.append((u,y,size,t))
                    for u,y,size,t in arcos:
                        d.line((u,y,u-s*size,y+size+2),pal[1],3)
                    for u,y,size,t in arcos:
                        line(u,y,u-s*size,y+size+1,pal[t-2])
                        if (u+y)%4!=1:line(u,y,u-s*size,y+size,pal[t-1])
                        line(u,y,u-s,y+1,pal[t-1])
                        dot(u,y,pal[t])
            else:
                flat=k in ('acacia','baoba','flamboyant')
                flores={'jacaranda':'231c39 412751 604089 8054b6 b080de d69af3 f5d7ff',
                   'flamboyant':'33182a 712130 a93321 dc491d f97c24 ffac40 ffe573'}
                size=w//5
                grupos=[]
                for j in range(3):
                    for i in range(-1,2):
                        a=x+i*(x-size-3-j)+r.randrange(-1,2)+(v-1)*j
                        b=alto+3-j*(5 if flat else 8)+r.randint(-2,2)+abs(i)*3
                        if j==2 and i==0:b=(12 if flat else 11)+v
                        galho([(x,h-17),(c,alto+8),(a,b)],3)
                        grupos.append((a,b))
                for i,(a,b) in enumerate(grupos):
                    p=cores(flores[k]) if k in flores and i>2 else pal
                    ramo(a,b,size,5 if flat else size,0,p)
                    if k in ('mangueira','frangipani'):
                        for j in range(2):
                            u=a+r.randint(-5,5)
                            y=b+r.randint(0,5)
                            oval(u-1,y,u+2,y+4,clay[3] if k=='mangueira' else pearl,deep)
                            dot(u,y+1,sun)
                            dot(u+1,y+2,pine)
            save('copa_'+k+'_'+str(v),'Copa '+k+' • raiz e escala preservadas • variação '+str(v+1))

def garganta():
    import math
    pedra=['#'+i for i in '241e28 3b2a30 513535 714537 946044 b77c4d e1a461'.split()]
    for v in range(3):
        r=Random(862+v)
        start(96,56)
        for j in (3,2,1,0):
            x=r.randrange(-7,0)
            while x<92:
                l=r.randint(10,20)
                y=9+j*11+round(3*math.cos(x/14+v*2))+r.randint(-2,2)
                m=min(95,x+l)
                b=min(55,y+r.randint(14,20))
                shape=[(x+4,y),(m-3,y+1),(m,y+6),(m-1,b-3),(m-4,b),(x+1,b-1),(x-2,y+5)]
                d.polygon(shape,pedra[1],pedra[0])
                d.polygon([(x+4,y+1),(m-4,y+2),(m-2,y+6),(m-5,b-4),(x+3,b-2),(x,y+6)],pedra[3+j%2])
                d.line([(x+2,y+7),(x+5,y+3),(m-5,y+3)],pedra[5],2)
                line(x+3,y+8,x+5,y+5,pedra[6])
                for i in range(4):
                    a=r.randint(x+3,x+l-4)
                    f=y+r.randint(5,11)
                    line(a,f,a+1,f-1,r.choice(pedra[2:6]))
                if j==0:
                    for a in range(x,m+1,2):
                        n=y+r.randint(0,3)
                        line(a,n-4,a,n+3,leaf[0])
                        oval(a-2,n-5,a+2,n+1,leaf[2],leaf[1])
                        line(a-1,n-4,a+1,n-5,leaf[3])
                        if r.randrange(4)==0:line(a,n-5,a-2,n-8,leaf[3])
                x+=l-1
        save('talude_'+str(v),'Serra • camadas de rocha e crista de capim')
    start(64,23)
    for y in [4,16]:
        wood(0,y,63,y+5)
    for i in range(9):
        x=1+i*7
        y=2+i%2
        wood(x,y,x+6,y+16,True)
        line(x+3,y+4,x+3,y+7+i%4,cedar)
        for b in [y+2,y+14]:dot(x+3,b,iron)
    for x in (1,57):
        for y in (0,14):
            wood(x,y,x+5,y+8,True)
            oval(x,y,x+5,y+3,straw,deep)
            line(x+1,y+4,x+4,y+4,umber)
    save('travessia','Serra • tábuas apoiadas em ambas as margens')


# Maps/springobjects.pt-BR: volumes curtos, contraste e luz no topo esquerdo.
ITENS={"carpa":[28,16],"nabo":[22,22],"semente_tomate":[26,26],"racao":[18,22],"tomate":[28,28],"ovo":[16,20],"flor":[17,22],"bagre":[27,19],"omelete":[26,17],"ensopado":[24,22],"salada":[24,20],"truta_ervas":[28,20],"bolinho_bagre":[28,22],"sopa_tomate":[24,20],"adubo":[26,22],"caldo_peixe":[24,22],"molho_peixe":[20,28],"truta":[28,14],"milho":[22,27],"abobora":[26,26],"laranja":[23,24],"semente_abobora":[25,25],"semente_milho":[23,25],"mandioca":[28,28],"semente_mandioca":[25,25],"batata_doce":[23,25],"semente_batata_doce":[20,22],"galinha":[24,28],"madeira":[19,16],"pedra":[25,22],"farinha":[22,24],"fuba":[19,23],"achard":[17,26],"leite":[14,25],"aloe":[15,23],"queijo_fresco":[22,20],"semente_nabo":[24,24]}

def feira_ilha():
    def pal(s):return ['#'+c for c in s.split()]
    milk=pal('493242 9a6870 d5a686 ffe4b3 fff9de')
    red=pal('421e30 8d2633 ce382a f37337 ffca63')
    gold=pal('51232a a64a1c e58d1e ffd34e fff4ad')
    violet=pal('301835 642855 a8486c e3838a fbc5ae')
    jade=pal('132631 185548 29985e 8dd244 dbf176')
    lake=pal('221c36 35446a 468caf 79dccc d9f7ef')
    nut=[deep,umber,cedar,pine,straw]
    def roundel(x,y,u,v,p):
        oval(x,y,u,v,p[1],p[0])
        oval(x+1,y+1,u-1,v-2,p[2],p[2])
        oval(x+2,y+1,(x+u)//2+1,(y+v)//2,p[3],p[3])
        line(x+2,y+3,x+3,y+2,p[4])
    def sprig(x,y,k=1):
        for s in [-1,1]:
            d.polygon([(x,y),(x+s*2,y-4),(x+s*5,y-5),(x+s*4,y-1)],jade[2],jade[0])
            line(x+s,y-1,x+s*4,y-4,jade[3])
        line(x,y,x+k,y-6,jade[1])
    def fish(x,y,w,p):
        d.polygon([(x,y),(x+w-2,y-4),(x+w-4,y),(x+w-2,y+4),(x+4,y+2)],p[2],ink)
        d.polygon([(x+4,y-2),(x+8,y-6),(x+12,y-6),(x+14,y-1)],p[1],ink)
        roundel(x,y-4,x+w-7,y+5,p)
        line(x+4,y+3,x+w-12,y+3,milk[3])
        for j in range(8,w-10,3):
            line(x+j,y-2,x+j+1,y,p[1])
        oval(x+2,y-2,x+5,y+1,ink,ink)
        dot(x+3,y-2,milk[4])
        d.polygon([(x+7,y),(x+12,y+1),(x+10,y+4)],p[3],p[0])
    for n,(w,h) in ITENS.items():
        start(w,h)
        x=w//2
        y=h//2
        b=h-2
        r=Random(n)
        if n in ('carpa','bagre','truta'):
            fish(1,y,w-1,{'carpa':gold,'bagre':[ink,iron,slate,zinc,pearl],'truta':lake}[n])
            if n=='bagre':
                for j in [2,5]:line(4,y+2,j-2,b,deep)
            if n=='truta':line(9,y,18,y+1,violet[3])
        elif n.startswith('semente_'):
            fruit=n[8:]
            p=dict(tomate=red,nabo=milk,abobora=[deep,clay[2],pine,straw,sun],milho=gold,mandioca=nut,batata_doce=violet)[fruit]
            wood(2,2,w-3,b,True)
            box(4,5,w-5,b-2,milk[3])
            box(3,3,w-4,5,p[1])
            line(4,3,w-5,3,p[3])
            for u in range(5,w-4,3):dot(u,b-1,straw)
            line(5,6,w-6,6,straw)
            for u in range(5,w-4,3):dot(u,4,milk[3])
            if fruit=='milho':
                roundel(x-3,y-4,x+3,y+5,gold)
                for k in [-1,1]:
                    line(x,y+5,x+k*5,y,jade[1])
                    line(x+k,y+4,x+k*4,y+1,jade[3])
            elif fruit=='abobora':
                for u in [-3,3,0]:roundel(x+u-3,y-1,x+u+3,y+5,p)
                line(x,y-2,x+1,y-4,jade[1])
            elif fruit in ('mandioca','batata_doce'):
                d.line((x+3,y-2,x-3,y+4),p[0],6)
                d.line((x+3,y-2,x-3,y+4),p[2],4)
                line(x+1,y-2,x-3,y+2,p[3])
                oval(x+1,y-4,x+5,y,p[3] if fruit=='batata_doce' else milk[3],p[0])
            else:
                roundel(x-4,y-1,x+4,y+6,p)
                sprig(x,y)
            if fruit=='milho':
                for j in range(3):line(x-2+j*2,y+1,x-2+j*2,y+4,oak)
            if fruit=='abobora':
                for j in [-2,2]:line(x+j,y+1,x+j,y+5,clay[1])
        elif n in ('racao','adubo','farinha','fuba'):
            p=dict(racao=nut,adubo=jade,farinha=milk,fuba=gold)[n]
            roundel(1,6,w-2,b,[deep,cedar,oak,straw,sun])
            d.polygon([(x-4,7),(x-6,2),(x-1,3),(x+4,1),(x+5,4),(x+3,8)],straw,deep)
            box(x-4,6,x+4,7,p[0])
            line(x-3,6,x+2,6,p[2])
            oval(x-5,10,x+5,b-2,p[3],p[0])
            if n=='adubo':sprig(x,b-3)
            else:
                for u in (-2,0,2):line(x+u,13+abs(u),x+u+1,12+abs(u),cedar)
        elif n in ('leite','molho_peixe','achard'):
            p=dict(leite=milk,achard=gold,molho_peixe=nut)[n]
            box(x-3,2,x+3,10,deep);box(x-2,3,x+2,10,p[3])
            roundel(1,7,w-2,b,lake)
            box(3,11,w-4,b-3,p[2])
            box(4,11,x,b-4,p[3])
            line(3,10,3,b-5,milk[4])
            box(x-4,1,x+4,5,deep);box(x-3,2,x+3,4,red[2] if n!='achard' else jade[2])
            line(x-3,2,x+1,2,straw)
            if n=='achard':
                for j in range(9):line(r.randrange(5,12),12+j,r.randrange(5,12),13+j,r.choice([jade[1],red[2],gold[3]]))
            if n=='molho_peixe':oval(5,14,14,19,straw,deep);dot(7,16,ink)
        elif n in ('ensopado','salada','sopa_tomate','caldo_peixe','omelete','truta_ervas','bolinho_bagre'):
            oval(1,5,w-2,b,lake[1],ink)
            oval(1,3,w-2,b-3,milk[4],lake[0])
            oval(3,5,w-4,b-5,dict(ensopado=oak,caldo_peixe=gold[2],sopa_tomate=red[2],salada=jade[2]).get(n,milk[2]),milk[1])
            if n=='truta_ervas':fish(4,10,20,lake);sprig(19,8)
            elif n=='omelete':
                d.polygon([(4,9),(9,4),(17,4),(22,9),(14,12),(6,12)],gold[3],gold[1]);line(7,8,13,5,sun)
                for i in [9,12,15]:dot(i,9,jade[1])
            elif n=='bolinho_bagre':
                for a,t in [(9,7),(18,8),(13,12)]:roundel(a-4,t-4,a+4,t+3,[deep,umber,oak,pine,straw])
            elif n=='sopa_tomate':
                d.arc((6,6,16,11),10,280,milk[4]);sprig(16,8)
            else:
                for i in range(12):
                    a=r.randint(6,w-7);t=r.randint(6,b-6)
                    oval(a-2,t-2,a+1,t+1,r.choice([jade[3],milk[3],red[3],gold[3]]),jade[1] if n=='salada' else cedar)
                if n=='salada':sprig(9,7);sprig(16,8)
                if n=='caldo_peixe':line(7,7,14,9,milk[4]);dot(12,8,ink)
        elif n in ('abobora','tomate','laranja','nabo'):
            p=dict(abobora=gold,tomate=red,laranja=gold,nabo=milk)[n]
            if n=='abobora':
                for j in (-5,5,0):roundel(x+j-6,7,x+j+6,b-abs(j)//3,p)
            else:roundel(2,6,w-3,b-1,p)
            sprig(x,7)
            if n in ('tomate','laranja','abobora'):
                line(x-6,11,x-4,9,milk[4])
                dot(x-6,12,milk[3])
                for a in range(-4,5,2):dot(x+a,b-3,red[1] if n=='tomate' else gold[1])
            if n=='nabo':line(x,b-2,x+1,b,milk[1])
            if n=='laranja':
                for u,t in [(13,14),(17,11),(15,17)]:dot(u,t,oak)
        elif n=='milho':
            roundel(5,2,17,b,gold)
            for j in range(6,20,3):
                for u in (8,11,14):line(u,j,u+1,j,gold[1]);dot(u,j-1,sun)
            for s in [-1,1]:
                d.polygon([(x,b),(x+s*9,11),(x+s*8,22),(x+s*3,b)],jade[2],jade[0])
                line(x+s*3,b-3,x+s*7,17,jade[3])
        elif n in ('mandioca','batata_doce'):
            p=nut if n=='mandioca' else violet
            for j in (0,6):
                a=x-1+j;t=5+j//2
                for l,col in [(10,p[0]),(8,p[2]),(4,p[3])]:
                    d.line([(a,t),(a-4,t+7),(a-5,b-4)],col,l)
                oval(a-4,t-3,a+3,t+3,milk[3] if n=='mandioca' else p[2],p[0])
                for i in range(3):line(a-i-3,t+5+i*3,a-i-1,t+6+i*3,p[1])
        elif n=='ovo':roundel(2,1,w-3,b,milk)
        elif n=='galinha':
            roundel(2,10,21,24,milk);roundel(7,4,21,17,milk)
            for u in (10,14,17):oval(u-2,1,u+2,6,red[2],red[0])
            d.polygon([(19,10),(23,12),(19,14)],gold[3],deep)
            oval(14,8,16,10,ink,ink);dot(14,8,sun)
            oval(4,14,12,20,milk[3],milk[1])
            for u in (8,14):line(u,24,u+2,26,oak)
        elif n=='madeira':
            for i in range(1):
                u=5+(i%2)*9;t=b-4-i*4
                d.line((u,t,u+7,t-6),deep,10);d.line((u,t,u+7,t-6),cedar,8)
                line(u,t-3,u+6,t-9,pine);oval(u-4,t-4,u+4,t+4,straw,deep);oval(u-2,t-2,u+2,t+2,pine,cedar)
        elif n=='flor':
            line(x,6,x,b,jade[1]);sprig(x,b-2)
            for a,t in [(8,4),(4,7),(12,7),(6,10),(10,10)]:roundel(a-3,t-3,a+3,t+3,violet)
            oval(6,5,10,9,gold[3],gold[1])
        elif n=='aloe':
            for j in [-6,5,-3,3,0]:
                t=2+abs(j)*2
                d.polygon([(x-2,b),(x+j,t),(x+3,b-2)],jade[2],jade[0]);line(x,b-2,x+j,t+2,jade[3])
        elif n=='queijo_fresco':
            d.polygon([(2,9),(14,3),(20,6),(20,15),(3,18)],milk[2],deep)
            d.polygon([(2,9),(14,3),(20,6),(12,11)],milk[4],milk[1]);line(12,11,12,16,milk[1]);dot(7,13,milk[1])
        elif n=='pedra':
            d.polygon([(1,14),(6,5),(14,2),(22,9),(23,17),(13,20),(3,18)],slate,ink)
            d.polygon([(2,14),(6,6),(14,3),(19,8),(10,13)],zinc,iron)
            line(6,7,13,4,pearl);line(10,13,12,18,iron)
        else: raise ValueError(n)
        save('feira_'+n,'Inventário • '+n.replace('_',' ')+' • dimensão original')


# TileSheets/crops: germinação, crescimento e colheita em escala de canteiro.
def horta_ilha():
    def colors(s): return ['#'+v for v in s.split()]
    greens=colors('152523 22502c 429035 87c733 cdec68')
    cool=colors('112933 185343 269451 71bc44 b6e95b')
    fruit=colors('511529 99212a e63921 ff7736 ffdd86')
    pumpkin=colors('62232a b34816 f57d17 ffb638 ffee81')
    root=colors('563142 99515c da98a0 ffe4b1 fff9d8')
    sweet=colors('3a1c32 703146 ad4663 df7081 fbc699')
    def globe(a,b,q,p):
        oval(a-q,b-q,a+q,b+q,p[1],p[0])
        oval(a-q+1,b-q+1,a+q-1,b+q-2,p[2],p[2])
        line(a-q+1,b,a,b-q+1,p[3])
        dot(a-1,b-q+1,p[4])
    for k,sz in {
        'nabo':[(8,8),(10,10),(12,14),(18,20)],
        'tomate':[(8,10),(12,12),(14,18),(18,20)],
        'milho':[(10,8),(12,14),(16,24),(20,27)],
        'mandioca':[(10,9),(14,13),(20,22),(24,28)],
        'batata_doce':[(10,8),(12,10),(20,14),(22,18)],
        'abobora':[(10,8),(12,12),(20,16),(26,22)],
    }.items():
        for stage,(w,h) in enumerate(sz):
            start(w,h)
            x=w//2
            y=h-2
            p=cool if k in ('tomate','batata_doce','mandioca') else greens
            def blade(a,b,u,v,fat=1):
                m=(a+u)//2
                t=min(b,v)-1
                d.polygon([(a,b),(m,t-fat),(u,v),(m,t+fat+2)],p[2],p[0])
                line(a,b,m,t+1,p[1])
                line(m,t,u,v,p[3])
                dot(m,t,p[4])
            def pair(a,b,rise,span):
                for side in (-1,1):
                    blade(a,b,a+span*side,b-rise+(side==1),1 if span<6 else 2)
            def fan(a,b):
                for dx,dy in [(-4,0),(-3,-3),(0,-4),(3,-3),(4,0)]:
                    d.line((a,b,a+dx,b+dy),p[0],3)
                    line(a,b,a+dx,b+dy,p[2 if dx>0 else 3])
                dot(a,b,p[4])
                dot(a-2,b-2,p[3])
            if stage==0:
                q={'nabo':root,'tomate':fruit,'milho':pumpkin,'abobora':root,'mandioca':sweet,'batata_doce':sweet}[k]
                for a,b in [(x-2,y-1),(x+2,y-2),(x+(1 if k in ("tomate","batata_doce") else -1),y-4)]:
                    if k=='mandioca':
                        line(a-1,b+1,a+1,b-1,deep)
                        line(a-1,b,a+1,b-2,pine)
                    else:
                        oval(a-1,b-1,a+1,b+1,q[2],q[0])
                        dot(a,b-1,q[4])
                        if k in ('abobora','batata_doce'): dot(a-1,b,q[3])
            elif stage==1:
                line(x,y,x,4,p[0]);line(x-1,y-1,x-1,5,p[3])
                if k=='mandioca':fan(x,6);blade(x,9,2,7)
                elif k=='milho':
                    line(x,9,x+1,1,p[1]);pair(x,10,5,5)
                elif k=='batata_doce':
                    pair(x,y-1,3,4);dot(x,y,sweet[2])
                elif k=='abobora':
                    for a in [3,8]:globe(a,5,2,p)
                    line(4,6,6,8,p[1]);line(8,7,6,8,p[1])
                else:
                    pair(x,6,3,x-2)
                    if k=='tomate':pair(x,9,2,5)
            elif k=='milho':
                box(x-1,4,x+1,y,p[0]);line(x,4,x,y,p[3])
                for j in range(4):
                    pair(x,y-2-j*4,2+j%2,min(x-2,8-j))
                for i in [-2,0,2]:line(x,6,x+i,1+abs(i),straw if stage==3 else p[2])
                if stage==3:
                    for a,b in [(x-4,13),(x+3,18)]:
                        oval(a-2,b-5,a+2,b+3,pumpkin[3],pumpkin[0])
                        for t in range(b-3,b+2,2):
                            line(a-1,t,a+1,t,pumpkin[2]);dot(a-1,t-1,sun)
                        blade(a,b+4,a+3,b)
            elif k=='mandioca':
                for s in (-1,1):
                    a=x+s*(x-6)
                    d.line([(x,y),(x,y-8),(a,8)],umber,3)
                    line(x-1,y,x-1,y-8,pine);line(x,y-8,a,8,oak)
                    fan(a,8);fan(a,14)
                fan(x,5)
                if stage==3:
                    fan(x,12)
                    for u in [-4,0,4]:
                        d.line((x,y-5,x+u,y-1),deep,4)
                        line(x,y-5,x+u,y-1,pine)
                        dot(x+u,y-2,straw)
            elif k=='tomate':
                line(x+1,y,x+1,2,umber);line(x,y,x,3,p[2])
                for b in (6,10,14):pair(x,b,2,x-2)
                if stage==3:
                    for a,b in [(5,9),(13,12),(7,15)]:
                        globe(a,b,3,fruit);line(a-1,b-3,a+1,b-3,p[1])
                else:
                    for a,b in [(3,9),(10,6)]:line(a-1,b,a+1,b,sun);dot(a,b+1,pine)
            elif k=='nabo':
                if stage==3:globe(x,y-5,5,root)
                else:line(x,y,x,6,p[1])
                for b in [9,6]:pair(x,b,3,x-2)
                line(x,6,x-1,1,p[1])
                if stage==3:line(x-2,y-4,x+2,y-4,sun)
            else:
                for a,b in [(4,8),(w-5,7),(x,5),(x-3,y-3),(x+4,y-3)]:
                    line(x,y,a,b,p[1])
                    if k=='abobora':
                        d.polygon([(a-3,b),(a-3,b-2),(a-1,b-2),(a,b-4),(a+1,b-2),(a+3,b-2),(a+3,b+1),(a,b+3)],p[2],p[0])
                        line(a-2,b-1,a,b+1,p[3]);line(a,b+1,a+2,b-1,p[1])
                        dot(a,b-2,p[4])
                    else:
                        d.polygon([(a,b+3),(a-3,b-1),(a-2,b-3),(a,b-2),(a+2,b-3),(a+3,b)],p[2],p[0])
                        line(a-2,b-2,a,b+1,p[3]);dot(a+1,b-1,p[1])
                if stage==3 and k=='abobora':
                    for u in [-4,4,0]:globe(x+u,y-6,5,pumpkin)
                    line(x,y-11,x+1,y-14,umber)
                    line(x+1,y-11,x+2,y-14,p[2])
                elif stage==3:
                    for u in [-3,3]:
                        globe(x+u,y-3,3,sweet)
                        line(x+u,y-1,x+u-2,y,sweet[1])
                else:
                    line(x-2,6,x,6,straw if k=='abobora' else sweet[3])
                    dot(x-1,5,sun)
            save('horta_'+k+'_'+str(stage),'Horta • '+k+' • fase '+str(stage))


def publish():
    for p,db,indent in [(R,ruler,1),(M,man,1),(L,ledger,2)]:
        p.write_text(json.dumps(db,ensure_ascii=False,indent=indent)+"\n")


if __name__=="__main__":
    sides()
    # Cada família tem semente estável, independente das fachadas paralelas.
    rng.seed(2112)
    village()
    room(False)
    room(True)
    coop()
    habitat()
    trades()
    bread()
    quintais_da_praca()
    paisagens_ilha()
    copas()
    garganta()
    feira_ilha()
    horta_ilha()
    publish()
