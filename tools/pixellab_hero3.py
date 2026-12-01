"""Protagonista M06 v2: corpo humanizado (proporções largas pela API; sem esticar sprite)."""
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
desc="adult farmer man, sturdy broad build, short messy brown hair, friendly face, blue work jacket with rolled sleeves over a cream shirt, brown trousers, brown leather boots, naturalistic detailed pixel art, soft dark outline"
base={"description":desc,"image_size":{"width":48,"height":48},"view":"low top-down","template_id":"mannequin","outline":"single color outline","shading":"medium shading","detail":"high detail","text_guidance_scale":9}
variants=[("herov2_a",{"type":"custom","head_size":1.25,"shoulder_width":1.45,"hip_width":1.3,"arms_length":1.0,"legs_length":0.95},1301),
          ("herov2_b",{"type":"preset","name":"heroic"},1302)]
for aid,prop,seed in variants:
    body=dict(base); body["proportions"]=prop; body["seed"]=seed
    ok,r,e=P.paid(aid,"characters","pilot",2,"/create-character-with-4-directions",body,note=f"protagonista v2 {aid}")
    if ok:
        cid=r["last_response"]["character_id"]; zipsave(cid,P.ART/"hero"/aid); open(f'/tmp/claude-0/{aid}_id','w').write(cid); print(aid,cid)
    else: print(aid,json.dumps(r)[:300])
