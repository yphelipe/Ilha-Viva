from pathlib import Path
import os,sys,json,hashlib,subprocess,time,re,datetime
OUT=Path('/workspace/scratch/7630c5cc7a67/qa-pf38/remaining-regressions')
SNAP=OUT/'snapshot';RUN=OUT/'runner-temp'
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
now=lambda:datetime.datetime.now(datetime.timezone.utc).isoformat()
first=json.loads((OUT/'execution.json').read_text())
assert first['first_failed_group']=='escala' and len(first['executions'])==4
assert not (OUT/'continuation.json').exists()
groups=[]
for line in (OUT/'tail_original.sh').read_text().splitlines():
    if line.startswith(('timeout ','python3 ','node ')): groups.append([line])
    else: groups[-1].append(line)
skip={
'python3 tools/qa_piso_ruido.py --check':{'reason':'No generated interior floor PNGs; glob would be empty and a zero exit would not verify floors.','missing_examples':['godot/data/interior/*_piso.png'],'source_png_count':0},
'python3 tools/qa_corpo_consistencia.py --check':{'reason':'Generated hero frame and mask PNGs are absent; Python Image.open cannot use Godot imported textures.','missing_examples':['godot/data/hero_anim_masc/ha_masc_walk_south_00.png'],'source_png_count':0},
}
for group in groups:
    command=group[0]
    if 'escala_ativos_tests.gd' in command:
        skip[command]={'reason':'The test measures generated fauna PNGs using Image.load_from_file, and UI source PNG existence controls conditional coverage. Required PNGs are absent; cannot count skipped branches as a pass.','missing_examples':['godot/data/fauna_m15/*/*.png','godot/data/ui_icons/egg.png'],'source_png_count':0}
    if 'interiores_povoado_tests.gd' in command:
        skip[command]={'reason':'Direct FileAccess.file_exists checks for generated interior floor/wall PNGs cannot pass with metadata/imported textures alone.','missing_examples':['godot/data/interior/*_piso.png'],'source_png_count':0}
env=os.environ.copy();env.update(first['environment_overrides'])
manifest={'started_at_utc':now(),'status':'running','authorization':'Root authorized continuing independent groups after confirmed missing-resource failures; keep image gates blocked, do not generate assets or modify sources.','prior_execution':{'path':'execution.json','sha256':sha(OUT/'execution.json'),'retained_failure':'escala, exit 1, 43 assertions; missing source PNGs'},'source_head':first['source_head'],'source_snapshot':str(SNAP),'environment_overrides':first['environment_overrides'],'shell':first['shell'],'executions':[],'blocked':[],'first_unattempted_sequence':5}
def persist(): (OUT/'continuation.json').write_text(json.dumps(manifest,ensure_ascii=False,indent=2)+'\n')
persist()
for idx,group in enumerate(groups,1):
    if idx<=4: continue
    command=group[0]
    log_match=re.search(r'\$RUNNER_TEMP/([^" ]+)\.log',command)
    if log_match: name=log_match.group(1)
    else:
        args=command.split();name=Path(args[1]).stem+'_'+('_'.join(x.strip('-') for x in args[2:]) or 'run');name=re.sub('[^A-Za-z0-9_.-]+','_',name)
    script=OUT/f'{idx:02d}-{name}.sh';script.write_text('\n'.join(group)+'\n')
    if command in skip:
        record={'sequence':idx,'name':name,'status':'blocked_missing_source_pngs_not_passed','command':command,'gate_lines':group[1:],'script':script.name,'script_sha256':sha(script),**skip[command]}
        manifest['blocked'].append(record);persist();print(f'BLOCKED {idx}/{len(groups)} {name}: source PNGs unavailable; not executed or passed',flush=True);continue
    log=OUT/f'{idx:02d}-{name}.stdout.log'
    print(f'START {idx}/{len(groups)} {name}',flush=True)
    begin=time.monotonic()
    with log.open('wb') as f:
        process=subprocess.run(['/bin/bash','--noprofile','--norc','-e','-o','pipefail',str(script)],cwd=SNAP,env=env,stdout=f,stderr=subprocess.STDOUT)
    elapsed=time.monotonic()-begin;txt=log.read_text(errors='replace')
    engine_log=RUN/(name+'.log') if log_match else None
    warnings=[l for l in txt.splitlines() if re.search(r'WARNING:|ERROR:|SCRIPT ERROR|Parse Error|ObjectDB.*leaked|resources still in use|FALHA',l)]
    record={'sequence':idx,'name':name,'command':command,'gate_lines':group[1:],'script':script.name,'script_sha256':sha(script),'exit_code':process.returncode,'elapsed_seconds':round(elapsed,3),'stdout_log':log.name,'stdout_sha256':sha(log),'stdout_bytes':log.stat().st_size,'markers':[l for l in txt.splitlines() if re.match(r'^[A-Z0-9_]+_OK(?:\s|$)',l)],'warnings_or_errors':warnings}
    if engine_log and engine_log.exists(): record['engine_log']={'path':str(engine_log.relative_to(OUT)),'bytes':engine_log.stat().st_size,'sha256':sha(engine_log)}
    manifest['executions'].append(record);persist()
    print(f'END {idx}/{len(groups)} {name} exit={process.returncode} seconds={elapsed:.3f}',flush=True)
    if warnings: print('\n'.join(warnings[:16]),flush=True)
    if process.returncode:
        manifest['status']='stopped_at_failure';manifest['first_failed_group']=name;manifest['first_failed_sequence']=idx
        print(txt[-16000:],flush=True);break
else: manifest['status']='completed_independent_groups_with_image_gates_blocked'
manifest['finished_at_utc']=now()
source_files=json.loads((OUT/'source-files.json').read_text())
manifest['source_snapshot_changes']=[item['path'] for item in source_files if not (SNAP/item['path']).is_file() or sha(SNAP/item['path'])!=item['sha256']]
manifest['groups_executed']=len(manifest['executions']);manifest['groups_blocked']=len(manifest['blocked'])
persist();print('RESULT '+manifest['status'],flush=True)
sys.exit(0 if manifest['status'].startswith('completed_') else 1)
