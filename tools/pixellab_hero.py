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
body={"description":"young farmer man, short messy brown hair, friendly face, blue work jacket with rolled sleeves over a cream shirt, dark brown trousers, brown leather boots, naturalistic detailed pixel art, soft dark outline","image_size":{"width":48,"height":48},"view":"low top-down","template_id":"mannequin","outline":"single color outline","shading":"medium shading","detail":"high detail","text_guidance_scale":9,"seed":1201}
ok,r,e=P.paid("hero_char_v1","characters","pilot",3,"/create-character-with-4-directions",body,note="protagonist PixelLab mannequin 48")
print(ok,json.dumps(r)[:300] if not ok else "")
if ok:
    cid=r["last_response"]["character_id"]; zipsave(cid,P.ART/"hero"/"char_v1"); open('/tmp/claude-0/hero_id','w').write(cid); print(cid)
