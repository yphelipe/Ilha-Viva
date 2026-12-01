import json,sys,base64
sys.path.insert(0,'tools')
import pixellab_client as P
from PIL import Image
CH1="4068e741-4b4a-414d-b708-550d4d29f1f4"
dirs=["east","west","north"]
body={"character_id":CH1,"mode":"template","template_animation_id":"walk-8-frames","animation_name":"walk8","directions":dirs}
ok,r,e=P.paid("cow_walk8_v1","fauna","pilot",5,"/characters/animations",body,note="cow walk-8-frames E/W/N (char v1)")
if ok: P.save_frames(r["jobs"],dirs,P.ART/"cow"/"walk8")
print("walk",ok)
ref=P.ART/'_refs'/'cow_palette_48.png'
body={"description":"brown Jersey dairy cow, quadruped standing on four legs viewed from the front, tan-brown coat with darker patches, pink muzzle, small horns, naturalistic detailed pixel art, soft dark brown outline",
 "image_size":{"width":48,"height":48},"view":"low top-down","template_id":"horse","outline":"single color outline","shading":"medium shading","detail":"high detail",
 "color_image":P.b64(ref),"force_colors":True,"seed":4811}
ok,r,e=P.paid("cow_char_v2","fauna","pilot",5,"/create-character-with-4-directions",body,note="cow v2 retry for clean south view (2nd paid attempt of variant)")
if ok:
    imgs=r['last_response']['images'];dest=P.ART/'cow'/'char_v2';dest.mkdir(parents=True,exist_ok=True)
    for d,v in imgs.items(): (dest/f'{d}.png').write_bytes(base64.b64decode(v['base64']))
print("char2",ok)
