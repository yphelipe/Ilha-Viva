import json,sys,io,zipfile,urllib.request,hashlib
sys.path.insert(0,'tools')
import pixellab_client as P
from pathlib import Path
base3={"image_size":{"width":48,"height":48},"view":"low top-down","template_id":"custom","outline":"single color outline","detail":"high detail","no_background":True}
jobs=[("fox_v3a","/create-character-v3",dict(base3,description="red fox in side profile, low slim body with short legs, rust orange fur on back and flanks, cream white throat chest and belly, black socks on the lower legs, large pointed ears with black backs, narrow pointed muzzle with black nose, very bushy tail almost as long as the body with a white tip, naturalistic detailed pixel art, soft dark brown outline",seed=901),2),
("fox_v3b","/create-character-v3",dict(base3,description="wild gray-and-rust fox in side profile, low body, short slender legs, rusty reddish neck and legs, grizzled gray back, white muzzle and throat, black stripe down a bushy dark-tipped tail, tall pointed ears with rust backs, narrow pointed snout, naturalistic detailed pixel art, soft dark brown outline",seed=902),2),
("fox_cat4","/create-character-with-4-directions",{"description":"red fox, low body, short legs, rust orange fur, cream white chest and throat, black socks on legs, large pointed ears, narrow muzzle, very bushy tail with white tip, naturalistic detailed pixel art","image_size":{"width":48,"height":48},"view":"low top-down","template_id":"cat","outline":"single color outline","detail":"high detail","text_guidance_scale":10,"seed":903},2)]
for aid,path,body,est in jobs:
    ok,r,e=P.paid(aid,"fauna","pilot",est,path,body,note=aid+" fox art direction fix")
    if not ok: continue
    cid=r["last_response"]["character_id"]
    req=urllib.request.Request(P.BASE+f"/characters/{cid}/zip",headers={"Authorization":"Bearer proxy"})
    z=zipfile.ZipFile(io.BytesIO(urllib.request.urlopen(req,timeout=120).read()))
    out=P.ART/"fox"/aid; out.mkdir(parents=True,exist_ok=True); man={"character_id":cid,"sha256":{}}
    for n in z.namelist():
        if n.endswith(".png") and "rotations" in n:
            b=z.read(n); (out/Path(n).name).write_bytes(b); man["sha256"][Path(n).name]=hashlib.sha256(b).hexdigest()
    (out/"manifest.json").write_text(json.dumps(man,indent=1)); print(aid,cid,sorted(man["sha256"]))
