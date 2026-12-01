"""M04 parity fixtures from the frozen Campo 20 oracle (HTML unchanged).
- climate: weather(day, seed) for 3650 days;
- land: soil/flora/fertility/hydrology/steward/garden chain (createFarm without
  the diagnostic food agents) for 730 days with scripted player actions.
Output: godot/data/m04_fixture.json
"""
import hashlib, json, os
from pathlib import Path
from playwright.sync_api import sync_playwright
ROOT=Path(__file__).resolve().parents[1]
HTML=ROOT/"runtime/campo-continental/Ilha_Viva_Campo_Continental_20.html"
assert hashlib.sha256(HTML.read_bytes()).hexdigest()=="a32b1068b5677d76ef4966cf044ed346a569a0fca7aae6d3ba8f6356ae1aa86a"
JS="""()=>{
 const {weather,daylightHours,profile}=us_world;const farmReport=us_farm.farmReport;
 const climate=[];for(let d=0;d<3650;d++){const w=weather(d,4801);climate.push([w.tempC,w.light,w.rainMm,w.month,w.daylightHours])}
 // createFarm() with the diagnostic food agents removed before the first tick.
 const s=us_flora.initFlora(COLS,ROWS,4801,1);s.agents=[];s.baseline=us_food_world.foodTotals(s);
 s.world.day=99;
 const W=s.world,home=Math.floor(W.h/2)*W.w+Math.floor(W.w/2);const plots=[home,home+1,home+W.w].map(index=>{const q=s.world.cells[index].soil;q.litterC+=q.plantC;q.litterN+=q.plantN;
   q.plantC=q.plantN=q.grassCarbon=q.grassNitrogen=q.legumeCarbon=q.legumeNitrogen=0;return {index,plantedDay:null,cutDay:null}});
 s.garden={schema:1,plots,stock:{starts:6,cropC:0,cropN:0}};
 const initial=structuredClone(s);
 let f=stepFarm(s);
 const actions={}, log=[], checkpoints=[];
 const plan={3:['collect',null],4:['plant',0],5:['plant',1],6:['water',0],20:['collect',null],21:['water',1],
   40:['harvest',0],41:['mulch',2],42:['plant',2],60:['harvest',1],200:['water',2],400:['harvest',2],401:['mulch',0]};
 const river=cellAt(riverX(300),300);
 for(let i=1;i<=730;i++){
   const p=plan[i];
   if(p){const [kind,k]=p;const idx=k===null?river:f.garden.plots[k].index;
     const fn={plant:plantFarm,water:waterFarm,harvest:harvestFarm,mulch:mulchFarm,collect:collectFarmWater}[kind];
     const r=fn(f,idx);f=r.farm;log.push({i,kind,index:idx,ok:r.ok,message:r.message});}
   f=stepFarm(f);
   if([1,2,5,30,45,90,180,365,500,730].includes(i))checkpoints.push({index:i,state:structuredClone(f),report:farmReport(f)});
 }
 return {profile:{tempC:profile.tempC,precipMm:profile.precipMm,wetDays:profile.wetDays,days:profile.days,latitude:profile.latitude},
   climate,initial,plan,river,log,checkpoints,consts:{area:100,initialStarts:6,startC:.8,startN:.8/18,COLS,ROWS,CELL_W,CELL_H}};
}"""
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ.get("CHROMIUM_PATH"))
    ctx=b.new_context(offline=True)
    ctx.route("http://ilha-viva.test/**",lambda r:r.fulfill(path=HTML,content_type="text/html; charset=utf-8") if r.request.is_navigation_request() else r.abort())
    page=ctx.new_page();errors=[];page.on("pageerror",lambda e:errors.append(str(e)))
    page.goto("http://ilha-viva.test/20");page.wait_for_function("window.Continental && typeof stepFarm==='function'")
    out=page.evaluate(JS)
    assert not errors,errors
    b.close()
(ROOT/"godot/data").mkdir(parents=True,exist_ok=True)
(ROOT/"godot/data/m04_fixture.json").write_text(json.dumps(out,ensure_ascii=False,separators=(",",":")))
print("M04 fixture: climate",len(out["climate"]),"days; land",len(out["checkpoints"]),"checkpoints; actions",[(l["i"],l["kind"],l["ok"]) for l in out["log"]])
