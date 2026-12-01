import json,sys
sys.path.insert(0,'tools')
import pixellab_client as P
CH=open('/tmp/claude-0/hero_id').read().strip()
dirs=["east","west","south","north"]
for aid,tpl,name in [("hero_walk8_v1","walking-8-frames","walk8"),("hero_run8_v1","running-8-frames","run8")]:
    body={"character_id":CH,"mode":"template","template_animation_id":tpl,"animation_name":name,"directions":dirs}
    ok,r,e=P.paid(aid,"characters","pilot",5,"/characters/animations",body,note=f"hero {tpl} 4 dirs")
    if ok: P.save_frames(r["jobs"],dirs,P.ART/"hero"/name)
    print(aid,ok,flush=True)
    if not ok: break
