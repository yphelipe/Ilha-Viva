import json,sys
sys.path.insert(0,'tools')
import pixellab_client as P
CH=open('/tmp/claude-0/fox_cat_id').read().strip()
dirs=["east","west"]
body={"character_id":CH,"mode":"template","template_animation_id":"walk-8-frames","animation_name":"walk8","directions":dirs}
ok,r,e=P.paid("foxv3_walk8_tpl_v1","fauna","pilot",3,"/characters/animations",body,note="fox v3a cat skeleton walk8 e/w")
if ok: print(P.save_frames(r["jobs"],dirs,P.ART/"fox"/"v3a_cat_walk8").keys())
print(ok)
