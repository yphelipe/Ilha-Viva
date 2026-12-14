"""Costa e alto da mata. Aplicar só depois dos lotes da rua dos ofícios."""
from mundo_mm24 import compilar

# Em maré cheia as tábuas ficam acima do canal. As duas curvas têm
# patamares secos. A rota nunca recolhe vizinhos já pisáveis no save.
ILHAS = {56:[(7,10),(13,15)],57:[(6,10),(12,15)],58:[(7,9),(13,14)],
         61:[(4,8)],62:[(3,9)],63:[(4,8)],64:[(6,7)]}
PONTES = {55:[(17,18)],56:[(16,18)],57:[(11,11),(16,18)],
          59:[(7,8)],60:[(7,8)]}
MANGUE = {"mangue":[14,57],"salina":[6,61]}


def trocar(d, trechos, antes, depois):
    for y, faixas in trechos.items():
        r=list(d['rows'][y])
        for a,b in faixas:
            for x in range(a,b+1):
                assert r[x]==antes,(x,y,r[x])
                r[x]=depois
        d["rows"][y]=''.join(r)


def montar(d):
    trocar(d, ILHAS, 'w','g')
    trocar(d, PONTES, 'w','p')
    d['mundo']=compilar(d)


def desfazer(d):
    trocar(d, PONTES, 'p','w')
    trocar(d, ILHAS, 'g','w')
    d['mundo']=compilar(d)
