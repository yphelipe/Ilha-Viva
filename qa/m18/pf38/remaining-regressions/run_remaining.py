from pathlib import Path
import os,sys,json,hashlib,shutil,subprocess,time,re,datetime
ROOT=Path('/workspace/scratch/7630c5cc7a67')
REPO=ROOT/'ilha-viva'
OUT=ROOT/'qa-pf38/remaining-regressions'
SNAP=OUT/'snapshot'
RUN=OUT/'runner-temp'
GODOT=ROOT/'runtime/Godot_v4.6.3-stable_linux.x86_64'
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
now=lambda:datetime.datetime.now(datetime.timezone.utc).isoformat()
OUT.mkdir(exist_ok=True,parents=True)
assert not SNAP.exists(), 'Do not reuse or overwrite an earlier execution snapshot'
SNAP.mkdir()
for folder in ('godot','tools','runtime'):
    shutil.copytree(REPO/folder,SNAP/folder,ignore=shutil.ignore_patterns('__pycache__','build'))
for f in ('GODOT_VERSION','requirements.txt'):
    shutil.copy2(REPO/f,SNAP/f)
RUN.mkdir()
workflow=REPO/'.github/workflows/godot-native.yml'
lines=workflow.read_text().splitlines()
start=next(i for i,l in enumerate(lines) if 'timeout 600' in l and 'pesca_tests.gd' in l)
end=next(i for i in range(start,len(lines)) if lines[i].startswith('      - name:'))
tail=[l[10:] for l in lines[start:end] if l.strip()]
(OUT/'tail_original.sh').write_text('\n'.join(tail)+'\n')
groups=[]
for line in tail:
    if line.startswith(('timeout ','python3 ','node ')):
        groups.append([line])
    else:
        assert groups
        groups[-1].append(line)
assert len(groups)>30
source_files=[]
for folder in ('godot','tools','runtime'):
    for p in sorted((SNAP/folder).rglob('*')):
        if p.is_file() and '.godot' not in p.parts and '__pycache__' not in p.parts:
            source_files.append({'path':str(p.relative_to(SNAP)),'bytes':p.stat().st_size,'sha256':sha(p)})
(OUT/'source-files.json').write_text(json.dumps(source_files,indent=2)+'\n')
env=os.environ.copy()
env.update({'GODOT':str(GODOT),'RUNNER_TEMP':str(RUN),'XDG_DATA_HOME':str(OUT/'xdg-data'),'XDG_CONFIG_HOME':str(OUT/'xdg-config'),'XDG_CACHE_HOME':str(OUT/'xdg-cache'),'GODOT_SILENCE_ROOT_WARNING':'1'})
manifest={'started_at_utc':now(),'status':'running','source_head':subprocess.check_output(['git','rev-parse','HEAD'],cwd=REPO,text=True).strip(),
'workflow':{'path':str(workflow),'sha256':sha(workflow),'first_line':start+1,'last_line':end,'tail_sha256':sha(OUT/'tail_original.sh')},
'source_snapshot':str(SNAP),'source_files_manifest':{'path':'source-files.json','sha256':sha(OUT/'source-files.json'),'count':len(source_files)},
'godot':{'path':str(GODOT),'sha256':sha(GODOT),'version':subprocess.check_output([str(GODOT),'--version'],text=True).strip()},
'environment_overrides':{k:env[k] for k in ('GODOT','RUNNER_TEMP','XDG_DATA_HOME','XDG_CONFIG_HOME','XDG_CACHE_HOME','GODOT_SILENCE_ROOT_WARNING')},
'shell':['/bin/bash','--noprofile','--norc','-e','-o','pipefail'],
'limits':['Local snapshot with existing imported resources; no clean editor import or asset generation repeated.','Generated PNG source files are absent in interior and hero animation directories; their later Python audits cannot establish complete coverage from this local fixture.','Earlier CI gates through progress_tests are not rerun.'],
'groups_total':len(groups),'executions':[]}
def persist():
    (OUT/'execution.json').write_text(json.dumps(manifest,ensure_ascii=False,indent=2)+'\n')
persist()
for idx,group in enumerate(groups,1):
    command=group[0]
    log_match=re.search(r'\$RUNNER_TEMP/([^" ]+)\.log',command)
    if log_match:
        name=log_match.group(1)
    else:
        args=command.split()
        name=Path(args[1]).stem+'_'+('_'.join(x.strip('-') for x in args[2:]) or 'run')
        name=re.sub('[^A-Za-z0-9_.-]+','_',name)
    script=OUT/f'{idx:02d}-{name}.sh'
    script.write_text('\n'.join(group)+'\n')
    log=OUT/f'{idx:02d}-{name}.stdout.log'
    print(f'START {idx}/{len(groups)} {name}',flush=True)
    begin=time.monotonic()
    with log.open('wb') as f:
        process=subprocess.run(['/bin/bash','--noprofile','--norc','-e','-o','pipefail',str(script)],cwd=SNAP,env=env,stdout=f,stderr=subprocess.STDOUT)
    elapsed=time.monotonic()-begin
    txt=log.read_text(errors='replace')
    engine_log=RUN/(name+'.log') if log_match else None
    warnings=[l for l in txt.splitlines() if re.search(r'WARNING:|ERROR:|SCRIPT ERROR|Parse Error|ObjectDB.*leaked|resources still in use|FALHA',l)]
    record={'sequence':idx,'name':name,'command':command,'gate_lines':group[1:],'script':script.name,'script_sha256':sha(script),'exit_code':process.returncode,'elapsed_seconds':round(elapsed,3),'stdout_log':log.name,'stdout_sha256':sha(log),'stdout_bytes':log.stat().st_size,'markers':[l for l in txt.splitlines() if re.match(r'^[A-Z0-9_]+_OK(?:\s|$)',l)],'warnings_or_errors':warnings}
    if engine_log and engine_log.exists():
        record['engine_log']={'path':str(engine_log.relative_to(OUT)),'bytes':engine_log.stat().st_size,'sha256':sha(engine_log)}
    manifest['executions'].append(record)
    persist()
    print(f'END {idx}/{len(groups)} {name} exit={process.returncode} seconds={elapsed:.3f}',flush=True)
    if warnings:
        print('\n'.join(warnings[:16]),flush=True)
    if process.returncode:
        manifest['status']='failed';manifest['first_failed_group']=name
        print(txt[-18000:],flush=True)
        break
else:
    manifest['status']='completed'
manifest['finished_at_utc']=now()
manifest['source_snapshot_changes']=[item['path'] for item in source_files if not (SNAP/item['path']).is_file() or sha(SNAP/item['path'])!=item['sha256']]
manifest['groups_executed']=len(manifest['executions'])
manifest['groups_not_executed']=[g[0] for g in groups[len(manifest['executions']):]]
persist()
print('RESULT '+manifest['status']+' groups='+str(len(manifest['executions']))+'/'+str(len(groups)),flush=True)
sys.exit(0 if manifest['status']=='completed' else 1)
