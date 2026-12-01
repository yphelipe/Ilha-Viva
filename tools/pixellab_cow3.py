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
SZ={"width":64,"height":64}
desc="realistic Jersey dairy cow in side profile, tan fawn brown coat with soft lighter muzzle and belly, pink udder, short dark horns, big ears, sturdy rectangular body, four straight legs with dark hooves, tail with dark tuft, naturalistic detailed pixel art, soft dark brown outline"
ok,r,e=P.paid("cow3_v3_char_v1","fauna","pilot",3,"/create-character-v3",{"description":desc,"image_size":SZ,"view":"low top-down","template_id":"custom","outline":"single color outline","detail":"high detail","seed":771,"no_background":True},note="vaca v3 64px")
assert ok
cid=r["last_response"]["character_id"]; zipsave(cid,P.ART/"cow"/"v3_64")
src=P.ART/"cow"/"v3_64"
body={"description":"Jersey dairy cow, tan fawn brown coat, pink udder, short horns, sturdy body, four legs with dark hooves, naturalistic detailed pixel art","image_size":SZ,"view":"low top-down","template_id":"horse","outline":"single color outline","detail":"high detail","text_guidance_scale":10,"seed":772,
 "directions":{"south":P.b64(src/"south.png"),"east":P.b64(src/"east.png")}}
ok,r,e=P.paid("cow3_horse_ref_v1","fauna","pilot",3,"/create-character-with-4-directions",body,note="vaca esqueleto de cavalo com referências")
assert ok
cid=r["last_response"]["character_id"]; zipsave(cid,P.ART/"cow"/"v3_horse"); open('/tmp/claude-0/cow3_id','w').write(cid)
body={"character_id":cid,"directions":["east"],"mode":"template","template_animation_id":"walk-8-frames","animation_name":"walk8"}
ok,r,e=P.paid("cow3_walk8_v1","fauna","pilot",2,"/characters/animations",body,note="vaca walk E")
if ok: P.save_frames(r["jobs"],["east"],P.ART/"cow"/"v3_walk8")
print("done",ok)
