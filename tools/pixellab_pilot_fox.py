import json,sys
sys.path.insert(0,'tools')
import pixellab_client as P
CH="a7b96d98-05da-4d1c-acea-c4124f1a40f0"
dirs=["east","west","south","north"]
for aid,tpl,name,est in [("fox_run8_v1","running-8-frames","run8",6),("fox_idle_v1","idle","idle",6)]:
    body={"character_id":CH,"mode":"template","template_animation_id":tpl,"animation_name":name,"directions":dirs}
    ok,r,e=P.paid(aid,"fauna","pilot",est,"/characters/animations",body,note=f"fox {tpl} 4 dirs")
    if ok: P.save_frames(r["jobs"],dirs,P.ART/"fox"/name)
    print(aid,ok)
