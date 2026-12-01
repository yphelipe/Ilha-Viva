import json,sys
sys.path.insert(0,'tools')
import pixellab_client as P
CH1="4068e741-4b4a-414d-b708-550d4d29f1f4"
jobs=[("cow_walk8_south_v1","walk-8-frames","walk8",["south"],2),("cow_idle_v1","idle","idle",["east","west","north"],4)]
for aid,tpl,name,dirs,est in jobs:
    body={"character_id":CH1,"mode":"template","template_animation_id":tpl,"animation_name":name,"directions":dirs}
    ok,r,e=P.paid(aid,"fauna","pilot",est,"/characters/animations",body,note=f"cow {tpl} {dirs}")
    if ok: P.save_frames(r["jobs"],dirs,P.ART/"cow"/name)
    print(aid,ok)
