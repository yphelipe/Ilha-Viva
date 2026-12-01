"""Fox at scene scale: v3 char (skeleton-less, 32px) -> cat-skeleton char with its own east/south refs -> template animations."""
import json,sys,io,zipfile,urllib.request,hashlib
sys.path.insert(0,'tools')
import pixellab_client as P
from pathlib import Path
SZ={"width":32,"height":32}
desc="red fox in side profile, low slim body with short legs, rust orange fur on back and flanks, cream white throat chest and belly, black socks on the lower legs, large pointed ears with black backs, narrow pointed muzzle with black nose, very bushy tail almost as long as the body with a white tip, naturalistic detailed pixel art, soft dark brown outline"
def zipsave(cid,out):
    req=urllib.request.Request(P.BASE+f"/characters/{cid}/zip",headers={"Authorization":"Bearer proxy"})
    z=zipfile.ZipFile(io.BytesIO(urllib.request.urlopen(req,timeout=120).read()))
    out.mkdir(parents=True,exist_ok=True); man={"character_id":cid,"sha256":{}}
    for n in z.namelist():
        if n.endswith(".png") and "rotations" in n:
            b=z.read(n); (out/Path(n).name).write_bytes(b); man["sha256"][Path(n).name]=hashlib.sha256(b).hexdigest()
    (out/"manifest.json").write_text(json.dumps(man,indent=1))
ok,r,e=P.paid("foxs_v3_char_v1","fauna","pilot",3,"/create-character-v3",{"description":desc,"image_size":SZ,"view":"low top-down","template_id":"custom","outline":"single color outline","detail":"high detail","seed":901,"no_background":True},note="fox 32px v3")
assert ok
cid=r["last_response"]["character_id"]; zipsave(cid,P.ART/"fox"/"s32_v3")
src=P.ART/"fox"/"s32_v3"
body={"description":"red fox with rust orange fur, cream white throat and chest, black socks on the legs, large pointed ears, narrow muzzle, very bushy tail with white tip, naturalistic detailed pixel art","image_size":SZ,"view":"low top-down","template_id":"cat","outline":"single color outline","detail":"high detail","text_guidance_scale":10,"seed":905,
 "directions":{"south":P.b64(src/"south.png"),"east":P.b64(src/"east.png")}}
ok,r,e=P.paid("foxs_cat_ref_v1","fauna","pilot",3,"/create-character-with-4-directions",body,note="fox 32 cat skeleton with refs")
assert ok
cid=r["last_response"]["character_id"]; zipsave(cid,P.ART/"fox"/"s32_cat"); open('/tmp/claude-0/fox_s32_id','w').write(cid)
jobs=[("foxs_walk8_v1",{"mode":"template","template_animation_id":"walk-8-frames","animation_name":"walk8"},["east"],"s32_walk8"),
("foxs_run8_v1",{"mode":"template","template_animation_id":"running-8-frames","animation_name":"run8"},["east"],"s32_run8"),
("foxs_idle_v1",{"mode":"template","template_animation_id":"idle","animation_name":"idle"},["east"],"s32_idle"),
("foxs_walk_south_v1",{"mode":"pixminimax","animation_name":"walk_south","action_description":"walking toward the camera on four legs with alternating steps, body upright on four legs, head forward, tail swaying behind, not sitting","subject_description":"a red fox with a bushy white-tipped tail","initial_pose":"standing on all four legs facing the camera","frame_count":8},["south"],"s32_walk_south")]
for aid,extra,dirs,out in jobs:
    body={"character_id":cid,"directions":dirs}; body.update(extra)
    ok,r,e=P.paid(aid,"fauna","pilot",2,"/characters/animations",body,note=f"{aid}")
    if ok: P.save_frames(r["jobs"],dirs,P.ART/"fox"/out)
    print(aid,ok,flush=True)
