import json,sys
sys.path.insert(0,'tools')
import pixellab_client as P
HEN="aa051065-1ac5-48c4-bd00-96f32680f4cd"
dirs=["east","west"]
body={"character_id":HEN,"directions":dirs,"mode":"pixminimax","animation_name":"walk_v2","seed":77,
 "action_description":"steady even walking cycle in place: the two yellow feet take turns lifting and planting flat on the ground line, the planted foot stays still on the ground while the body moves over it, body height constant, head moves forward and back smoothly with each step",
 "subject_description":"a brown laying hen with red comb","initial_pose":"standing on both legs in profile","frame_count":8}
ok,r,e=P.paid("hen_walk_pm_v2","fauna","pilot",3,"/characters/animations",body,note="hen walk pixminimax v2 (2nd attempt) e/w")
if ok: print(P.save_frames(r["jobs"],dirs,P.ART/"hen"/"walk_pm2").keys())
print(ok)
