"""Composicao LOCAL (sem gerar, sem custo) do interior da oficina: o pixflux devolveu moveis/vigas sobre fundo TRANSPARENTE (piso e parede ausentes em 3 tentativas f1/f2/f3,
diagnostico: canvas largo + gabarito com piso uniforme -> o modelo trata o piso como fundo). Preenche SO os pixels transparentes internos com amostras de piso e parede
cortadas do interior do Teo (PixelLab, mesma paleta). Nenhum pixel inventado. python tools/compor_interior.py"""
from PIL import Image
a = Image.open("art_candidatos/povoado/interior_oficina_f1.png").convert("RGBA")
t = Image.open("art_candidatos/povoado/interior_teo_f1.png").convert("RGBA")
piso = t.crop((70, 108, 150, 134))      # tabuas horizontais limpas (sem objetos)
parede = t.crop((114, 6, 128, 40))        # tabuas verticais de parede limpas
W, H = a.size
out = a.copy()
WALL_Y = 60                              # linha da viga/rodape no f1 (y~60)
for y in range(8, H - 12):
    for x in range(8, W - 8):
        if a.getpixel((x, y))[3] < 200:
            if y < WALL_Y:
                out.putpixel((x, y), parede.getpixel(((x - 8) % parede.width, (y - 8) % parede.height)))
            else:
                out.putpixel((x, y), piso.getpixel(((x - 8) % piso.width, (y - WALL_Y) % piso.height)))
out.save("art_candidatos/povoado/interior_oficina_comp.png")
print(out.size)
