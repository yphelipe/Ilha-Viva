import json,sys,base64,hashlib
sys.path.insert(0,'tools')
import pixellab_client as P
from PIL import Image
out=P.ART/"tecidos"; out.mkdir(exist_ok=True)
jobs=[("xadrez","red and black buffalo plaid flannel shirt fabric, flat top-down texture swatch filling the whole image, regular check pattern, pixel art",{"width":32,"height":32}),
      ("jeans","blue denim jeans fabric, flat top-down texture swatch filling the whole image, fine weave with a slightly faded streak, pixel art",{"width":32,"height":32})]
for name,desc,size in jobs:
    if (out/f"{name}.png").exists(): continue
    body={"description":desc,"image_size":size,"detail":"medium detail","seed":3200}
    ok,r,e=P.paid(f"tecido_{name}_v2" if name=="xadrez" else f"tecido_{name}","characters","pilot",1,"/create-image-pixen",body,note=f"tecido {name} para máscara de roupa")
    if ok:
        (out/f"{name}_resposta.json").write_text(json.dumps(r)[:200000])     # grava a resposta bruta ANTES de interpretar
        def acha(o):
            if isinstance(o,dict):
                for k,v in o.items():
                    if k in ("base64","image") and isinstance(v,str) and len(v)>200: return v
                    x=acha(v)
                    if x: return x
            if isinstance(o,list):
                for v in o:
                    x=acha(v)
                    if x: return x
            return None
        img=acha(r)
        raw=base64.b64decode(img); (out/f"{name}.png").write_bytes(raw); print(name,hashlib.sha256(raw).hexdigest(),Image.open(out/f"{name}.png").size)
    else: print(name,json.dumps(r)[:200])
S='/tmp/claude-0/-home-user-Ilha-Viva/e5f45e70-edb5-5f47-9b28-3240360bab94/scratchpad/'
ims=[Image.open(out/f"{n}.png").convert("RGBA") for n in ("xadrez","jeans") if (out/f"{n}.png").exists()]
s=Image.new("RGBA",(sum(i.width*8+10 for i in ims),ims[0].height*8),(90,90,90,255)); x=0
for i in ims: s.alpha_composite(i.resize((i.width*8,i.height*8),Image.NEAREST),(x,0)); x+=i.width*8+10
s.save(S+"tecidos.png")
