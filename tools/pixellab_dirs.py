import json,sys
sys.path.insert(0,'tools')
import pixellab_client as P
FOXC=open('/tmp/claude-0/fox_v3a_id').read().strip()
import os
COWC=json.load(open(P.ART/"cow"/"v3_64"/"manifest.json"))["character_id"]
jobs=[("fox_north_pm_v1",FOXC,"north","walking away from the camera on four legs with alternating steps, seen from behind, body upright on four legs, tail swaying, not sitting","a red fox with a bushy white-tipped tail","standing on all four legs seen from behind","fox","v3a_walk_north"),
("cow_south_pm_v1",COWC,"south","walking toward the camera on four legs with alternating steps, body upright on four legs, head forward and steady, tail swinging behind","a tan Jersey dairy cow with short horns and a pink udder","standing on all four legs facing the camera","cow","v3_walk_south"),
("cow_north_pm_v1",COWC,"north","walking away from the camera on four legs with alternating steps, seen from behind, body upright on four legs, tail swinging","a tan Jersey dairy cow with short horns","standing on all four legs seen from behind","cow","v3_walk_north")]
for aid,ch,d,act,sub,pose,kind,out in jobs:
    body={"character_id":ch,"directions":[d],"mode":"pixminimax","animation_name":out,"action_description":act,"subject_description":sub,"initial_pose":pose,"frame_count":8}
    ok,r,e=P.paid(aid,"fauna","pilot",2,"/characters/animations",body,note=f"{aid} direção ausente")
    if ok: P.save_frames(r["jobs"],[d],P.ART/kind/out)
    print(aid,ok,flush=True)
