import json,sys
sys.path.insert(0,'tools')
import pixellab_client as P
HEN="aa051065-1ac5-48c4-bd00-96f32680f4cd"
dirs=["east","west"]
body={"character_id":HEN,"directions":dirs,"mode":"pixminimax","animation_name":"walk",
 "action_description":"walking forward with alternating steps of its two yellow legs, head bobbing slightly, body level, standing upright on both feet",
 "subject_description":"a brown laying hen with red comb","initial_pose":"standing on both legs in profile","frame_count":8}
ok,r,e=P.paid("hen_walk_pm_v1","fauna","pilot",3,"/characters/animations",body,note="hen walk pixminimax e/w")
if ok: print(P.save_frames(r["jobs"],dirs,P.ART/"hen"/"walk_pm").keys())
print(ok)
