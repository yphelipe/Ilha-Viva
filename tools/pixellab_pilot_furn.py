import json,sys,base64,hashlib
sys.path.insert(0,'tools')
import pixellab_client as P
from PIL import Image
common={"view":"low top-down","outline":"single color outline","shading":"medium shading","detail":"high detail","text_guidance_scale":9}
jobs=[("bed_v1","bed","simple rustic wooden single bed with a straw mattress, white pillow and a folded green wool blanket, farmhouse furniture, naturalistic detailed pixel art",(56,48),401),
("nest_v1","nest","wooden nesting box for hens filled with straw, with two brown eggs, farm coop furniture, naturalistic detailed pixel art",(40,32),402),
("trough_v1","trough","long wooden feeding trough for chickens with grain inside, farm furniture, naturalistic detailed pixel art",(48,32),403)]
out=P.ART/"furniture"; out.mkdir(exist_ok=True)
ims=[]
for aid,name,desc,(w,h),seed in jobs:
    body=dict(common); body.update({"description":desc,"image_size":{"width":w,"height":h},"seed":seed})
    ok,r,e=P.paid(aid,"furniture_objects","pilot",2,"/map-objects",body,note=name)
    if ok:
        raw=base64.b64decode(r['last_response']['image']); (out/(name+"_v1.png")).write_bytes(raw); print(name,hashlib.sha256(raw).hexdigest(),flush=True); ims.append(Image.open(out/(name+"_v1.png")).convert("RGBA"))
S='/tmp/claude-0/-home-user-Ilha-Viva/e5f45e70-edb5-5f47-9b28-3240360bab94/scratchpad/'
s=Image.new('RGBA',(sum(i.width*5+10 for i in ims),max(i.height for i in ims)*5),(110,90,70,255)); x=0
for i in ims: s.alpha_composite(i.resize((i.width*5,i.height*5),Image.NEAREST),(x,0)); x+=i.width*5+10
s.save(S+'furn1.png')
