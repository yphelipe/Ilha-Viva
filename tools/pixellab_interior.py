import json,sys,base64,hashlib
sys.path.insert(0,'tools')
import pixellab_client as P
from PIL import Image
common={"view":"low top-down","outline":"single color outline","shading":"medium shading","detail":"high detail","text_guidance_scale":9}
jobs=[("table_v1","table","rustic wooden dining table with two simple wooden chairs, a cloth runner and a clay jug, farmhouse furniture, naturalistic detailed pixel art",(64,52),403),
("chest_v1","chest","sturdy wooden storage chest with iron bands and a lock, farmhouse furniture, naturalistic detailed pixel art",(40,36),404),
("stove_v1","stove","small cast-iron wood stove with a chimney pipe and a pot on top, farmhouse kitchen furniture, naturalistic detailed pixel art",(44,56),405)]
out=P.ART/"furniture"
for aid,name,desc,(w,h),seed in jobs:
    if (out/(name+"_v1.png")).exists(): continue
    body=dict(common); body.update({"description":desc,"image_size":{"width":w,"height":h},"seed":seed})
    ok,r,e=P.paid(aid,"furniture_objects","pilot",1,"/map-objects",body,note=name+" interior casa")
    if ok:
        raw=base64.b64decode(r['last_response']['image']); (out/(name+"_v1.png")).write_bytes(raw); print(name,hashlib.sha256(raw).hexdigest(),flush=True)
ims=[Image.open(out/f).convert("RGBA") for f in ["bed_v1.png","table_v1.png","chest_v1.png","stove_v1.png"] if (out/f).exists()]
S='/tmp/claude-0/-home-user-Ilha-Viva/e5f45e70-edb5-5f47-9b28-3240360bab94/scratchpad/'
s=Image.new('RGBA',(sum(i.width*5+10 for i in ims),max(i.height for i in ims)*5),(150,120,90,255)); x=0
for i in ims: s.alpha_composite(i.resize((i.width*5,i.height*5),Image.NEAREST),(x,0)); x+=i.width*5+10
s.save(S+'interior_furn.png')
