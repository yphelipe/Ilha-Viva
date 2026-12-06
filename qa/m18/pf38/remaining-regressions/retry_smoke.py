from pathlib import Path
import json,hashlib,zipfile,os,subprocess,time,re,datetime
OUT=Path('/workspace/scratch/7630c5cc7a67/qa-pf38/remaining-regressions')
SNAP=OUT/'snapshot';RETRY=OUT/'smoke-with-vau';RETRY.mkdir()
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
now=lambda:datetime.datetime.now(datetime.timezone.utc).isoformat()
apk=Path('/workspace/scratch/7630c5cc7a67/runtime/pf37-3ff8d3c8.apk')
expected='726a03029196ae29cc1131d8625067993ac8d9c27d3855c2df0a83f95281d5da'
assert sha(apk)==expected
resource='assets/design/vau_m18.json'
with zipfile.ZipFile(apk) as z:
    assert resource in z.namelist()
    payload=z.read(resource)
fd=json.loads(payload)
meta_path=SNAP/'godot/design/atlas_m17.json'
meta=json.loads(meta_path.read_text())
# Atlas.meta() reads this exact JSON. Layout._apply_atlas sets regional_water_start
# before appending each element of Atlas.meta().agua; therefore its difference is len(agua).
assert fd['atlas']==meta['hash_camadas'],(fd['atlas'],meta['hash_camadas'])
assert len(fd['deep'])==len(meta['agua']),(len(fd['deep']),len(meta['agua']))
target=SNAP/'godot/design/vau_m18.json'
assert not target.exists()
target.write_bytes(payload)
assert sha(target)==hashlib.sha256(payload).hexdigest()
first=json.loads((OUT/'execution.json').read_text())
continuation=json.loads((OUT/'continuation.json').read_text())
prior=next(x for x in continuation['executions'] if x['name']=='smoke_m06')
script=RETRY/'smoke.sh';script.write_text('\n'.join([prior['command']]+prior['gate_lines'])+'\n')
run=RETRY/'runner-temp';run.mkdir()
env=os.environ.copy();env.update(first['environment_overrides']);env['RUNNER_TEMP']=str(run)
manifest={'started_at_utc':now(),'status':'running','source_head':first['source_head'],
'original_failure':{'exit_code':prior['exit_code'],'elapsed_seconds':prior['elapsed_seconds'],'engine_log':prior['engine_log'],'continuation_sha256':sha(OUT/'continuation.json')},
'resource_reuse':{'apk':str(apk),'apk_bytes':apk.stat().st_size,'apk_sha256':expected,'apk_source_commit':'3ff8d3c8e9f5c9dfe662cb63074be16295a1e719','zip_entry':resource,'target':str(target),'bytes':len(payload),'sha256':sha(target),'only_extracted_resource':True,'no_art_generated':True},
'compatibility':{'atlas_source':'res://design/atlas_m17.json via Atlas.meta()','atlas_file_sha256':sha(meta_path),'resource_atlas':fd['atlas'],'current_atlas_hash_camadas':meta['hash_camadas'],'atlas_equal':True,'deep_count':len(fd['deep']),'expected_deep_count':len(meta['agua']),'deep_count_compatible':True,'shallow_count':len(fd['shallow']),'count_derivation':'layout_m15.gd::_apply_atlas stores start before appending Atlas.meta().agua, hence river_polys.size() - regional_water_start == len(Atlas.meta().agua).','layout_source_sha256':sha(SNAP/'godot/scripts/sim/layout_m15.gd')},
'command':prior['command'],'gate_lines':prior['gate_lines'],'script_sha256':sha(script),'environment_overrides':{**first['environment_overrides'],'RUNNER_TEMP':str(run)}}
def persist(): (RETRY/'execution.json').write_text(json.dumps(manifest,ensure_ascii=False,indent=2)+'\n')
persist();print('COMPATIBLE atlas='+str(fd['atlas'])+' deep='+str(len(fd['deep']))+'; START smoke retry',flush=True)
log=RETRY/'stdout.log';begin=time.monotonic()
with log.open('wb') as f:
    p=subprocess.run(['/bin/bash','--noprofile','--norc','-e','-o','pipefail',str(script)],cwd=SNAP,env=env,stdout=f,stderr=subprocess.STDOUT)
manifest['elapsed_seconds']=round(time.monotonic()-begin,3);manifest['exit_code']=p.returncode
text=log.read_text(errors='replace');engine=run/'smoke_m06.log'
manifest['stdout']={'path':'stdout.log','bytes':log.stat().st_size,'sha256':sha(log)}
manifest['engine_log']={'path':'runner-temp/smoke_m06.log','bytes':engine.stat().st_size,'sha256':sha(engine)}
manifest['markers']=[l for l in text.splitlines() if re.match(r'^[A-Z0-9_]+_OK(?:\s|$)',l)]
manifest['warnings_or_errors']=[l for l in text.splitlines() if re.search(r'WARNING:|ERROR:|SCRIPT ERROR|Parse Error|ObjectDB.*leaked|resources still in use|FALHA',l)]
manifest['status']='passed_workflow_gate' if p.returncode==0 else 'failed_workflow_gate'
manifest['finished_at_utc']=now()
files=json.loads((OUT/'source-files.json').read_text())
manifest['existing_snapshot_files_changed']=[x['path'] for x in files if not (SNAP/x['path']).is_file() or sha(SNAP/x['path'])!=x['sha256']]
manifest['intentional_added_file']='godot/design/vau_m18.json'
persist();print(json.dumps({'status':manifest['status'],'exit':p.returncode,'seconds':manifest['elapsed_seconds'],'markers':manifest['markers'],'diagnostics':manifest['warnings_or_errors']},ensure_ascii=False),flush=True)
if p.returncode: print(text[-16000:],flush=True)
sys.exit(p.returncode)
