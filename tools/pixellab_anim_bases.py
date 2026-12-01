"""Animações das bases aprovadas (M06 rodada 4). Uso: python tools/pixellab_anim_bases.py <masc|fem> <walking-8-frames|running-8-frames|sleep-cycle> <dir[,dir]> <nome_saida>
Cada direção custa 1 geração; passa pelo guarda de orçamento (teto de protagonistas)."""
import json,sys
sys.path.insert(0,'tools')
import pixellab_client as P
sex,tpl,dirs,out=sys.argv[1],sys.argv[2],sys.argv[3].split(','),sys.argv[4]
CH=open(f'/tmp/claude-0/base_{sex}_a_id').read().strip()
aid=f"anim_{sex}_{out}"
body={"character_id":CH,"mode":"template","template_animation_id":tpl,"animation_name":out,"directions":dirs}
ok,r,e=P.paid(aid,"characters","pilot",len(dirs),"/characters/animations",body,note=f"{sex} {tpl} {dirs}")
if ok: P.save_frames(r["jobs"],dirs,P.ART/"hero"/f"{sex}_{out}")
print(aid,ok)
