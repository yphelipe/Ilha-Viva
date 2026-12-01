"""M04: reproduce the Campo 20 rabbit/fox collapse in the frozen HTML oracle.
Runs the original liveStep() headless for several years under controlled
experiments and writes qa/m04/fauna_campo20_investigation.json.
The oracle HTML is never modified; experiments patch parameters in memory only.
"""
import hashlib, json, os, sys
from pathlib import Path
from playwright.sync_api import sync_playwright
ROOT=Path(__file__).resolve().parents[1]
HTML=ROOT/"runtime/campo-continental/Ilha_Viva_Campo_Continental_20.html"
assert hashlib.sha256(HTML.read_bytes()).hexdigest()=="a32b1068b5677d76ef4966cf044ed346a569a0fca7aae6d3ba8f6356ae1aa86a"
DAYS=int(sys.argv[1]) if len(sys.argv)>1 else 1095
RUN="""([days,patch])=>{
  const base=structuredClone(farm);
  const original={rabbit:{...FAUNA.rabbit},fox:{...FAUNA.fox},gest:FAUNA.gestation};
  eval(patch);
  let f=structuredClone(base);const rows=[];let firstExtinct=null,foxDeath=null;
  const kitsPer=window.__kits||2;
  for(let d=0;d<days;d++){
    f=liveStep(f);
    const z=f.predation,fox=z.fox,plant=f.world.cells.reduce((n,c)=>n+c.soil.plantC*100,0);
    const berry=f.world.cells.reduce((n,c)=>n+c.soil.berryC*100,0);
    if(z.prey.length===0&&firstExtinct===null)firstExtinct=f.world.day;
    if(!fox.alive&&foxDeath===null)foxDeath={day:f.world.day,cause:fox.cause};
    if(d%15===0||d===days-1)rows.push({day:f.world.day,month:f.world.last.climate.month,rabbits:z.prey.length,
      adults:z.prey.filter(a=>a.age>=FAUNA.maturity).length,females:z.prey.filter(a=>a.sex==='F'&&a.age>=FAUNA.maturity).length,
      foxAlive:fox.alive,foxReserveC:+fox.reserve.C.toFixed(4),foxBodyC:+fox.C.toFixed(4),foxHungry:fox.hungryDays,
      kills:z.ledger.kills,attempts:z.ledger.attempts,births:z.births,conceptions:z.conceptions,
      interruptions:z.interruptions,hunger:z.deaths.hunger,age:z.deaths.age,berryEatenC:+z.ledger.berryEatenC.toFixed(3),
      meatEatenC:+z.flows.meat.C.toFixed(3),plantC:+plant.toFixed(1),berryC:+berry.toFixed(3)});
  }
  Object.assign(FAUNA.rabbit,original.rabbit);Object.assign(FAUNA.fox,original.fox);FAUNA.gestation=original.gest;
  const z=f.predation;
  return {firstExtinct,foxDeath,final:rows.at(-1),rows,
    foxDemandCPerYear:FAUNA.fox.need*365,rabbitBodyC:FAUNA.rabbit.adult,
    cells:f.world.cells.length,areaM2:f.world.cells.length*100};
}"""
EXPERIMENTS={
 "baseline":"",
 "sem_raposa":"window.__noFox=true;const _px=pxStep;pxStep=(f,o)=>_px(f,{...o,allowHunt:false});",
}
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ.get("CHROMIUM_PATH"))
    ctx=b.new_context(offline=True)
    ctx.route("http://ilha-viva.test/**",lambda r:r.fulfill(path=HTML,content_type="text/html; charset=utf-8") if r.request.is_navigation_request() else r.abort())
    page=ctx.new_page();errors=[];page.on("pageerror",lambda e:errors.append(str(e)))
    page.goto("http://ilha-viva.test/20");page.wait_for_function("window.Continental && typeof liveStep==='function'")
    out={"oracle_sha256":"a32b1068b5677d76ef4966cf044ed346a569a0fca7aae6d3ba8f6356ae1aa86a","days":DAYS,"experiments":{}}
    for name,patch in EXPERIMENTS.items():
        page.reload();page.wait_for_function("window.Continental && typeof liveStep==='function'")
        try:
            out["experiments"][name]=page.evaluate(RUN,[DAYS,patch])
        except Exception as e:
            out["experiments"][name]={"error":str(e)[:400]}
        r=out["experiments"][name]
        print(name,{k:r.get(k) for k in ("firstExtinct","foxDeath","final","error")})
    page.reload();page.wait_for_function("window.Continental && typeof liveStep==='function'")
    out["diagnostico_reproducao_sem_raposa"]=page.evaluate("""()=>{const _px=pxStep;pxStep=(f,o)=>_px(f,{...o,allowHunt:false});let f=structuredClone(farm);
     const founders=f.predation.prey.map(a=>({id:a.id,sex:a.sex,age:a.age,reserveC:a.reserve.C,hunger:a.hunger??null}));
     const fail={days:0,season:0,reserveC:0,reserveN:0,maleFarther135px:0,maleHungry:0,cooldown:0,allConditions:0,femaleDead:0};const dist=[];
     for(let d=0;d<500;d++){f=liveStep(f);const z=f.predation,cl=f.world.last.climate,F=z.prey.find(a=>a.sex==='F'),M=z.prey.find(a=>a.sex==='M');fail.days++;
      if(!F||!M){fail.femaleDead+=F?0:1;continue}
      const s=cl.month>=2&&cl.month<=8,rc=F.reserve.C>=.086,rn=F.reserve.N>=.011,near=Math.hypot(F.x-M.x,F.y-M.y)<135,mh=M.hunger<.75,cd=!F.cooldown;
      dist.push(Math.round(Math.hypot(F.x-M.x,F.y-M.y)));
      if(!s)fail.season++;if(!rc)fail.reserveC++;if(!rn)fail.reserveN++;if(!near)fail.maleFarther135px++;if(!mh)fail.maleHungry++;if(!cd)fail.cooldown++;if(s&&rc&&rn&&near&&mh&&cd)fail.allConditions++;}
     dist.sort((a,b)=>a-b);return {founders,conditionFailures:fail,mateDistancePxMin:dist[0],mateDistancePxMedian:dist[dist.length>>1],conceptions:f.predation.conceptions,deaths:f.predation.deaths}}""")
    print("diagnostico",out["diagnostico_reproducao_sem_raposa"])
    assert not errors,errors
    b.close()
(ROOT/"qa/m04").mkdir(parents=True,exist_ok=True)
(ROOT/"qa/m04/fauna_campo20_investigation.json").write_text(json.dumps(out,ensure_ascii=False,indent=1))
