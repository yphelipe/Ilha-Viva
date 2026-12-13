"""Máscara de volumes para init_image. Sem textura ou uso no jogo."""
from pathlib import Path
import json
from PIL import Image, ImageDraw

raiz=Path(__file__).resolve().parents[1]
cores=json.loads((raiz/'Obsidian/paleta_arquitetura_proposta.json').read_text())['cores']
m=[c['hex'] for c in cores if c['rampa']=='madeira']
guia=Image.new('RGBA',(100,80))
d=ImageDraw.Draw(guia)
d.rectangle((7,31,92,73),fill=m[1])
d.rectangle((6,71,93,76),fill=m[2])
for x in (7,87):
    d.rectangle((x,34,x+5,76),fill=m[-2],outline=m[0])
    d.line((x+2,49, x+15 if x<50 else x-10,36),fill=m[3],width=3)
d.rectangle((21,59,78,72),fill=m[3],outline=m[0])
d.rectangle((19,56,80,60),fill=m[-2],outline=m[0])
d.polygon([(8,4),(91,4),(98,34),(1,34)],fill=m[3],outline=m[0])
d.rectangle((2,34,97,39),fill=m[1],outline=m[0])
d.rectangle((7,3,92,6),fill=m[-2],outline=m[0])
guia.save(raiz/'tools/guias/redes_mm48.png')
