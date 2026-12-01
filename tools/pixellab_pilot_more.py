import json,sys
sys.path.insert(0,'tools')
import pixellab_client as P
CH1="4068e741-4b4a-414d-b708-550d4d29f1f4"
FOX="a7b96d98-05da-4d1c-acea-c4124f1a40f0"
jobs=[("cow_eating_v1",CH1,{"mode":"template","template_animation_id":"eating","animation_name":"eating"},["east","west"],4,"eating"),
      ("cow_restidle_v1",CH1,{"mode":"template","template_animation_id":"rest-idle","animation_name":"rest_idle"},["east","west","north"],5,"rest_idle"),
      ("cow_sleep_v1",CH1,{"mode":"template","template_animation_id":"sleep-cycle","animation_name":"sleep_cycle"},["east","west"],4,"sleep_cycle"),
      ("fox_south_walk_pm_v1",FOX,{"mode":"pixminimax","animation_name":"walk_south_pm","action_description":"walking toward the camera on all four legs with alternating steps, body upright standing on four legs, not sitting","subject_description":"a gray fox with rust legs and white chest","initial_pose":"standing on all four legs facing the camera","frame_count":8},["south"],6,"walk_south_pm")]
for aid,ch,extra,dirs,est,name in jobs:
    body={"character_id":ch,"directions":dirs}
    body.update(extra)
    ok,r,e=P.paid(aid,"fauna","pilot",est,"/characters/animations",body,note=f"{aid} {dirs}")
    if ok:
        sub=("cow" if ch==CH1 else "fox")
        P.save_frames(r["jobs"],dirs,P.ART/sub/name)
    print(aid,ok,flush=True)
