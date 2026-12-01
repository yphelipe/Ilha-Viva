"""Bases estáticas do protagonista (M06 rodada 3): masculina e feminina, v3 do zero + esqueleto 'mannequin' (animável depois)."""
import json,sys,io,zipfile,urllib.request,hashlib
sys.path.insert(0,'tools')
import pixellab_client as P
from pathlib import Path
def zipsave(cid,out):
    req=urllib.request.Request(P.BASE+f"/characters/{cid}/zip",headers={"Authorization":"Bearer proxy"})
    z=zipfile.ZipFile(io.BytesIO(urllib.request.urlopen(req,timeout=120).read()))
    out.mkdir(parents=True,exist_ok=True); man={"character_id":cid,"sha256":{}}
    for n in z.namelist():
        if n.endswith(".png") and "rotations" in n:
            b=z.read(n); (out/Path(n).name).write_bytes(b); man["sha256"][Path(n).name]=hashlib.sha256(b).hexdigest()
    (out/"manifest.json").write_text(json.dumps(man,indent=1))
COMMON=("charming 2D farm-game character, about three and a half heads tall, large readable head with clear eyes and simple friendly face, "
        "full torso with visible shoulders, arms and hands, visible legs and boots, rounded readable shapes, clean flat colors with soft shading, strong dark outline, "
        "seen from a high three-quarter top-down angle")
jobs={"base_masc_a":("young farmer man, medium-length tousled brown hair, light skin, blue work jacket open over a cream shirt, brown trousers, brown leather boots, "+COMMON,2101),
      "base_fem_a":("young farmer woman, auburn hair in a thick braid over one shoulder, light tan skin, green work jacket open over a white blouse, long brown skirt, brown leather boots, "+COMMON,2102)}
import os
for aid,(desc,seed) in jobs.items():
    if (P.ART/"hero"/aid/"south.png").exists():
        continue
    body={"description":desc,"image_size":{"width":48,"height":48},"view":"high top-down","template_id":"mannequin","outline":"single color outline","detail":"high detail","seed":seed,"no_background":True}
    ok,r,e=P.paid(aid,"characters","pilot",2,"/create-character-v3",body,note=f"base estática {aid} (v3 do zero + mannequin)")
    if ok:
        cid=r["last_response"]["character_id"]; zipsave(cid,P.ART/"hero"/aid); open(f'/tmp/claude-0/{aid}_id','w').write(cid); print(aid,cid)
    else: print(aid,json.dumps(r)[:300])
