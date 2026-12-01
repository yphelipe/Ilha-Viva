import json,sys,base64,hashlib
sys.path.insert(0,'tools')
import pixellab_client as P
from PIL import Image
ref=P.ART/'_refs'/'coop_init_96.png'
base={"image_size":{"width":96,"height":96},"view":"low top-down","outline":"single color outline","shading":"medium shading","detail":"high detail","init_image":P.b64(ref)}
jobs=[("coop_repaired_v2","repaired_v2",dict(description="small wooden chicken coop freshly repaired, clean tan plank walls with visible grain and nails, new green shingle roof, sturdy dark doorway on the left wall, rural farm building, naturalistic detailed pixel art",init_image_strength=200,text_guidance_scale=9,seed=312)),
("coop_degraded_v1","degraded_v1",dict(description="small abandoned wooden chicken coop in ruin, gray rotten weathered planks with gaps and missing boards, roof half collapsed with holes and moss, sagging broken doorway on the left wall, overgrown rural farm building, naturalistic detailed pixel art",init_image_strength=330,text_guidance_scale=10,seed=313))]
for aid,name,extra in jobs:
    body=dict(base); body.update(extra)
    ok,r,e=P.paid(aid,"buildings","pilot",2,"/map-objects",body,note=name)
    if ok:
        raw=base64.b64decode(r['last_response']['image']); (P.ART/'coop'/(name+'.png')).write_bytes(raw); print(name,hashlib.sha256(raw).hexdigest())
S='/tmp/claude-0/-home-user-Ilha-Viva/e5f45e70-edb5-5f47-9b28-3240360bab94/scratchpad/'
ims=[Image.open(P.ART/'_refs/coop_init_96.png')]+[Image.open(P.ART/'coop'/n).convert('RGBA') for n in ['repaired_v2.png','degraded_v1.png'] if (P.ART/'coop'/n).exists()]
s=Image.new('RGBA',(96*3*len(ims)+20,96*3),(90,120,70,255))
for i,im in enumerate(ims): s.alpha_composite(im.convert('RGBA').resize((288,288),Image.NEAREST),(i*298,0))
s.save(S+'coop2.png')
