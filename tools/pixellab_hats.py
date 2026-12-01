"""Chapéus por edição das próprias bases aprovadas (1 geração por vista; oeste espelha o leste). A camada do chapéu é extraída
por diferença com a base original, então a perspectiva e o encaixe na cabeça vêm do mesmo quadro. Uso: python tools/pixellab_hats.py <id> "<descrição>" <vistas,separadas>"""
import json,sys,base64,hashlib
sys.path.insert(0,'tools')
import pixellab_client as P
from PIL import Image
hid,desc,views=sys.argv[1],sys.argv[2],sys.argv[3].split(',')
src=P.ART/"hero"/"base_masc_a"
out=P.ART/(sys.argv[4] if len(sys.argv)>4 else "hats")/hid; out.mkdir(parents=True,exist_ok=True)
for v in views:
    if (out/f"{v}.png").exists(): continue
    body={"image":P.b64(src/f"{v}.png"),"description":desc,"no_background":True,"seed":3100}
    ok,r,e=P.paid(f"hat_{hid}_{v}_r2","characters","pilot",1,"/edit-image-pixen",body,note=f"chapeu {hid} vista {v} (edição da base masculina)")
    if not ok: print("falhou",v,json.dumps(r)[:200]); continue
    lr=r.get("last_response") or {}
    img=lr.get("image") or (lr.get("images") or [None])[0]
    if isinstance(img,dict): img=img.get("base64")
    raw=base64.b64decode(img); (out/f"{v}.png").write_bytes(raw); print(v,hashlib.sha256(raw).hexdigest(),Image.open(out/f"{v}.png").size)
