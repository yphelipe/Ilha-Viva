import json,sys
sys.path.insert(0,'tools')
import pixellab_client as P
CH=open('/tmp/claude-0/fox_cat_id').read().strip()
jobs=[("foxv3_run8_tpl_v1",{"mode":"template","template_animation_id":"running-8-frames","animation_name":"run8"},["east"],"v3a_cat_run8",2),
("foxv3_walk8_north_v1",{"mode":"template","template_animation_id":"walk-8-frames","animation_name":"walk8n"},["north"],"v3a_cat_walk8n",2),
("foxv3_idle_tpl_v1",{"mode":"template","template_animation_id":"idle","animation_name":"idle"},["east"],"v3a_cat_idle",2),
("foxv3_walk_south_pm_v1",{"mode":"pixminimax","animation_name":"walk_south","action_description":"walking toward the camera on four legs with alternating steps, body upright on four legs, head forward, tail swaying behind, not sitting","subject_description":"a red fox with a bushy white-tipped tail","initial_pose":"standing on all four legs facing the camera","frame_count":8},["south"],"v3a_cat_walk_south",2)]
for aid,extra,dirs,out,est in jobs:
    body={"character_id":CH,"directions":dirs}; body.update(extra)
    ok,r,e=P.paid(aid,"fauna","pilot",est,"/characters/animations",body,note=f"{aid} {dirs}")
    if ok: P.save_frames(r["jobs"],dirs,P.ART/"fox"/out)
    print(aid,ok,flush=True)
