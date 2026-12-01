import json,sys
sys.path.insert(0,'tools')
import pixellab_client as P
from PIL import Image
ref=P.ART/'_refs'/'coop_init_96.png'
im=Image.open(P.ROOT/'godot/data/galinheiro_exterior.png').convert('RGBA')
c=Image.new('RGBA',(96,96),(0,0,0,0)); c.paste(im,((96-im.width)//2,96-im.height-4),im); c.save(ref)
body={"description":"small wooden chicken coop, weathered plank walls, green shingle roof, dark open doorway on the left wall, rural farm building, naturalistic detailed pixel art, soft outline",
 "image_size":{"width":96,"height":96},"view":"low top-down","outline":"single color outline","shading":"medium shading","detail":"high detail",
 "init_image":P.b64(ref),"init_image_strength":450,"text_guidance_scale":9,"seed":311}
ok,r,e=P.paid("coop_repaired_v1","buildings","pilot",3,"/map-objects",body,note="coop repaired, init from approved footprint")
print(ok,json.dumps(r)[:600])
