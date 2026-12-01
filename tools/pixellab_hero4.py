import json,sys
sys.path.insert(0,'tools')
import pixellab_client as P
CH=open('/tmp/claude-0/herov2_a_id').read().strip()
dirs=["east","south","north"]
for aid,tpl,name in [("herov2_walk8_v1","walking-8-frames","v2_walk8"),("herov2_run8_v1","running-8-frames","v2_run8")]:
    body={"character_id":CH,"mode":"template","template_animation_id":tpl,"animation_name":name,"directions":dirs}
    ok,r,e=P.paid(aid,"characters","pilot",4,"/characters/animations",body,note=f"protagonista v2 {tpl} e/s/n")
    if ok: P.save_frames(r["jobs"],dirs,P.ART/"hero"/name)
    print(aid,ok,flush=True)
    if not ok: break
