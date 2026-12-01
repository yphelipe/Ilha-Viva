import json,sys,io,zipfile,urllib.request,hashlib
sys.path.insert(0,'tools')
import pixellab_client as P
from pathlib import Path
src=P.ART/"fox"/"fox_v3a"
body={"description":"red fox with rust orange fur, cream white throat and chest, black socks on the legs, large pointed ears, narrow muzzle, very bushy tail with white tip, naturalistic detailed pixel art","image_size":{"width":48,"height":48},"view":"low top-down","template_id":"cat","outline":"single color outline","detail":"high detail","text_guidance_scale":10,"seed":905,
 "directions":{"south":P.b64(src/"south.png"),"east":P.b64(src/"east.png")}}
aid="foxv3_cat_ref_v1"
ok,r,e=P.paid(aid,"fauna","pilot",3,"/create-character-with-4-directions",body,note="fox cat skeleton with v3a east/south refs")
if ok:
    cid=r["last_response"]["character_id"]
    req=urllib.request.Request(P.BASE+f"/characters/{cid}/zip",headers={"Authorization":"Bearer proxy"})
    z=zipfile.ZipFile(io.BytesIO(urllib.request.urlopen(req,timeout=120).read()))
    out=P.ART/"fox"/"v3a_cat"; out.mkdir(parents=True,exist_ok=True); man={"character_id":cid,"sha256":{}}
    for n in z.namelist():
        if n.endswith(".png") and "rotations" in n:
            b=z.read(n); (out/Path(n).name).write_bytes(b); man["sha256"][Path(n).name]=hashlib.sha256(b).hexdigest()
    (out/"manifest.json").write_text(json.dumps(man,indent=1)); print(cid,sorted(man["sha256"]))
    open('/tmp/claude-0/fox_cat_id','w').write(cid)
else: print(json.dumps(r)[:600])
