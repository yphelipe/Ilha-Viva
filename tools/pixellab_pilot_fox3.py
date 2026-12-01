import json,sys
sys.path.insert(0,'tools')
import pixellab_client as P
CH=open('/tmp/claude-0/fox_v3a_id').read().strip()
dirs=["east","west"]
body={"character_id":CH,"directions":dirs,"mode":"pixminimax","animation_name":"walk","seed":11,
 "action_description":"walking forward on four legs with alternating steps, diagonal legs moving together, each paw lifts and then plants flat on the ground, body low and level, head forward and steady, bushy tail trailing and swaying slightly",
 "subject_description":"a red fox with a bushy white-tipped tail","initial_pose":"standing on all four legs in profile","frame_count":8}
ok,r,e=P.paid("foxv3_walk_ew_v1","fauna","pilot",3,"/characters/animations",body,note="fox v3a walk e/w pixminimax")
if ok: print(P.save_frames(r["jobs"],dirs,P.ART/"fox"/"v3a_walk").keys())
print(ok)
