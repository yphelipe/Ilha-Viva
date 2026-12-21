"""Prancheta de ofícios do Cabo. Execute na raiz. Nenhum bitmap de entrada."""
from pathlib import Path
from random import Random
import hashlib
import json
from PIL import Image, ImageDraw

ROOT = Path('godot/art')
SOURCE = 'tools/desenho_atelies.py'
BASE = '9c1dd173f237c418bc7f7b2fd51594affacf960c'
novos = {}

def cores(s):
    return ['#'+x for x in s.split()]

ink,night,coffee,bark,rust,honey,flax,cream = cores('190f1d 302031 47232a 703326 a45329 dc8438 f3bb64 ffe2a0')
sea = cores('151e32 22364a 305467 50838a 8fb7a1 e1dba7')
brick = cores('391324 642329 9d3825 c55521 f18839 ffc05a')
palm = cores('3a1b1c 6a3521 955323 bb762b e8aa43 ffda74')
slate = cores('231930 37213e 493554 64507a 9083a5 cab2b0')
stone = cores('282033 473441 674d51 906e63 b99275 e4c091')
olive = cores('122224 22402a 416232 739332 b5c83e f5e781')
blue = cores('151731 26214a 393478 3f59a3 5b90d1 aed9dc')

def canvas(w,h,key):
    global im,d,r
    im=Image.new('RGBA',(w,h))
    d=ImageDraw.Draw(im)
    r=Random(key)

def keep(key,note,modelo,quadros=1):
    assert key not in novos and im.getbbox() and im.width%quadros==0
    novos[key]=(im,note,modelo,quadros)

def box(x,y,u,v,c):
    d.rectangle((x,y,u,v),fill=c)
def pt(x,y,c):
    d.point((x,y),c)
def line(x,y,u,v,c):
    d.line((x,y,u,v),c)
def ell(x,y,u,v,c,o=ink):
    d.ellipse((x,y,u,v),fill=c,outline=o)
def poly(seq,c,o=None):
    d.polygon(seq,fill=c,outline=o)
def beam(x,y,u,v):
    for dy,c in enumerate((ink,honey,rust,bark,ink)):
        line(x,y+dy,u,v+dy,c)
    for t in (x+2,u-2):
        pt(t,y+2 if y==v else round(y+(t-x)*(v-y)/(u-x))+2,night)

def post(x,y,v,w=5):
    box(x,y,x+w-1,v,ink)
    for t in range(1,w-1):
        line(x+t,y+1,x+t,v-1,[honey,rust,bark,bark,coffee][min(t-1,4)])
    for j in range(y+4,v-2,9):
        line(x+1,j,x+1,j+1,rust)
        pt(x+2,j-1,coffee)
    for j in (y+3,v-4):
        box(x,j,x+w-1,j+1,coffee)
        pt(x+1,j,flax)

def base(x,u,y):
    box(x,y,u,y+6,ink)
    for row in (0,3):
        i=x+1
        while i<u-1:
            b=min(u-1,i+r.randrange(4,10))
            box(i,y+row+1,b,y+row+2,r.choice(stone[1:3]))
            line(i,y+row+1,b-1,y+row+1,r.choice(stone[3:5]))
            i=b+2

def boards(x,y,u,v,pal,vertical=True):
    box(x,y,u,v,ink)
    for i in range(x+1 if vertical else y+1,u if vertical else v,6):
        for j in range(5):
            c=pal[[4,3,3,2,1][j]]
            if vertical:
                if i+j<u: line(i+j,y+1,i+j,v-1,c)
            elif i+j<v: line(x+1,i+j,u-1,i+j,c)
        for t in range(y+3 if vertical else x+3,v-4 if vertical else u-4,7):
            b=i+r.randrange(1,4)
            c=r.choice(pal[1:4])
            if vertical and b<u:line(b,t,b,t+2,c)
            elif not vertical and b<v:line(t,b,t+3,b,c)
    box(x+1,y+1,u-1,y+3,pal[1])

def tiles(x,u,y,rows,pal,slant=2):
    """Panos desencontrados. Fios de luz interrompidos no lábio de cada telha."""
    bottom=y+5*rows
    box(x,bottom-1,u,bottom+4,ink)
    line(x+1,bottom+1,u-1,bottom+1,bark)
    line(x+2,bottom+2,u-2,bottom+2,coffee)
    for k in reversed(range(rows)):
        q=y+k*5
        a=x+(rows-1-k)*slant
        b=u-(rows-1-k)*slant
        box(a,q,b,q+5,ink)
        for t in range(a-4*(k%2),b,8):
            i=max(a+1,t+1)
            j=min(b-1,t+7)
            if i>=j:continue
            box(i,q+1,j,q+4,pal[2])
            line(i,q+1,j,q+1,pal[1])
            # Aresta inferior curva e brilho quebrado. Uma junta interna
            # recebe sombra colorida, o contorno escuro fica na silhueta.
            face=r.choice((2,3,3,3))
            line(i,q+2,j-1,q+2,pal[face])
            line(i+1,q+3,j-1,q+3,pal[face])
            line(i+1,q+4,j-1,q+4,pal[2])
            if j-i>3:
                line(i+1,q+2,i+2,q+2,pal[4] if t<u*.66 else pal[3])
                pt(j-1,q+3,pal[2])
                pt(i+1,q+4,pal[3])
            if j<b-2:line(j+1,q+1,j+1,q+3,pal[1])
            if k>0:line(i,q,j,q,pal[1])
            # Borda saliente e sombra na junção. A faixa sob o
            # beiral permanece mais fria do que a fiada do meio.
            if j-i>=4:
                pt(i+1,q+1,pal[3])
                pt(j-1,q+4,pal[1])
                if (k+t//8)%3:pt(i+2,q+3,pal[4 if t*2<u+x else 3])
            if k+1==rows:line(i,q+5,j,q+5,pal[0])
    a=x+(rows-1)*slant
    b=u-(rows-1)*slant
    box(a-1,y-2,b+1,y+1,ink)
    line(a,y-1,b,y-1,pal[4])
    line(a,y,b,y,pal[2])
    for t in range(a+3,b-1,7):
        pt(t,y-1,pal[5])
        line(t+1,y-1,t+1,y,pal[1])

def gable(x,y,w,pal):
    poly([(x-w,y+w),(x,y),(x+w,y+w)],coffee,ink)
    for j in range(4,w+1):
        for dx in range(3-j,j-2):
            if pal==stone:
                # Pinho vertical, sob o oitão da cooperativa.
                c=(1,3,4,3,3,2,2)[dx%7]
                if j-abs(dx)<6 or j>w-3:c=max(1,c-1)
                pt(x+dx,y+j,palm[c])
            else:
                c=(1,3,3,2,2,2)[j%6]
                if dx+j<6 or j-dx<7:c=1
                if (dx+3*(j//6))%20==0:c=1
                pt(x+dx,y+j,pal[c])
    beam(x-w-1,y+w,x,y-1)
    beam(x,y-1,x+w+1,y+w)
    line(x-w+1,y+w,x,y+1,flax)
    beam(x-w+1,y+w+2,x+w-1,y+w+2)

def window(x,y,w,h,glaze=sea):
    box(x-2,y-2,x+w+1,y+h+2,coffee)
    box(x-1,y-1,x+w,y+h,ink)
    for i in range(x,x+w-3,5):
        for j in range(y,y+h-4,7):
            box(i,j,i+3,j+5,glaze[1])
            box(i,j+1,i+2,j+4,glaze[2])
            line(i,j+4,i+2,j+2,glaze[4])
            pt(i,j+1,glaze[5])
    line(x-2,y-2,x+w,y-2,honey)
    beam(x-3,y+h,x+w+2,y+h)

def clerestory(x,y,n,h,pal):
    # O reflexo cruza as vidraças em diagonal contínua, interrompido pelos caixilhos.
    w=8*n+1
    box(x-2,y-2,x+w+1,y+h+1,ink)
    for i in range(n):
        u=x+1+i*8
        for j in range(h):
            for k in range(7):
                t=k+8*i+j//2
                c=pal[2+(j>h//2)]
                if t in (7,8,20,21,33): c=pal[4]
                if j in (0,1) or k==6:c=pal[1]
                pt(u+k,y+j,c)
        line(u-1,y,u-1,y+h,coffee)
    line(x-1,y+h//2,x+w,y+h//2,coffee)
    line(x,y+h//2+1,x+w,y+h//2+1,rust)
    beam(x-2,y+h,x+w+1,y+h)
    beam(x-2,y-4,x+w+1,y-4)

def gate(x,b,pal,wide=19):
    a=x-wide//2
    u=x+wide//2
    y=b-31
    box(a-3,y-2,u+3,b,ink)
    boards(a,y,u,b-1,pal)
    post(a-4,y-2,b-1)
    post(u,y-2,b-1)
    beam(a-5,y-3,u+5,y-3)
    for j in [y+3,b-7]:
        box(a+1,j,u-1,j+2,pal[1])
        line(a+1,j,u-1,j,pal[4])
        for i in (a+2,u-2):pt(i,j+1,ink)
    line(x,y+2,x,b-2,coffee)
    box(u-4,b-15,u-2,b-12,ink)
    pt(u-3,b-14,cream)
    box(a-2,b-2,u+2,b,stone[1])
    line(a-1,b-2,u+1,b-2,stone[5])

def basket(x,y,w):
    for i in range(10):
        q=i//4
        line(x+q,y+i,x+w-q,y+i,ink)
        for t in range(1+q,w-q):
            pt(x+t,y+i,palm[1+(t+i%2*2)%4] if i%3 else palm[3])
    ell(x-1,y-2,x+w+1,y+2,palm[4])
    line(x+2,y,x+w-2,y,coffee)

def facades():
    canvas(120,86,'latania')
    # Varanda de Bako, teto de folhas atadas, escama de junco e telheiro lateral.
    boards(6,38,113,80,palm,False)
    base(6,113,79)
    for x in (6,58,108):post(x,42,81,6)
    gate(40,85,sea)
    window(14,55,10,14)
    box(66,53,104,75,coffee)
    window(70,54,30,14)
    for x in (64,101): post(x,50,81)
    for x,y,w in [(70,65,15),(84,61,12),(80,72,18),(67,74,13)]:
        basket(x,y,w)
    for y in [45,42]:line(4,y,115,y,coffee)
    for k in reversed(range(6)):
        y=5+7*k
        x=(5-k)*7+1
        box(x,y,119-x,y+6,palm[1])
        for u in range(x,120-x,2):
            v=y+r.randrange(6,9)
            line(u,y,u-1,v,ink)
            line(u,y,u-1,v-2,palm[r.choice([2,3,3,4])])
            line(u+1,y,u,v-1,palm[r.choice([1,2])])
            pt(u,y+2,palm[5])
    for x in [37,52,67,82]:
        u=x+(x-59)*5//4
        for i,c in enumerate([coffee,rust,honey,coffee]):
            line(x+i,4,u+i,46,c)
    beam(34,1,85,1)
    for i in range(35,85,5):pt(i,1,cream)
    gable(40,23,20,palm)
    ell(36,32,44,40,palm[4])
    for i in range(37,44,2):line(i,35,i,38,coffee)
    # Sombra das esteiras de latânia e apoio dos cestos no estrado.
    for x in range(66,101,6):
        line(x,82,x+5,82,coffee)
        line(x,83,x+3,83,rust)
    for x in (8,55,104):
        line(x,47,x+4,51,coffee)
        line(x,48,x+4,52,bark)
    for x in (28,49):
        post(x,48,53,4)
    keep('varanda_bako','Trançado • varanda em latânia, balcão de cestos e porta x40','Buildings/Beach Cabin.xnb')

    canvas(120,74,'brisa')
    base(3,116,67)
    boards(4,34,115,67,sea)
    for x in [4,36,71,110]:post(x,33,70,6)
    gate(56,73,palm,21)
    # Duas baias, cada uma dividida em duas folhas, esteio central e
    # duas juntas metálicas. Luz de cima no lado exposto da aleta.
    for x,w in [(10,25),(78,30)]:
        box(x,39,x+w,63,coffee)
        for y in range(41,62,5):
            line(x+1,y,x+w-1,y,sea[1])
            line(x+1,y+1,x+w-1,y+1,sea[3])
            line(x+1,y+2,x+w-1,y+2,sea[2])
            line(x+1,y+3,x+w-1,y+3,sea[2])
            line(x+3,y+1,x+6,y+1,sea[4])
        post(x+w//2-2,39,64)
        for u in (x,x+w-4):
            for y in (45,56):
                box(u,y,u+4,y+1,night)
                pt(u+2,y,stone[4])
        beam(x-1,63,x+w+1,63)
    for x in (39,66):
        post(x,39,69,5)
        line(x+1,44,x+1,49,palm[1])
    box(48,46,64,55,coffee)
    for u in (49,54,59):
        box(u,47,u+3,54,sea[1])
        line(u,51,u+3,48,sea[3])
        pt(u,48,sea[5])
    line(48,55,64,55,flax)
    # Lanternim alto e aberturas de circulação de ar.
    box(23,5,95,23,ink)
    for x in range(25,95,8):
        box(x,8,x+3,17,sea[2])
        line(x,8,x,17,honey)
    # Vão do lanternim. As ripas tocam os dois telhados.
    for u in range(24,94,10):
        box(u,9,u+8,16,sea[1])
        line(u+1,10,u+7,10,sea[3])
        line(u+1,12,u+7,12,sea[2])
        post(u,7,17,4)
    for u in (23,90):post(u,6,17)
    tiles(18,100,2,1,brick,0)
    tiles(0,119,15,4,sea,3)
    for x in [5,34,72,108]:
        line(x,37,x+4,42,ink)
        line(x,36,x+4,41,rust)
    for u in (6,31,76,104):
        post(u,36,44,5)
        line(u,40,u+3,40,bark)
    # Travessa de secagem pela face oeste, presa por duas cordoalhas.
    beam(7,44,36,44)
    for u in (10,32):
        line(u,41,u+2,48,coffee)
        line(u+1,41,u+3,47,flax)
    keep('brisa','Secagem • lanternim, venezianas e porta x56','Buildings/Shed.xnb')

    canvas(122,87,'indigo')
    base(4,116,80)
    boards(4,39,117,80,stone,False)
    for x in (4,15,56,109):post(x,36,82,7)
    gate(37,86,blue)
    window(72,54,30,14,blue)
    for i,pal in enumerate([brick,blue,palm,sea]):
        x=66+i*10
        box(x,53,x+9,77,ink)
        for j in range(9):
            line(x+j,54,x+j,74+(j%3),pal[[2,3,4,3,2,3,3,1,1][j]])
            pt(x+j,68+(j%4)//2,pal[5])
    # O bastidor da tinturaria lança sombra sob as dobras.
    for j in (68,78,88,98):
        line(j,74,j+6,74,night)
        line(j+1,75,j+5,75,coffee)
        for t in range(4):pt(j+2*t,71-(t%2),cream)
    beam(64,50,108,50)
    tiles(0,121,18,6,slate,2)
    gable(37,1,31,brick)
    window(32,17,10,12)
    for x in (6,61):post(x,35,48,6)
    for x in (22,47):
        line(x,38,x,46,ink)
        box(x-2,44,x+2,50,ink)
        box(x-1,45,x+1,49,honey)
        line(x-1,46,x-1,48,cream)
    # Pano lateral da empena abaixo da cumeeira.
    for k in range(7):
        u,v=39+4*k,5+4*k
        line(u,v,u+5,v+5,brick[1])
        line(u+1,v,u+6,v+5,brick[2])
        line(u+2,v,u+5,v+3,brick[3])
    for u in (18,50):post(u,35,41,5)
    keep('indigo','Cabo • empena cerâmica, ardósia e amostras de tingimento x37','Buildings/Plank Cabin.xnb')

    canvas(118,89,'beneficio')
    base(6,112,82)
    boards(6,37,111,82,stone)
    box(9,43,62,79,'#eac391')
    for x in (6,59,106):post(x,39,83,6)
    tiles(2,73,15,6,brick,2)
    tiles(67,116,30,4,brick,3)
    gable(38,1,32,stone)
    window(33,17,10,14)
    gate(38,88,palm,25)
    # Reboco de cal irregular e sombra fria do telheiro.
    for j in range(7):
        line(12,48+j,22-j,48+j,stone[3 if j<4 else 4])
        line(55+j//2,48+j,58,48+j,stone[4])
    for i,j in [(14,70),(18,74),(16,66),(52,76),(55,62)]:
        box(i,j,i+2,j+1,stone[4])
        line(i,j,i+2,j,stone[5])
    for x in [13,51]:
        box(x,78,x+6,81,stone[3])
        line(x,78,x+6,78,stone[4])
    beam(13,48,26,61)
    beam(48,61,61,48)
    box(70,53,100,75,ink)
    for i in range(3):
        x=72+i*9
        ell(x,57,x+7,67,olive[2] if i==1 else brick[2])
        box(x+1,55,x+6,57,honey)
        line(x+2,59,x+2,64,cream)
    for x in (72,81,90):
        line(x+1,62,x+6,62,flax)
        line(x+2,63,x+5,63,cream)
        line(x+1,55,x+6,55,palm[4])
    beam(67,68,104,68)
    for x in [68,99]:post(x,71,82)
    # Chaminé lateral com cinta de tijolos.
    for y in range(9,34,4):
        box(84,y,95,y+3,ink)
        box(85,y,94,y+2,stone[3])
        line(85,y,85,y+2,stone[5])
        pt(89+y%3,y+1,stone[1])
    beam(82,7,97,7)
    # Quina da chaminé, água-furtada e tampa das caixas sob o balcão.
    for y in (13,17,21,25,29):
        box(93,y,95,y+2,stone[2])
        pt(94,y,stone[3])
    for x in (73,85):
        box(x,72,x+12,81,coffee)
        for j in (73,77):
            box(x+1,j,x+11,j+2,palm[2])
            line(x+1,j,x+10,j,palm[3])
            pt(x+2,j+1,palm[1])
    keep('beneficio','Beneficiamento • reforma entregue, balcão de compotas entre vãos','Buildings/Stone Cabin.xnb')

FLOOR='Maps/walls_and_floors.xnb'
ROOM='Maps/farmhouse_tiles.xnb'
FURN='TileSheets/furniture.xnb'

def interiors():
    # Oito tábuas de larguras inteiras, sem nó na linha de emenda.
    canvas(112,64,'fibra de sisal')
    for j in range(0,64,8):
        box(0,j,111,j+7,r.choice(cores('b36a46 b06c45 b06b47 b87049')))
        line(0,j,111,j,'#855038')
        line(0,j+1,111,j+1,'#c98053')
        for x in range((j*5+13)%56,112,56):
            line(x,j+1,x,j+7,'#824333')
            pt(x+2,j+3,'#8f4f33')
        for _ in range(8):
            x=r.randrange(102)
            y=j+r.randrange(2,7)
            line(x,y,x+r.randrange(2,10),y,r.choice(['#bd7545','#a16142']))
    keep('trancado_piso','Aula • assoalho de tamarindo com cavilhas',FLOOR)
    canvas(112,48,'esteira')
    box(0,0,111,47,'#cc925b')
    for y in range(6,32,3):
        for x in range(y%2*3,112,6):
            line(x,y,x+2,y,'#e6a75f')
            line(x+3,y+1,x+5,y+1,'#bb7750')
    boards(-1,31,113,47,palm)
    beam(-1,29,113,29)
    for x in range(0,112,8):
        poly([(x,35),(x+4,39),(x,43),(x-4,39)],coffee)
        pt(x,39,flax)
    beam(-1,43,113,43)
    for j in (7,14,21):
        line(86,j+2,97,j,coffee)
        line(87,j+1,97,j-1,flax)
        pt(94,j,ink)
    for x in (87,95):
        line(x,6,x,26,bark)
        pt(x,10,palm[4])
    keep('trancado_parede','Aula • parede de fibra e lambril com losangos',FLOOR)
    canvas(16,62,'rafia')
    post(4,0,61,7)
    for y in (5,52):
        for i in range(3):line(4,y+i*2,10,y+i*2-1,flax)
    keep('trancado_esteio','Varanda • ombreira com nós de ráfia',ROOM)
    canvas(40,36,'lume')
    boards(0,2,39,31,sea)
    clerestory(8,6,3,22,[coffee,slate[2],'#bc753e','#d89047','#ffda79',cream])
    for x in (1,34):
        for y in range(6,29,4):
            line(x,y,x+4,y,sea[4])
            line(x,y+1,x+4,y+1,sea[1])
    beam(2,31,37,31)
    keep('trancado_janela','Aula • caixilho e folhas de veneziana abertas',ROOM)
    canvas(76,48,'tramador')
    for x in (2,66):post(x,0,47,7)
    for y in (4,34):beam(0,y,75,y)
    for i in range(28):
        x=10+2*i
        line(x,9,x,33,flax if i%3 else cream)
        line(x+1,9,x+1,33,coffee)
        for y in range(22,33):
            c=sea[2] if (i+y)%2 else sea[3]
            if abs((i+2)%7-3)==abs(y-27):c=cream
            line(x,y,x+1,y,c)
    beam(4,16,70,16)
    for x in range(12,66,8):
        line(x,15,x+2,21,bark)
        pt(x,15,cream)
    for x in (0,64):beam(x,43,x+11,43)
    keep('trancado_tear','Trançado • pente de madeira e primeira faixa',FURN)
    canvas(42,23,'cofos')
    basket(1,11,19)
    basket(22,11,18)
    basket(13,2,14)
    keep('trancado_cestos','Aula • três alturas de cofo',FURN)
    canvas(48,29,'acabamento')
    for x in [3,39]:post(x,12,28,6)
    boards(0,6,47,20,palm,False)
    for i in range(5):
        line(13+i,10,22+i,12,flax if i%2 else cream)
    ell(3,0,11,10,sea[2])
    ell(3,0,11,4,night)
    for x in (28,34,40):
        line(x,3,x-3,15,coffee)
        line(x+1,4,x-2,13,stone[5])
    keep('trancado_acabamento','Nicho do artesão • agulhas, tigela e aparas',FURN)

    canvas(112,64,'cedro salino')
    for x in range(0,112,8):
        box(x,0,x+7,63,r.choice(cores('926653 966b53 956655 916152')))
        line(x,0,x,63,'#684640')
        line(x+1,0,x+1,63,'#ab7a5e')
        for y in range((x*3+3)%32,64,32):
            line(x,y,x+7,y,'#604037')
            pt(x+5,y+2,coffee)
        for _ in range(4):
            u=x+r.randrange(2,7)
            y=r.randrange(56)
            line(u,y,u,y+5,r.choice(cores('9b7058 835849')))
    keep('secagem_piso','Corredor • ripas de drenagem no sentido do vento',FLOOR)
    canvas(112,48,'respirar')
    boards(-2,0,115,47,sea,False)
    for y in range(6,30,5):
        for x in range(0,112,8):
            line(x,y,x+6,y,sea[0])
            line(x,y+1,x+6,y+1,sea[3])
    for x in (4,25,72,96):post(x,2,45)
    clerestory(35,10,3,26,sea)
    beam(-1,42,113,42)
    # Pequeno rolo de corda pendurado no esteio da baia.
    for x in (81,83,85):
        ell(x,16,x+6,31,coffee,ink)
        ell(x+1,17,x+5,29,sea[1],palm[3])
    line(85,13,85,18,coffee)
    line(83,20,91,20,palm[4])
    line(91,21,92,34,palm[3])
    keep('secagem_parede','Duas baias • aberturas de ventilação e janela azul',FLOOR)
    canvas(14,61,'ferragem')
    post(3,0,60,7)
    for y in (4,48):
        box(3,y,9,y+4,sea[0])
        box(4,y+1,8,y+3,sea[2])
        pt(5,y+1,sea[5])
    keep('secagem_esteio','Secagem • pilar com cinta de metal',ROOM)
    canvas(80,55,'tendal')
    for x in (5,68):
        post(x,0,54,7)
        beam(x-3,50,x+9,50)
    beam(0,2,79,2)
    beam(8,22,25,5)
    beam(54,5,71,22)
    for x in range(17,66,8):
        line(x,4,x,10,cream)
        line(x+1,6,x+1,12,coffee)
    keep('secagem_portico','Secagem • mãos francesas, encaixes e ganchos livres',FURN)
    canvas(43,30,'juncos')
    for x in range(5,36,2):
        u=x+r.randrange(-5,5)
        line(x,21,u,r.randrange(0,10),r.choice(olive[1:5]))
    boards(0,13,42,29,palm,False)
    for x in (1,35):post(x,12,29,6)
    keep('secagem_reserva','Reserva de junco cortado e caixa ripada',FURN)
    for nome,larg,alt in [('umida',53,29),('seca',42,26)]:
        canvas(larg,alt,nome)
        for x in range(1,larg-4,7):
            pal=olive if nome=='umida' else palm
            for i in range(6):
                b=alt-1-r.randrange(4)
                line(x+i,2,x+i-1,b,pal[(1,4,2,3,1,2)[i]])
                pt(x+i-1,b-2,pal[4])
            for y,c in enumerate([ink,cream,rust,ink]):line(x,3+y,x+5,3+y,c)
        keep('secagem_'+nome,'Tendal • fibra '+nome+' por dentro e na baia externa',FURN)
    canvas(34,14,'troca')
    for y in range(12):
        line(0,y,33,y,blue[[0,4,1,2,3,2,1,2,3,2,4,0][y]])
    for x in range(1,34,2):
        line(x,11,x,13,flax)
        pt(x,4+x%4,cream)
    keep('trancado_faixa','Bako • faixa pronta para Kanto',FURN)

    # A divisória de índigo termina em y127. A travessia ocupa y128..143.
    canvas(304,160,'oficina de cor')
    box(0,0,303,159,night)
    for x,u in [(16,207),(224,287)]:
        boards(x,6,u,66,stone,False)
        beam(x-5,59,u+5,59)
        beam(x-6,0,u+6,0)
        for a in (x-6,u+1):post(a,2,127 if a in [208,218] else 148,6)
        beam(x-6,143,u+6,143)
    clerestory(28,18,5,28,sea)
    for x in [22,70,108,199,225,279]:post(x,3,63,6)
    for x,pal in [(117,brick),(135,blue),(153,sea),(171,palm),(239,slate),(257,brick)]:
        for j in range(18):
            c=pal[(1,2,3,4,3,2)[j%6]]
            line(x+j,10,x+j,49+j%3,c)
            pt(x+j,40+j%5,pal[5])
            pt(x+j,36+j%5,pal[0])
    for x in range(82,102,4):
        ell(x-2,19,x+2,39,blue[(x//4)%3+1])
    beam(78,15,105,15)
    for x in (96,128):post(x,144,159)
    keep('tinturaria_sala','Tinturaria • galeria de meadas e divisória recuada',ROOM)
    canvas(96,80,'ladrilhos')
    for y in range(0,80,8):
        for x in range(0,96,12):
            box(x,y,x+11,y+7,'#77514a')
            box(x+1,y+1,x+11,y+7,r.choice(cores('a36b55 a16c56 a66d56')))
            line(x+1,y+1,x+10,y+1,'#bb805f')
            pt(x+1,y+2,'#ca9069')
            pt(x+9,y+6,'#895743')
    keep('tinturaria_piso','Tinturaria • terracota lavável nos dois ambientes',FLOOR)
    canvas(46,48,'urdidura')
    for x in (1,40):post(x,0,47)
    for x in range(7,39,2):line(x,7,x,41,flax if x%4==1 else cream)
    for y in [3,15,37]:beam(0,y,45,y)
    for j in range(10):
        line(6,25+j,39,25+j,blue[1+j%3])
    keep('tinturaria_tear','Kanto • tear de índigo, rolos e trama em curso',FURN)
    canvas(26,25,'cuba')
    ell(1,10,24,24,coffee)
    for x in range(2,24):
        line(x,5,x,20-(x-13)**2//30,palm[(x%5)])
    for y in (8,15):beam(1,y,24,y)
    ell(0,0,25,10,flax)
    ell(2,2,23,9,blue[1])
    line(5,6,14,6,blue[4])
    keep('tinturaria_cuba','Cabo • tina de pigmento com duas cintas',FURN)
    canvas(60,39,'tinteiro')
    for x in (2,52):post(x,11,37,6)
    boards(0,0,59,28,palm,False)
    box(4,4,55,14,coffee)
    for x in range(6,54,6):
        ell(x,7,x+3,10,stone[2])
    beam(0,15,59,15)
    # A bancada de semeadura tem espessura e um utensílio de trabalho.
    for x in range(5,53,5):
        line(x,6,x+2,6+(x%2),stone[3])
        pt(x+1,10,palm[2])
    line(3,14,56,14,honey)
    for x in (3,51):post(x,19,33,6)
    line(32,25,42,20,coffee)
    line(32,24,42,19,flax)
    poly([(40,20),(47,18),(46,22),(43,23)],sea[3],ink)
    keep('tinturaria_canteiro','Canteiro de hibisco • berço de terra e cavaletes',FURN)

    canvas(42,24,'cesto de sementes')
    for i,c in enumerate([brick,olive,sea]):
        x=2+11*i
        ell(x,0,x+10,17,c[2])
        box(x+1,1,x+9,3,coffee)
        line(x+1,2,x+9,2,c[4])
        pt(x+1,5,c[5])
        line(x+2,6,x+2,9,c[4])
    beam(0,15,41,15)
    for x in (2,34):post(x,17,23,5)
    keep('tinturaria_potes','Anexo leste • pigmentos em potes de barro vidrado',FURN)


rose=cores('461428 7b1f39 b52a44 e84c52 ff9080 ffd49d')
herb=cores('152924 204935 32703b 66a539 b4cf48 f0ea71')
ice=cores('2e2437 483544 6c666d 8a9aa5 c6d4d0 e8e8d5')

def blade(x,y,u,v,w,colors):
    m=(u+x)//2
    n=(y+v)//2
    poly([(x,y),(m-w,n),(u,v),(m+w,n+1),(x+1,y)],colors[1],colors[0])
    line(x,y,m,n,colors[2])
    line(m,n,u,v,colors[3])
    if w>=2:line(m-1,n,m-1,n+2,colors[4])

def bloom(x,y,p):
    for u,v in ((-2,0),(2,0),(0,-2),(-1,2),(1,2)):
        ell(x+u-1,y+v-1,x+u+1,y+v+1,p[3],p[0])
        pt(x+u-1,y+v,p[4])
    pt(x,y,p[5])
    pt(x,y+1,honey)

def bosques():
    # Em cada local: germinação, altura adulta, dispersão e dormência.
    for regiao,flora in zip(['pomar','vila','moinho','mata','serra','vale','mangue','litoral'],
                            ['bordadura de alho','pervinca da praça','junco da nascente','samambaia de sombra',
                             'urze da pedra','capim de espiga','propágulos do mangue','ipomeia da praia']):
        for est,ciclo in enumerate(['spring','summer','fall','winter']):
            canvas(46,26,regiao+ciclo)
            for x,y,n in [(10,21,8),(24,18,9),(38,22,5)]:
                ell(x-n,y-2,x+n,y+1,(35,22,32,94),None)
                for _ in range(6):
                    pt(x+r.randint(-n,n),y+r.randrange(4),r.choice([olive[2],olive[3],coffee]))
            if regiao=='pomar':
                for x,y,h in [(9,21,11),(22,18,15),(37,22,8)]:
                    for k in [-7,5,1,-4,6]:
                        blade(x,y,x+k,y-r.randrange(4,7)-(4 if est==1 else 0),2,palm if est>1 else herb)
                    if est<3:
                        line(x,y,x+1,y-h,herb[0])
                        if est==0:bloom(x+1,y-h,slate)
                        elif est==1:
                            for i in (-2,0,2):ell(x+i,y-h-2,x+i+2,y-h+1,cream,slate[2])
                        else:ell(x-2,y-h,x+1,y-h+4,palm[3])
                    elif x!=37:line(x-5,y-4,x-2,y-5,ice[5])
            elif regiao=='vila':
                for x,y in [(9,20),(26,17),(37,21)]:
                    for u in [-4,2,0,6]:
                        h=r.randrange(3,9)
                        ell(x+u-3,y-h,x+u+2,y-1,olive[2],olive[0])
                        line(x+u-2,y-h+1,x+u,y-h+3,olive[4])
                    if est==0:bloom(x-1,y-8,rose)
                    if est==1:
                        bloom(x-4,y-7,rose)
                        bloom(x+4,y-9,brick)
                    if est==2:
                        for i in range(3):pt(x-4+i*4,y+2,rose[4])
                        ell(x,y-10,x+2,y-6,brick[2])
                    if est==3:line(x-2,y-7,x+3,y-7,ice[5])
            elif regiao=='moinho':
                for x,y in [(9,22),(14,21),(22,18),(38,22)]:
                    h=(10,15,12,5)[est]+r.randrange(4)
                    for u in [-5,3,-2]:
                        blade(x,y,x+u,y-h+r.randrange(4),1,herb if est<2 else palm)
                    if est in (1,2):
                        line(x,y,x+2,y-h,palm[1])
                        ell(x+1,y-h-3,x+3,y-h+2,brick[2] if est==1 else flax)
                    if est==3:
                        line(x-5,y-1,x+3,y-1,ice[4])
                        line(x-1,y-4,x+2,y-6,ice[5])
            elif regiao=='mata':
                for x,y in [(10,21),(23,18),(37,22)]:
                    for dx in [-8,1,7]:
                        h=r.randrange(6,11)+(0,4,2,-2)[est]
                        p=palm if est==2 and dx<0 else herb
                        line(x,y,x+dx,y-h,p[0])
                        for i in range(2,h,2):
                            xx=x+dx*i//h
                            line(xx-2,y-i-2,xx+2,y-i,p[1])
                            line(xx-2,y-i-3,xx,y-i-2,p[3])
                            pt(xx+2,y-i-1,p[4])
                    if est==0:
                        line(x-2,y,x-2,y-12,olive[0])
                        ell(x-3,y-15,x+1,y-11,olive[4])
                        pt(x-1,y-13,olive[2])
            elif regiao=='serra':
                for x,y,w in [(9,21,7),(20,18,9),(36,22,6)]:
                    poly([(x-w,y),(x-2,y-w),(x+4,y-w+2),(x+w,y),(x+1,y+1)],slate[2],ink)
                    line(x-w+1,y-1,x-2,y-w+1,stone[4])
                    line(x-2,y-w+1,x+4,y-w+3,ice[5] if est==3 else stone[5])
                    for u in [1,5,-4]:
                        v=y-w-r.randint(1,5)
                        line(x,y-2,x+u,v,coffee)
                        for j in range(3):
                            pt(x+u+j%2,v+j*2,olive[4] if est<2 else palm[4])
                        if est==0:ell(x+u-1,v-2,x+u+1,v,rose[3])
                        if est==1:bloom(x+u,v,slate)
                        if est==3:line(x-5,y-3,x+1,y-6,ice[4])
            elif regiao=='vale':
                for x,y in [(8,21),(14,19),(23,17),(34,22),(39,20)]:
                    for j in range(6):
                        u=x+r.randrange(-6,7)
                        v=y-r.randint(4,[11,16,14,7][est])
                        line(x,y,u,v,olive[0] if est<2 else palm[1])
                        line(x+1,y,u+1,v+1,(olive[3],herb[4],palm[4],palm[3])[est])
                        if j%3==0 and est in [1,2]:
                            line(u,v,u+1,v-4,coffee)
                            for k in range(4):pt(u+k%2,v-k,cream if est==2 else flax)
                        if est==3 and j%2:pt(u,v,ice[5])
            elif regiao=='mangue':
                for x,y in [(10,21),(23,18),(37,21)]:
                    for u in [-7,5,0]:
                        line(x,y-6,x+u,y,night)
                        line(x-1,y-6,x+u-1,y-1,rust)
                    v=y-[10,15,12,9][est]
                    line(x,y-4,x+1,v,coffee)
                    for u in range(-5,7,4):
                        ell(x+u-2,v-1,x+u+2,v+4,herb[2])
                        line(x+u-1,v,x+u+1,v+2,herb[4])
                    if est==1:ell(x-2,v-3,x+1,v+1,flax)
                    if est==2:
                        line(x+4,v+4,x+3,y-1,coffee)
                        line(x+5,v+5,x+4,y,olive[4])
                    if est==3:line(x-8,y,x-5,y,sea[4])
            else:
                for x in range(3,43):
                    y=18+(abs(x-22)//5)+int((x%9)<5)
                    pt(x,y,coffee)
                    if (x+est)%5==0:
                        ell(x-2,y-4,x+3,y,herb[2])
                        line(x-1,y-3,x+1,y-1,herb[4])
                for x in [[8,25],[11,21,38],[19],[]][est]:bloom(x,12+abs(x-22)//4,rose)
                if est>=2:
                    ell(32,17,36,22,palm[3])
                    line(33,18,34,20,cream)
            keep(regiao+'_'+ciclo,flora+' • '+['primavera','verão','outono','inverno'][est], 'Maps/'+ciclo+'_outdoorsTileSheet.xnb')

def visitantes():
    # A libélula dobra duas asas por lado. A mariposa fecha e abre os pares em leque.
    for nome in ['libelula','mariposa','nectarinia','andorinha']:
        canvas(88,20,nome)
        for fase in range(4):
            x=fase*22+10
            h=[7,3,-4,1][fase]
            if nome=='libelula':
                for s in [1,-1]:
                    for v in [1,-1]:
                        poly([(x,10),(x+s*9,10-v*2-h//2),(x+s*6,10-v*3-h//2),(x,10)],sea[4],sea[1])
                        pt(x+s*6,10-v*2-h//2,cream)
                line(x,11,x-6,16,night)
                line(x,10,x-6,15,sea[3])
                ell(x-2,8,x+2,12,blue[3])
                pt(x+1,9,sea[5])
            elif nome=='mariposa':
                for s in (1,-1):
                    u=[9,5,2,7][fase]
                    poly([(x,9),(x+s*u,2),(x+s*(u-1),10),(x+s*2,15),(x+s*3,18),(x,12)],olive[4],night)
                    line(x+s,10,x+s*(u-1),6,cream)
                    pt(x+s*(u-1),8,brick[1])
                line(x,6,x,13,night)
            else:
                p=blue if nome=='andorinha' else sea
                if nome=='andorinha':
                    poly([(x-4,10),(x-10,7),(x-7,11),(x-10,14),(x-1,12)],p[2],ink)
                else:
                    poly([(x-4,10),(x-9,17),(x-5,16),(x,12)],sea[2],ink)
                    line(x-7,15,x-4,13,sea[4])
                ell(x-6,7,x+4,14,p[2])
                line(x-3,13,x+1,13,cream)
                ell(x+1,5,x+6,10,p[1])
                pt(x+4,7,cream)
                line(x+6,8,x+10,8,ink)
                if nome=='nectarinia':
                    pt(x+10,9,ink)
                    line(x+2,9,x+3,11,rose[3])
                # A pena extrema cruza o tronco na recuperação e volta
                # dobrada. O olho e o flanco ficam na mesma coordenada.
                if nome=='nectarinia':
                    h=[6,2,-6,0][fase]
                    poly([(x-5,10),(x-6,9-h),(x-2,8-h),(x,11)],p[3],ink)
                    line(x-4,10,x-4,9-h,p[4])
                else:
                    poly([(x-5,11),(x-9,8-h),(x-3,9-h),(x+1,11)],p[3],ink)
                    line(x-4,10,x-7,9-h,p[4])
        keep(nome,'Fauna em voo • '+nome, 'TileSheets/critters.xnb',4)

def retratos():
    pele=cores('62282a 904135 bd6141 e5925a ffbe80 ffdd9e')
    for quem,analogia in [('teo','Willy'),('lucia','Pierre'),('bento','Clint')]:
        for conversa in [False,True]:
            canvas(30,31,quem)
            if quem=='teo':
                poly([(1,30),(4,23),(14,19),(24,22),(28,30)],coffee,ink)
                for x in (4,22):
                    box(x,24,x+3,29,cream)
                    line(x,26,x+3,26,honey)
                ell(4,5,24,23,night)
                ell(7,7,23,24,pele[2])
                ell(9,7,22,22,pele[4],None)
                ell(4,3,23,13,sea[2])
                ell(11,0,16,4,sea[3])
                for i in (6,9,12,15,18):line(i,8,i+2,4,sea[3])
                poly([(3,12),(8,8),(18,7),(24,10),(25,13),(18,11),(11,12),(5,15)],sea[2],ink)
                line(7,11,17,8,sea[4])
                line(17,8,22,10,sea[3])
                line(8,20,10,22,pele[3])
                line(10,24,13,29,flax)
                line(17,29,21,24,flax)
                pt(16,27,cream)
                eyes=(12,19)
            elif quem=='lucia':
                ell(4,0,25,28,coffee)
                ell(17,1,27,12,bark)
                for i in (6,10,14,18):line(i,6,i+4,3,rust)
                poly([(1,30),(4,22),(15,19),(24,22),(28,30)],cream,ink)
                for x in (7,20):box(x,23,x+2,30,olive[2])
                box(9,27,21,30,brick[1])
                line(10,28,19,28,brick[3])
                ell(6,6,22,23,pele[2])
                ell(7,7,20,21,pele[3],None)
                line(9,9,16,7,pele[4])
                poly([(4,15),(5,6),(13,2),(18,3),(15,5),(11,9),(7,11)],bark,ink)
                line(7,7,13,3,rust)
                line(19,5,22,9,night)
                line(23,10,24,18,coffee)
                pt(22,18,flax)
                pt(5,17,flax)
                eyes=(10,17)
            else:
                poly([(0,30),(2,23),(15,17),(26,22),(29,30)],rust,ink)
                for x in (6,20):
                    box(x,22,x+3,30,night)
                    pt(x+1,26,flax)
                ell(5,4,25,25,stone[4])
                box(8,8,22,21,pele[2])
                box(10,8,22,19,pele[3])
                ell(5,10,8,16,pele[3])
                ell(8,17,23,25,stone[3],coffee)
                line(9,20,13,23,stone[5])
                line(18,23,22,21,stone[4])
                ell(4,0,25,10,stone[2])
                line(6,5,11,2,stone[4])
                line(12,2,19,2,stone[3])
                poly([(6,8),(18,5),(27,6),(28,8),(12,10),(7,12)],stone[3],ink)
                line(12,8,22,6,stone[5])
                eyes=(12,20)
            for x in eyes:
                y=14 if quem!='bento' else 13
                line(x-2,y-2,x+1,y-3,coffee)
                if conversa:
                    line(x-1,y,x+1,y,ink)
                    pt(x-2,y+1,ink)
                    line(x-2,y+3,x,y+3,brick[3])
                else:
                    box(x-1,y,x+1,y+2,ink)
                    pt(x-1,y,cream)
                    pt(x,y+2,coffee)
                if quem=='lucia':
                    d.ellipse((x-3,y-2,x+3,y+3),outline=sea[0])
                    pt(x-2,y-1,sea[5])
            x=sum(eyes)//2
            if quem=='lucia':pt(x,y,ink)
            line(x,y+3,x+1,y+4,pele[1])
            line(x-1,y+6,x+2,y+6,coffee)
            if conversa:
                pt(x-2,y+5,coffee)
                pt(x+3,y+5,coffee)
                line(x-1,y+5,x+2,y+5,cream)
            if quem=='bento':
                for side in [-1,1]:
                    line(x,y+4,x+side*4,y+5,cream)
                    line(x+side*3,y+5,x+side*5,y+6,stone[5])
            # Contraluz sob a aba e volume das roupas em vez de uma
            # linha preta contínua entre pescoço, gola e ombro.
            if quem=='teo':
                line(6,24,9,27,palm[3])
                line(19,10,21,11,pele[2])
                line(4,24,8,22,flax)
                line(25,25,27,29,coffee)
            elif quem=='lucia':
                line(5,23,8,22,flax)
                line(22,24,26,29,palm[3])
                line(10,24,13,26,stone[4])
                pt(14,25,sea[2])
                line(19,7,22,10,palm[2])
            else:
                line(3,24,5,23,honey)
                line(24,25,26,29,bark)
                line(13,27,17,27,stone[2])
                line(10,26,14,29,coffee)
            keep('perfil_'+quem+('_sorriso' if conversa else '_dia'),
                 'Amigos • '+quem+(' após a conversa' if conversa else ' antes de conversar'),
                 'Portraits/'+analogia+'.xnb')

def ferramentas():
    for tool in ('enxada','picareta','machado','foice','mao','sementes','regador'):
        canvas(20,20,tool)
        if tool in ('enxada','picareta','machado','foice'):
            for x,c in enumerate([ink,honey,bark,ink]):
                line(1+x,17,12+x,5,c)
            if tool=='enxada':
                poly([(5,5),(7,1),(12,1),(17,7),(12,12),(10,13),(8,11),(12,7)],sea[1],ink)
                line(6,5,8,2,sea[5])
                line(9,3,14,7,sea[3])
                line(10,11,14,7,sea[4])
                line(12,2,15,5,flax)
            if tool=='picareta':
                poly([(2,3),(7,1),(12,2),(17,6),(18,10),(18,15),(15,9),(9,5),(5,4)],stone[3],ink)
                line(6,2,10,2,sea[5])
                line(13,4,16,7,sea[4])
                line(13,2,16,5,flax)
            if tool=='machado':
                poly([(7,4),(10,1),(14,4),(18,5),(18,11),(14,15),(11,15),(11,9)],slate[2],ink)
                line(10,3,16,7,slate[4])
                line(12,14,17,9,cream)
                line(14,14,17,11,sea[4])
            if tool=='foice':
                poly([(3,7),(5,3),(10,1),(15,2),(18,5),(18,10),(16,12),(12,9),(15,8),(14,5),(10,4),(7,5)],sea[3],ink)
                line(6,3,11,2,cream)
                line(13,3,16,5,sea[5])
                line(15,9,17,8,flax)
            line(1,16,4,18,coffee)
            pt(3,16,flax)
        if tool=='regador':
            ell(8,1,16,11,sea[4])
            d.ellipse((10,3,14,9),fill=(0,0,0,0),outline=ink)
            ell(13,8,19,15,sea[3])
            d.ellipse((14,10,17,13),fill=(0,0,0,0),outline=ink)
            box(6,7,16,17,ink)
            box(7,8,15,16,sea[2])
            box(8,9,10,15,sea[3])
            line(7,10,14,10,sea[4])
            poly([(7,12),(1,7),(1,10),(6,16),(8,16)],sea[3],ink)
            line(0,10,3,6,ink)
            line(1,10,4,6,flax)
            pt(9,11,cream)
        if tool=='sementes':
            box(3,2,16,18,ink)
            box(4,3,15,17,palm[3])
            box(5,6,14,15,cream)
            line(5,4,14,4,brick[1])
            ell(7,10,12,14,brick[3])
            ell(6,7,9,10,herb[3])
            line(9,10,13,7,herb[1])
            line(11,9,13,8,herb[4])
            pt(8,11,cream)
        if tool=='mao':
            poly([(8,18),(7,15),(2,10),(2,8),(4,8),(6,10),(5,4),(6,3),(8,4),(8,2),(10,1),(11,3),(13,2),(14,4),(14,6),(16,5),(17,7),(16,13),(14,16),(14,18)],honey,ink)
            for x,y in [(7,5),(10,3),(13,4),(16,7)]:
                line(x,y,x,y+4,cream)
                line(x-1,y,x-1,y+4,bark)
            box(8,10,13,13,flax)
            line(8,16,13,16,coffee)
            line(8,17,13,17,sea[3])
        keep('uso_'+tool,'HUD e mochila • '+tool,'TileSheets/tools.xnb')

def rebanho():
    for ave in (True,False):
        for comeu in (True,False):
            canvas(22,22,'manejo')
            if ave:
                poly([(1,8),(4,9),(7,6),(12,8),(10,15),(5,16)],stone[4],ink)
                ell(4,8,16,18,cream)
                ell(10,4,18,13,cream)
                for x,y in [(10,3),(13,2),(15,3)]:ell(x,y,x+3,y+3,brick[3])
                pt(16,8,ink)
                line(18,9,20,9,coffee)
                pt(18,10,honey)
                ell(15,11,17,14,brick[3])
                ell(5,10,12,15,stone[5],stone[3])
                line(7,17,7,20,ink)
                line(12,18,13,20,ink)
                line(5,14,8,16,palm[3])
                line(6,12,10,12,cream)
                line(4,12,4,14,palm[4])
                line(6,20,9,20,coffee)
                pt(11,20,bark)
                nome='galinha'
            else:
                for s in [-1,1]:
                    x=10+7*s
                    poly([(x,9),(x-s*2,5),(x+s,1),(x+s,6)],cream,ink)
                    ell(x-3,7,x+3,11,rust)
                    pt(x,9,brick[4])
                ell(5,4,16,18,stone[4])
                poly([(7,6),(14,6),(12,9),(10,14)],cream)
                for x in (7,14):box(x,10,x+1,11,ink)
                ell(6,13,15,19,coffee)
                for x in (8,12):line(x,15,x+1,16,stone[4])
                line(6,7,7,6,stone[5])
                line(15,7,15,9,stone[3])
                line(6,12,7,13,palm[1])
                line(8,14,12,14,stone[3])
                pt(4,9,stone[5])
                nome='zebu'
            if comeu:
                ell(13,13,21,21,herb[1])
                line(15,17,17,19,cream)
                line(17,19,20,15,cream)
            else:
                ell(13,16,21,20,bark)
                line(13,16,21,16,ink)
                pt(17,13,flax)
            keep('manejo_'+nome+('_saco' if not comeu else '_ok'),
                 'Ficha de '+nome+' • '+('já comeu' if comeu else 'aguarda ração'),
                 'Animals/'+('White Chicken' if ave else 'Brown Cow')+'.xnb')


def conservas():
    # Fecho móvel da baia. As venezianas embutidas continuam atrás do junco.
    canvas(27,23,'fecho duplo')
    for x in (0,14):
        for y in range(0,21,4):
            box(x,y,x+12,y+3,sea[1])
            line(x+1,y+1,x+11,y+1,sea[3])
            line(x+1,y+2,x+11,y+2,sea[2])
        for y in (3,16):
            line(x+1,y,x+11,y,coffee)
            pt(x+3,y,stone[4])
        post(x+10 if x==0 else x,0,22,3)
    line(10,12,15,12,palm[4])
    keep('secagem_veneziana','Baia sem lote • veneziana de dupla folha e trinco',ROOM)

    # Galeria dos tachos, dois postos e alcova de retirada rebaixada.
    canvas(256,176,'cooperativa de conservas')
    for x,u,b,f in [(16,159,64,159),(160,239,80,143)]:
        box(10 if x==16 else x,b-50,u+6,f+6,night)
        box(x,b-47,u,b-2,'#b77552')
        for y in range(b-45,b-5,5):
            for i in range(x+1+(y%2)*4,u-7,9):
                box(i,y,i+7,y+3,r.choice(cores('c08058 c18059 bb7952 b87451')))
                line(i,y,i+6,y,'#cf9467')
        beam(x-5,b-51,u+5,b-51)
        beam(x,b-5,u,b-5)
        for j in range(b,f,8):
            line(x,j,u,j,stone[2])
            for i in range(x-(j//8%2)*8,u,16):
                lo=max(x,i)
                hi=min(i+15,u)
                box(lo,j+1,hi,j+7,r.choice(cores('a1765c a47a5f 9c725c 9f755d')))
                line(lo,j+1,hi,j+1,'#b68869')
                line(lo,j+1,lo,j+7,'#795049')
                for t in range(2):
                    k=r.randint(lo+1,hi-1)
                    pt(k,j+r.randint(2,6),'#946954')
        beam(x-4,f+1,u+4,f+1)
    for x,b,f in [(10,13,165),(154,13,79),(154,144,165),(239,29,149)]:
        post(x,b,f,7)
    # Soleira dupla e encaixe do corredor, livres de máquinas.
    for y in range(160,176,4):
        box(96,y,127,y+3,bark)
        line(96,y,127,y,palm[4])
        line(96,y+1,127,y+1,palm[2])
    for x in (91,128):post(x,159,175,5)
    clerestory(71,22,4,27,sea)
    # Pratos de cobre, chaleira e potes secos da alcova.
    beam(20,22,62,22)
    for x,y,w in [(26,37,5),(40,39,7),(55,34,5)]:
        line(x,24,x,y,bark)
        ell(x-w,y-w,x+w,y+w,brick[2])
        ell(x-w+1,y-w+1,x+w-2,y+w-2,palm[3],brick[1])
        line(x-w+2,y-2,x-1,y-w+2,flax)
    boards(111,23,150,49,sea,False)
    for x,c in [(113,olive),(126,brick),(137,stone)]:
        ell(x,30,x+10,43,c[2])
        box(x+1,28,x+9,31,coffee)
        line(x+2,29,x+8,29,palm[4])
        line(x+2,33,x+2,38,c[4])
    beam(109,43,152,43)
    for x in [169,214]:post(x,33,76,6)
    for y in [40,57]:
        for n,x in enumerate([177,187,197,206]):
            c=[olive,brick,sea,palm][(n+y)%4]
            box(x,y,x+7,y+11,ink)
            box(x+1,y+1,x+6,y+10,c[2])
            line(x+1,y+2,x+1,y+8,c[4])
            line(x+2,y+6,x+5,y+6,cream)
            line(x,y,x+7,y,honey)
        beam(174,y+12,216,y+12)
    for x,y in [(32,80),(96,80),(176,96)]:
        ell(x-1,y-2,x+48,y+2,'#704e46',None)
        ell(x+4,y-1,x+45,y+1,'#583d3d',None)
        for u in (x,x+42):post(u,y-19,y-1,6)
        boards(x+4,y-14,x+43,y-3,sea,True)
        box(x,y-22,x+47,y-12,coffee)
        for j in (y-21,y-17):
            box(x+1,j,x+46,j+2,palm[3])
            line(x+1,j,x+45,j,palm[4])
        beam(x,y-14,x+47,y-14)
    # Bancada do recibo e balança suspensa no anexo.
    box(183,75,195,82,coffee)
    for i in range(3):line(184,75+2*i,193,75+2*i,cream)
    line(200,79,214,79,ink)
    line(207,78,207,61,coffee)
    line(202,64,212,64,honey)
    ell(200,69,205,72,palm[3])
    ell(210,69,215,72,palm[3])
    keep('conservas_sala','Beneficiamento • balcões, viga interrompida e expedição', 'Maps/townInterior.xnb')

    for tipo in ('preparo','farinha','fuba','achard','queijo_fresco'):
        canvas(42,20,tipo)
        ell(4,14,37,19,coffee,None)
        if tipo=='preparo':
            for x in [5,32]:ell(x,10,x+5,13,stone[2])
            ell(9,6,32,18,brick[2])
            line(12,12,15,15,brick[4])
            ell(7,4,34,10,stone[2])
            line(10,7,30,7,stone[4])
            box(19,2,22,5,ink)
            pt(20,2,cream)
        elif tipo=='farinha':
            for x,y in [(7,0),(18,1)]:
                ell(x,y+3,x+14,y+16,stone[4])
                line(x+3,y+1,x+11,y,coffee)
                line(x+5,y+3,x+10,y+3,rust)
                line(x+2,y+7,x+2,y+12,cream)
                line(x+5,y+7,x+10,y+12,sea[2])
        elif tipo=='fuba':
            basket(4,7,24)
            ell(6,4,27,10,flax,palm[2])
            line(12,5,20,5,cream)
            for x in [25,29]:
                ell(x,6,x+5,17,honey)
                for y in (8,11,14):line(x+1,y,x+2,y,flax)
        elif tipo=='achard':
            for x,y in [(8,1),(20,0)]:
                ell(x,y+3,x+11,y+17,brick[2])
                for j in [6,10,13]:
                    line(x+3,y+j,x+8,y+j-1,brick[4])
                box(x,y+1,x+11,y+4,coffee)
                line(x+1,y+2,x+10,y+2,palm[4])
                line(x+2,y+7,x+2,y+10,cream)
        else:
            ell(6,9,35,18,sea[3])
            ell(9,5,32,15,palm[4])
            ell(9,2,32,10,cream)
            line(19,6,27,8,flax)
            for x in [12,22,26]:pt(x,12,palm[2])
        keep('conservas_'+tipo,'Bancada • '+tipo,'TileSheets/furniture_2.xnb' if tipo=='preparo' else 'Maps/springobjects.xnb')

def publish():
    paths=[ROOT/'MANIFEST.json',Path('godot/data/regua_escala.json'),Path('ledger/arte_local.json')]
    man,reg,led=[json.loads(p.read_text()) for p in paths]
    for name,(pic,note,ref,n) in novos.items():
        short='r92_'+name
        key='sprites/'+short
        path=ROOT/(key+'.png')
        if path.exists():
            assert led['assets'][key]['originais']==[SOURCE]
        pic.save(path)
        a,b,u,v=pic.getbbox()
        size=dict(w=pic.width,h=pic.height,sha256=hashlib.sha256(path.read_bytes()).hexdigest())
        man['assets'][key]=dict(file=str(path),**size,source='Ilha Viva • desenho em pixels por coordenadas (Pillow)',cost=0,status='pendente_em_cena',note=note)
        reg['classes'][short]=dict(w=[u-a]*2,h=[v-b]*2,nota=note)
        reg['ativos'][key]=short
        led['assets'][key]=dict(**size,base=BASE,originais=[SOURCE],geracao=SOURCE+'::'+name,
            fonte_sha256=hashlib.sha256(Path(SOURCE).read_bytes()).hexdigest(),quadros=n,meta_csv=ref)
    for path,obj,indent in zip(paths,[man,reg,led],[1,1,2]):
        path.write_text(json.dumps(obj,ensure_ascii=False,indent=indent)+'\n')
    print('ATELIES',len(novos),'total',len(led['assets']))

if __name__=='__main__':
    facades()
    interiors()
    bosques()
    visitantes()
    ferramentas()
    retratos()
    rebanho()
    conservas()
    publish()
