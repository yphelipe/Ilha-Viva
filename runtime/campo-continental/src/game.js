
"use strict";
const us_soil_cell = (() => {
// Experimental continental soil cell; no calibrated species or spatial transport yet.
function initialState(){
  return {water:70,snow:0,plantC:0.18,plantN:0.0072,litterC:0.4,litterN:0.018,microbeC:0.04,microbeN:0.005,mineralN:0.006};
}

function stepSoil(state,climate,canopyC=state.plantC){
  // Prototype coefficients, not field-calibrated. Water mm; C and N kg/m²; one simulated day.
  const s={...state};
  const keys=Object.keys(initialState());
  for(const k of keys) if(!Number.isFinite(s[k])||s[k]<0)throw new Error("invalid state "+k);
  const {rainMm,tempC,light}=climate;
  if(!Number.isFinite(rainMm)||rainMm<0||!Number.isFinite(tempC)||!Number.isFinite(light)||light<0||light>1)throw new Error("invalid weather");
  const clamp=(v,lo,hi)=>Math.min(hi,Math.max(lo,v));
  let rain=tempC<=0?0:rainMm;
  s.snow+=rainMm-rain;
  const melt=Math.min(s.snow,Math.max(0,tempC)*1.5);
  s.snow-=melt;
  const liquid=rain+melt;
  const infiltration=Math.min(liquid,Math.max(0,110-s.water),tempC<=0?0:35);
  const runoff=liquid-infiltration;
  s.water+=infiltration;
  const drainage=Math.min(s.water,Math.max(0,s.water-75)*0.14);
  s.water-=drainage;
  // A canopy shades the soil and transpires from the same finite root-zone stock.
  // Empirical atmospheric demand, not Penman–Monteith reference ET.
  if (!Number.isFinite(canopyC) || canopyC < 0) throw Error("invalid canopy carbon");
  const cover = canopyC / (canopyC + 0.12);
  const demand = Math.max(0, tempC) * 0.18 * light;
  const soilEvap = Math.min(s.water, demand * (1 - cover));
  s.water -= soilEvap;
  const transpiration = Math.min(s.water, demand * cover * clamp(s.water / 45, 0, 1));
  s.water -= transpiration;
  const evap = soilEvap + transpiration;
  const wet=clamp(s.water/75,0,1);
  const oxygen=clamp((115-s.water)/40,0,1);
  const thermal=clamp((tempC+2)/22,0,1)*clamp((42-tempC)/17,0,1);
  const activity=wet*oxygen*thermal;
  const leachedN=Math.min(s.mineralN,s.mineralN*drainage/110);
  s.mineralN-=leachedN;
  // Microbial death transfers C and N to litter without inventing material.
  const turnover=0.009*activity;
  const deadMC=s.microbeC*turnover,deadMN=s.microbeN*turnover;
  s.microbeC-=deadMC;s.microbeN-=deadMN;s.litterC+=deadMC;s.litterN+=deadMN;
  const frac=clamp(0.035*activity*s.microbeC/(0.025+s.microbeC),0,1);
  const decC=s.litterC*frac,decN=s.litterN*frac;
  s.litterC-=decC;s.litterN-=decN;
  // Simplified microbial C:N of 8; available N constrains biomass accumulation.
  const microbialGrowth=Math.min(decC*0.35,(decN+s.mineralN)*8);
  const microbialNeed=microbialGrowth/8;
  s.microbeC+=microbialGrowth;s.microbeN+=microbialNeed;
  s.mineralN+=decN-microbialNeed;
  const microbialResp=decC-microbialGrowth;
  const plantTurnover=clamp(0.002+0.015*(1-wet)+0.005*(tempC<=0?1:0),0,1);
  const fallenC=s.plantC*plantTurnover,fallenN=s.plantN*plantTurnover;
  s.plantC-=fallenC;s.plantN-=fallenN;s.litterC+=fallenC;s.litterN+=fallenN;
  const plantResp=Math.min(s.plantC,s.plantC*0.006*thermal);
  s.plantC-=plantResp;
  const potential=0.012*light*activity*clamp(s.plantC/0.08,0,1);
  const growth=Math.min(potential,s.mineralN*25);
  s.plantC+=growth;s.plantN+=growth/25;s.mineralN-=growth/25;
  for(const k of keys){if(s[k]<-1e-12||!Number.isFinite(s[k]))throw new Error("invalid result "+k);if(s[k]<0)s[k]=0;}
  return {state:s,flux:{precipitation:rainMm,melt,infiltration,runoff,drainage,evap,soilEvap,transpiration,carbonUptake:growth,respiredC:microbialResp+plantResp,leachedN,detritusC:fallenC,decC,microbialGrowth}};
}

return {initialState, stepSoil};
})();
const us_world = (() => {
const {initialState,stepSoil} = us_soil_cell;
// NOAA US Climate Normals 1991–2020. Original station units are retained here.
const stationTempF = [38.7,42.1,48.4,57.0,64.8,71.8,75.1,74.0,68.3,57.9,47.8,41.4];
const stationPrecipIn = [4.13,3.46,3.80,4.17,4.13,4.79,4.67,5.04,4.13,3.37,3.72,4.18];
const profile = {
  id: "blue-ridge-asheville-1991-2020", reference: "NOAA NCEI USW00003812",
  latitude: 35.4319, stationElevationM: 645.3, cellM: 10,
  tempC: stationTempF.map(f => (f - 32) * 5 / 9),
  precipMm: stationPrecipIn.map(inches => inches * 25.4),
  wetDays: [10.5,9.8,11.9,10.6,11.5,13.4,13.9,13.1,9.2,7.8,8.8,10.0],
  days: [31,28,31,30,31,30,31,31,30,31,30,31]
};

function daylightHours(day, latitude = profile.latitude) {
  const declination = 0.409 * Math.sin(2 * Math.PI * (day % 365 + 1) / 365 - 1.39);
  const cosine = -Math.tan(latitude * Math.PI / 180) * Math.tan(declination);
  return 24 / Math.PI * Math.acos(Math.max(-1, Math.min(1, cosine)));
}
function hash01(seed,x,y){let n=(seed^Math.imul(x+1,374761393)^Math.imul(y+1,668265263))|0;n=Math.imul(n^(n>>>13),1274126177);return ((n^(n>>>16))>>>0)/4294967296}

function newWorld(w=32,h=24,seed=4801){
  if(!Number.isInteger(w)||!Number.isInteger(h)||w<3||h<3||w*h>16384)throw Error("invalid dimensions");
  const cells=Array.from({length:w*h},(_,i)=>{const x=i%w,y=Math.floor(i/w),u=x/(w-1),v=y/(h-1);const valley=.49+.14*Math.sin(v*6.3);const z=650+110*Math.abs(u-valley)+45*Math.sin(u*5.7+v*2.9)**2+30*(1-v)+8*(hash01(seed,x,y)-.5);const s=initialState();s.water=45+32*(1-Math.abs(u-valley));s.plantC=.13+.13*hash01(seed+9,x,y);s.plantN=s.plantC/25;return {z,soil:s,surface:0};});
  return {w,h,seed,day:0,cells,last:null};
}

function weather(day,seed){
  let d=day%365,m=0;while(d>=profile.days[m]){d-=profile.days[m];m++}
  const probability = profile.wetDays[m] / profile.days[m];
  const rain = hash01(seed,day,1) < probability
    ? profile.precipMm[m] / profile.wetDays[m] * (.3 + 1.4 * hash01(seed,day,2)) : 0;
  const hours = daylightHours(day);
  // Within-month anomalies have zero expectation and the observed mean remains the target.
  return {tempC:profile.tempC[m]+(hash01(seed,day,3)-.5)*14,
    light:hours/24,daylightHours:hours,rainMm:rain,month:m};
}

function surfaceEvaporation(available,tempC,light){
  if(tempC<=0||available<=0)return 0;
  const potential=Math.min(6,0.16*tempC*Math.max(0,Math.min(1,light)));
  return Math.min(available,potential);
}
function advance(world,override=null,reverse=false){
  const {w,h,cells}=world,cl=override||weather(world.day,world.seed);
  const next=cells.map(c=>({z:c.z,soil:null,surface:0}));
  const ledger={precipitation:0,evap:0,soilEvap:0,surfaceEvap:0,transpiration:0,drainage:0,outflow:0,carbonUptake:0,respiredC:0,leachedN:0,routed:0};
  const order=Array.from({length:cells.length},(_,i)=>reverse?cells.length-1-i:i);
  const transfers=[];
  for(const i of order){
    const c=cells[i],x=i%w,y=Math.floor(i/w),tempC=cl.tempC-(c.z-profile.stationElevationM)*.0065;
    const s={...c.soil};
    const intake=tempC>0?Math.min(c.surface,Math.max(0,110-s.water),15):0;
    s.water+=intake;
    const {state,flux}=stepSoil(s,{rainMm:cl.rainMm,tempC,light:cl.light});
    next[i].soil=state;
    for(const k of ["precipitation","evap","soilEvap","transpiration","drainage","carbonUptake","respiredC","leachedN"])ledger[k]+=flux[k];
    const pooled=c.surface-intake+flux.runoff;
    const surfaceLoss=surfaceEvaporation(pooled,tempC,cl.light);
    ledger.surfaceEvap+=surfaceLoss;ledger.evap+=surfaceLoss;
    const available=pooled-surfaceLoss;
    let target=-1,best=c.z;
    for(const [dx,dy] of [[-1,0],[1,0],[0,-1],[0,1]]){const nx=x+dx,ny=y+dy;if(nx<0||ny<0||nx>=w||ny>=h)continue;const j=ny*w+nx;if(cells[j].z<best){best=cells[j].z;target=j}}
    const edge=x===0||y===0||x===w-1||y===h-1;
    const flow=target>=0?available*.65:edge?available*.65:0;
    next[i].surface=available-flow;
    transfers.push({i,target,flow});
  }
  // Canonical order of accumulation makes reverse traversal produce identical states.
  transfers.sort((a,b)=>a.i-b.i);
  for(const {target,flow} of transfers){if(target>=0){next[target].surface+=flow;ledger.routed+=flow}else ledger.outflow+=flow}
  return {...world,day:world.day+1,cells:next,last:{climate:cl,ledger}};
}

function totals(world){
  return world.cells.reduce((a,c)=>{a.water+=c.soil.water+c.soil.snow+c.surface;for(const [k,v] of Object.entries(c.soil)){if(k.endsWith("C"))a.C+=v;if(k.endsWith("N"))a.N+=v}return a},{water:world.steward?.tankMm ?? 0,C:0,N:0})
}

return {profile, daylightHours, newWorld, weather, advance, totals, surfaceEvaporation};
})();
const us_adaptive_agents = (() => {
const {newWorld,advance,totals} = us_world;
const {initialState} = us_soil_cell;
// Diagnostic mobile agents: route learning only; not a calibrated animal or NPC model.
function clamp01(x){return Math.max(0,Math.min(1,x))}

function adjacent(world,i){const x=i%world.w,y=Math.floor(i/world.w),n=[i];if(x>0)n.push(i-1);if(x<world.w-1)n.push(i+1);if(y>0)n.push(i-world.w);if(y<world.h-1)n.push(i+world.w);return n.sort((a,b)=>a-b)}

function perceivedRisk(cell){return clamp01(cell.surface/25+cell.soil.snow/80)}

function rememberedRisk(agent,i,day){const m=agent.memory.find(m=>m.cell===i);return m?m.risk*Math.pow(.5,Math.max(0,day-m.day)/30):0}

function createAgent(world,id,pos){if(!Number.isInteger(pos)||pos<0||pos>=world.cells.length)throw Error("invalid position");return {id,pos,memory:[],visits:0,encounters:0,last:null}}

function decide(agent,world){
 const options=adjacent(world,agent.pos).map(i=>{const c=world.cells[i],visible=perceivedRisk(c),memory=rememberedRisk(agent,i,world.day);const cover=clamp01(c.soil.plantC/.3);const cost=i===agent.pos?0:.04;const novelty=agent.memory.some(m=>m.cell===i)?0:.06;return {cell:i,visible,memory,cover,score:cover*.5-visible*.7-memory*1.25-cost+novelty}});
 options.sort((a,b)=>b.score-a.score||a.cell-b.cell);return options[0];
}

function experience(agent,world,choice,disturbances){
 if(!adjacent(world,agent.pos).includes(choice.cell))throw Error("nonlocal action");
 const noise=disturbances.some(e=>e.cell===choice.cell&&e.until>world.day);
 const risk=clamp01(perceivedRisk(world.cells[choice.cell])+(noise?.9:0));
 const old=rememberedRisk(agent,choice.cell,world.day);
 const learned=clamp01(old*.35+risk*.65);
 const memory=agent.memory.filter(m=>m.cell!==choice.cell&&world.day-m.day<=180);
 memory.push({cell:choice.cell,risk:learned,day:world.day});
 memory.sort((a,b)=>b.day-a.day||a.cell-b.cell);
 return {...agent,pos:choice.cell,memory:memory.slice(0,24),visits:agent.visits+1,encounters:agent.encounters+(noise?1:0),last:{day:world.day,from:agent.pos,to:choice.cell,visible:choice.visible,expected:choice.memory,observed:risk,noise,learned}};
}

function createSimulation(w=32,h=24,seed=4801,count=6){
 const world=newWorld(w,h,seed);if(!Number.isInteger(count)||count<1||count>64||count>world.cells.length)throw Error("invalid count");
 const agents=Array.from({length:count},(_,i)=>createAgent(world,i,Math.floor((i+.5)*world.cells.length/count)));
 return {schema:1,world,agents,disturbances:[]};
}

function addDisturbance(sim,cell,duration=3){
 if(!Number.isInteger(cell)||cell<0||cell>=sim.world.cells.length||!Number.isInteger(duration)||duration<1||duration>30)throw Error("invalid disturbance");
 return {...sim,disturbances:[...sim.disturbances.filter(e=>e.cell!==cell&&e.until>sim.world.day),{cell,until:sim.world.day+duration+1}].sort((a,b)=>a.cell-b.cell)};
}

function advanceSimulation(sim,override=null){
 const world=advance(sim.world,override);const disturbances=sim.disturbances.filter(e=>e.until>world.day);
 const agents=sim.agents.map(a=>experience(a,world,decide(a,world),disturbances));
 return {...sim,world,agents,disturbances};
}

function encodeSimulation(sim){return JSON.stringify(sim)}

function decodeSimulation(raw){
 if(typeof raw!=="string"||raw.length>10000000)throw Error("invalid save size");
 const s=JSON.parse(raw),w=s?.world;
 const int=(v,min,max)=>Number.isInteger(v)&&v>=min&&v<=max;
 const num=(v,min,max)=>Number.isFinite(v)&&v>=min&&v<=max;
 if(s?.schema!==1||!w||!int(w.w,3,128)||!int(w.h,3,128)||!int(w.day,0,10000000)||!int(w.seed,-2147483648,2147483647)||!Array.isArray(w.cells)||w.cells.length!==w.w*w.h)throw Error("invalid world save");
 const keys=Object.keys(initialState());
 for(const c of w.cells){if(!c||!num(c.z,-10000,10000)||!num(c.surface,0,1e9)||!keys.every(k=>num(c.soil?.[k],0,1e9)))throw Error("invalid cell save")}
 if(!Array.isArray(s.agents)||!s.agents.length||s.agents.length>64||!Array.isArray(s.disturbances)||s.disturbances.length>w.cells.length)throw Error("invalid agents");
 const ids=new Set();
 for(const a of s.agents){if(!a||!int(a.id,0,63)||ids.has(a.id)||!int(a.pos,0,w.cells.length-1)||!int(a.visits,0,w.day)||!int(a.encounters,0,a.visits)||!Array.isArray(a.memory)||a.memory.length>24)throw Error("invalid agent");ids.add(a.id);const seen=new Set();for(const m of a.memory){if(!m||!int(m.cell,0,w.cells.length-1)||seen.has(m.cell)||!num(m.risk,0,1)||!int(m.day,0,w.day))throw Error("invalid memory");seen.add(m.cell)}}
 for(const e of s.disturbances)if(!e||!int(e.cell,0,w.cells.length-1)||!int(e.until,w.day+1,w.day+31))throw Error("invalid event");
 return s;
}

function diagnose(sim,baseline){
 const current=totals(sim.world),delta={water:current.water-baseline.water,C:current.C-baseline.C,N:current.N-baseline.N};
 return {day:sim.world.day,agents:sim.agents.length,observations:sim.agents.reduce((n,a)=>n+a.visits,0),noiseEncounters:sim.agents.reduce((n,a)=>n+a.encounters,0),memories:sim.agents.reduce((n,a)=>n+a.memory.length,0),delta,flags:[...(delta.C<-.01?["net_carbon_loss"]:[]),...(delta.N<-.001?["net_nitrogen_loss"]:[])]};
}

return {adjacent, rememberedRisk, createAgent, decide, experience, createSimulation, addDisturbance, advanceSimulation, encodeSimulation, decodeSimulation, diagnose};
})();
const us_food_world = (() => {
const {advance,totals,profile} = us_world;
const {adjacent,rememberedRisk,experience,createSimulation,decodeSimulation} = us_adaptive_agents;
// Abstract forager: synthetic coefficients, not a species model. Stocks kg C/N per agent; soil kg/m².
const metabolism={"bodyC":0.16,"bodyN":0.02,"reserveMax":0.15,"initialReserve":0.09,"maintenance":0.018,"moveCost":0.004,"maxIntake":0.055,"assimilation":0.65,"starveDays":5};
function bounded(x){return Math.max(0,Math.min(1,x))}

function createFoodWorld(w=32,h=24,seed=4801,count=6){
 const s=createSimulation(w,h,seed,count);
 return {...s,foodSchema:1,agents:s.agents.map(a=>({...a,alive:true,reserveC:metabolism.initialReserve,bodyC:metabolism.bodyC,bodyN:metabolism.bodyN,deficitDays:0,consumedC:0,consumedN:0,deathDay:null,feeding:null})),foodLedger:{eatenC:0,eatenN:0,respiredC:0,litterC:0,litterN:0,deaths:0,harvestC:0,harvestN:0},dailyFood:null};
}

function foodTotals(s){
 const t=totals(s.world),area=profile.cellM**2;
 return {waterL:t.water*area,C:t.C*area+s.agents.reduce((n,a)=>n+a.bodyC+a.reserveC,0),N:t.N*area+s.agents.reduce((n,a)=>n+a.bodyN,0)};
}

function foodChoice(a,w){
 const hunger=bounded(1-a.reserveC/metabolism.reserveMax),area=profile.cellM**2;
 return adjacent(w,a.pos).map(i=>{const c=w.cells[i],visible=bounded(c.surface/25+c.soil.snow/80),memory=rememberedRisk(a,i,w.day),food=bounded(c.soil.plantC*area/metabolism.maxIntake/4)*(1-bounded(c.soil.snow/50)),cover=bounded(c.soil.plantC/.3),cost=i===a.pos?0:.08,novelty=a.memory.some(m=>m.cell===i)?0:.025;return {cell:i,visible,memory,score:food*(.2+1.3*hunger)+cover*.15-visible*.7-memory*1.25-cost+novelty}}).sort((a,b)=>b.score-a.score||a.cell-b.cell)[0];
}

function allocateFood(world,requests){
 const area=profile.cellM**2,byCell=new Map(),allocation=new Map();
 for(const r of requests){if(!byCell.has(r.cell))byCell.set(r.cell,[]);byCell.get(r.cell).push(r)}
 for(const [i,group] of [...byCell].sort((a,b)=>a[0]-b[0])){
  group.sort((a,b)=>a.id-b.id);const c=world.cells[i],s=c.soil;
  const total=group.reduce((n,r)=>n+r.demand,0),available=s.plantC*area*(1-bounded(s.snow/50)),taken=Math.min(total,available),ratio=s.plantC>0?s.plantN/s.plantC:0;
  for(const r of group){const C=total>0?taken*r.demand/total:0;allocation.set(r.id,{C,N:C*ratio})}
  s.plantC-=taken/area;s.plantN-=taken*ratio/area;
  if(s.plantC<0&&s.plantC>-1e-12)s.plantC=0;if(s.plantN<0&&s.plantN>-1e-12)s.plantN=0;
 }
 return allocation;
}

function advanceFoodWorld(sim,override=null){
 const w=advance(sim.world,override),area=profile.cellM**2,disturbances=sim.disturbances.filter(e=>e.until>w.day);
 const plans=sim.agents.filter(a=>a.alive).map(a=>{const choice=foodChoice(a,w),cost=metabolism.maintenance+(choice.cell===a.pos?0:metabolism.moveCost),demand=Math.min(metabolism.maxIntake,Math.max(0,(metabolism.reserveMax-a.reserveC+cost)/metabolism.assimilation));return {id:a.id,cell:choice.cell,choice,cost,demand}});
 const map=new Map(plans.map(p=>[p.id,p])),allocation=allocateFood(w,plans);
 const daily={eatenC:0,eatenN:0,respiredC:0,litterC:0,litterN:0,deaths:0,harvestC:0,harvestN:0};
 const agents=sim.agents.map(a=>{if(!a.alive)return a;const p=map.get(a.id),f=allocation.get(a.id),b=experience(a,w,p.choice,disturbances),s=w.cells[p.cell].soil;
  const assimilated=Math.min(f.C*metabolism.assimilation,metabolism.reserveMax-a.reserveC+p.cost);
  const available=a.reserveC+assimilated,resp=Math.min(p.cost,available),reserve=available-resp;
  let litterC=f.C-assimilated,litterN=f.N;
  const deficit=resp+1e-12<p.cost?a.deficitDays+1:0,alive=deficit<metabolism.starveDays;
  if(!alive){litterC+=a.bodyC+reserve;litterN+=a.bodyN;daily.deaths++}
  s.litterC+=litterC/area;s.litterN+=litterN/area;
  daily.eatenC+=f.C;daily.eatenN+=f.N;daily.respiredC+=resp;daily.litterC+=litterC;daily.litterN+=litterN;
  return {...b,alive,reserveC:alive?reserve:0,bodyC:alive?a.bodyC:0,bodyN:alive?a.bodyN:0,deficitDays:deficit,consumedC:a.consumedC+f.C,consumedN:a.consumedN+f.N,deathDay:alive?null:w.day,feeding:{day:w.day,foodC:f.C,foodN:f.N,respiredC:resp,demand:p.demand}};
 });
 const foodLedger=Object.fromEntries(Object.keys(daily).map(k=>[k,sim.foodLedger[k]+daily[k]]));
 return {...sim,world:w,agents,disturbances,foodLedger,dailyFood:daily};
}

function harvestFoodWorld(sim,i,fraction=.5){
 if(!Number.isInteger(i)||i<0||i>=sim.world.cells.length||!Number.isFinite(fraction)||fraction<0||fraction>1)throw Error("invalid harvest");
 const cells=sim.world.cells.slice(),c=cells[i],soil={...c.soil},area=profile.cellM**2,C=soil.plantC*fraction,N=soil.plantN*fraction;
 soil.plantC-=C;soil.plantN-=N;cells[i]={...c,soil};
 return {...sim,world:{...sim.world,cells},foodLedger:{...sim.foodLedger,harvestC:sim.foodLedger.harvestC+C*area,harvestN:sim.foodLedger.harvestN+N*area}};
}

function decodeFoodWorld(raw){
 const s=decodeSimulation(raw);
 if(s.foodSchema!==1||!s.foodLedger||!Object.keys(createFoodLedger()).every(k=>Number.isFinite(s.foodLedger[k])&&s.foodLedger[k]>=0))throw Error("invalid food schema");
 for(const a of s.agents){if(typeof a.alive!=="boolean"||!["reserveC","bodyC","bodyN","consumedC","consumedN"].every(k=>Number.isFinite(a[k])&&a[k]>=0)||a.reserveC>metabolism.reserveMax+1e-10||!Number.isInteger(a.deficitDays)||a.deficitDays<0||a.deficitDays>metabolism.starveDays||(a.alive?(a.deathDay!==null||a.bodyC!==metabolism.bodyC||a.bodyN!==metabolism.bodyN):(a.reserveC!==0||a.bodyC!==0||a.bodyN!==0||!Number.isInteger(a.deathDay)||a.deathDay<1||a.deathDay>s.world.day)))throw Error("invalid metabolism")}
 return s;
}

function createFoodLedger(){return {eatenC:0,eatenN:0,respiredC:0,litterC:0,litterN:0,deaths:0,harvestC:0,harvestN:0}}

return {metabolism, createFoodWorld, foodTotals, foodChoice, allocateFood, advanceFoodWorld, harvestFoodWorld, decodeFoodWorld};
})();
const us_microbiology = (() => {
const {profile,weather} = us_world;
const {createFoodWorld,foodTotals,advanceFoodWorld,decodeFoodWorld} = us_food_world;
const fertilityProfile={"id":"coweeta-deposition-pilot-v1","source":"Walker et al. 2023 doi:10.5194/bg-20-971-2023; regional forest analog, not farm calibration","totalKgNHaYr":6.7,"wetInorganicKgNHaYr":3.69,"otherKgNHaYr":3.01,"stableTransferPerDay":0.0015,"stableReleasePerDay":0.00008,"initialStableFraction":0.55};
function fertLedger(){return {depositionN:0,wetN:0,otherN:0,uptakeC:0,soilRespC:0,agentRespC:0,leachN:0,protectedC:0,protectedN:0,releasedC:0,releasedN:0}}

function initFactors(w=32,h=24,seed=4801,count=6,factors={deposition:true,protection:true,initialPool:true,fixation:false}){
 const sim=createFoodWorld(w,h,seed,count);
 const cells=sim.world.cells.map(c=>{const s={...c.soil},f=fertilityProfile.initialStableFraction;s.stableC=factors.initialPool?s.litterC*f:0;s.stableN=factors.initialPool?s.litterN*f:0;s.litterC-=s.stableC;s.litterN-=s.stableN;return {...c,soil:s}});
 const result={...sim,world:{...sim.world,cells},fertilitySchema:1,enabled:!!factors.protection,factors:{...factors},fertilityLedger:fertLedger(),dailyFertility:null};
 return {...result,baseline:foodTotals(result)};
}

function factorAdvance(sim,override=null){
 const cl=override||weather(sim.world.day,sim.world.seed),area=profile.cellM**2,annualRain=profile.precipMm.reduce((a,b)=>a+b,0),p=fertilityProfile;
 const daily=fertLedger();
 const cells=sim.world.cells.map(c=>{
  const s={...c.soil},temp=cl.tempC-(c.z-650)*.0065,moisture=Math.min(1,s.water/75),thermal=Math.max(0,Math.min(1,(temp+2)/22)),activity=moisture*thermal;
  const wet=sim.factors.deposition?p.wetInorganicKgNHaYr/10000*cl.rainMm/annualRain:0,other=sim.factors.deposition?p.otherKgNHaYr/10000/365:0;
  // Snow deposition is stored in soil mineral pool immediately in this abstraction.
  s.mineralN+=wet+other;daily.wetN+=wet*area;daily.otherN+=other*area;daily.depositionN+=(wet+other)*area;
  const release=sim.factors.protection?p.stableReleasePerDay*activity:0;
  const rc=s.stableC*release,rn=s.stableN*release;s.stableC-=rc;s.stableN-=rn;s.litterC+=rc;s.litterN+=rn;daily.releasedC+=rc*area;daily.releasedN+=rn*area;
  return {...c,soil:s};
 });
 const next=advanceFoodWorld({...sim,world:{...sim.world,cells}},cl);
 for(const c of next.world.cells){
  const s=c.soil,temp=cl.tempC-(c.z-650)*.0065,activity=Math.min(1,s.water/75)*Math.max(0,Math.min(1,(temp+2)/22));
  const f=sim.factors.protection?p.stableTransferPerDay*activity:0,C=s.litterC*f,N=s.litterN*f;s.litterC-=C;s.litterN-=N;s.stableC+=C;s.stableN+=N;daily.protectedC+=C*area;daily.protectedN+=N*area;
 }
 const l=next.world.last.ledger;daily.uptakeC=l.carbonUptake*area;daily.soilRespC=l.respiredC*area;daily.leachN=l.leachedN*area;daily.agentRespC=next.dailyFood.respiredC;
 const ledger=Object.fromEntries(Object.keys(daily).map(k=>[k,sim.fertilityLedger[k]+daily[k]]));
 return {...next,fertilityLedger:ledger,dailyFertility:daily};
}

function decodeFactorsBase(raw){
 const s=decodeFoodWorld(raw);
 if(s.fertilitySchema!==1||typeof s.enabled!=="boolean"||!s.fertilityLedger||!s.baseline||!Object.keys(fertLedger()).every(k=>Number.isFinite(s.fertilityLedger[k])&&s.fertilityLedger[k]>=0)||!["waterL","C","N"].every(k=>Number.isFinite(s.baseline[k])&&s.baseline[k]>=0))throw Error("invalid fertility schema");
 for(const c of s.world.cells)if(!["stableC","stableN"].every(k=>Number.isFinite(c.soil[k])&&c.soil[k]>=0))throw Error("invalid stable pool");
 return s;
}

function factorReportBase(s){
 const t=foodTotals(s),f=s.fertilityLedger,area=profile.cellM**2;
 return {day:s.world.day,enabled:s.enabled,total:t,stableC:s.world.cells.reduce((n,c)=>n+c.soil.stableC*area,0),stableN:s.world.cells.reduce((n,c)=>n+c.soil.stableN*area,0),deltaC:t.C-s.baseline.C,deltaN:t.N-s.baseline.N,ledger:f,residualC:s.baseline.C+f.uptakeC-f.soilRespC-f.agentRespC-s.foodLedger.harvestC-t.C,residualN:s.baseline.N+f.depositionN-f.leachN-s.foodLedger.harvestN-t.N};
}

const fixationProfile={"hostFraction":0.25,"maxKgNHaYear":100,"costKgCPerKgN":8,"hostTargetCN":18,"nonHostTargetCN":25,"mineralInhibitionKgM2":0.002,"source":"UGA white clover 100–150 lb N/acre/year vigorous stand; model ceiling 100 kg/ha/year illustrative, not calibrated"};
function fixClamp(v){return Math.max(0,Math.min(1,v))}

function fixationCell(s,cl,hostFraction,p=fixationProfile){
 const n={...s}, thermal=fixClamp((cl.tempC-5)/15)*fixClamp((38-cl.tempC)/10),moist=fixClamp(s.water/45)*fixClamp((115-s.water)/40),inhib=1/(1+s.mineralN/p.mineralInhibitionKgM2);
 const hostC=s.plantC*hostFraction,capacity=hostC/p.hostTargetCN+(s.plantC-hostC)/p.nonHostTargetCN;
 const gap=Math.max(0,capacity-s.plantN);
 const fixedN=Math.min(p.maxKgNHaYear/10000/365*hostFraction*thermal*moist*cl.light*inhib,gap/(1+p.costKgCPerKgN/p.hostTargetCN),hostC*.02/p.costKgCPerKgN);
 const costC=fixedN*p.costKgCPerKgN;
 n.plantC-=costC;n.plantN+=fixedN;
 return {soil:n,fixedN,costC};
}

function initMicro(w=32,h=24,seed=4801,count=6,factors={deposition:true,protection:true,initialPool:true,fixation:true}){
 const s=initFactors(w,h,seed,count,factors);
 return {...s,microSchema:1,fixLedger:{fixedN:0,costC:0},dailyFix:{fixedN:0,costC:0}};
}

function microAdvance(s,override=null){
 const cl=override||weather(s.world.day,s.world.seed),next=factorAdvance(s,cl),area=profile.cellM**2,daily={fixedN:0,costC:0};
 if(s.factors.fixation)for(const c of next.world.cells){const r=fixationCell(c.soil,{...cl,tempC:cl.tempC-(c.z-650)*.0065},fixationProfile.hostFraction);c.soil=r.soil;daily.fixedN+=r.fixedN*area;daily.costC+=r.costC*area}
 return {...next,fixLedger:{fixedN:s.fixLedger.fixedN+daily.fixedN,costC:s.fixLedger.costC+daily.costC},dailyFix:daily};
}

function microReport(s){const r=factorReportBase(s);return {...r,factors:s.factors,fixLedger:s.fixLedger,residualC:r.residualC-s.fixLedger.costC,residualN:r.residualN+s.fixLedger.fixedN}}

function decodeMicro(raw){const s=decodeFactorsBase(raw);if(s.microSchema!==1||!s.factors||!["deposition","protection","initialPool","fixation"].every(k=>typeof s.factors[k]==="boolean")||!s.fixLedger||!["fixedN","costC"].every(k=>Number.isFinite(s.fixLedger[k])&&s.fixLedger[k]>=0))throw Error("invalid micro save");return s}

return {fertilityProfile, initFactors, factorAdvance, decodeFactorsBase, factorReportBase, fixationProfile, fixationCell, initMicro, microAdvance, microReport, decodeMicro};
})();
const us_flora = (() => {
const {stepSoil} = us_soil_cell;
const {profile,weather,surfaceEvaporation} = us_world;
const {experience} = us_adaptive_agents;
const {foodTotals,foodChoice,allocateFood,metabolism,harvestFoodWorld} = us_food_world;
const {initFactors,decodeFactorsBase,factorReportBase,fertilityProfile} = us_microbiology;
const floraParams={"grassCN":28,"legumeCN":18,"grassRate":0.014,"legumeRate":0.011,"initialLegumeFraction":0.25,"fixationMaxKgNHaYr":100,"fixationCost":8,"capacityC":0.65,"nodulationRate":0.04};
function floraFertLedger(){return {depositionN:0,wetN:0,otherN:0,uptakeC:0,soilRespC:0,agentRespC:0,leachN:0,protectedC:0,protectedN:0,releasedC:0,releasedN:0}}
function floraWorldAdvance(world,override=null,reverse=false,fixation=true){
  const {w,h,cells}=world,cl=override||weather(world.day,world.seed);
  const next=cells.map(c=>({z:c.z,soil:null,surface:0}));
  const ledger={precipitation:0,evap:0,soilEvap:0,surfaceEvap:0,transpiration:0,drainage:0,outflow:0,carbonUptake:0,respiredC:0,leachedN:0,routed:0,fixedN:0,fixCostC:0};
  const order=Array.from({length:cells.length},(_,i)=>reverse?cells.length-1-i:i);
  const transfers=[];
  for(const i of order){
    const c=cells[i],x=i%w,y=Math.floor(i/w),tempC=cl.tempC-(c.z-650)*.0065;
    const s={...c.soil};
    const intake=tempC>0?Math.min(c.surface,Math.max(0,110-s.water),15):0;
    s.water+=intake;
    const {state,flux}=groupedSoil(s,{rainMm:cl.rainMm,tempC,light:cl.light},fixation);
    next[i].soil=state;
    for(const k of ["precipitation","evap","soilEvap","transpiration","drainage","carbonUptake","respiredC","leachedN","fixedN","fixCostC"])ledger[k]+=flux[k];
    const pooled=c.surface-intake+flux.runoff;
    const surfaceLoss=surfaceEvaporation(pooled,tempC,cl.light);
    ledger.surfaceEvap+=surfaceLoss;ledger.evap+=surfaceLoss;
    const available=pooled-surfaceLoss;
    let target=-1,best=c.z;
    for(const [dx,dy] of [[-1,0],[1,0],[0,-1],[0,1]]){const nx=x+dx,ny=y+dy;if(nx<0||ny<0||nx>=w||ny>=h)continue;const j=ny*w+nx;if(cells[j].z<best){best=cells[j].z;target=j}}
    const edge=x===0||y===0||x===w-1||y===h-1;
    const flow=target>=0?available*.65:edge?available*.65:0;
    next[i].surface=available-flow;
    transfers.push({i,target,flow});
  }
  // Canonical order of accumulation makes reverse traversal produce identical states.
  transfers.sort((a,b)=>a.i-b.i);
  for(const {target,flow} of transfers){if(target>=0){next[target].surface+=flow;ledger.routed+=flow}else ledger.outflow+=flow}
  return {...world,day:world.day+1,cells:next,last:{climate:cl,ledger}};
}
function floraFoodAdvance(sim,override=null){
 const w=floraWorldAdvance(sim.world,override,false,sim.factors.fixation),area=profile.cellM**2,disturbances=sim.disturbances.filter(e=>e.until>w.day);
 const plans=sim.agents.filter(a=>a.alive).map(a=>{const choice=foodChoice(a,w),cost=metabolism.maintenance+(choice.cell===a.pos?0:metabolism.moveCost),demand=Math.min(metabolism.maxIntake,Math.max(0,(metabolism.reserveMax-a.reserveC+cost)/metabolism.assimilation));return {id:a.id,cell:choice.cell,choice,cost,demand}});
 const map=new Map(plans.map(p=>[p.id,p])),allocation=allocateFood(w,plans);for(const c of w.cells)reconcilePlants(c.soil);
 const daily={eatenC:0,eatenN:0,respiredC:0,litterC:0,litterN:0,deaths:0,harvestC:0,harvestN:0};
 const agents=sim.agents.map(a=>{if(!a.alive)return a;const p=map.get(a.id),f=allocation.get(a.id),b=experience(a,w,p.choice,disturbances),s=w.cells[p.cell].soil;
  const assimilated=Math.min(f.C*metabolism.assimilation,metabolism.reserveMax-a.reserveC+p.cost);
  const available=a.reserveC+assimilated,resp=Math.min(p.cost,available),reserve=available-resp;
  let litterC=f.C-assimilated,litterN=f.N;
  const deficit=resp+1e-12<p.cost?a.deficitDays+1:0,alive=deficit<metabolism.starveDays;
  if(!alive){litterC+=a.bodyC+reserve;litterN+=a.bodyN;daily.deaths++}
  s.litterC+=litterC/area;s.litterN+=litterN/area;
  daily.eatenC+=f.C;daily.eatenN+=f.N;daily.respiredC+=resp;daily.litterC+=litterC;daily.litterN+=litterN;
  return {...b,alive,reserveC:alive?reserve:0,bodyC:alive?a.bodyC:0,bodyN:alive?a.bodyN:0,deficitDays:deficit,consumedC:a.consumedC+f.C,consumedN:a.consumedN+f.N,deathDay:alive?null:w.day,feeding:{day:w.day,foodC:f.C,foodN:f.N,respiredC:resp,demand:p.demand}};
 });
 const foodLedger=Object.fromEntries(Object.keys(daily).map(k=>[k,sim.foodLedger[k]+daily[k]]));
 return {...sim,world:w,agents,disturbances,foodLedger,dailyFood:daily};
}
function floraFactorAdvance(sim,override=null){
 const cl=override||weather(sim.world.day,sim.world.seed),area=profile.cellM**2,annualRain=profile.precipMm.reduce((a,b)=>a+b,0),p=fertilityProfile;
 const daily=floraFertLedger();
 const cells=sim.world.cells.map(c=>{
  const s={...c.soil},temp=cl.tempC-(c.z-650)*.0065,moisture=Math.min(1,s.water/75),thermal=Math.max(0,Math.min(1,(temp+2)/22)),activity=moisture*thermal;
  const wet=sim.factors.deposition?p.wetInorganicKgNHaYr/10000*cl.rainMm/annualRain:0,other=sim.factors.deposition?p.otherKgNHaYr/10000/365:0;
  // Snow deposition is stored in soil mineral pool immediately in this abstraction.
  s.mineralN+=wet+other;daily.wetN+=wet*area;daily.otherN+=other*area;daily.depositionN+=(wet+other)*area;
  const release=sim.factors.protection?p.stableReleasePerDay*activity:0;
  const rc=s.stableC*release,rn=s.stableN*release;s.stableC-=rc;s.stableN-=rn;s.litterC+=rc;s.litterN+=rn;daily.releasedC+=rc*area;daily.releasedN+=rn*area;
  return {...c,soil:s};
 });
 const next=floraFoodAdvance({...sim,world:{...sim.world,cells}},cl);
 for(const c of next.world.cells){
  const s=c.soil,temp=cl.tempC-(c.z-650)*.0065,activity=Math.min(1,s.water/75)*Math.max(0,Math.min(1,(temp+2)/22));
  const f=sim.factors.protection?p.stableTransferPerDay*activity:0,C=s.litterC*f,N=s.litterN*f;s.litterC-=C;s.litterN-=N;s.stableC+=C;s.stableN+=N;daily.protectedC+=C*area;daily.protectedN+=N*area;
 }
 const l=next.world.last.ledger;daily.uptakeC=l.carbonUptake*area;daily.soilRespC=l.respiredC*area;daily.leachN=l.leachedN*area;daily.agentRespC=next.dailyFood.respiredC;
 const ledger=Object.fromEntries(Object.keys(daily).map(k=>[k,sim.fertilityLedger[k]+daily[k]]));
 return {...next,fertilityLedger:ledger,dailyFertility:daily};
}
function plantClamp(x){return Math.max(0,Math.min(1,x))}
function initFlora(w=32,h=24,seed=4801,count=6,fixation=true,fraction=.25){
 if(!Number.isFinite(fraction)||fraction<0||fraction>1)throw Error("invalid fraction");
 const s=initFactors(w,h,seed,count,{deposition:true,protection:true,initialPool:true,fixation});
 for(const c of s.world.cells){const q=c.soil;q.legumeCarbon=q.plantC*fraction;q.grassCarbon=q.plantC-q.legumeCarbon;q.legumeNitrogen=q.plantN*fraction;q.grassNitrogen=q.plantN-q.legumeNitrogen;q.nodulation=0}
 return {...s,floraSchema:1,floraLedger:{fixedN:0,fixCostC:0},dailyFlora:{fixedN:0,fixCostC:0}};
}
function groupedSoil(state,cl,fixation){
 const p=floraParams;
 // The grouped pools handle plant metabolism below and still shade and transpire here.
 const {state:s,flux}=stepSoil({...state,plantC:0,plantN:0},cl,state.grassCarbon+state.legumeCarbon);
 const wet=plantClamp(s.water/75),oxygen=plantClamp((115-s.water)/40),thermal=plantClamp((cl.tempC+2)/22)*plantClamp((42-cl.tempC)/17),activity=wet*oxygen*thermal;
 for(const g of ["grass","legume"]){
  const C=g+"Carbon",N=g+"Nitrogen",turn=plantClamp((g==="grass"?.002:.003)+.015*(1-wet)+(cl.tempC<=0?.005:0)),fallenC=s[C]*turn,fallenN=s[N]*turn;
  s[C]-=fallenC;s[N]-=fallenN;if('leafC' in s){s.leafC+=fallenC;s.leafN+=fallenN}else{s.litterC+=fallenC;s.litterN+=fallenN}
  const respiration=s[C]*.006*thermal;s[C]-=respiration;flux.respiredC+=respiration;flux.detritusC+=fallenC;
 }
 const space=plantClamp(1-(s.grassCarbon+s.legumeCarbon)/p.capacityC),inhibition=1/(1+s.mineralN/.002);
 const nodeTarget=fixation&&s.legumeCarbon>1e-12?activity*inhibition:0;
 s.nodulation=plantClamp(s.nodulation+(nodeTarget-s.nodulation)*p.nodulationRate);
 const grossG=p.grassRate*cl.light*activity*space*plantClamp(s.grassCarbon/.08),grossL=p.legumeRate*cl.light*activity*space*plantClamp(s.legumeCarbon/.06);
 const demandG=grossG/p.grassCN,demandL=grossL/p.legumeCN,scale=demandG+demandL>0?Math.min(1,s.mineralN/(demandG+demandL)):0,ng=demandG*scale,nl=demandL*scale;
 const fix=fixation?Math.min(p.fixationMaxKgNHaYr/10000/365*plantClamp(s.legumeCarbon/.12)*s.nodulation*cl.light*activity,(demandL-nl)/(1+p.fixationCost/p.legumeCN)):0;
 const cost=fix*p.fixationCost,growthG=ng*p.grassCN,growthL=(nl+fix)*p.legumeCN;
 s.mineralN=Math.max(0,s.mineralN-ng-nl);s.grassCarbon+=growthG;s.grassNitrogen+=ng;s.legumeCarbon+=growthL;s.legumeNitrogen+=nl+fix;
 s.plantC=s.grassCarbon+s.legumeCarbon;s.plantN=s.grassNitrogen+s.legumeNitrogen;
 flux.carbonUptake+=growthG+growthL+cost;flux.respiredC+=cost;flux.fixedN=fix;flux.fixCostC=cost;
 return {state:s,flux};
}
function reconcilePlants(s){
 const c=s.grassCarbon+s.legumeCarbon,n=s.grassNitrogen+s.legumeNitrogen;
 const rc=c>0?s.plantC/c:0,rn=n>0?s.plantN/n:0;
 s.grassCarbon*=rc;s.legumeCarbon*=rc;s.grassNitrogen*=rn;s.legumeNitrogen*=rn;
 s.plantC=s.grassCarbon+s.legumeCarbon;s.plantN=s.grassNitrogen+s.legumeNitrogen;
}
function floraAdvance(s,override=null){
 const n=floraFactorAdvance(s,override),area=profile.cellM**2,l=n.world.last.ledger,daily={fixedN:l.fixedN*area,fixCostC:l.fixCostC*area};
 return {...n,floraLedger:{fixedN:s.floraLedger.fixedN+daily.fixedN,fixCostC:s.floraLedger.fixCostC+daily.fixCostC},dailyFlora:daily};
}
function floraHarvest(s,i,fraction=.5){
 const n=harvestFoodWorld(s,i,fraction);reconcilePlants(n.world.cells[i].soil);return n;
}
function floraReport(s){
 const r=factorReportBase(s),area=profile.cellM**2;
 const sums=s.world.cells.reduce((a,c)=>{const q=c.soil;a.grassC+=q.grassCarbon*area;a.legumeC+=q.legumeCarbon*area;a.grassN+=q.grassNitrogen*area;a.legumeN+=q.legumeNitrogen*area;a.nodulation+=q.nodulation/s.world.cells.length;return a},{grassC:0,legumeC:0,grassN:0,legumeN:0,nodulation:0});
 return {...r,...sums,floraLedger:s.floraLedger,residualN:r.residualN+s.floraLedger.fixedN};
}
function decodeFlora(raw){
 const s=decodeFactorsBase(raw);
 if(s.floraSchema!==1||!s.factors||typeof s.factors.fixation!=="boolean"||!["fixedN","fixCostC"].every(k=>Number.isFinite(s.floraLedger?.[k])&&s.floraLedger[k]>=0))throw Error("invalid flora");
 for(const c of s.world.cells){const q=c.soil;if(!["grassCarbon","legumeCarbon","grassNitrogen","legumeNitrogen","nodulation"].every(k=>Number.isFinite(q[k])&&q[k]>=0)||q.nodulation>1||Math.abs(q.plantC-q.grassCarbon-q.legumeCarbon)>1e-10||Math.abs(q.plantN-q.grassNitrogen-q.legumeNitrogen)>1e-10)throw Error("invalid plant pools")}
 return s;
}
return {floraParams, initFlora, groupedSoil, floraAdvance, floraHarvest, floraReport, decodeFlora};
})();
const us_steward = (() => {
// Prototype decisions for one grower servicing a fixed kitchen garden.
// Each of the four plots occupies one 10 m × 10 m scientific cell.
const gardenPolicy = Object.freeze({
  tankCapacityMm: 4,   // 400 L over 100 m² (1 mm = 1 L/m²).
  dailyWorkMm: 0.4,   // 40 L carried daily, an experimental labour budget.
  targetWaterMm: 70,  // Operational target in the simplified soil bucket.
  maxObservedLossMm: 12,
  dailyRetention: 0.95,
  observationWeight: 0.4,
});

function gardenCells(world) {
  const home = Math.floor(world.h/2)*world.w + Math.floor(world.w/2);
  return {home, indices:[home-world.w, home-1, home+1, home+world.w]};
}

function initialSteward(world) {
  const {home,indices} = gardenCells(world);
  return {
    id:'hortelao-01', home, tankMm:0, day:null,
    plots:indices.map(index=>({index, lossMm:0, waterAfterMm:world.cells[index].soil.water})),
    last:{action:'inspect', target:null, mm:0, capturedMm:0, reason:'Primeira ronda da horta.'}
  };
}

function inRange(value, low, high) {
  return Number.isFinite(value) && value>=low && value<=high;
}

// Throws before a save with invalid memory, locations or storage is accepted.
function validateSteward(world) {
  const s = world.steward;
  if (s === undefined) return true;
  const {home,indices} = gardenCells(world);
  if (!s || s.id!=='hortelao-01' || s.home!==home ||
      !inRange(s.tankMm,0,gardenPolicy.tankCapacityMm) ||
      !Number.isInteger(s.day) || s.day<0 || s.day>world.day ||
      !Array.isArray(s.plots) || s.plots.length!==indices.length)
    throw Error('Reserva ou identificação inválida do hortelão.');
  for (const [i,p] of s.plots.entries()) {
    if (!p || p.index!==indices[i] ||
        !inRange(p.lossMm,0,gardenPolicy.maxObservedLossMm) ||
        !inRange(p.waterAfterMm,0,Infinity))
      throw Error('Memória de talhão inválida.');
  }
  const e = s.last;
  if (!e || typeof e.reason!=='string' || e.reason.length>160 ||
      !inRange(e.capturedMm,0,gardenPolicy.tankCapacityMm) ||
      !inRange(e.mm,0,gardenPolicy.dailyWorkMm) ||
      !(e.action==='inspect' && e.target===null && e.mm===0 ||
        e.action==='irrigate' && indices.includes(e.target) && e.mm>0))
    throw Error('Registro de rega inválido.');
  return true;
}

// The grower encounters only the yard catchment and four adjoining plots.
// Mutates the newly advanced world's water and memory, once per simulated day.
function stepSteward(world) {
  const previous = world.steward ?? initialSteward(world);
  if (previous.day===world.day) return previous;
  const elapsed = previous.day===null ? 0 : world.day-previous.day;
  if (elapsed<0) throw Error('O relógio do hortelão retrocedeu.');

  const {home} = previous;
  const yard = world.cells[home];
  const climate = world.last?.climate;
  const aboveFreezing = climate && climate.tempC-(yard.z-650)*0.0065>0;
  const capturedMm = aboveFreezing ? Math.min(yard.surface,gardenPolicy.tankCapacityMm-previous.tankMm) : 0;
  yard.surface -= capturedMm;
  let tankMm = previous.tankMm+capturedMm;
  let candidate = null, bestDeficit = 0;
  const plots = previous.plots.map(p=>{
    const cell = world.cells[p.index], water = cell.soil.water;
    let lossMm = p.lossMm * gardenPolicy.dailyRetention**elapsed;
    const thawed = climate && climate.tempC-(cell.z-650)*0.0065>0 && cell.soil.snow===0;
    if (elapsed===1 && thawed && climate.rainMm===0) {
      // Net change since our previous post-irrigation reading, not a causal
      // estimate of transpiration alone. Only consecutive dry visits train it.
      const observed = Math.min(gardenPolicy.maxObservedLossMm,Math.max(0,p.waterAfterMm-water));
      lossMm += gardenPolicy.observationWeight*(observed-lossMm);
    }
    const record = {index:p.index, lossMm, waterAfterMm:water};
    const deficit = gardenPolicy.targetWaterMm-water+lossMm;
    if (thawed && cell.soil.plantC>0 && water<gardenPolicy.targetWaterMm && deficit>bestDeficit) {
      candidate = record;
      bestDeficit = deficit;
    }
    return record;
  });

  let last = {action:'inspect',target:null,mm:0,capturedMm,reason:'Os talhões dispensam rega hoje.'};
  if (!aboveFreezing) last.reason = 'A rega está suspensa pelo frio.';
  else if (candidate && tankMm<=0) last.reason = 'Talhão seco, cisterna vazia.';
  else if (candidate) {
    const cell = world.cells[candidate.index];
    const mm = Math.min(tankMm,gardenPolicy.dailyWorkMm,gardenPolicy.targetWaterMm-cell.soil.water);
    tankMm -= mm;
    cell.soil.water += mm;
    candidate.waterAfterMm = cell.soil.water;
    last = {action:'irrigate',target:candidate.index,mm,capturedMm,
            reason:'Rega pela umidade medida e pela perda aprendida no talhão.'};
  }
  world.steward = {id:previous.id,home,day:world.day,tankMm,plots,last};
  return world.steward;
}

return {validateSteward, stepSteward};
})();
const us_farm = (() => {
// Field actions exchange kg of C/N with the CP-10 vegetation pools (kg/m²).
const {initFlora,floraAdvance,floraHarvest,decodeFlora,floraReport} = us_flora;
const {profile} = us_world;
const {stepSteward,validateSteward} = us_steward;

const area = profile.cellM ** 2;
const initialStarts = 6;
const startC = 0.8; // kg C per batch of vegetative starts, a gameplay parameter.
const startN = startC / 18;
const nonnegative = n => Number.isFinite(n) && n >= 0;

function bedIndices(world) {
  const home = Math.floor(world.h/2)*world.w + Math.floor(world.w/2);
  return [home,home+1,home+world.w];
}

function createFarm(w=8,h=7,seed=4801) {
  const farm = initFlora(w,h,seed,4);
  // Initialize the spring scenario on April 10 of a non-leap calendar.
  farm.world.day = 99;
  const plots = bedIndices(farm.world).map(index => {
    const s = farm.world.cells[index].soil;
    s.litterC += s.plantC;
    s.litterN += s.plantN;
    s.plantC = s.plantN = s.grassCarbon = s.grassNitrogen = s.legumeCarbon = s.legumeNitrogen = 0;
    return {index,plantedDay:null,cutDay:null};
  });
  farm.garden = {schema:1, plots, stock:{starts:initialStarts,cropC:0,cropN:0}};
  return stepFarm(farm);
}

function stepFarm(farm) {
  const next = floraAdvance(farm);
  stepSteward(next.world);
  return next;
}

function setPlot(farm,plot,stock) {
  return {...farm,garden:{...farm.garden,stock,
    plots:farm.garden.plots.map(p => p.index===plot.index ? plot : p)}};
}

function plantFarm(farm,index) {
  const plot = farm.garden.plots.find(p => p.index===index);
  if (!plot) return {farm,ok:false,message:'Aproxime-se de um dos canteiros.'};
  if (plot.plantedDay!==null) return {farm,ok:false,message:'Este canteiro já está plantado.'};
  const stock = farm.garden.stock;
  if (stock.starts<1) return {farm,ok:false,message:'Os lotes de mudas acabaram.'};
  const cells = farm.world.cells.slice(), cell = cells[index], soil = {...cell.soil};
  if (soil.snow>0) return {farm,ok:false,message:'Aguarde o degelo para plantar.'};
  soil.legumeCarbon += startC/area;
  soil.legumeNitrogen += startN/area;
  soil.plantC = soil.grassCarbon+soil.legumeCarbon;
  soil.plantN = soil.grassNitrogen+soil.legumeNitrogen;
  cells[index] = {...cell,soil};
  const next = setPlot({...farm,world:{...farm.world,cells}},{...plot,plantedDay:farm.world.day},
    {...stock,starts:stock.starts-1});
  return {farm:next,ok:true,message:'Mudas de leguminosa plantadas.'};
}

function harvestFarm(farm,index) {
  const plot = farm.garden.plots.find(p => p.index===index);
  if (!plot || plot.plantedDay===null) return {farm,ok:false,message:'Plante um canteiro para colher.'};
  const days = farm.world.day-(plot.cutDay ?? plot.plantedDay);
  const soil = farm.world.cells[index].soil;
  if (cropStatus(farm,index).kind!=='ready') {
    return {farm,ok:false,message:'Aguarde o crescimento do canteiro para cortar a forragem.'};
  }
  // Retain viable foliage for regrowth. The foraging agents see the reduced stock next tick.
  const next = floraHarvest(farm,index,.35), stock = farm.garden.stock;
  const C = next.foodLedger.harvestC-farm.foodLedger.harvestC;
  const N = next.foodLedger.harvestN-farm.foodLedger.harvestN;
  return {farm:setPlot(next,{...plot,cutDay:farm.world.day},
    {...stock,cropC:stock.cropC+C,cropN:stock.cropN+N}),ok:true,
    message:'Forragem guardada. A vegetação remanescente pode rebrotar.'};
}


// The shared cistern is part of world.totals; transfer water instead of creating it.
function waterFarm(farm,index) {
  const plot=farm.garden.plots.find(p=>p.index===index);
  if(!plot || plot.plantedDay===null)return {farm,ok:false,message:'Plante um canteiro antes de regar.'};
  const world=farm.world, steward=world.steward, cell=world.cells[index], soil=cell.soil;
  if(soil.snow>0 || !world.last?.climate || world.last.climate.tempC-(cell.z-profile.stationElevationM)*.0065<=0)
    return {farm,ok:false,message:'Aguarde o degelo para regar.'};
  const mm=Math.min(steward?.tankMm??0,0.4,Math.max(0,75-soil.water));
  if(mm<=1e-12)return {farm,ok:false,message:soil.water>=75?'O solo já está úmido.':'Cisterna vazia. Aguarde a chuva.'};
  const water=soil.water+mm, cells=world.cells.slice();
  cells[index]={...cell,soil:{...soil,water}};
  const updated={...steward,tankMm:steward.tankMm-mm,
    plots:steward.plots.map(p=>p.index===index?{...p,waterAfterMm:water}:p)};
  const garden={...farm.garden,manualWaterL:(farm.garden.manualWaterL??0)+mm*area};
  return {farm:{...farm,garden,world:{...world,cells,steward:updated}},ok:true,
    message:'Rega: '+(mm*area).toFixed(0)+' litros retirados da cisterna.'};
}


// Source water must already be present in the selected hydrological cell.
function collectFarmWater(farm,index) {
  const w=farm.world, c=w.cells[index], s=w.steward;
  if(!Number.isInteger(index)||!c||!s)return {farm,ok:false,message:'Fonte indisponível.'};
  if(!w.last?.climate || w.last.climate.tempC-(c.z-profile.stationElevationM)*.0065<=0)
    return {farm,ok:false,message:'A água superficial está congelada.'};
  const mm=Math.min(c.surface,0.4,Math.max(0,4-s.tankMm));
  if(mm<=1e-12)return {farm,ok:false,message:s.tankMm>=4?'Cisterna cheia.':'Não há água disponível neste trecho.'};
  const cells=w.cells.slice();cells[index]={...c,surface:c.surface-mm};
  return {farm:{...farm,world:{...w,cells,steward:{...s,tankMm:s.tankMm+mm}},
    garden:{...farm.garden,collectedWaterL:(farm.garden.collectedWaterL??0)+mm*area}},ok:true,
    message:'Água coletada: '+(mm*area).toFixed(0)+' L para a cisterna.'};
}
// Cut forage is an internal stock, not new fertilizer. Decomposers process the returned litter.
function mulchFarm(farm,index) {
  const p=farm.garden.plots.find(p=>p.index===index),s=farm.garden.stock;
  if(!p)return {farm,ok:false,message:'A cobertura deve ser aplicada a um canteiro.'};
  if(farm.world.cells[index].soil.snow>0)return {farm,ok:false,message:'Aguarde o degelo.'};
  if(s.cropC<=1e-12)return {farm,ok:false,message:'Não há forragem armazenada.'};
  const C=Math.min(s.cropC,0.5),N=s.cropN*C/s.cropC;
  const cells=farm.world.cells.slice(),c=cells[index];
  cells[index]={...c,soil:{...c.soil,litterC:c.soil.litterC+C/area,litterN:c.soil.litterN+N/area}};
  const stock={...s,cropC:s.cropC-C,cropN:Math.max(0,s.cropN-N)};
  const garden={...farm.garden,stock,mulchedC:(farm.garden.mulchedC??0)+C,mulchedN:(farm.garden.mulchedN??0)+N};
  return {farm:{...farm,garden,world:{...farm.world,cells}},ok:true,message:'Cobertura orgânica aplicada. A decomposição liberará nutrientes gradualmente.'};
}
function cropStatus(farm,index) {
  const p=farm.garden.plots.find(p=>p.index===index);
  if(!p)return {kind:'outside',days:0,progress:0};
  if(p.plantedDay===null)return {kind:'empty',days:0,progress:0};
  const s=farm.world.cells[index].soil,days=farm.world.day-(p.cutDay??p.plantedDay);
  const progress=Math.min(1,days/14,s.legumeCarbon*area/(startC*1.5));
  return {kind:progress>=1&&s.snow===0?'ready':s.snow>0?'frozen':'growing',days,progress};
}

function farmReport(farm) {
  const base = floraReport(farm), s = farm.garden.stock, planted = initialStarts-s.starts;
  return {...base,storedCarbonKg:s.cropC+s.starts*startC,storedNitrogenKg:s.cropN+s.starts*startN,
    residualC:base.residualC+planted*startC+(farm.garden.mulchedC??0)+(farm.livestock?.ledger.manureC??0)-(farm.livestock?.ledger.grazedC??0)+(farm.predation?.ledger.meatReturnedC??0)+(farm.predation?.ledger.carcassDecayC??0)+faunaSoilBoundary(farm,'C'),residualN:base.residualN+planted*startN+(farm.garden.mulchedN??0)+(farm.livestock?.ledger.manureN??0)-(farm.livestock?.ledger.grazedN??0)+(farm.predation?.ledger.meatReturnedN??0)+(farm.predation?.ledger.carcassDecayN??0)+faunaSoilBoundary(farm,'N')};
}

function validateFarm(farm) {
  decodeFlora(JSON.stringify(farm));
  validateSteward(farm.world);
  const g=farm.garden, s=g?.stock, indices=bedIndices(farm.world);
  if (g?.schema!==1 || !s || !Number.isInteger(s.starts) || s.starts<0 || s.starts>initialStarts ||
      !nonnegative(s.cropC) || !nonnegative(s.cropN) || !nonnegative(g.manualWaterL??0) || !nonnegative(g.collectedWaterL??0) ||
      !nonnegative(g.mulchedC??0) || !nonnegative(g.mulchedN??0) ||
      Math.abs(s.cropC+(g.mulchedC??0)+(g.fedC??0)-farm.foodLedger.harvestC)>1e-8 || Math.abs(s.cropN+(g.mulchedN??0)+(g.fedN??0)-farm.foodLedger.harvestN)>1e-8 ||
      !Array.isArray(g.plots) || g.plots.length!==indices.length) throw Error('Estoque ou canteiros inválidos.');
  let planted=0;
  for (const [i,p] of g.plots.entries()) {
    if (p?.index!==indices[i] || p.plantedDay!==null &&
        (!Number.isInteger(p.plantedDay) || p.plantedDay<0 || p.plantedDay>farm.world.day) ||
        p.cutDay!==null && (!Number.isInteger(p.cutDay) || p.plantedDay===null ||
        p.cutDay<p.plantedDay+3 || p.cutDay>farm.world.day)) throw Error('Histórico de plantio inválido.');
    if (p.plantedDay!==null) planted++;
  }
  if (s.starts+planted!==initialStarts) throw Error('Inventário de mudas inconsistente.');
  return true;
}

return {createFarm, stepFarm, plantFarm, harvestFarm, waterFarm, collectFarmWater, mulchFarm, cropStatus, farmReport, validateFarm};
})();
const {weather,profile} = us_world;
const {createFarm,stepFarm,plantFarm,harvestFarm,waterFarm,collectFarmWater,mulchFarm,cropStatus,validateFarm} = us_farm;
const HERO = {"atlas":{"walk":{"down":[{"id":"158d1b4de1e3b6361b","w":41,"h":80,"ax":20.46,"ay":76.15,"mirror":false},{"id":"296cc20706d6ebe985","w":45,"h":84,"ax":25.29,"ay":79.56,"mirror":false},{"id":"7ea50768a88d203f88","w":41,"h":82,"ax":17.33,"ay":78.99,"mirror":false},{"id":"b8d27b8ca6d13ed682","w":43,"h":82,"ax":19.18,"ay":78.55,"mirror":false}],"left":[{"id":"aa8cfa6217a90f2b64","w":37,"h":77,"ax":19.18,"ay":73.6,"mirror":false},{"id":"182a337d32f5433f07","w":45,"h":76,"ax":20.17,"ay":71.04,"mirror":false},{"id":"41d72d65f5b0aa0566","w":38,"h":76,"ax":21.31,"ay":72.17,"mirror":false},{"id":"47a57199cc2a5bdd8a","w":45,"h":75,"ax":21.6,"ay":69.62,"mirror":false}],"right":[{"id":"17b60efedcfec97b52","w":36,"h":77,"ax":18.04,"ay":73.03,"mirror":false},{"id":"8a7fb55e79b66c37a0","w":44,"h":77,"ax":23.02,"ay":72.08,"mirror":false},{"id":"c21311b91d28ae1002","w":36,"h":77,"ax":14.92,"ay":73.88,"mirror":false},{"id":"4eea21dba7e140399d","w":46,"h":77,"ax":25.01,"ay":71.89,"mirror":false}],"up":[{"id":"f8cf675e170a3dab2f","w":41,"h":80,"ax":18.75,"ay":75.58,"mirror":false},{"id":"08446b646b67453051","w":41,"h":83,"ax":23.87,"ay":75.3,"mirror":false},{"id":"43bd239be3f12593f5","w":41,"h":79,"ax":18.47,"ay":74.73,"mirror":false},{"id":"6799b451a4c9f26527","w":42,"h":82,"ax":25.15,"ay":73.03,"mirror":false}]},"run":{"down":[{"id":"v21f2b34fa27516357a","w":47,"h":83,"ax":25.57,"ay":75.87,"mirror":false,"scale":1},{"id":"v21d752749849038166","w":44,"h":83,"ax":23.52,"ay":79.28,"mirror":false,"scale":1},{"id":"v21d442b85720b1c8e1","w":44,"h":83,"ax":23.01,"ay":77.86,"mirror":false,"scale":1},{"id":"v21da36fb2ef7426830","w":43,"h":79,"ax":19.83,"ay":75.02,"mirror":false,"scale":1}],"left":[{"id":"v210b0a887fe307fca3","w":61,"h":82,"ax":29.86,"ay":75.87,"mirror":false,"scale":1},{"id":"v21876939ede09b8c7d","w":36,"h":80,"ax":20.11,"ay":76.15,"mirror":false,"scale":1},{"id":"v21346c29bc938c7818","w":66,"h":80,"ax":29.57,"ay":74.45,"mirror":false,"scale":1},{"id":"v211b24303106966e86","w":37,"h":80,"ax":20.17,"ay":76.61,"mirror":false,"scale":1}],"right":[{"id":"v21d78fabaa648b1b12","w":61,"h":82,"ax":31.45,"ay":77.01,"mirror":false,"scale":1},{"id":"v2114352a96354274c5","w":38,"h":81,"ax":17.05,"ay":78.25,"mirror":false,"scale":1},{"id":"v21223cf4a752a00323","w":63,"h":77,"ax":28.4,"ay":71.61,"mirror":false,"scale":1},{"id":"v21d082afec61e8c0eb","w":39,"h":81,"ax":13.86,"ay":77.01,"mirror":false,"scale":1}],"up":[{"id":"v21cedc31a218f063d9","w":43,"h":82,"ax":24.15,"ay":77.57,"mirror":false,"scale":1},{"id":"v213081ca5e8562015e","w":44,"h":84,"ax":18.54,"ay":77.01,"mirror":false,"scale":1},{"id":"v21ddc6e85960255b8d","w":42,"h":84,"ax":18.48,"ay":78.99,"mirror":false,"scale":1},{"id":"v21bcf32d8d2b0bc5a7","w":41,"h":81,"ax":23.5,"ay":74.45,"mirror":false,"scale":1}]},"water":{"down":[{"id":"576c44d053bedb0fa2","w":44,"h":79,"ax":25.57,"ay":75.02,"mirror":false},{"id":"53481474b339466431","w":41,"h":84,"ax":24.44,"ay":74.86,"mirror":false},{"id":"026b11884eae9998ff","w":45,"h":79,"ax":25.72,"ay":74.73,"mirror":false}],"left":[{"id":"d08e697f61bf970c8f","w":43,"h":81,"ax":26.99,"ay":76.44,"mirror":false},{"id":"1f4aec60fdd0046746","w":62,"h":81,"ax":44.75,"ay":76.15,"mirror":false},{"id":"3b57720a2ca935790b","w":37,"h":81,"ax":23.87,"ay":76.44,"mirror":false}],"right":[{"id":"652a423fdf4c37ee73","w":36,"h":80,"ax":17.05,"ay":75.02,"mirror":false},{"id":"54de31dfbcae9fd4bc","w":59,"h":80,"ax":12.36,"ay":74.73,"mirror":false},{"id":"3ac416859ed0ad5b77","w":32,"h":80,"ax":16.62,"ay":75.3,"mirror":false}],"up":[{"id":"9e7b2ced7ff5fdcfa3","w":45,"h":85,"ax":19.89,"ay":79.28,"mirror":false},{"id":"4bc7dc7aaceced081f","w":60,"h":85,"ax":19.75,"ay":79.56,"mirror":false},{"id":"bbbc668f0b9ab5f0ab","w":44,"h":84,"ax":19.75,"ay":78.99,"mirror":false}]},"axe":{"down":[{"id":"5039caf5e637801604","w":128,"h":128,"ax":64,"ay":101,"mirror":false,"scale":1},{"id":"855b39761a3e899284","w":128,"h":128,"ax":64,"ay":101,"mirror":false,"scale":1},{"id":"d93f39f4075d523a79","w":128,"h":128,"ax":64,"ay":101,"mirror":false,"scale":1},{"id":"9d79949eabc3429b40","w":128,"h":128,"ax":64,"ay":101,"mirror":false,"scale":1},{"id":"8e21ecb10808ae6170","w":128,"h":128,"ax":64,"ay":101,"mirror":false,"scale":1},{"id":"a3d8c6f12f07a0bc5f","w":128,"h":128,"ax":64,"ay":101,"mirror":false,"scale":1},{"id":"27833e3890808993f3","w":128,"h":128,"ax":64,"ay":101,"mirror":false,"scale":1}],"right":[{"id":"91541c3e4dea72f878","w":128,"h":128,"ax":64,"ay":101,"mirror":false,"scale":1},{"id":"3f3eeba58e8462a40e","w":128,"h":128,"ax":64,"ay":101,"mirror":false,"scale":1},{"id":"f665501e404b7a60be","w":128,"h":128,"ax":64,"ay":101,"mirror":false,"scale":1},{"id":"24a78aa474641db148","w":128,"h":128,"ax":64,"ay":101,"mirror":false,"scale":1},{"id":"92038e62f541c0c304","w":128,"h":128,"ax":64,"ay":101,"mirror":false,"scale":1},{"id":"bedf6336a5ed1181fd","w":128,"h":128,"ax":64,"ay":101,"mirror":false,"scale":1}],"up":[{"id":"87fc180a9113a2aeee","w":128,"h":128,"ax":64,"ay":101,"mirror":false,"scale":1},{"id":"939d77b89467fd316b","w":128,"h":128,"ax":64,"ay":101,"mirror":false,"scale":1},{"id":"68b02ee20ba42e12c6","w":128,"h":128,"ax":64,"ay":101,"mirror":false,"scale":1},{"id":"eacb4d8942a0868808","w":128,"h":128,"ax":64,"ay":101,"mirror":false,"scale":1},{"id":"92a336e0684cacefec","w":128,"h":128,"ax":64,"ay":101,"mirror":false,"scale":1},{"id":"bdbe2395687b6edb0e","w":128,"h":128,"ax":64,"ay":101,"mirror":false,"scale":1}],"left":[{"id":"f4c2ab6c0f49ccea2b","w":128,"h":128,"ax":64,"ay":101,"mirror":false,"scale":1},{"id":"f095a3ec007f63a41d","w":128,"h":128,"ax":64,"ay":101,"mirror":false,"scale":1},{"id":"c12d01563123633038","w":128,"h":128,"ax":64,"ay":101,"mirror":false,"scale":1},{"id":"74d745f72bac029933","w":128,"h":128,"ax":64,"ay":101,"mirror":false,"scale":1},{"id":"2c306d3011ffd5c70a","w":128,"h":128,"ax":64,"ay":101,"mirror":false,"scale":1},{"id":"331e1b9d1369fac0c9","w":128,"h":128,"ax":64,"ay":101,"mirror":false,"scale":1}]},"sickle":{"down":[{"id":"v21e5409a92072257bd","w":55,"h":82,"ax":32.59,"ay":77.57,"mirror":false,"scale":1},{"id":"v21125bbdef8f7fbf63","w":67,"h":80,"ax":24.93,"ay":71.31,"mirror":false,"scale":1},{"id":"v2190f501095d91308f","w":66,"h":82,"ax":33.25,"ay":77.57,"mirror":false,"scale":1}],"right":[{"id":"v219f8fc106428b56e5","w":55,"h":74,"ax":19.35,"ay":71.97,"mirror":false,"scale":1.06},{"id":"v213e15c141a1264b13","w":60,"h":73,"ax":19.93,"ay":70.96,"mirror":false,"scale":1.06},{"id":"v211328438ac20deb62","w":67,"h":75,"ax":25.85,"ay":72.95,"mirror":false,"scale":1.06},{"id":"v21e53e9555b3e8f589","w":70,"h":74,"ax":24.9,"ay":70.93,"mirror":false,"scale":1.06},{"id":"v2179cb9540ae907fcd","w":70,"h":70,"ax":23.57,"ay":67.61,"mirror":false,"scale":1.06},{"id":"v21066f2ead38422b09","w":48,"h":74,"ax":18.67,"ay":72.64,"mirror":false,"scale":1.06}],"up":[{"id":"v21fc629d56cd737425","w":52,"h":83,"ax":20.74,"ay":78.43,"mirror":false,"scale":1},{"id":"v218c8f767e3a6d099e","w":82,"h":82,"ax":55.91,"ay":77.01,"mirror":false,"scale":1},{"id":"v2120d0eac4b433ea09","w":56,"h":83,"ax":21.6,"ay":78.71,"mirror":false,"scale":1}],"left":[{"id":"v211d669baefdd533c0","w":55,"h":74,"ax":34.15,"ay":71.97,"mirror":true,"scale":1.06},{"id":"v2163b39a87d0f05c06","w":60,"h":73,"ax":33.57,"ay":70.96,"mirror":true,"scale":1.06},{"id":"v2114b587da099d2d73","w":67,"h":75,"ax":40.15,"ay":72.95,"mirror":true,"scale":1.06},{"id":"v21056c60f756e0c18d","w":70,"h":74,"ax":46.1,"ay":70.93,"mirror":true,"scale":1.06},{"id":"v21191c739aa6d480ad","w":70,"h":70,"ax":41.43,"ay":67.61,"mirror":true,"scale":1.06},{"id":"v21edd18bde66c46039","w":48,"h":74,"ax":28.33,"ay":72.64,"mirror":true,"scale":1.06}]},"swimPants":{"down":[{"id":"68b42610fee1ea4b6b","w":68,"h":80,"ax":34.38,"ay":33.84,"mirror":false},{"id":"a15508700eb93ff4ac","w":80,"h":81,"ax":40.07,"ay":34.19,"mirror":false},{"id":"29bbdcce64dde72622","w":88,"h":81,"ax":44.61,"ay":34.31,"mirror":false},{"id":"994fcbac541e8852f9","w":69,"h":81,"ax":34.95,"ay":34.08,"mirror":false}],"right":[{"id":"b2cd8e28ef3417c2b6","w":68,"h":73,"ax":40.07,"ay":30.85,"mirror":false},{"id":"dc683ead0e6de8a7ac","w":82,"h":75,"ax":47.74,"ay":31.69,"mirror":false},{"id":"f6a11a5e39fbb7921c","w":89,"h":74,"ax":50.3,"ay":31.21,"mirror":false},{"id":"e8ac17a78a99ca9f00","w":68,"h":74,"ax":41.77,"ay":31.33,"mirror":false}],"up":[{"id":"9d148793696c0eefae","w":66,"h":78,"ax":31.54,"ay":32.67,"mirror":false},{"id":"5c86e7686b4fa93ec7","w":78,"h":79,"ax":38.64,"ay":33.15,"mirror":false},{"id":"437060a7013d82597e","w":88,"h":80,"ax":43.48,"ay":33.51,"mirror":false},{"id":"33040dafa612bf2042","w":67,"h":78,"ax":33.25,"ay":32.67,"mirror":false}],"left":[{"id":"31e64221825325ca43","w":68,"h":73,"ax":27.56,"ay":30.85,"mirror":false},{"id":"55fc40eead76aec2a2","w":82,"h":75,"ax":34.38,"ay":31.69,"mirror":false},{"id":"0ace276465c787d062","w":89,"h":74,"ax":38.64,"ay":31.21,"mirror":false},{"id":"59535171cd1d9a0272","w":68,"h":74,"ax":26.43,"ay":31.33,"mirror":false}]},"idle":{"down":[{"id":"158d1b4de1e3b6361b","w":41,"h":80,"ax":20.46,"ay":76.15,"mirror":false}],"left":[{"id":"aa8cfa6217a90f2b64","w":37,"h":77,"ax":19.18,"ay":73.6,"mirror":false}],"right":[{"id":"17b60efedcfec97b52","w":36,"h":77,"ax":18.04,"ay":73.03,"mirror":false}],"up":[{"id":"f8cf675e170a3dab2f","w":41,"h":80,"ax":18.75,"ay":75.58,"mirror":false}]},"hoe":{"down":[{"id":"db3414a5e8867db5ab","w":128,"h":128,"ax":64,"ay":101,"mirror":false,"scale":1},{"id":"a14d9b0cd637b70715","w":128,"h":128,"ax":64,"ay":101,"mirror":false,"scale":1},{"id":"814acc7f549bc61e3f","w":128,"h":128,"ax":64,"ay":101,"mirror":false,"scale":1},{"id":"552777310a0cd4dddc","w":128,"h":128,"ax":64,"ay":101,"mirror":false,"scale":1},{"id":"741555b2e6e8393987","w":128,"h":128,"ax":64,"ay":101,"mirror":false,"scale":1},{"id":"c04b71ebc2f03073a7","w":128,"h":128,"ax":64,"ay":101,"mirror":false,"scale":1}],"right":[{"id":"7580480fccce79dc57","w":128,"h":128,"ax":64,"ay":101,"mirror":false,"scale":1},{"id":"c846f3d7062e8d7fd0","w":128,"h":128,"ax":64,"ay":101,"mirror":false,"scale":1},{"id":"264cc5dc023970466e","w":128,"h":128,"ax":64,"ay":101,"mirror":false,"scale":1},{"id":"56c8c1c6f81cc9a998","w":128,"h":128,"ax":64,"ay":101,"mirror":false,"scale":1},{"id":"a521375c8b84f4f0ba","w":128,"h":128,"ax":64,"ay":101,"mirror":false,"scale":1},{"id":"49db769305b5f4cc2e","w":128,"h":128,"ax":64,"ay":101,"mirror":false,"scale":1}],"up":[{"id":"e3d88e8cfb3c980a6d","w":128,"h":128,"ax":64,"ay":101,"mirror":false,"scale":1},{"id":"d9cdf1341297f2ece6","w":128,"h":128,"ax":64,"ay":101,"mirror":false,"scale":1},{"id":"49a872aa61e76867b0","w":128,"h":128,"ax":64,"ay":101,"mirror":false,"scale":1},{"id":"4e3de03791950f1b12","w":128,"h":128,"ax":64,"ay":101,"mirror":false,"scale":1},{"id":"f07ba7fd1c5ead24e3","w":128,"h":128,"ax":64,"ay":101,"mirror":false,"scale":1},{"id":"c57493c3ac9933ea59","w":128,"h":128,"ax":64,"ay":101,"mirror":false,"scale":1}],"left":[{"id":"d449b8e1b9fc81927c","w":128,"h":128,"ax":64,"ay":101,"mirror":false,"scale":1},{"id":"5bf7c98039b3bd6263","w":128,"h":128,"ax":64,"ay":101,"mirror":false,"scale":1},{"id":"87c7a8504aa7e107d4","w":128,"h":128,"ax":64,"ay":101,"mirror":false,"scale":1},{"id":"bc2d6e5b55ad036c7a","w":128,"h":128,"ax":64,"ay":101,"mirror":false,"scale":1},{"id":"b392e34b82a904f140","w":128,"h":128,"ax":64,"ay":101,"mirror":false,"scale":1},{"id":"80606094883b6fdba3","w":128,"h":128,"ax":64,"ay":101,"mirror":false,"scale":1}]}},"images":{"6799b451a4c9f26527":"data:image/png;base64,@@ASSET:img_001.png@@","d93f39f4075d523a79":"data:image/png;base64,@@ASSET:img_002.png@@","v21edd18bde66c46039":"data:image/png;base64,@@ASSET:img_003.png@@","c12d01563123633038":"data:image/png;base64,@@ASSET:img_004.png@@","b2cd8e28ef3417c2b6":"data:image/png;base64,@@ASSET:img_005.png@@","v21056c60f756e0c18d":"data:image/png;base64,@@ASSET:img_006.png@@","f4c2ab6c0f49ccea2b":"data:image/png;base64,@@ASSET:img_007.png@@","v21125bbdef8f7fbf63":"data:image/png;base64,@@ASSET:img_008.png@@","v2163b39a87d0f05c06":"data:image/png;base64,@@ASSET:img_009.png@@","v21191c739aa6d480ad":"data:image/png;base64,@@ASSET:img_010.png@@","0ace276465c787d062":"data:image/png;base64,@@ASSET:img_011.png@@","v210b0a887fe307fca3":"data:image/png;base64,@@ASSET:img_012.png@@","v21223cf4a752a00323":"data:image/png;base64,@@ASSET:img_013.png@@","9e7b2ced7ff5fdcfa3":"data:image/png;base64,@@ASSET:img_014.png@@","a15508700eb93ff4ac":"data:image/png;base64,@@ASSET:img_015.png@@","e8ac17a78a99ca9f00":"data:image/png;base64,@@ASSET:img_016.png@@","v21ddc6e85960255b8d":"data:image/png;base64,@@ASSET:img_017.png@@","939d77b89467fd316b":"data:image/png;base64,@@ASSET:img_018.png@@","652a423fdf4c37ee73":"data:image/png;base64,@@ASSET:img_019.png@@","9d148793696c0eefae":"data:image/png;base64,@@ASSET:img_020.png@@","41d72d65f5b0aa0566":"data:image/png;base64,@@ASSET:img_021.png@@","182a337d32f5433f07":"data:image/png;base64,@@ASSET:img_022.png@@","aa8cfa6217a90f2b64":"data:image/png;base64,@@ASSET:img_023.png@@","f665501e404b7a60be":"data:image/png;base64,@@ASSET:img_024.png@@","4eea21dba7e140399d":"data:image/png;base64,@@ASSET:img_025.png@@","54de31dfbcae9fd4bc":"data:image/png;base64,@@ASSET:img_026.png@@","8e21ecb10808ae6170":"data:image/png;base64,@@ASSET:img_027.png@@","29bbdcce64dde72622":"data:image/png;base64,@@ASSET:img_028.png@@","59535171cd1d9a0272":"data:image/png;base64,@@ASSET:img_029.png@@","v21d442b85720b1c8e1":"data:image/png;base64,@@ASSET:img_030.png@@","576c44d053bedb0fa2":"data:image/png;base64,@@ASSET:img_031.png@@","55fc40eead76aec2a2":"data:image/png;base64,@@ASSET:img_032.png@@","158d1b4de1e3b6361b":"data:image/png;base64,@@ASSET:img_033.png@@","92038e62f541c0c304":"data:image/png;base64,@@ASSET:img_034.png@@","5039caf5e637801604":"data:image/png;base64,@@ASSET:img_035.png@@","v2190f501095d91308f":"data:image/png;base64,@@ASSET:img_036.png@@","68b42610fee1ea4b6b":"data:image/png;base64,@@ASSET:img_037.png@@","bbbc668f0b9ab5f0ab":"data:image/png;base64,@@ASSET:img_038.png@@","v211d669baefdd533c0":"data:image/png;base64,@@ASSET:img_039.png@@","v219f8fc106428b56e5":"data:image/png;base64,@@ASSET:img_040.png@@","v21bcf32d8d2b0bc5a7":"data:image/png;base64,@@ASSET:img_041.png@@","1f4aec60fdd0046746":"data:image/png;base64,@@ASSET:img_042.png@@","eacb4d8942a0868808":"data:image/png;base64,@@ASSET:img_043.png@@","026b11884eae9998ff":"data:image/png;base64,@@ASSET:img_044.png@@","v21d082afec61e8c0eb":"data:image/png;base64,@@ASSET:img_045.png@@","3b57720a2ca935790b":"data:image/png;base64,@@ASSET:img_046.png@@","3ac416859ed0ad5b77":"data:image/png;base64,@@ASSET:img_047.png@@","331e1b9d1369fac0c9":"data:image/png;base64,@@ASSET:img_048.png@@","v21d752749849038166":"data:image/png;base64,@@ASSET:img_049.png@@","v21e53e9555b3e8f589":"data:image/png;base64,@@ASSET:img_050.png@@","43bd239be3f12593f5":"data:image/png;base64,@@ASSET:img_051.png@@","437060a7013d82597e":"data:image/png;base64,@@ASSET:img_052.png@@","f095a3ec007f63a41d":"data:image/png;base64,@@ASSET:img_053.png@@","b8d27b8ca6d13ed682":"data:image/png;base64,@@ASSET:img_054.png@@","dc683ead0e6de8a7ac":"data:image/png;base64,@@ASSET:img_055.png@@","v21fc629d56cd737425":"data:image/png;base64,@@ASSET:img_056.png@@","08446b646b67453051":"data:image/png;base64,@@ASSET:img_057.png@@","17b60efedcfec97b52":"data:image/png;base64,@@ASSET:img_058.png@@","c21311b91d28ae1002":"data:image/png;base64,@@ASSET:img_059.png@@","v213e15c141a1264b13":"data:image/png;base64,@@ASSET:img_060.png@@","v21cedc31a218f063d9":"data:image/png;base64,@@ASSET:img_061.png@@","v2120d0eac4b433ea09":"data:image/png;base64,@@ASSET:img_062.png@@","v2114b587da099d2d73":"data:image/png;base64,@@ASSET:img_063.png@@","v21f2b34fa27516357a":"data:image/png;base64,@@ASSET:img_064.png@@","2c306d3011ffd5c70a":"data:image/png;base64,@@ASSET:img_065.png@@","31e64221825325ca43":"data:image/png;base64,@@ASSET:img_066.png@@","bdbe2395687b6edb0e":"data:image/png;base64,@@ASSET:img_067.png@@","v21da36fb2ef7426830":"data:image/png;base64,@@ASSET:img_068.png@@","4bc7dc7aaceced081f":"data:image/png;base64,@@ASSET:img_069.png@@","5c86e7686b4fa93ec7":"data:image/png;base64,@@ASSET:img_070.png@@","24a78aa474641db148":"data:image/png;base64,@@ASSET:img_071.png@@","296cc20706d6ebe985":"data:image/png;base64,@@ASSET:img_072.png@@","v211b24303106966e86":"data:image/png;base64,@@ASSET:img_073.png@@","v213081ca5e8562015e":"data:image/png;base64,@@ASSET:img_074.png@@","v2114352a96354274c5":"data:image/png;base64,@@ASSET:img_075.png@@","87fc180a9113a2aeee":"data:image/png;base64,@@ASSET:img_076.png@@","bedf6336a5ed1181fd":"data:image/png;base64,@@ASSET:img_077.png@@","8a7fb55e79b66c37a0":"data:image/png;base64,@@ASSET:img_078.png@@","91541c3e4dea72f878":"data:image/png;base64,@@ASSET:img_079.png@@","3f3eeba58e8462a40e":"data:image/png;base64,@@ASSET:img_080.png@@","v21d78fabaa648b1b12":"data:image/png;base64,@@ASSET:img_081.png@@","53481474b339466431":"data:image/png;base64,@@ASSET:img_082.png@@","74d745f72bac029933":"data:image/png;base64,@@ASSET:img_083.png@@","994fcbac541e8852f9":"data:image/png;base64,@@ASSET:img_084.png@@","27833e3890808993f3":"data:image/png;base64,@@ASSET:img_085.png@@","v21876939ede09b8c7d":"data:image/png;base64,@@ASSET:img_086.png@@","v21066f2ead38422b09":"data:image/png;base64,@@ASSET:img_087.png@@","v218c8f767e3a6d099e":"data:image/png;base64,@@ASSET:img_088.png@@","f6a11a5e39fbb7921c":"data:image/png;base64,@@ASSET:img_089.png@@","v2179cb9540ae907fcd":"data:image/png;base64,@@ASSET:img_090.png@@","7ea50768a88d203f88":"data:image/png;base64,@@ASSET:img_091.png@@","a3d8c6f12f07a0bc5f":"data:image/png;base64,@@ASSET:img_092.png@@","v21346c29bc938c7818":"data:image/png;base64,@@ASSET:img_093.png@@","v21e5409a92072257bd":"data:image/png;base64,@@ASSET:img_094.png@@","9d79949eabc3429b40":"data:image/png;base64,@@ASSET:img_095.png@@","68b02ee20ba42e12c6":"data:image/png;base64,@@ASSET:img_096.png@@","47a57199cc2a5bdd8a":"data:image/png;base64,@@ASSET:img_097.png@@","855b39761a3e899284":"data:image/png;base64,@@ASSET:img_098.png@@","f8cf675e170a3dab2f":"data:image/png;base64,@@ASSET:img_099.png@@","d08e697f61bf970c8f":"data:image/png;base64,@@ASSET:img_100.png@@","92a336e0684cacefec":"data:image/png;base64,@@ASSET:img_101.png@@","33040dafa612bf2042":"data:image/png;base64,@@ASSET:img_102.png@@","v211328438ac20deb62":"data:image/png;base64,@@ASSET:img_103.png@@","db3414a5e8867db5ab":"data:image/png;base64,@@ASSET:img_104.png@@","a14d9b0cd637b70715":"data:image/png;base64,@@ASSET:img_105.png@@","814acc7f549bc61e3f":"data:image/png;base64,@@ASSET:img_106.png@@","552777310a0cd4dddc":"data:image/png;base64,@@ASSET:img_107.png@@","741555b2e6e8393987":"data:image/png;base64,@@ASSET:img_108.png@@","c04b71ebc2f03073a7":"data:image/png;base64,@@ASSET:img_109.png@@","7580480fccce79dc57":"data:image/png;base64,@@ASSET:img_110.png@@","c846f3d7062e8d7fd0":"data:image/png;base64,@@ASSET:img_111.png@@","264cc5dc023970466e":"data:image/png;base64,@@ASSET:img_112.png@@","56c8c1c6f81cc9a998":"data:image/png;base64,@@ASSET:img_113.png@@","a521375c8b84f4f0ba":"data:image/png;base64,@@ASSET:img_114.png@@","49db769305b5f4cc2e":"data:image/png;base64,@@ASSET:img_115.png@@","e3d88e8cfb3c980a6d":"data:image/png;base64,@@ASSET:img_116.png@@","d9cdf1341297f2ece6":"data:image/png;base64,@@ASSET:img_117.png@@","49a872aa61e76867b0":"data:image/png;base64,@@ASSET:img_118.png@@","4e3de03791950f1b12":"data:image/png;base64,@@ASSET:img_119.png@@","f07ba7fd1c5ead24e3":"data:image/png;base64,@@ASSET:img_120.png@@","c57493c3ac9933ea59":"data:image/png;base64,@@ASSET:img_121.png@@","d449b8e1b9fc81927c":"data:image/png;base64,@@ASSET:img_122.png@@","5bf7c98039b3bd6263":"data:image/png;base64,@@ASSET:img_123.png@@","87c7a8504aa7e107d4":"data:image/png;base64,@@ASSET:img_124.png@@","bc2d6e5b55ad036c7a":"data:image/png;base64,@@ASSET:img_125.png@@","b392e34b82a904f140":"data:image/png;base64,@@ASSET:img_126.png@@","80606094883b6fdba3":"data:image/png;base64,@@ASSET:img_127.png@@"}};
const NEW_REGIONS = {"copa0_0":[2,2,105,132],"copa1_0":[109,2,105,132],"copa2_0":[216,2,105,132],"copa3_0":[323,2,75,132],"copa0_1":[400,2,88,121],"copa1_1":[490,2,88,121],"copa2_1":[580,2,88,121],"copa3_1":[670,2,58,121],"copa0_2":[730,2,75,126],"copa1_2":[807,2,75,126],"copa2_2":[884,2,75,126],"copa3_2":[2,136,76,126],"casa":[80,136,210,204],"celeiro":[292,136,235,218],"pedra":[529,136,31,22],"cerca":[562,136,58,27],"ground_1":[622,136,9,8],"ground_2":[633,136,9,8],"ground_3":[644,136,9,8],"ground_4":[655,136,9,8],"ground_5":[666,136,5,8],"ground_6":[673,136,10,8],"ground_7":[685,136,8,8],"ground_8":[695,136,10,14],"ground_9":[707,136,13,14],"ground_10":[722,136,13,14],"ground_11":[737,136,14,14],"ground_12":[753,136,17,14],"ground_13":[772,136,12,14],"stump_1":[786,136,20,14],"log_1":[808,136,27,14]};
const NEW_SCENE = "data:image/png;base64,@@ASSET:img_128.png@@";
const REGIONS = {
  "casa": [
    0,
    0,
    149,
    113
  ],
  "celeiro": [
    150,
    0,
    177,
    137
  ],
  "cerca": [
    328,
    0,
    58,
    27
  ],
  "pedra": [
    387,
    0,
    36,
    21
  ],
  "copa0_0": [
    424,
    0,
    112,
    129
  ],
  "copa0_1": [
    0,
    138,
    112,
    129
  ],
  "copa0_2": [
    113,
    138,
    112,
    129
  ],
  "copa1_0": [
    226,
    138,
    112,
    129
  ],
  "copa1_1": [
    339,
    138,
    112,
    129
  ],
  "copa1_2": [
    452,
    138,
    112,
    129
  ],
  "copa2_0": [
    0,
    268,
    112,
    129
  ],
  "copa2_1": [
    113,
    268,
    112,
    129
  ],
  "copa2_2": [
    226,
    268,
    112,
    129
  ],
  "copa3_0": [
    339,
    268,
    112,
    129
  ],
  "copa3_1": [
    452,
    268,
    112,
    129
  ],
  "copa3_2": [
    0,
    398,
    112,
    129
  ]
}
;
const SCENE_IMAGE = "data:image/png;base64,@@ASSET:img_129.png@@";
// Leito, caminho e pegadas compartilham coordenadas com colisão e inspeção.
const CELL_W = 192, CELL_H = 112, COLS = 8, ROWS = 7;
const MAP_W = COLS*CELL_W, MAP_H = ROWS*CELL_H;
const clampField = (n,a,b) => Math.max(a,Math.min(n,b));
const cellAt = (x,y) => clampField(Math.floor(y/CELL_H),0,ROWS-1)*COLS+clampField(Math.floor(x/CELL_W),0,COLS-1);
const riverX = y => 543+64*Math.sin(y/107)+25*Math.cos(y/51);
const pathY = x => 415+45*Math.sin((x-814)/192)+17*Math.sin((x-814)/77);
const riverWidth = y => 27+7*Math.sin(y/74);
const bridgeY = pathY(500);
const bridgeX = riverX(bridgeY);
const bridgeLeft = bridgeX-52, bridgeRight = bridgeX+52;
const onBridge = (x,y) => x>=bridgeLeft && x<=bridgeRight && Math.abs(y-bridgeY)<=14;
const SCENES = FIELD_BUILDINGS.map(building=>({...building,name:building.id,building}));
for(const [x,y] of [[955,398],[1080,392],[1133,389]])SCENES.push({name:'cerca',x,y,hw:25,depth:4});
for (let i=0;i<3;i++) SCENES.push({name:'cerca', x:630+53*i, y:479-i*3,hw:25,depth:4});
function noiseField(x,y,seed=0) {
    let n = Math.imul(x+seed+19,374761393) ^ Math.imul(y+29,668265263);
    n=Math.imul(n^(n>>>13),1274126177);return ((n^(n>>>16))>>>0)/4294967296;
}
for (let gy=0;gy<12;gy++) for (let gx=0;gx<21;gx++) {
    const x=Math.round((gx+noiseField(gx,gy,4)*.8)*76), y=Math.round((gy+noiseField(gx,gy,5)*.75)*67);
    if (x>MAP_W-8 || y>MAP_H-6 || Math.abs(x-riverX(y))<riverWidth(y)+8 || Math.abs(y-pathY(x))<40) continue;
    if (FIELD_BUILDINGS.some(b=>fieldInside(b,x,y,-19))) continue;
    if ((x>635 && x<1135 && y>230 && y<570) || (x>960 && x<1190 && y>270 && y<690)) continue;
    if (noiseField(gx,gy,1)<.69) {
        SCENES.push({name:'tree', x,y,variant:(gx+gy)%3,hw:7,depth:5});
    } else if(noiseField(gx,gy,2)<.65) SCENES.push({name:'pedra',x,y,hw:12,depth:6});
}
function blocked(x,y) {
    if(x<5 || x>MAP_W-5 || y<5 || y>MAP_H-5)return true;
    if(Math.abs(x-riverX(y))<riverWidth(y)-2 && !onBridge(x,y))return true;
    return SCENES.some(o=>o.building?fieldBuildingBlocked(o.building,x,y):
        Math.abs(x-o.x)<o.hw+3&&y>o.y-o.depth-3&&y<o.y+3);
}
function seasonIndex(month) { return month<2 || month===11?3:month<5?0:month<8?1:2; }
const seasonNames = ['Primavera','Verão','Outono','Inverno'];
const grasses=[
 ['#879558','#98a45f','#a7af6c','#74894e','#64794b'],
 ['#718749','#80914c','#90a052','#607d47','#547245'],
 ['#9d965c','#b0a16b','#beaa75','#93905b','#858654'],
 ['#969581','#a5a58e','#b3b09a','#858979','#777e70']
];
const groundLayer=document.createElement('canvas');groundLayer.width=MAP_W;groundLayer.height=MAP_H;
const groundBrush=groundLayer.getContext('2d',{alpha:false});
function paintGround(world,season,aquatic=null) {
    const g=groundBrush, grass=grasses[season];
    g.fillStyle=grass[0];g.fillRect(0,0,MAP_W,MAP_H);
    // Barrancos, cascalho e sulcos de roda têm bordas independentes em cada scanline.
    for(let y=0;y<MAP_H;y++){
        const x=riverX(y), half=riverWidth(y), jitter=noiseField(y,3)*4;
        const surface=world.cells[cellAt(x,y)].surface;
        const reach=aquatic?.reaches[Math.min(ROWS-1,Math.floor(y/CELL_H))];
        const wet=reach?Math.min(1,reach.water/20000):Math.min(1,surface/4);
        g.fillStyle='#8b8869';g.fillRect(Math.round(x-half-5-jitter),y,Math.round(2*half+11),1);
        g.fillStyle='#b2a68b';g.fillRect(Math.round(x-half-2),y,Math.round(2*half+5),1);
        g.fillStyle='#858c80';g.fillRect(Math.round(x-half+2+jitter),y,Math.round(2*half-7),1);
        if(wet>.02){
            const span=Math.max(2,Math.round(half*Math.sqrt(wet)));
            g.fillStyle=wet>.3?'#537f83':'#718e88';
            g.fillRect(Math.round(x-span),y,span*2,1);
            if(y%5===0){
                g.fillStyle='#a0b1a0';g.fillRect(Math.round(x-span*.7+jitter),y,Math.min(span,8),1);
            }
        }
    }
    for(let x=0;x<MAP_W;x++){
        const y=pathY(x),riverbed=Math.abs(x-riverX(y))<riverWidth(y)+5;
        if(riverbed) continue;
        const half=14+3*Math.sin(x/47)+noiseField(x,1)*3;
        g.fillStyle='#928356';g.fillRect(x,Math.floor(y-half),1,Math.round(half*2));
        g.fillStyle='#c0ac78';g.fillRect(x,Math.floor(y-half+3),1,Math.round(half*2-5));
        g.fillStyle='#b49d70';g.fillRect(x,Math.floor(y-half*.6),1,3);g.fillRect(x,Math.floor(y+half*.53),1,3);
    }
    // Textura estável entre dias. O estado local altera geada, relva e solo exposto.
    for(let i=0;i<22000;i++){
        const x=Math.floor(noiseField(i,11)*MAP_W), y=Math.floor(noiseField(i,12)*MAP_H);
        const c=world.cells[cellAt(x,y)], variation=noiseField(i,13), channel=Math.abs(x-riverX(y));
        const trail=Math.abs(y-pathY(x));let color;
        if(channel<riverWidth(y)+3) {
            const reach=aquatic?.reaches[Math.min(ROWS-1,Math.floor(y/CELL_H))];
            if(reach?channel<riverWidth(y)*Math.sqrt(Math.min(1,reach.water/20000)):c.surface>1&&channel<riverWidth(y)*.55)continue;
            color=variation>.5?'#aeb09a':'#737e72';
        } else if(trail<17)color=variation>.65?'#cfbc8e':'#a9966c';
        else if(c.soil.snow>1 && noiseField(i,14)<Math.min(.9,c.soil.snow/14))color='#e1e4d6';
        else {
            const patch=Math.sin(x/65+Math.sin(y/70))+Math.cos((x+y)/83);
            color=c.soil.water<35&&variation>.45?'#a99b69':c.soil.water>85&&variation>.45?'#61744f':grass[variation>.82?2:patch>0?1:variation>.38?3:4];
        }
        g.fillStyle=color;g.fillRect(x,y,2+Math.floor(variation*6),1);
        if(channel>riverWidth(y)+3 && trail>20 && variation>.83){
            g.fillRect(x+1,y-2,1,3);g.fillRect(x+3,y-1,1,2);
        }
    }
    // Cultivated beds are drawn once by drawBeds.
    // Pools are visual proxies for actual cell surface storage, not additional water.
    for(let i=0;i<world.cells.length;i++){
      const c=world.cells[i];if(c.surface<2||c.soil.snow>1)continue;
      const x=(i%COLS+.5)*CELL_W,y=(Math.floor(i/COLS)+.5)*CELL_H;
      if(Math.abs(x-riverX(y))<riverWidth(y)+30||Math.abs(y-pathY(x))<28||blocked(x,y))continue;
      const width=Math.min(26,Math.round(5+Math.sqrt(c.surface)*3));
      for(let j=-3;j<=3;j++){const ww=Math.max(2,Math.round(width*Math.sqrt(1-j*j/16)));g.fillStyle=j===-2?'#9aa99a':'#778e86';g.fillRect(Math.round(x-ww/2),y+j,ww,1)}
    }
    // Ponte fixa acima do leito, inclusive em dias de canal seco.
    g.fillStyle='#534e3f';g.fillRect(bridgeLeft,bridgeY-15,104,31);
    for(let x=bridgeLeft+1;x<bridgeRight;x+=5){
        g.fillStyle=noiseField(x,9)>.5?'#a79470':'#978467';g.fillRect(x,bridgeY-14,4,29);
        g.fillStyle='#c1ac83';g.fillRect(x,bridgeY-14,1,26);
    }
    fieldPaintPaths(g);
    g.fillStyle='#72684e';g.fillRect(bridgeLeft,bridgeY-16,104,3);
    g.fillStyle='#c7b591';g.fillRect(bridgeLeft,bridgeY-17,104,1);
}

// Mesmo formato para arquivo portátil e para o slot de armazenamento do navegador.
function validateFieldPlayer(farm, player) {
    const world = farm?.world;
    if (world?.w !== COLS || world.h !== ROWS ||
        !Number.isFinite(player?.x) || !Number.isFinite(player.y) ||
        blocked(player.x, player.y) || !['up','down','left','right'].includes(player.dir)) {
        throw Error('Posição ou mapa incompatível com o campo continental.');
    }
}

function encodeFarmSave(farm, player) {
    validateFieldPlayer(farm, player);
    validateFarm(farm);lvValidate(farm.livestock);phenologyValidate(farm);dcValidate(farm);pxValidate(farm);aqValidate(farm.aquatic,farm.world.day);
    return JSON.stringify({format:'ilha-viva/vale-do-amieiro', version:1, layout:19, farm,
        player:{x:player.x, y:player.y, dir:player.dir}});
}

function decodeFarmSave(text) {
    const data = JSON.parse(text);
    if (data?.format !== 'ilha-viva/vale-do-amieiro' || data.version !== 1)
        throw Error('Arquivo de outra região ou versão.');
    if(data.layout===undefined){
        fieldLegacyPosition(data.player);
        for(const animal of [...(data.farm?.livestock?.animals??[]),...(data.farm?.forest?.animals??[]),
            ...(data.farm?.predation?.prey??[]),...(data.farm?.predation?.carcasses??[]),
            data.farm?.predation?.fox]){
            fieldLegacyPosition(animal);
            fieldLegacyPosition(animal?.memory);
        }
    }else if(data.layout!==19)throw Error('Geometria de mapa incompatível.');
    validateFieldPlayer(data.farm, data.player);
    validateFarm(data.farm);if(data.farm.livestock){data.farm.livestock=lvMigrate(data.farm.livestock);lvValidate(data.farm.livestock);if(data.farm.livestock.day!==data.farm.world.day)throw Error("Dia do manejo incompatível");}else data.farm.livestock=lvNew(data.farm.world.day);
    data.farm.phenology??=phenologyInit(data.farm);phenologyValidate(data.farm);if(!data.farm.decomposition)data.farm=dcInit(data.farm);dcValidate(data.farm);if(!data.farm.reproduction)data.farm=rpInit(data.farm);if(!data.farm.forest)data.farm=fwInit(data.farm);fwValidate(data.farm);rpValidate(data.farm);if(!data.farm.predation)data.farm=pxInit(data.farm);data.farm=faunaMigrate(data.farm);pxValidate(data.farm);data.farm.aquatic??=aqInit(data.farm.world.day);aqValidate(data.farm.aquatic,data.farm.world.day);return {farm:data.farm, player:data.player};
}

const element = id => document.getElementById(id);
const fieldCanvas = element('field');
const fieldContext = fieldCanvas.getContext('2d', {alpha:false});
const sceneImages=[new Image(),new Image()];
let scenery=sceneImages[0];
const spriteAudit={worldFrames:0,missing:0};
function worldSprite(g,image,rect,...destination){
    if(!image.naturalWidth||!rect||rect[0]+rect[2]>image.naturalWidth||
        rect[1]+rect[3]>image.naturalHeight){spriteAudit.missing++;return}
    spriteAudit.worldFrames++;
    g.drawImage(image,...rect,...destination);
}
let newArt=true;
const heroImages = new Map();
let lastHeroFrame=null;
const heroDiagnostics={requested:0,fallbacks:0,missing:0,drawn:0};
const slot = 'ilha-viva.campo-continental.cp11';
const seasonCalendar = ['jan','fev','mar','abr','mai','jun','jul','ago','set','out','nov','dez'];
/* CP17: point navigation on the same collision geometry used by the player.
   8px lattice with continuous segment checks; distance budgets in logical px/phase. */
const NAV_STEP=8;
function lvClear(a,b){const n=Math.max(1,Math.ceil(Math.hypot(b.x-a.x,b.y-a.y)/2));for(let i=0;i<=n;i++){const t=i/n;if(blocked(a.x+(b.x-a.x)*t,a.y+(b.y-a.y)*t))return false}return true}
function lvPath(a,b){
 if(blocked(a.x,a.y)||blocked(b.x,b.y))return null;
 if(lvClear(a,b))return [{x:a.x,y:a.y},{x:b.x,y:b.y}];
 const nx=Math.ceil(MAP_W/NAV_STEP),ny=Math.ceil(MAP_H/NAV_STEP),key=(x,y)=>y*nx+x,pt=k=>({x:(k%nx)*NAV_STEP,y:Math.floor(k/nx)*NAV_STEP});
 function anchor(p){const gx=Math.round(p.x/NAV_STEP),gy=Math.round(p.y/NAV_STEP),c=[];for(let dy=-2;dy<=2;dy++)for(let dx=-2;dx<=2;dx++){const x=gx+dx,y=gy+dy;if(x<1||y<1||x>=nx||y>=ny)continue;const k=key(x,y),q=pt(k);if(lvClear(p,q))c.push([Math.hypot(p.x-q.x,p.y-q.y),k])}c.sort((a,b)=>a[0]-b[0]||a[1]-b[1]);return c[0]?.[1]}
 const start=anchor(a),end=anchor(b);if(start===undefined||end===undefined)return null;
 const prev=new Map([[start,-1]]),q=[start];let at=0;
 while(at<q.length&&at<3000&&!prev.has(end)){const k=q[at++],x=k%nx,y=Math.floor(k/nx),p=pt(k);for(const [dx,dy] of [[1,0],[0,1],[-1,0],[0,-1]]){const xx=x+dx,yy=y+dy;if(xx<1||yy<1||xx>=nx||yy>=ny)continue;const j=key(xx,yy);if(prev.has(j)||!lvClear(p,pt(j)))continue;prev.set(j,k);q.push(j)}}
 if(!prev.has(end))return null;const raw=[b];for(let k=end;k!==-1;k=prev.get(k))raw.push(pt(k));raw.push(a);raw.reverse();
 const out=[{x:a.x,y:a.y}];let i=0;while(i<raw.length-1){let j=raw.length-1;while(j>i+1&&!lvClear(raw[i],raw[j]))j--;out.push({x:raw[j].x,y:raw[j].y});i=j}return out;
}
function lvTravel(a,target,budget){const p=lvPath(a,target);if(!p)return {path:[{x:a.x,y:a.y}],arrived:false};const path=[p[0]];let left=budget;for(let i=1;i<p.length;i++){const prev=path.at(-1),next=p[i],d=Math.hypot(next.x-prev.x,next.y-prev.y);if(d>left){const t=left/d;path.push({x:prev.x+(next.x-prev.x)*t,y:prev.y+(next.y-prev.y)*t});return {path,arrived:false}}path.push(next);left-=d}return {path,arrived:true}}
const pathLengths=new WeakMap();
function lvInterpolate(path,t){
    let stops=pathLengths.get(path);
    if(!stops){
        stops=[0];
        for(let i=1;i<path.length;i++)
            stops.push(stops.at(-1)+Math.hypot(path[i].x-path[i-1].x,path[i].y-path[i-1].y));
        pathLengths.set(path,stops);
    }
    if(t>=1||!stops.at(-1))return {...path.at(-1),face:null};
    const distance=stops.at(-1)*Math.max(0,t);
    let left=1,right=stops.length-1;
    while(left<right){
        const mid=(left+right)>>1;
        if(stops[mid]<=distance)left=mid+1;
        else right=mid;
    }
    const a=path[left-1],b=path[left],u=(distance-stops[left-1])/(stops[left]-stops[left-1]);
    return {x:a.x+(b.x-a.x)*u,y:a.y+(b.y-a.y)*u,face:b.x===a.x?null:b.x>a.x?1:-1};
}


/* Experimental maintenance model; no body growth, reproduction, full diet or calibrated animal physiology. */
const LV_SPEC={hen:{name:'Galinha',feed:'ration',food:.045,water:.25,budget:80},rooster:{name:'Galo',feed:'ration',food:.055,water:.30,budget:80},cow:{name:'Vaca Jersey',feed:'hay',food:3.2,water:42,budget:140},rabbit:{name:'Coelho selvagem',feed:null,food:.035,water:0,budget:130}};
const LV_SITES={ration:{x:863,y:435},hay:{x:896,y:451},water:{x:870,y:462},rest:{x:838,y:446},nest:{x:849,y:425}};
const LV_CAP={ration:2,hay:20,water:160};
const LV_RABBITS=[{id:4,kind:'rabbit',x:682,y:510},{id:5,kind:'rabbit',x:722,y:555}];
function lvAnimal(a){return {...a,hunger:0,thirst:0,nStress:0,lastIntake:{C:0,N:0,targetN:0},action:'rest',face:1,route:[]}}
function lvNew(day){return {schema:2,day,animals:[{id:1,kind:'hen',x:841,y:431},{id:2,kind:'rooster',x:852,y:458},{id:3,kind:'cow',x:907,y:426},...LV_RABBITS].map(lvAnimal),ration:{C:2,N:.12},hay:{C:20,N:.8},water:160,ledger:{feedC:0,feedN:0,waterIn:0,importC:0,importN:0,respC:0,manureC:0,manureN:0,returnedWater:0,evapWater:0,grazedC:0,grazedN:0},initial:{C:22,N:.92,water:160}}}
function lvMigrate(l){if(l.schema===2)return {...l,animals:l.animals.map(a=>({...a,nStress:a.nStress??0,lastIntake:a.lastIntake??{C:0,N:0,targetN:0}}))};if(l.schema!==1)return l;return {...l,schema:2,animals:[...l.animals.map(a=>({...a,route:[],nStress:0,lastIntake:{C:0,N:0,targetN:0}})),...LV_RABBITS.map(lvAnimal)],ledger:{...l.ledger,grazedC:0,grazedN:0}}}
function lvReport(l){const k=l.ledger;return {C:l.initial.C+k.feedC+k.importC+k.grazedC-l.ration.C-l.hay.C-k.respC-k.manureC,N:l.initial.N+k.feedN+k.importN+k.grazedN-l.ration.N-l.hay.N-k.manureN,water:l.initial.water+k.waterIn-l.water-k.returnedWater-k.evapWater}}
const lvFinite=n=>Number.isFinite(n)&&n>=0;
function lvPoint(p){return p&&lvFinite(p.x)&&lvFinite(p.y)&&p.x>=5&&p.x<=MAP_W-5&&p.y>=5&&p.y<=MAP_H-5}
function lvValidate(l){if(!l||l.schema!==2||!Number.isInteger(l.day)||!Array.isArray(l.animals)||l.animals.length!==5)throw Error('Manejo inválido');for(const k of ['ration','hay'])if(!lvFinite(l[k]?.C)||!lvFinite(l[k]?.N)||l[k].C>LV_CAP[k]+1e-8)throw Error('Estoque inválido');if(!lvFinite(l.water)||l.water>LV_CAP.water+1e-8||!Object.values(l.ledger).every(lvFinite))throw Error('Água ou fluxos inválidos');const acts=['rest','eat','drink','walk','graze'];for(const [i,a] of l.animals.entries()){if(a.id!==i+1||a.kind!==['hen','rooster','cow','rabbit','rabbit'][i]||!lvPoint(a)||![a.hunger,a.thirst].every(lvFinite)||a.hunger>1||a.thirst>1||!lvFinite(a.nStress)||a.nStress>1||!a.lastIntake||![a.lastIntake.C,a.lastIntake.N,a.lastIntake.targetN].every(lvFinite)||!acts.includes(a.action)||![1,-1].includes(a.face)||!Array.isArray(a.route)||a.route.length>4||!a.route.every(p=>lvPoint(p)&&acts.includes(p.action)&&Array.isArray(p.path)&&p.path.length<=300&&p.path.every(lvPoint)))throw Error('Animal inválido')};if(Object.values(lvReport(l)).some(v=>!Number.isFinite(v)||Math.abs(v)>1e-7))throw Error('Balanço do manejo inválido');return true}
function lvTakePlant(q,g,demand,area=100){
 const ck=g+'Carbon',nk=g+'Nitrogen',before=q[ck],take=Math.min(Math.max(0,demand),Math.max(0,before-.005)*area),n=before>0?q[nk]*take/before:0;
 q[ck]=Math.max(0,before-take/area);q[nk]=Math.max(0,q[nk]-n/area);return {C:take,N:n};
}
function lvPasture(w,plots,a){const candidates=[];for(let i=0;i<w.cells.length;i++){if(plots.has(i))continue;const s=w.cells[i].soil;if(s.snow>1||s.plantC<=.01)continue;const x0=(i%COLS)*CELL_W,y0=Math.floor(i/COLS)*CELL_H;for(const [u,v] of [[.25,.25],[.5,.5],[.75,.75],[.25,.75],[.75,.25]]){const x=x0+CELL_W*u,y=y0+CELL_H*v,d=Math.hypot(a.x-x,a.y-y);if(d>250||blocked(x,y)||Math.abs(y-pathY(x))<22)continue;if(a.kind==='cow'&&(x<680||x>1160||y<395||y>665))continue;if(a.kind==='rabbit'&&(x<610||x>1000||y<455||y>730))continue;const food=a.kind==='cow'?s.grassCarbon+s.legumeCarbon*.5:s.legumeCarbon*2+s.grassCarbon;const quality=s.plantC>0?Math.min(1,30*s.plantN/s.plantC):0;const score=food*100*(.35+.65*quality)-d*.06;candidates.push({x,y,index:i,score})}}candidates.sort((a,b)=>b.score-a.score||a.index-b.index);return candidates[0]??null}
function lvShelter(a){const candidates=[];for(const o of SCENES){if(o.name!=='tree')continue;const x=o.x+12,y=o.y+10,d=Math.hypot(x-a.x,y-a.y);if(x>=610&&x<=1000&&y>=455&&y<=730&&d<180&&!blocked(x,y))candidates.push({x,y,d})}candidates.sort((a,b)=>a.d-b.d);return candidates[0]??{x:a.x,y:a.y}}
function lvStep(farm){const l=structuredClone(farm.livestock),w={...farm.world,cells:farm.world.cells.slice()},area=100,plots=new Set(farm.garden.plots.map(p=>p.index));l.day=w.day;
 function soilEdit(i,fn){const c=w.cells[i],s={...c.soil};fn(s);w.cells[i]={...c,soil:s}}
 function eatReturn(a,C,N){const manure=C*.35;l.ledger.respC+=C-manure;l.ledger.manureC+=manure;l.ledger.manureN+=N;soilEdit(cellAt(a.x,a.y),s=>{s.litterC+=manure/area;s.litterN+=N/area})}
 function graze(a,demand){const i=cellAt(a.x,a.y),s=w.cells[i].soil;if(plots.has(i)||s.snow>1)return {C:0,N:0};let C=0,N=0;soilEdit(i,q=>{for(const g of ['grass','legume']){const bite=lvTakePlant(q,g,demand-C,area);C+=bite.C;N+=bite.N}q.plantC=q.grassCarbon+q.legumeCarbon;q.plantN=q.grassNitrogen+q.legumeNitrogen});l.ledger.grazedC+=C;l.ledger.grazedN+=N;eatReturn(a,C,N);return {C,N}}
 for(let j=0;j<l.animals.length;j++){const a=l.animals[(j+w.day)%l.animals.length];if(a.kind==='rabbit')continue;const spec=LV_SPEC[a.kind],heat=Math.max(0,(w.last.climate.tempC-24)*.025),needWater=spec.water*(1+heat),needFood=spec.food;let drank=0,ate=0,ateN=0;a.route=[];
  const fox=farm.predation?.fox,alert=faunaAlert(a,fox,w.day);
  for(let t=0;t<4;t++){let key='rest',action='rest',target=null;const wantFood=ate<needFood-1e-9,wantWater=drank<needWater-1e-9;
   {if(wantWater&&l.water>1e-9&&(t===0||!wantFood)){key='water';action='drink'}else if(wantFood&&l[spec.feed].C>1e-9){key=spec.feed;action='eat'}else if(wantFood&&a.kind==='cow'&&(t===1||t===2||t===3)){target=lvPasture(w,plots,a);if(target)action='graze'}else if(wantWater&&l.water>1e-9){key='water';action='drink'}else if(t===3&&a.kind==='hen')key='nest';if(!target){const p=LV_SITES[key],offset=a.kind==='cow'?0:a.id===1?-8:8;target={x:p.x+offset,y:p.y+(a.kind==='cow'?0:4)}}}
   let travel;
   if(alert&&t<2){
       const [cx,cy]=fieldLocal(FIELD_BUILDINGS[2],.55,.16);
       const refuge=a.kind==='cow'?{x:1000,y:464}:{x:cx,y:cy};
       const safe=Math.hypot(refuge.x-fox.x,refuge.y-fox.y)>Math.hypot(a.x-fox.x,a.y-fox.y)+6;
       travel=safe?fwTravel(a,refuge,a.kind==='cow'?46:70):faunaFlee(a,fox,[],a.kind==='cow'?40:62);
       action=travel.path.length>1?'walk':'rest';
   }else travel=lvTravel(a,target,spec.budget);
   const last=travel.path.at(-1);if(Math.abs(last.x-a.x)>1)a.face=last.x>a.x?1:-1;a.x=last.x;a.y=last.y;if(!travel.arrived)action=travel.path.length>1?'walk':'rest';a.action=action;a.route.push({x:a.x,y:a.y,action,face:a.face,path:travel.path});
   if(action==='graze'){const bite=graze(a,needFood-ate);ate+=bite.C;ateN+=bite.N}
   if(action==='drink'){const v=Math.min(l.water,needWater-drank);l.water-=v;drank+=v;const ret=v*.7;l.ledger.returnedWater+=ret;l.ledger.evapWater+=v-ret;const i=cellAt(a.x,a.y),c=w.cells[i];w.cells[i]={...c,surface:c.surface+ret/area}}
   if(action==='eat'){const s=l[spec.feed],C=Math.min(s.C,needFood-ate),N=s.C>0?s.N*C/s.C:0;s.C-=C;s.N=Math.max(0,s.N-N);ate+=C;ateN+=N;eatReturn(a,C,N)}
  }const targetN=needFood/(a.kind==='hen'||a.kind==='rooster'?20:30),satisfaction=Math.min(1,ateN/targetN);
 a.lastIntake={C:ate,N:ateN,targetN};a.nStress=Math.max(0,Math.min(1,a.nStress+.25*(1-satisfaction)-.15*satisfaction));a.hunger=Math.max(0,Math.min(1,a.hunger+.3*(1-ate/needFood)-.25*ate/needFood));a.thirst=needWater>0?Math.max(0,Math.min(1,a.thirst+.5*(1-drank/needWater)-.4*drank/needWater)):0;
 }const next={...farm,world:w,livestock:l};lvValidate(l);return next}
function lvRefill(farm,kind){const l=structuredClone(farm.livestock),g={...farm.garden,stock:{...farm.garden.stock}},w=farm.world;let next=farm,amount=0;if(kind==='water'){amount=Math.min(LV_CAP.water-l.water,(w.steward?.tankMm??0)*100);if(amount>0){l.water+=amount;l.ledger.waterIn+=amount;next={...farm,world:{...w,steward:{...w.steward,tankMm:w.steward.tankMm-amount/100}}}}}else if(kind==='hay'){amount=Math.min(LV_CAP.hay-l.hay.C,g.stock.cropC);if(amount>0){const N=g.stock.cropN*amount/g.stock.cropC;g.stock.cropC-=amount;g.stock.cropN=Math.max(0,g.stock.cropN-N);g.fedC=(g.fedC??0)+amount;g.fedN=(g.fedN??0)+N;l.hay.C+=amount;l.hay.N+=N;l.ledger.feedC+=amount;l.ledger.feedN+=N;next={...farm,garden:g}}}else if(kind==='ration'){amount=LV_CAP.ration-l.ration.C;if(amount>0){l.ration.C+=amount;l.ration.N+=amount*.06;l.ledger.importC+=amount;l.ledger.importN+=amount*.06}}if(amount<=1e-9)return {farm,ok:false,message:'Sem estoque disponível ou recipiente cheio.'};lvValidate(l);return {farm:{...next,livestock:l},ok:true,message:kind==='ration'?'Ração trazida de fora do vale (entrada registrada).':kind==='water'?'Bebedouro abastecido: '+amount.toFixed(1)+' L da cisterna.':'Forragem transferida: '+amount.toFixed(2)+' kg C do estoque.'}}

const LV_ATLAS={"hen_walk_0":[0,0,12,13],"hen_walk_1":[14,0,12,13],"hen_walk_2":[28,0,12,13],"hen_walk_3":[42,0,12,13],"hen_eat_0":[56,0,12,13],"hen_eat_1":[70,0,12,12],"hen_eat_2":[84,0,12,12],"hen_eat_3":[98,0,12,12],"hen_rest_0":[112,0,12,10],"hen_rest_1":[126,0,12,10],"cow_walk_0":[140,0,44,29],"cow_walk_1":[186,0,44,29],"cow_walk_2":[232,0,44,29],"cow_walk_3":[278,0,44,29],"cow_eat_0":[324,0,42,27],"cow_eat_1":[368,0,43,27],"cow_eat_2":[413,0,43,27],"cow_eat_3":[458,0,43,27],"cow_rest_0":[0,31,42,29],"cow_rest_1":[44,31,45,29],"cow_rest_2":[91,31,42,30],"cow_rest_3":[135,31,42,29],"rooster_walk_0":[179,31,14,15],"rooster_walk_1":[195,31,14,15],"rooster_walk_2":[211,31,14,15],"rooster_walk_3":[227,31,14,15],"comedouro_0":[243,31,18,15],"comedouro_1":[263,31,18,15],"comedouro_2":[283,31,18,15],"bebedouro_0":[303,31,15,16],"bebedouro_1":[320,31,15,16],"bebedouro_2":[337,31,15,16],"feno_0":[354,31,28,18],"feno_1":[384,31,19,18],"feno_2":[405,31,18,18],"nest":[425,31,12,9],"rabbit_walk_0":[0,100,12,10],"rabbit_walk_1":[14,100,12,10],"rabbit_walk_2":[28,100,12,10],"rabbit_walk_3":[42,100,12,10],"rabbit_walk_4":[56,100,12,10],"rabbit_walk_5":[70,100,12,10],"rabbit_eat_0":[84,100,11,9],"rabbit_eat_1":[97,100,11,9],"rabbit_eat_2":[110,100,11,9],"rabbit_eat_3":[123,100,11,9],"rabbit_rest_0":[136,100,12,9],"rabbit_rest_1":[150,100,13,12],"rabbit_rest_2":[165,100,13,12],"rabbit_rest_3":[180,100,11,10]};
const lvImage=new Image();lvImage.src="data:image/png;base64,@@ASSET:img_130.png@@";
const PHENO_NAMES=['broto','jovem','vegetativo','floração potencial','pós-floração potencial'];
function phenologyInit(f){return {schema:1,day:f.world.day,heat:f.world.cells.map(c=>c.soil.legumeCarbon>.025?120:0)}}
function phenologyValidate(f){const p=f.phenology;if(!p||p.schema!==1||p.day!==f.world.day||!Array.isArray(p.heat)||p.heat.length!==f.world.cells.length||!p.heat.every(x=>Number.isFinite(x)&&x>=0&&x<=650))throw Error('Fenologia inválida');return true}
function phenologyStep(before,next){const p=before.phenology??phenologyInit(before),cl=next.world.last.climate;const heat=next.world.cells.map((c,i)=>{const q=c.soil,old=before.world.cells[i].soil,local=cl.tempC-(c.z-profile.stationElevationM)*.0065;
 if(q.legumeCarbon<.002||local<=0||q.snow>1)return 0;
 const reset=q.legumeCarbon<old.legumeCarbon*.65||q.legumeCarbon<.008;
 return Math.min(650,(reset?0:p.heat[i])+Math.max(0,local-5)*Math.min(1,q.water/45)*cl.light);
 });return {...next,phenology:{schema:1,day:next.world.day,heat}}}
function phenologyStage(f,i){const q=f.world.cells[i].soil,h=f.phenology.heat[i];if(q.snow>1||q.legumeCarbon<.002)return -1;if(q.legumeCarbon<.008)return 0;if(q.legumeCarbon<.025||h<40)return 1;if(h<220||q.legumeCarbon<.045)return 2;if(h<420)return 3;return 4}
const DC_ATLAS={"wood_0":[0,0,32,25],"wood_1":[48,0,32,24],"wood_2":[96,0,32,25],"wood_3":[144,0,33,22],"fungi_0":[0,32,8,6],"fungi_1":[48,32,9,9],"fungi_2":[96,32,12,11],"fungi_3":[144,32,11,9],"leaf_0":[0,64,21,18],"leaf_1":[48,64,22,17],"leaf_2":[96,64,22,17],"leaf_3":[144,64,22,17]};const dcImage=new Image();dcImage.src="data:image/png;base64,@@ASSET:img_131.png@@";
/* CP19: distinct physical pools, kg C/N per square metre. Initial reclassification,
   not an additional source. Wood fragmentation and leaf litter feed the existing
   microbial pool; fungal fruiting is a visual suitability proxy, not a species. */
const DC_AREA=100, DC_RATE={wood:.00017,leaf:.022};
const dcClamp=v=>Math.max(0,Math.min(1,v));
function dcActivity(s,temp){return dcClamp((temp-1)/20)*dcClamp((42-temp)/17)*dcClamp(s.water/50)*dcClamp((115-s.water)/40)}
function dcRelease(s,temp){
 const activity=dcActivity(s,temp),out={woodC:0,woodN:0,leafC:0,leafN:0};
 for(const kind of ['wood','leaf']){
  const fraction=DC_RATE[kind]*activity;
  for(const e of ['C','N']){const k=kind+e,amount=s[k]*fraction;s[k]-=amount;s['litter'+e]+=amount;out[k]=amount*DC_AREA}
 }
 return out;
}
function dcPosition(i){
 const col=i%COLS,row=Math.floor(i/COLS);
 for(let j=0;j<20;j++){
  const x=col*CELL_W+(0.18+noiseField(i*23+j,170)*.64)*CELL_W,y=row*CELL_H+(0.2+noiseField(i*23+j,171)*.6)*CELL_H;
  if(blocked(x,y)||Math.abs(y-pathY(x))<27||Math.abs(x-riverX(y))<riverWidth(y)+20||Math.hypot(x-805,y-415)<40)continue;
  return {x:Math.round(x),y:Math.round(y)};
 }return null;
}
function dcInit(f){
 const plots=new Set(f.garden.plots.map(p=>p.index)), sites=[],cells=f.world.cells.map((c,i)=>{
  const s={...c.soil},pos=plots.has(i)?null:dcPosition(i),near=pos&&SCENES.some(o=>o.name==='tree'&&Math.hypot(pos.x-o.x,pos.y-o.y)<120);
  const woodFraction=(near&&noiseField(i,180)<.56) ? .36 : 0,leafFraction=pos ? .24 : 0;
  s.woodC=s.litterC*woodFraction;s.woodN=s.litterN*woodFraction;s.leafC=s.litterC*leafFraction;s.leafN=s.litterN*leafFraction;
  s.litterC-=s.woodC+s.leafC;s.litterN-=s.woodN+s.leafN;
  if(pos)sites.push({...pos,index:i,woodInitial:s.woodC,leafAge:0,fruiting:0,fruitPeak:0});
  return {...c,soil:s};
 });
 return {...f,world:{...f.world,cells},decomposition:{schema:1,day:f.world.day,sites,ledger:{woodC:0,woodN:0,leafC:0,leafN:0}}};
}
function dcValidate(f){
 const d=f.decomposition;if(!d||d.schema!==1||d.day!==f.world.day||!Array.isArray(d.sites)||d.sites.length>f.world.cells.length)throw Error('Decomposição inválida');
 const seen=new Set();for(const p of d.sites){if(!Number.isInteger(p.index)||p.index<0||p.index>=f.world.cells.length||seen.has(p.index)||!lvPoint(p)||cellAt(p.x,p.y)!==p.index||!lvFinite(p.woodInitial)||!lvFinite(p.leafAge)||!lvFinite(p.fruiting)||p.fruiting>1||!lvFinite(p.fruitPeak)||p.fruitPeak>1)throw Error('Sítio de decomposição inválido');seen.add(p.index)}
 if(!['woodC','woodN','leafC','leafN'].every(k=>lvFinite(d.ledger?.[k]))||!f.world.cells.every(c=>['woodC','woodN','leafC','leafN'].every(k=>lvFinite(c.soil[k]))))throw Error('Estoque de detritos inválido');return true;
}
function dcPrepare(f){
 const cl=us_world.weather(f.world.day,f.world.seed),ledger={...f.decomposition.ledger};
 const cells=f.world.cells.map(c=>{const s={...c.soil},temp=cl.tempC-(c.z-profile.stationElevationM)*.0065,out=dcRelease(s,temp);for(const k of Object.keys(ledger))ledger[k]+=out[k];return {...c,soil:s}});
 return {...f,world:{...f.world,cells},decomposition:{...f.decomposition,ledger}};
}
function dcFinish(before,next){
 const cl=next.world.last.climate,sites=before.decomposition.sites.map(p=>{const s=next.world.cells[p.index].soil,old=before.world.cells[p.index].soil,temp=cl.tempC-(next.world.cells[p.index].z-profile.stationElevationM)*.0065,activity=dcActivity(s,temp),fresh=s.leafC>old.leafC*1.08;
 const suitability=s.snow>1?0:activity*dcClamp((s.woodC+s.leafC)/.045)*dcClamp(s.microbeC/.02);
 const fruiting=dcClamp(p.fruiting+(suitability-p.fruiting)*.12);return {...p,leafAge:s.leafC<.001?0:Math.min(365,(fresh?p.leafAge*.65:p.leafAge)+activity),fruiting,fruitPeak:fruiting<.12?0:Math.max(p.fruitPeak,fruiting)};
 });return {...next,decomposition:{...next.decomposition,day:next.world.day,sites}};
}
function dcWoodStage(s,p){if(p.woodInitial<=0||s.woodC<.0005)return -1;const r=s.woodC/p.woodInitial;return r>.8?0:r>.5?1:r>.22?2:3}
function dcLeafStage(s,p){if(s.leafC<.001)return -1;return p.leafAge<6?0:p.leafAge<24?1:p.leafAge<65?2:3}
function dcFungusStage(s,p){if(s.snow>1||p.fruiting<.18)return -1;return p.fruitPeak>.55&&p.fruiting<p.fruitPeak*.72?3:p.fruiting<.35?0:p.fruiting<.55?1:2}
function dcReport(f){const a={woodC:0,woodN:0,leafC:0,leafN:0};for(const c of f.world.cells)for(const k of Object.keys(a))a[k]+=c.soil[k]*DC_AREA;return {stocks:a,transferred:{...f.decomposition.ledger},sites:f.decomposition.sites.length}}
function dcActors(){const arr=[];if(!dcImage.naturalWidth)return arr;for(const p of farm.decomposition.sites){const s=farm.world.cells[p.index].soil;if(s.snow>1)continue;for(const [kind,stage,dx,dy] of [['wood',dcWoodStage(s,p),0,0],['leaf',dcLeafStage(s,p),-20,6],['fungi',dcFungusStage(s,p),15,4]]){if(stage<0)continue;const x=p.x+dx,y=p.y+dy;if(blocked(x,y)||Math.abs(x-riverX(y))<riverWidth(y)+5)continue;const r=DC_ATLAS[kind+'_'+stage];if(x<camera.x-40||x>camera.x+fieldCanvas.width+40||y<camera.y-40||y>camera.y+fieldCanvas.height+40)continue;arr.push({y,draw:g=>worldSprite(g,dcImage,r,Math.round(x-camera.x-r[2]/2),Math.round(y-camera.y-r[3]),r[2],r[3])})}}return arr}

const RP_ATLAS=[[0,0,5,5],[8,0,5,5],[16,0,5,5],[24,0,5,5],[32,0,5,5],[40,0,5,5]];const rpImage=new Image();rpImage.src="data:image/png;base64,@@ASSET:img_132.png@@";
/* CP20: a cohort-level white-clover-inspired seed model. All plant/seed pools
   kg C/N m^-2, ledger kg for the entire map. Not a calibrated population model. */
const RP_AREA=100,RP_COUNT=8,RP_NECTAR=.000002;
const rpClamp=v=>Math.max(0,Math.min(1,v));
const rpKeys=['seedC','seedN','fruitC','fruitN'];
const rpLedger=()=>({producedC:0,producedN:0,maturedC:0,maturedN:0,dispersedC:0,dispersedN:0,germinatedC:0,germinatedN:0,decayedC:0,decayedN:0,nectarC:0,visits:0,crossVisits:0});
function rpPosition(i){
 for(let j=0;j<4;j++){const x=(i%COLS)*CELL_W+(.18+noiseField(i*7+j,111)*.64)*CELL_W,y=Math.floor(i/COLS)*CELL_H+(.18+noiseField(i*7+j,112)*.64)*CELL_H;if(!blocked(x,y)&&Math.abs(y-pathY(x))>=24&&Math.abs(x-riverX(y))>=riverWidth(y)+10)return {x,y};}return null;
}
function rpInit(f){
 const plots=new Set(f.garden.plots.map(p=>p.index)),sites=f.world.cells.map((c,i)=>plots.has(i)?null:rpPosition(i));
 const available=sites.flatMap((p,i)=>p?[i]:[]);if(!available.length)throw Error('Sem habitat disponível');
 const cells=f.world.cells.map(c=>({...c,soil:{...c.soil,seedC:0,seedN:0,fruitC:0,fruitN:0}}));
 return {...f,world:{...f.world,cells},reproduction:{schema:1,day:f.world.day,heat:cells.map(()=>0),lastRelease:cells.map(()=>-1),agents:Array.from({length:RP_COUNT},(_,i)=>({id:i,cell:available[Math.floor(i*available.length/RP_COUNT)],route:[]})),ledger:rpLedger()}};
}
function rpValidate(f){
 const r=f.reproduction,n=f.world.cells.length,idx=i=>Number.isInteger(i)&&i>=0&&i<n;
 if(!r||r.schema!==1||r.day!==f.world.day||!Array.isArray(r.heat)||r.heat.length!==n||!r.heat.every(v=>Number.isFinite(v)&&v>=0&&v<=150)||!Array.isArray(r.lastRelease)||r.lastRelease.length!==n||!r.lastRelease.every(v=>Number.isInteger(v)&&v>=-1&&v<=f.world.day)||!Array.isArray(r.agents)||r.agents.length!==RP_COUNT||!r.agents.every((a,i)=>a.id===i&&idx(a.cell)&&Array.isArray(a.route)&&a.route.length<=2&&a.route.every(idx)&&(!a.route.length||a.route.at(-1)===a.cell))||!Object.keys(rpLedger()).every(k=>lvFinite(r.ledger?.[k]))||!Number.isInteger(r.ledger.visits)||!Number.isInteger(r.ledger.crossVisits)||r.ledger.crossVisits>r.ledger.visits||!f.world.cells.every(c=>rpKeys.every(k=>lvFinite(c.soil[k]))))throw Error('Banco de sementes inválido');
 const t=rpReport(f);for(const e of ['C','N']){const l=r.ledger;if(Math.abs(l['produced'+e]-l['germinated'+e]-l['decayed'+e]-(f.forest?.ledger['herbEaten'+e]??0)-t.stocks['seed'+e]-t.stocks['fruit'+e])>1e-7||l['dispersed'+e]>l['matured'+e]+1e-7||l['matured'+e]>l['produced'+e]+1e-7)throw Error('Balanço do banco de sementes inválido')}return true;
}
function rpTransfer(s,from,to,fraction){const a={C:0,N:0};for(const e of ['C','N']){const k=from+e,x=s[k]*rpClamp(fraction);s[k]-=x;s[to+e]+=x;a[e]=x*RP_AREA}return a}
function rpGermination(s,temp,light){
 if(temp<6||temp>32||s.snow>0||s.water<20||s.water>100||light<.15)return {C:0,N:0};
 const room=rpClamp(1-(s.grassCarbon+s.legumeCarbon)/.32),suit=rpClamp((temp-6)/12)*rpClamp((32-temp)/8)*rpClamp((s.water-20)/25)*rpClamp((100-s.water)/25)*light;
 const a={C:0,N:0};for(const [e,k] of [['C','legumeCarbon'],['N','legumeNitrogen']]){const key='seed'+e,x=s[key]*.05*room*suit;s[key]-=x;s[k]+=x;a[e]=x*RP_AREA}return a;
}
function rpAggregate(s){s.plantC=s.grassCarbon+s.legumeCarbon;s.plantN=s.grassNitrogen+s.legumeNitrogen}
function rpStep(f,allowPollinators=true){
 const r=structuredClone(f.reproduction),w=f.world,cl=w.last.climate,plots=new Set(f.garden.plots.map(p=>p.index)),sites=w.cells.map((_,i)=>plots.has(i)?null:rpPosition(i));
 const cells=w.cells.map(c=>({...c,soil:{...c.soil}})),l=r.ledger,local=i=>cl.tempC-(cells[i].z-profile.stationElevationM)*.0065;
 const add=(prefix,a)=>{l[prefix+'C']+=a.C;l[prefix+'N']+=a.N};
 const mature=[];
 for(let i=0;i<cells.length;i++){
  const s=cells[i].soil,t=local(i);if(!sites[i])continue;
  add('decayed',rpTransfer(s,'seed','litter',.0002+dcActivity(s,t)*.0004));
  add('germinated',rpGermination(s,t,cl.light));
  if(s.fruitC>1e-12){if(s.snow>1||s.legumeCarbon<.008){add('decayed',rpTransfer(s,'fruit','litter',1));r.heat[i]=0}else{r.heat[i]=Math.min(150,r.heat[i]+Math.max(0,t-5)*rpClamp(s.water/45));if(r.heat[i]>=150){const a=rpTransfer(s,'fruit','seed',1);add('matured',a);mature.push([i,a]);r.lastRelease[i]=w.day;r.heat[i]=0}}}else r.heat[i]=0;
  rpAggregate(s);
 }
 // Disperse 15% of just-matured seeds to viable adjacent cells; no in-place cascade.
 for(const [i,a] of mature){const near=us_adaptive_agents.adjacent(w,i).filter(j=>j!==i&&sites[j]);if(!near.length)continue;const j=near[Math.floor(noiseField(i+w.day*17,191)*near.length)%near.length];for(const e of ['C','N']){const key='seed'+e,x=a[e]*.15/RP_AREA;cells[i].soil[key]-=x;cells[j].soil[key]+=x;l['dispersed'+e]+=x*RP_AREA}}
 const flowering=sites.flatMap((p,i)=>p&&phenologyStage(f,i)===3&&cells[i].soil.legumeCarbon>.045&&cells[i].soil.legumeNitrogen>1e-6&&local(i)>10?[i]:[]);
 let nectar=0;
 function visit(i){const s=cells[i].soil;if(s.legumeCarbon-.045<RP_NECTAR)return false;s.legumeCarbon-=RP_NECTAR;nectar+=RP_NECTAR*RP_AREA;l.visits++;rpAggregate(s);return true}
 for(const a of r.agents){a.route=[];if(!allowPollinators||cl.rainMm>4||cl.light<.3||!sites[a.cell])continue;
  const start=sites[a.cell],near=flowering.filter(i=>Math.hypot(sites[i].x-start.x,sites[i].y-start.y)<CELL_W*3);
  near.sort((i,j)=>Math.hypot(sites[i].x-start.x,sites[i].y-start.y)-Math.hypot(sites[j].x-start.x,sites[j].y-start.y)||i-j);
  if(!near.length)continue;const i=near[(a.id+w.day)%Math.min(near.length,4)];if(!visit(i))continue;a.cell=i;a.route=[i];
  const other=near.filter(j=>j!==i&&Math.hypot(sites[j].x-sites[i].x,sites[j].y-sites[i].y)<CELL_W*2);
  if(!other.length)continue;const j=other[(a.id+w.day)%other.length];if(!visit(j))continue;a.cell=j;a.route.push(j);l.crossVisits++;
  const s=cells[j].soil;if(s.fruitC>.0005)continue;
  const frac=Math.min(.003,.00008/s.legumeCarbon),C=s.legumeCarbon*frac,N=s.legumeNitrogen*frac;
  s.legumeCarbon-=C;s.legumeNitrogen-=N;s.fruitC+=C;s.fruitN+=N;l.producedC+=C*RP_AREA;l.producedN+=N*RP_AREA;rpAggregate(s);
 }
 l.nectarC+=nectar;r.day=w.day;
 // Nectar is an immediate respiration proxy for the foraging cohort, not an extra stock.
 const fertilityLedger={...f.fertilityLedger,soilRespC:f.fertilityLedger.soilRespC+nectar};
 const dailyFertility={...f.dailyFertility,soilRespC:f.dailyFertility.soilRespC+nectar};
 const last={...w.last,ledger:{...w.last.ledger,respiredC:w.last.ledger.respiredC+nectar/RP_AREA,pollinatorRespC:nectar/RP_AREA}};
 return {...f,world:{...w,cells,last},fertilityLedger,dailyFertility,reproduction:r};
}
function rpReport(f){const stocks={seedC:0,seedN:0,fruitC:0,fruitN:0};for(const c of f.world.cells)for(const k of rpKeys)stocks[k]+=c.soil[k]*RP_AREA;return {stocks,ledger:{...f.reproduction.ledger},active:f.reproduction.agents.filter(a=>a.route.length>0).length,seedCells:f.world.cells.filter(c=>c.soil.seedC>1e-8).length}}
function rpActors(){const arr=[];if(!rpImage.naturalWidth||!farm.reproduction)return arr;const now=performance.now();for(const a of farm.reproduction.agents){if(!a.route.length)continue;const p=rpPosition(a.route[0]),q=rpPosition(a.route.at(-1));if(!p||!q)continue;const elapsed=lvMotion?Math.min(1,Math.max(0,(now-lvMotion.start)/3000)):1;const x=p.x+(q.x-p.x)*elapsed,y=p.y+(q.y-p.y)*elapsed;
 if(x<camera.x-10||x>camera.x+fieldCanvas.width+10||y<camera.y-10||y>camera.y+fieldCanvas.height+10)continue;
 const frame=Math.floor(now/110)%6,r=RP_ATLAS[frame];arr.push({y,draw:g=>{worldSprite(g,rpImage,r,Math.round(x-camera.x-r[2]/2),Math.round(y-camera.y-6-Math.sin(now/180+a.id)*2),r[2],r[3])}})}return arr}

const FW_ATLAS={"squirrel_walk":[[0,0,17,12],[32,0,17,12],[64,0,17,12],[96,0,17,12],[128,0,17,12],[160,0,17,12]],"squirrel_eat":[[0,16,12,12],[32,16,12,12],[64,16,12,12],[96,16,12,12],[128,16,12,12],[160,16,12,12]],"squirrel_rest":[[0,32,12,11],[32,32,12,12],[64,32,11,12],[96,32,12,12],[128,32,11,12],[160,32,11,11]],"cardinal_walk":[[0,48,10,7],[32,48,9,9],[64,48,9,9],[96,48,9,9],[128,48,9,9],[160,48,9,8]],"cardinal_eat":[[0,64,11,9],[32,64,11,9],[64,64,11,9],[96,64,11,9],[128,64,10,8],[160,64,11,9]],"cardinal_rest":[[0,80,11,9],[32,80,11,9]],"mast":[[184,88,6,6]]};const fwImage=new Image();fwImage.src="data:image/png;base64,@@ASSET:img_133.png@@";
/* CP21: functional forest food and wildlife pilot. No full tree biomass or animal body pools. */
const FW_AREA=100,FW_KEYS=['mastC','mastN','cacheC','cacheN'];
const fwLedger=()=>({producedC:0,producedN:0,cachedC:0,cachedN:0,recoveredC:0,recoveredN:0,mastEatenC:0,mastEatenN:0,herbEatenC:0,herbEatenN:0,decayedC:0,decayedN:0,respC:0,returnedC:0,returnedN:0});
function fwSites(f){const garden=new Set(f.garden.plots.map(p=>p.index)),m=new Map();for(const t of SCENES){if(t.name!=='tree')continue;for(const [dx,dy] of [[13,12],[-13,12],[12,-10]]){const x=t.x+dx,y=t.y+dy,i=cellAt(x,y);if(x<5||y<5||x>=MAP_W-5||y>=MAP_H-5||garden.has(i)||blocked(x,y))continue;if(!m.has(i))m.set(i,{i,x,y});break;}}return [...m.values()].sort((a,b)=>a.i-b.i)}
function fwInit(f){const sites=fwSites(f);if(sites.length<4)throw Error('Sem locais florestais');const cells=f.world.cells.map(c=>({...c,soil:{...c.soil,mastC:0,mastN:0,cacheC:0,cacheN:0}}));return {...f,world:{...f.world,cells},forest:{schema:1,day:f.world.day,animals:['squirrel','squirrel','cardinal','cardinal'].map((kind,id)=>{const p=sites[Math.floor((id+.5)*sites.length/4)];return {id,kind,x:p.x,y:p.y,face:1,hunger:0,action:'rest',route:[],intakeC:0,intakeN:0}}),ledger:fwLedger()}}}
function fwTake(s,key,kg){const C=Math.min(s[key+'C']*FW_AREA,Math.max(0,kg)),N=s[key+'C']>0?s[key+'N']*C/s[key+'C']:0;s[key+'C']=Math.max(0,s[key+'C']-C/FW_AREA);s[key+'N']=Math.max(0,s[key+'N']-N/FW_AREA);return {C,N}}
function fwAdd(s,key,a){s[key+'C']+=a.C/FW_AREA;s[key+'N']+=a.N/FW_AREA}
function fwReport(f){const stocks={mastC:0,mastN:0,cacheC:0,cacheN:0};for(const c of f.world.cells)for(const k of FW_KEYS)stocks[k]+=c.soil[k]*FW_AREA;const l=f.forest.ledger;return {stocks,ledger:{...l},animals:f.forest.animals.length,residualC:l.producedC-l.mastEatenC-l.decayedC-stocks.mastC-stocks.cacheC,residualN:l.producedN-l.mastEatenN-l.decayedN-stocks.mastN-stocks.cacheN}}
function fwValidate(f){const z=f.forest;if(!z||z.schema!==1||z.day!==f.world.day||!Object.keys(fwLedger()).every(k=>lvFinite(z.ledger?.[k]))||!f.world.cells.every(c=>FW_KEYS.every(k=>lvFinite(c.soil[k])))||z.animals?.length!==4||!z.animals.every((a,i)=>a.id===i&&a.kind===(i<2?'squirrel':'cardinal')&&Number.isFinite(a.x)&&Number.isFinite(a.y)&&!blocked(a.x,a.y)&&a.hunger>=0&&a.hunger<=1&&lvFinite(a.intakeC)&&lvFinite(a.intakeN)&&Array.isArray(a.route)&&a.route.length<=2&&a.route.every(r=>Array.isArray(r.path)&&r.path.length>0&&r.path.every(p=>Number.isFinite(p.x)&&Number.isFinite(p.y)))))throw Error('Fauna florestal inválida');const r=fwReport(f),l=z.ledger;if(Math.abs(r.residualC)>1e-7||Math.abs(r.residualN)>1e-7||Math.abs(l.mastEatenC+l.herbEatenC-l.respC-l.returnedC)>1e-7||Math.abs(l.mastEatenN+l.herbEatenN-l.returnedN)>1e-7||l.recoveredC>l.cachedC+1e-7||l.recoveredN>l.cachedN+1e-7)throw Error('Balanço florestal inválido');return true}
function fwTravel(a,target,budget){const t=lvTravel(a,target,budget);const path=[t.path[0]];for(const q of t.path.slice(1)){const p=path.at(-1),n=Math.max(1,Math.ceil(Math.hypot(q.x-p.x,q.y-p.y)*4));let clear=lvClear(p,q);for(let j=1;clear&&j<=n;j++){const u=j/n;clear=!blocked(p.x+(q.x-p.x)*u,p.y+(q.y-p.y)*u)}if(!clear)return {path,arrived:false};path.push(q)}return {path,arrived:t.arrived}}
function fwStep(f){if(!f.forest)return f;const z=structuredClone(f.forest),w=f.world,cl=w.last.climate,cells=w.cells.map(c=>({...c,soil:{...c.soil}})),sites=fwSites(f),l=z.ledger,day=w.day,month=cl.month;let uptake=0,resp=0;const add=(k,a)=>{l[k+'C']+=a.C;l[k+'N']+=a.N};
 // Canopy reproductive allocation proxy: atmospheric carbon assimilation and mineral N debit.
 for(const p of sites){const s=cells[p.i].soil,temp=cl.tempC-(cells[p.i].z-profile.stationElevationM)*.0065;if(month>=7&&month<=10&&temp>5&&s.snow===0){const C=Math.min(.012*rpClamp(cl.light)*rpClamp(s.water/55)*rpClamp((temp-5)/15),s.mineralN*FW_AREA*45,Math.max(0,.6-s.mastC*FW_AREA));const N=C/45;s.mineralN-=N/FW_AREA;fwAdd(s,'mast',{C,N});add('produced',{C,N});uptake+=C}}
 for(const c of cells){const s=c.soil,activity=dcActivity(s,cl.tempC);for(const key of ['mast','cache']){const a=fwTake(s,key,s[key+'C']*FW_AREA*(key==='mast'?.007:.002)*activity);fwAdd(s,'litter',a);add('decayed',a)}}
 const herbs=sites.map(p=>({...p})); // Ground-accessible herbaceous seed bank; not a full cardinal diet.
 for(let j=0;j<z.animals.length;j++){const a=z.animals[(j+day)%z.animals.length],bird=a.kind==='cardinal',need=bird?.003:.015;let eaten=0,nitrogen=0;a.route=[];
  const fox=f.predation?.fox;
  a.response=null;
  if(faunaAlert(a,fox,day)){
   const flight=wildlifeRefuge(a,fox,sites,bird?160:100),end=flight.path.at(-1);
   a.response=bird?'flight':flight.arrived?'canopy':'flee';
   if(Math.abs(end.x-a.x)>1)a.face=end.x>a.x?1:-1;Object.assign(a,end);a.action=flight.path.length>1?'walk':'rest';
   a.route=[{path:flight.path,action:a.action,face:a.face}];a.intakeC=0;a.intakeN=0;a.hunger=rpClamp(a.hunger+.25);continue;
  }
  for(let phase=0;phase<2;phase++){const options=(bird?herbs:sites).map(p=>{const s=cells[p.i].soil,d=Math.hypot(p.x-a.x,p.y-a.y),key=bird?'seed':s.mastC>1e-9?'mast':s.cacheC>1e-9?'cache':'seed',stock=s[key+'C']*FW_AREA;return {...p,key,stock,d,score:Math.min(1,stock/need)*3-d/220}}).filter(p=>p.d<(bird?420:240)&&p.stock>1e-9&&cells[p.i].soil.snow<1);options.sort((p,q)=>q.score-p.score||p.i-q.i);const target=options[0];let act='rest',path=[{x:a.x,y:a.y}];
   if(target){const travel=bird?{path:[{x:a.x,y:a.y},{x:target.x,y:target.y}],arrived:true}:fwTravel(a,target,120);path=travel.path;const end=path.at(-1);if(Math.abs(end.x-a.x)>1)a.face=end.x>a.x?1:-1;a.x=end.x;a.y=end.y;act=travel.arrived?'eat':path.length>1?'walk':'rest';if(travel.arrived){const s=cells[target.i].soil,key=target.key,food=fwTake(s,key,Math.max(0,need-eaten));add(key==='seed'?'herbEaten':'mastEaten',food);if(key==='cache')add('recovered',food);eaten+=food.C;nitrogen+=food.N;const returned=food.C*.35;fwAdd(s,'litter',{C:returned,N:food.N});l.returnedC+=returned;l.returnedN+=food.N;resp+=food.C-returned;l.respC+=food.C-returned;
    // Cache in the same visited cell: burial is real; spatial transport is deferred until a carried-stock model exists.
    if(!bird&&key==='mast'&&month>=7&&month<=10&&eaten>=need*.75){const saved=fwTake(s,'mast',.012);fwAdd(s,'cache',saved);add('cached',saved);if(saved.C>0)act='cache';}
   }}a.action=act;a.route.push({path,action:act,face:a.face});}
  a.intakeC=eaten;a.intakeN=nitrogen;a.hunger=rpClamp(a.hunger+.25*(1-eaten/need)-.2*eaten/need);
 }
 z.day=day;const fertilityLedger={...f.fertilityLedger,uptakeC:f.fertilityLedger.uptakeC+uptake,soilRespC:f.fertilityLedger.soilRespC+resp},dailyFertility={...f.dailyFertility,uptakeC:f.dailyFertility.uptakeC+uptake,soilRespC:f.dailyFertility.soilRespC+resp};const last={...w.last,ledger:{...w.last.ledger,carbonUptake:w.last.ledger.carbonUptake+uptake/FW_AREA,respiredC:w.last.ledger.respiredC+resp/FW_AREA}};return {...f,world:{...w,cells,last},forest:z,fertilityLedger,dailyFertility};
}
function fwActors(){if(!fwImage.naturalWidth||!farm.forest)return [];const arr=[],now=performance.now();for(const p of fwSites(farm)){const q=farm.world.cells[p.i].soil;if(q.mastC*FW_AREA<.015||q.snow>1||p.x<camera.x-8||p.x>camera.x+fieldCanvas.width+8||p.y<camera.y-8||p.y>camera.y+fieldCanvas.height+8)continue;const r=FW_ATLAS.mast[0];arr.push({y:p.y,draw:g=>{worldSprite(g,fwImage,r,Math.round(p.x-camera.x-r[2]/2),Math.round(p.y-camera.y-r[3]),r[2],r[3])}})}for(const a of farm.forest.animals){const {x,y,action:act,face,lift}=motionRoute(a,motionAge(now));const key=a.kind+'_'+(act==='walk'?'walk':act==='eat'||act==='cache'?'eat':'rest'),frames=FW_ATLAS[key],r=frames[Math.floor(now/(act==='walk'?150:350))%frames.length];if(x<camera.x-30||y<camera.y-30||x>camera.x+fieldCanvas.width+30||y>camera.y+fieldCanvas.height+30)continue;arr.push({y,draw:g=>{g.save();g.translate(Math.round(x-camera.x),Math.round(y-camera.y-lift));g.scale(face,1);worldSprite(g,fwImage,r,Math.round(-r[2]/2),-r[3],r[2],r[3]);g.restore()}})}return arr}

const PX_ATLAS={"rest":[[0,0,30,14],[32,0,30,24]],"walk":[[64,0,30,15],[96,0,30,15],[128,0,30,15],[160,0,30,16]],"stalk":[[192,0,30,14]],"alert":[[224,0,24,24]],"jump":[[256,0,28,24]],"meat":[[288,0,30,15]],"berry":[[0,40,30,20]],"fruit":[[32,40,10,10]]};const pxImage=new Image();pxImage.src="data:image/png;base64,@@ASSET:img_134.png@@";
/* CP22: finite rabbit bodies and carcasses; seasonal berry resource. kg C/N; illustrative parameters. */
const PX_AREA=100,PX_BODY={C:.18,N:.045};
const pxLedger=()=>({kills:0,attempts:0,escapes:0,berryProducedC:0,berryProducedN:0,berryEatenC:0,berryEatenN:0,berryDecayC:0,berryDecayN:0,meatEatenC:0,meatEatenN:0,meatRespC:0,meatReturnedC:0,meatReturnedN:0,carcassDecayC:0,carcassDecayN:0,berryRespC:0});
function pxInit(f){const sites=fwSites(f),r=f.livestock.animals.find(a=>a.kind==='rabbit');const p=sites.slice().sort((a,b)=>Math.abs(Math.hypot(a.x-r.x,a.y-r.y)-100)-Math.abs(Math.hypot(b.x-r.x,b.y-r.y)-100))[0];return {...f,world:{...f.world,cells:f.world.cells.map(c=>({...c,soil:{...c.soil,berryC:0,berryN:0}}))},predation:{schema:1,day:f.world.day,fox:{x:p.x,y:p.y,face:1,hunger:.35,action:'rest',route:[{x:p.x,y:p.y}],lastMeal:'none',intakeC:0,failedDays:0},prey:f.livestock.animals.filter(a=>a.kind==='rabbit').map(a=>({id:a.id,alive:true,...PX_BODY})),carcasses:[],ledger:pxLedger()}}}
function pxReport(f) {
    const z=f.predation,l=z.ledger,live=faunaTotal(z.prey);
    const dead=z.carcasses.reduce((sum,a)=>{faunaAdd(sum,a);return sum},faunaStock());
    const fox=faunaTotal([z.fox]);
    const berry=f.world.cells.reduce((sum,c)=>{
        sum.C+=c.soil.berryC*PX_AREA;sum.N+=c.soil.berryN*PX_AREA;return sum;
    },faunaStock());
    const residual=e=>2*PX_BODY[e]+z.opening[e]+z.flows.grazed[e]+z.flows.fruit[e]
        -live[e]-fox[e]-dead[e]-z.flows.respired[e]-z.flows.returned[e]
        -l['meatReturned'+e]-l['carcassDecay'+e]-(e==='C'?l.meatRespC:0);
    return {live,dead,berry,alive:z.prey.length,fox:{...z.fox},ledger:{...l},
        births:z.births,conceptions:z.conceptions,interruptions:z.interruptions,deaths:{...z.deaths},
        residualC:residual('C'),residualN:residual('N'),
        berryResidualC:l.berryProducedC-l.berryEatenC-l.berryDecayC-berry.C,
        berryResidualN:l.berryProducedN-l.berryEatenN-l.berryDecayN-berry.N};
}
function pxValidate(f) {
    const z=f.predation, stock=a=>a&&lvFinite(a.C)&&lvFinite(a.N);
    const count=n=>Number.isSafeInteger(n)&&n>=0;
    const point=p=>lvPoint(p)&&!blocked(p.x,p.y);
    const memory=m=>m===null||(point(m)&&count(m.day)&&m.day<=z.day);
    const actor=a=>stock(a)&&stock(a.reserve)&&point(a)&&count(a.age)&&count(a.cooldown)&&
        count(a.hungryDays)&&['F','M'].includes(a.sex)&&typeof a.alive==='boolean'&&
        (a.alive?a.cause===null:['age','hunger','predation'].includes(a.cause)&&!a.C&&!a.N&&!a.reserve.C&&!a.reserve.N&&!a.pregnancy&&!a.route?.length)&&
        lvFinite(a.hunger)&&a.hunger<=1&&[1,-1].includes(a.face)&&memory(a.memory)&&
        (a.pregnancy===null||(a.alive&&a.sex==='F'&&a.age>=FAUNA.maturity&&
            stock(a.pregnancy.stock)&&a.pregnancy.stock.C===2*FAUNA.kit.C&&a.pregnancy.stock.N===2*FAUNA.kit.N&&
            count(a.pregnancy.due)&&a.pregnancy.due>=z.day&&a.pregnancy.due<=z.day+FAUNA.gestation));
    const fox=z?.fox;
    if(!z||z.schema!==2||z.day!==f.world.day||!actor(fox)||fox.pregnancy!==null||!memory(fox.sighting??null)||
        !['rest','walk','stalk','escape','hunt','meat','berry','search'].includes(fox.action)||
        !lvFinite(fox.intakeC)||!count(fox.failedDays)||!['none','meat','berry'].includes(fox.lastMeal)||
        !Array.isArray(fox.route)||fox.route.length>300||!fox.route.every(lvPoint)||
        !stock(z.opening)||!Object.keys(faunaFlows()).every(k=>stock(z.flows?.[k]))||
        !Object.keys(pxLedger()).every(k=>lvFinite(z.ledger?.[k]))||
        ![z.nextId,z.births,z.conceptions,z.interruptions,z.deaths?.hunger,z.deaths?.age].every(count)||
        z.nextId!==6+z.births||!Array.isArray(z.prey)||!z.prey.every(a=>actor(a)&&a.alive&&
        count(a.id)&&a.id>=4&&a.id<z.nextId&&a.kind==='rabbit'&&
        (a.motherId===undefined||(count(a.motherId)&&a.motherId>=4&&a.motherId<a.id))&&
        ['rest','walk','graze'].includes(a.action)&&Array.isArray(a.route)&&a.route.length<=1&&
        a.route.every(r=>lvPoint(r)&&[1,-1].includes(r.face)&&['rest','walk','graze'].includes(r.action)&&
            Array.isArray(r.path)&&r.path.length>0&&r.path.length<=300&&r.path.every(lvPoint))&&
        stock(a.lastIntake)&&lvFinite(a.lastIntake.targetN)&&lvFinite(a.nStress)&&a.nStress<=1)||
        new Set(z.prey.map(a=>a.id)).size!==z.prey.length||
        !Array.isArray(z.carcasses)||!z.carcasses.every(a=>stock(a)&&point(a)&&count(a.id)&&
            (a.id===0?!fox.alive:a.id>=4&&a.id<z.nextId&&!z.prey.some(p=>p.id===a.id&&p.alive)))||
        new Set(z.carcasses.map(a=>a.id)).size!==z.carcasses.length||
        !f.world.cells.every(c=>lvFinite(c.soil.berryC)&&lvFinite(c.soil.berryN)))throw Error('Fauna inválida');
    const r=pxReport(f);
    if([r.residualC,r.residualN,r.berryResidualC,r.berryResidualN].some(x=>!Number.isFinite(x)||Math.abs(x)>1e-7)||
        z.ledger.attempts!==z.ledger.kills+z.ledger.escapes||
        2+z.births!==z.prey.length+z.ledger.kills+z.deaths.hunger+z.deaths.age-Number(!fox.alive)||
        z.conceptions!==z.births/2+z.interruptions+z.prey.filter(a=>a.pregnancy).length)throw Error('Balanço da fauna inválido');
    return true;
}
function pxTake(a,amount){const C=Math.min(a.C,Math.max(0,amount)),N=a.C>0?a.N*C/a.C:0;a.C=Math.max(0,a.C-C);a.N=Math.max(0,a.N-N);return {C,N}}
function pxNoise(day,id){let x=Math.imul(day+1,0x9e3779b1)^Math.imul(id+9,0x85ebca6b);x=Math.imul(x^(x>>>16),0x7feb352d);x=Math.imul(x^(x>>>15),0x846ca68b);return ((x^(x>>>16))>>>0)/4294967296}
function pxStep(f,{allowHunt=true,allowForage=true}={}){const z=structuredClone(f.predation),l=z.ledger,a=z.fox,w=f.world,cl=w.last.climate,sites=fwSites(f),cells=w.cells.map(c=>({...c,soil:{...c.soil}})),day=w.day,month=cl.month;let uptake=0;a.route=a.alive?[{x:a.x,y:a.y}]:[];a.action='rest';a.intakeC=0;a.lastMeal='none';
 const add=(k,b)=>{l[k+'C']+=b.C;l[k+'N']+=b.N};
 for(const p of sites){const s=cells[p.i].soil;if(month>=5&&month<=8&&cl.tempC>10&&s.snow===0){const C=Math.min(.028*rpClamp(cl.light)*rpClamp(s.water/45)*rpClamp((cl.tempC-10)/12),s.mineralN*100*55,Math.max(0,.22-s.berryC*100)),N=C/55;s.mineralN-=N/100;fwAdd(s,'berry',{C,N});add('berryProduced',{C,N});uptake+=C}}
 for(const c of cells){const s=c.soil;const b=fwTake(s,'berry',s.berryC*100*(.018+.035*dcActivity(s,cl.tempC)));fwAdd(s,'litter',b);add('berryDecay',b)}
 for(const d of z.carcasses){
    const soil=cells[cellAt(d.x,d.y)].soil;
    const remaining=d.C+d.N;
    const decay=remaining<=1e-8?faunaStock(d.C,d.N):
        pxTake(d,d.C*(.025+.08*dcActivity(soil,cl.tempC)));
    if(remaining<=1e-8)Object.assign(d,faunaStock());
    fwAdd(soil,'litter',decay);
    add('carcassDecay',decay);
 }
 z.carcasses=z.carcasses.filter(d=>d.C+d.N>0);
 faunaRabbits(f,z,cells,cl,allowForage);
 if(a.alive){
    const spec=FAUNA.fox;
    const distance=p=>Math.hypot(p.x-a.x,p.y-a.y);
    const travel=(target,budget)=>{
        const t=fwTravel(a,target,budget),p=t.path.at(-1);
        a.route=t.path;
        if(Math.abs(p.x-a.x)>.5)a.face=p.x>a.x?1:-1;
        Object.assign(a,p);
        a.action=t.path.length>1?'walk':'search';
        return t.arrived;
    };
    const eat=(target,meal)=>{
        const soil=cells[cellAt(a.x,a.y)].soil;
        const bite=meal==='meat'?pxTake(target,spec.bite):fwTake(cells[target.i].soil,'berry',spec.bite);
        if(meal==='meat')faunaAdd(z.flows.meat,bite);
        else{add('berryEaten',bite);faunaAdd(z.flows.fruit,bite)}
        faunaEat(z,a,bite,spec,soil);
        a.intakeC=bite.C;a.lastMeal=meal;a.action=meal;
        if(bite.C>.008)a.memory={x:a.x,y:a.y,day};
    };
    const carcass=z.carcasses.filter(p=>p.C>1e-8&&distance(p)<240)
        .sort((p,q)=>distance(p)-distance(q)||p.id-q.id)[0];
    const berry=sites.filter(p=>cells[p.i].soil.berryC*PX_AREA>.008&&distance(p)<220)
        .sort((p,q)=>distance(p)-distance(q)||p.i-q.i)[0];
    const prey=allowHunt&&z.prey.filter(p=>p.alive&&faunaPerceives(a,p,FAUNA_SIGHT.fox))
        .sort((p,q)=>distance(p)-distance(q)||p.id-q.id)[0];
    if(a.reserve.C>spec.need*5){a.action='rest'}
    else if(carcass){if(travel(carcass,135))eat(carcass,'meat')}
    else if(prey&&(!berry||a.reserve.N<.025||distance(prey)<distance(berry))){
        a.sighting={x:prey.x,y:prey.y,day};
        const encounter=faunaChase(a,prey),end=encounter.foxPath.at(-1);
        if(Math.abs(end.x-a.x)>.5)a.face=end.x>a.x?1:-1;
        Object.assign(a,end,{route:encounter.foxPath,action:'stalk'});
        const refuge=encounter.preyPath.at(-1);
        const path=[...(prey.route[0]?.path??[{x:prey.x,y:prey.y}]),...encounter.preyPath.slice(1)];
        if(Math.abs(refuge.x-prey.x)>.5)prey.face=refuge.x>prey.x?1:-1;
        if(path.length<=300){
            Object.assign(prey,refuge,{action:'walk'});
            prey.route=[{x:prey.x,y:prey.y,face:prey.face,action:'walk',path}];
        }
        l.attempts++;
        const cover=rpClamp(cells[cellAt(prey.x,prey.y)].soil.plantC/.25);
        if(encounter.contact&&pxNoise(day+w.seed,prey.id)<.29*(1-cover*.65)){
            a.sighting=null;
            faunaDie(z,prey,'predation');
            eat(z.carcasses.at(-1),'meat');
            a.action='hunt';
        }else{
            l.escapes++;
            a.action='escape';
        }
    }else if(berry){if(travel(berry,120))eat(berry,'berry')}
    else{
        const nearby=sites.filter(p=>distance(p)>25&&distance(p)<220);
        const remembered=a.memory&&day-a.memory.day<=4&&distance(a.memory)>12;
        const target=faunaSighting(a,day)??(remembered?a.memory:nearby.length?
            nearby[Math.floor(pxNoise(day+w.seed,0)*nearby.length)]:null);
        if(target)travel(target,100);
        a.action='search';
    }
    a.failedDays=a.intakeC>0?0:a.failedDays+1;
    faunaMaintain(z,a,spec,cells[cellAt(a.x,a.y)].soil,rpClamp((4-cl.tempC)/18)*.25);
    if(a.alive)faunaGrow(a,spec.adult,.014);
 }
 z.prey=z.prey.filter(a=>a.alive);
 z.day=day;
 return {...f,predation:z,
    world:{...w,cells,last:{...w.last,ledger:{...w.last.ledger,
        carbonUptake:w.last.ledger.carbonUptake+uptake/PX_AREA}}},
    fertilityLedger:{...f.fertilityLedger,uptakeC:f.fertilityLedger.uptakeC+uptake},
    dailyFertility:{...f.dailyFertility,uptakeC:f.dailyFertility.uptakeC+uptake}};
}
function pxActors(){
 if(!pxImage.naturalWidth||!farm.predation)return [];
 const arr=[],now=performance.now(),elapsed=motionAge(now);
 const fox=farm.predation.fox;
 const a=fox.alive?fox:elapsed<MOTION_REVEAL?lvMotion?.prior.find(p=>p.kind==='fox'):null;
 if(a){
    let x=a.x,y=a.y,act=fox.alive?a.action:'rest',face=a.face;
    if(elapsed<2.8&&a.route.length>1){
        const u=Math.min(1,elapsed/2.5),p=lvInterpolate(a.route,u);
        x=p.x;y=p.y;face=p.face??face;
        if(u<1)act='walk';
        else if(a.action==='hunt')act='stalk';
    }else if(act==='hunt'&&elapsed<3.1)act='jump';
    if(elapsed>=MOTION_SECONDS&&(act==='walk'||act==='search'))act='rest';
    const frames=PX_ATLAS[({rest:'rest',walk:'walk',search:'walk',stalk:'stalk',escape:'alert',
        hunt:'meat',meat:'meat',berry:'berry',jump:'jump'})[act]];
    const r=frames[Math.floor(now/180)%frames.length];
    arr.push({y,draw:g=>{
        g.save();g.translate(Math.round(x-camera.x),Math.round(y-camera.y));g.scale(face,1);
        worldSprite(g,pxImage,r,Math.round(-r[2]/2),-r[3],r[2],r[3]);g.restore();
    }});
 }
 for(const p of fwSites(farm)){if(farm.world.cells[p.i].soil.berryC*100<.015)continue;const b=PX_ATLAS.fruit[0];arr.push({y:p.y,draw:g=>worldSprite(g,pxImage,b,Math.round(p.x-camera.x-b[2]/2),Math.round(p.y-camera.y-b[3]),b[2],b[3])})}return arr}

function liveStep(f){const prepared=dcPrepare(f);const next=pxStep(fwStep(rpStep(dcFinish(f,phenologyStep(f,lvStep(stepFarm(prepared)))))));return aqFarmStep(next)}

let farm = createFarm(COLS, ROWS, 4801);farm.livestock=lvNew(farm.world.day);farm.phenology=phenologyInit(farm);farm=dcInit(farm);dcValidate(farm);farm=rpInit(farm);rpValidate(farm);farm=fwInit(farm);fwValidate(farm);farm=faunaMigrate(pxInit(farm));pxValidate(farm);farm.aquatic=aqInit(farm.world.day);
let lvMotion=null, activeRoom=null;
let player = {x:805,y:415,dir:'down'};
const camera = {x:0,y:0};
let inspected = null, work = null, gait = 0, isMoving = false, isRunning = false;
let touchRun = false, stickVector={x:0,y:0}, stickPointer=null, zoomMode=1;
let showWeather=true, weatherPhase=0;
let season = 0, needsPaint = true, lastTime = 0, request = 0, autoTimer = null;
const keysHeld = new Set(), directions = new Map();
const groundObjects = [...SCENES].sort((a,b)=>a.y-b.y);
const keyVectors = {ArrowUp:'up',KeyW:'up',ArrowDown:'down',KeyS:'down',ArrowLeft:'left',KeyA:'left',ArrowRight:'right',KeyD:'right'};
const twoPlaces = new Intl.NumberFormat('pt-BR',{maximumFractionDigits:2});
function formatted(value) {return twoPlaces.format(value)}
function selectedCell() {return inspected ?? cellAt(player.x,player.y)}
function environment() {return farm.world.last?.climate ?? weather(farm.world.day,farm.world.seed)}
function notice(message) {element('feedback').textContent=message}
function schedule() {
    needsPaint=true;
    if(!request) request=requestAnimationFrame(frame);
}
function follow() {
    camera.x=Math.round(clampField(player.x-fieldCanvas.width*.46,0,MAP_W-fieldCanvas.width));
    camera.y=Math.round(clampField(player.y-fieldCanvas.height*.60,0,MAP_H-fieldCanvas.height));
}
function resizeField() {
    const rect=fieldCanvas.getBoundingClientRect();
    const zoom=zoomMode===1?1:2;
    fieldCanvas.width=Math.min(MAP_W,Math.max(1,Math.round(rect.width/zoom)));
    fieldCanvas.height=Math.min(MAP_H,Math.max(1,Math.round(rect.height/zoom)));
    follow();draw();schedule();
}
function zoneAt(x,y){
 const room=fieldRoomAt(x,y);
 if(room)return room.label;
 if(x>962&&x<1190&&y>411&&y<625)return 'Pasto';
 if(x>=810&&x<=960&&y>=355&&y<487)return 'Quintal';
 if(onBridge(x,y))return 'Ponte do Amieiro';
 if(Math.abs(x-riverX(y))<riverWidth(y)+45)return 'Margem do riacho';
 if(farm.garden.plots.some(p=>{const b=bedPoint(p.index);return Math.hypot(x-b.x,y-b.y)<75}))return 'Horta';
 if(x>910&&x<1200&&y>305&&y<630)return 'Pátio dos animais';
 if(Math.hypot(x-798,y-372)<145)return 'Sede da fazenda';
 if(Math.abs(y-pathY(x))<30)return 'Caminho rural';
 return 'Mata e prados';
}
function updateLocation(){const z=zoneAt(player.x,player.y);element('location').textContent=z;
 element('zone-hint').textContent={'Ponte do Amieiro':'Atravesse para explorar a outra margem.','Margem do riacho':'Aproxime-se da água para coletar.','Horta':'Abra Fazenda para plantar, regar ou colher.','Pátio dos animais':'Abra Animais para cuidar dos estoques.','Sede da fazenda':'Explore a horta, o pátio e o riacho.','Caminho rural':'Siga a trilha para encontrar outras áreas.','Mata e prados':'Explore a vegetação e observe a fauna.','Pasto':'Área aberta para o gado.','Quintal':'Caminhos ligam a casa, a horta e os abrigos.'}[z]??'Entre e saia pela porta.';
}
function updateOverview(){
 const canvas=element('overview');if(!canvas||element('panel-map').hidden)return;
 const g=canvas.getContext('2d'),sx=canvas.width/MAP_W,sy=canvas.height/MAP_H;
 g.imageSmoothingEnabled=false;g.drawImage(groundLayer,0,0,canvas.width,canvas.height);
 g.save();g.scale(sx,sy);
 for(const o of SCENES){g.fillStyle=o.name==='tree'?'#40583b':o.name==='pedra'?'#a19b83':'#6d5139';g.fillRect(o.x-o.hw,o.y-o.depth,Math.max(4,o.hw*2),Math.max(6,o.depth));}
 for(const p of farm.garden.plots){const b=bedPoint(p.index);g.fillStyle='#f0d597';g.fillRect(b.x-22,b.y,44,15)}
 g.strokeStyle='#fff0bf';g.lineWidth=5;g.strokeRect(camera.x,camera.y,fieldCanvas.width,fieldCanvas.height);
 g.fillStyle='#e8b95d';g.beginPath();g.arc(player.x,player.y,13,0,Math.PI*2);g.fill();g.strokeStyle='#273829';g.stroke();g.restore();
}
function setFieldTab(name){
 for(const key of ['farm','animals','map','journal']){const active=key===name;element('tab-'+key).setAttribute('aria-selected',String(active));element('panel-'+key).hidden=!active}
 if(name==='map')updateOverview();
}

function updateGround() {
    season=seasonIndex(environment().month);
    paintGround(farm.world,season,farm.aquatic);
    updatePanel(); updateOverview(); schedule();
}
function updatePanel() {
    const w=farm.world, cl=environment(), index=selectedCell(), c=w.cells[index];
    const row=Math.floor(index/COLS)+1,col=index%COLS+1;
    updateLocation();
    let d=w.day%365,m=0;while(d>=profile.days[m]){d-=profile.days[m];m++}element('date').textContent=seasonNames[season]+' · '+(d+1)+' '+seasonCalendar[m]+' · Ano '+(Math.floor(w.day/365)+1);
    element('climate').textContent=formatted(cl.tempC)+' °C · '+(cl.rainMm>0?formatted(cl.rainMm)+' mm de chuva':'sem chuva');
    element('place').textContent=(inspected===null?'Parcela aos seus pés':'Parcela observada')+' · '+row+' / '+col;
    element('cell').textContent='Água no solo '+formatted(c.soil.water)+' mm · Gramíneas '+formatted(100*c.soil.grassCarbon)+' kg C · Leguminosas '+formatted(100*c.soil.legumeCarbon)+' kg C';
    element('agent').textContent=w.steward?.last?.reason || '';
    const l=w.last?.ledger;const localTemp=cl.tempC-(c.z-profile.stationElevationM)*.0065;
    element('hydrology').textContent='Solo: '+(c.soil.water<40?'seco':c.soil.water>85?'muito úmido':'úmido')+' · '+(c.soil.snow>0?'Neve '+formatted(c.soil.snow)+' mm · ':'')+'Água superficial '+formatted(c.surface)+' mm · '+(localTemp<=0?'frio local':'')+' · Evaporação superficial no vale '+formatted((l?.surfaceEvap??0)*100)+' L/dia';
    updateStock();
    const aq=farm.aquatic.reaches[row-1];element('aquatic-status').textContent='Riacho, trecho '+row+' / '+ROWS+' · '+formatted(aq.temp)+' °C · Oxigênio '+formatted(aqDO(aq))+' mg/L · Água '+formatted(aq.water)+' L · Algas '+formatted(aq.algaeC*1000)+' g C · Detritos '+formatted(aq.detC*1000)+' g C';
    const dc=dcReport(farm);element('decomposition-status').textContent='Detritos nesta parcela: madeira '+formatted(c.soil.woodC*100)+' kg C · folhas '+formatted(c.soil.leafC*100)+' kg C. Transferido para matéria orgânica ativa no vale: '+formatted(dc.transferred.woodC+dc.transferred.leafC)+' kg C.';
    const rp=rpReport(farm);element('reproduction-status').textContent='Banco de sementes: '+rp.stocks.seedC.toFixed(3)+' kg C em '+rp.seedCells+' parcelas · Polinizadores ativos: '+rp.active+' · Visitas cruzadas: '+rp.ledger.crossVisits+' · Germinação acumulada: '+rp.ledger.germinatedC.toFixed(3)+' kg C.';
    const fr=fwReport(farm);element('forest-status').textContent='Floresta: '+fr.animals+' animais · Sementes arbóreas '+fr.stocks.mastC.toFixed(2)+' kg C · Reservas enterradas '+fr.stocks.cacheC.toFixed(2)+' kg C · Consumo de sementes herbáceas '+fr.ledger.herbEatenC.toFixed(3)+' kg C.';
    const px=pxReport(farm);element('predator-status').textContent='Raposa-cinzenta: '+(px.fox.alive?({rest:'descansando',walk:'andando',search:'procurando alimento',stalk:'espreitando',escape:'presa escapou',hunt:'caçou e comeu',meat:'comendo carne',berry:'comendo frutos'})[px.fox.action]:'morta ('+(px.fox.cause==='age'?'idade':'fome')+')')+' · Coelhos '+px.alive+' · Nascimentos '+px.births+' · Gestações '+farm.predation.prey.filter(a=>a.pregnancy).length+' · Caças '+px.ledger.kills+' · Frutos '+px.berry.C.toFixed(2)+' kg C · Fome '+Math.round(px.fox.hunger*100)+'%.';
    const livestockState=farm.livestock;element('livestock-status').textContent='Animais: '+faunaVisible(farm).map(a=>LV_SPEC[a.kind].name+' '+(a.thirst>.6?'com sede':a.hunger>.6?'com fome':a.nStress>.6?'déficit de N':({eat:'comendo',drink:'bebendo',rest:'descansando',walk:'andando',graze:'pastando'})[a.action])).join(' · ');
    element('livestock-stock').textContent='Bebedouro '+formatted(livestockState.water)+' L · Feno '+formatted(livestockState.hay.C)+' kg C · Ração '+formatted(livestockState.ration.C)+' kg C · Pasto consumido '+formatted(livestockState.ledger.grazedC)+' kg C · N ingerido hoje '+formatted(livestockState.animals.reduce((n,a)=>n+a.lastIntake.N,0)*1000)+' g';
    element('phenology').textContent='Leguminosas: '+(PHENO_NAMES[phenologyStage(farm,index)]??'sem cobertura ativa')+' · C:N '+(c.soil.plantN>0?(c.soil.plantC/c.soil.plantN).toFixed(1):'indisponível')+' (estoques reais; estágio aproximado)';
}
function move(dx,dy,seconds,run=false) {
    if(work||!Number.isFinite(seconds)||seconds<=0||!Number.isFinite(dx)||!Number.isFinite(dy))return false;
    const length=Math.hypot(dx,dy);
    if(!length)return false;
    const horizontal=player.dir==='left'||player.dir==='right';
    const switchRatio=1.15;
    const faceX=horizontal?Math.abs(dy)<Math.abs(dx)*switchRatio:Math.abs(dx)>Math.abs(dy)*switchRatio;
    player.dir=faceX?(dx<0?'left':'right'):(dy<0?'up':'down');
    const distance=(run?135:82)*Math.min(seconds,.15)*Math.min(1,length), n=Math.max(1,Math.ceil(distance/2));
    const sx=distance*dx/length/n, sy=distance*dy/length/n;
    const beforeX=player.x,beforeY=player.y,previousCell=selectedCell();
    for(let i=0;i<n;i++){
        if(!blocked(player.x+sx,player.y))player.x+=sx;
        if(!blocked(player.x,player.y+sy))player.y+=sy;
    }
    const traveled=Math.hypot(player.x-beforeX,player.y-beforeY);
    gait+=traveled/(run?12:13);
    activeRoom=fieldRoomAt(player.x,player.y,activeRoom);
    inspected=null;
    if(previousCell!==selectedCell())updatePanel();
    updateLocation(); if(!element('panel-map').hidden)updateOverview();
    follow();schedule();
    return traveled>0;
}
function heroImage(id) {
    if(!heroImages.has(id)){
        const image=new Image();image.onload=schedule;image.src=HERO.images[id];heroImages.set(id,image);
    }
    return heroImages.get(id);
}
function drawHero() {
    const kind=work?.kind ?? (isMoving?(isRunning?'run':'walk'):'idle');
    const seq=HERO.atlas[kind][player.dir];
    const i=work?Math.min(seq.length-1,Math.floor(work.elapsed/work.duration*seq.length)):Math.floor(gait)%seq.length;
    let f=seq[i],im=heroImage(f.id);const g=fieldContext;heroDiagnostics.requested++;
    if(!im.naturalWidth){
        heroDiagnostics.fallbacks++;
        const substitute=[...seq.slice(i),...seq.slice(0,i),...HERO.atlas.idle[player.dir]].find(q=>heroImage(q.id).naturalWidth>0);
        if(substitute){f=substitute;im=heroImage(f.id)}
        else if(lastHeroFrame){f=lastHeroFrame;im=heroImage(f.id)}
    }
    if(!im.naturalWidth){
        heroDiagnostics.fallbacks++;
        const x=Math.round(player.x-camera.x),y=Math.round(player.y-camera.y);
        g.fillStyle='#283831';g.fillRect(x-4,y-12,8,12);
        g.fillStyle='#bc996f';g.fillRect(x-3,y-19,6,7);
        heroDiagnostics.drawn++;
        return;
    }
    lastHeroFrame=f;heroDiagnostics.drawn++;
    // 80 px da prancha correspondem a ~35 px no mundo; porta frontal mede 41 px.
    const scale=.45;
    g.save();g.translate(Math.round(player.x-camera.x),Math.round(player.y-camera.y));
    g.fillStyle='#262d254a';g.beginPath();g.ellipse(0,-1,6,2.4,0,0,Math.PI*2);g.fill();
    if(f.mirror)g.scale(-1,1);
    g.drawImage(im,Math.round(-(f.mirror?f.w-f.ax:f.ax)*scale),Math.round(-f.ay*scale),Math.round(f.w*scale),Math.round(f.h*scale));
    g.restore();
}
function drawNaturalDetail(g){
 if(scenery.naturalHeight!==356||season===3)return;
 for(let i=0;i<560;i++){
 const x=Math.floor(noiseField(i,71)*MAP_W),y=Math.floor(noiseField(i,72)*MAP_H);
 if(x<camera.x-20||x>camera.x+fieldCanvas.width+20||y<camera.y-20||y>camera.y+fieldCanvas.height+20)continue;
 if(Math.abs(x-riverX(y))<riverWidth(y)+10||Math.abs(y-pathY(x))<23||blocked(x,y))continue;
 if(farm.garden.plots.some(p=>{const b=bedPoint(p.index);return Math.abs(x-b.x)<53&&Math.abs(y-b.y)<32}))continue;
 if(x>650&&x<1160&&y>270&&y<540&&noiseField(i,74)<.72)continue;
 const soil=farm.world.cells[cellAt(x,y)].soil;if(soil.snow>1||soil.plantC<.035||noiseField(i,73)>Math.min(1,soil.plantC/.22))continue;
 const r=NEW_REGIONS['ground_'+(1+i%13)];worldSprite(g,scenery,r,Math.round(x-camera.x-r[2]/2),Math.round(y-camera.y-r[3]),r[2],r[3]);
 }
}
const PHENO_ATLAS=[[0, 0, 4, 3], [19, 0, 8, 8], [38, 0, 15, 10], [57, 0, 15, 14], [76, 0, 15, 14]];const phenoImage=new Image();phenoImage.src="data:image/png;base64,@@ASSET:img_135.png@@";
function drawPhenology(g){if(!phenoImage.naturalWidth)return;
 for(let i=0;i<farm.world.cells.length;i++){
  let stage=phenologyStage(farm,i);const soil=farm.world.cells[i].soil;if(stage===4&&soil.fruitC<.000001&&(farm.reproduction.lastRelease[i]<0||farm.world.day-farm.reproduction.lastRelease[i]>15))stage=2;if(stage<0)continue;
  if(farm.garden.plots.some(p=>p.index===i))continue;
  const count=Math.min(4,Math.max(1,Math.ceil(soil.legumeCarbon/.035))),r=PHENO_ATLAS[stage];
  for(let j=0;j<count;j++){const x=(i%COLS)*CELL_W+(0.18+noiseField(i*7+j,111)*.64)*CELL_W,y=Math.floor(i/COLS)*CELL_H+(0.18+noiseField(i*7+j,112)*.64)*CELL_H;
   if(x<camera.x-20||x>camera.x+fieldCanvas.width+20||y<camera.y-20||y>camera.y+fieldCanvas.height+20||blocked(x,y)||Math.abs(y-pathY(x))<24||Math.abs(x-riverX(y))<riverWidth(y)+10)continue;
   worldSprite(g,phenoImage,r,Math.round(x-camera.x-r[2]/2),Math.round(y-camera.y-r[3]),r[2],r[3]);
  }
 }
}

function drawWeather(g){
 if(!showWeather)return;
 const cl=environment(),w=fieldCanvas.width,h=fieldCanvas.height;
 if(cl.rainMm<=0)return;
 const snow=cl.tempC-(farm.world.cells[cellAt(player.x,player.y)].z-profile.stationElevationM)*.0065<=0;
 const count=Math.min(95,Math.max(8,Math.round(cl.rainMm*3)));
 g.save();g.fillStyle=snow?'#edf1ea':'#a5bbc4';g.globalAlpha=snow?.8:.45;
 for(let i=0;i<count;i++){
  const x=Math.floor((noiseField(i,91)*w+weatherPhase*(snow?1:3))%w),y=Math.floor((noiseField(i,92)*h+weatherPhase*(snow?2:9))%h);
  g.fillRect(x,y,snow?2:1,snow?2:5);
 }
 g.restore();
}
function lvDraw(g,key,x,y,face=1,size=1){const r=LV_ATLAS[key];if(!r||!lvImage.naturalWidth)return;g.save();g.translate(Math.round(x-camera.x),Math.round(y-camera.y));if(face<0)g.scale(-1,1);const w=Math.round(r[2]*size),h=Math.round(r[3]*size);worldSprite(g,lvImage,r,-Math.floor(w/2),-h,w,h);g.restore()}
function lvActors(){
 const l=farm.livestock,now=performance.now(),elapsed=motionAge(now),arr=[];
 const animals=motionFauna(faunaVisible(farm),kind=>['rabbit','hen','rooster','cow'].includes(kind),elapsed);
 for(const a of animals){
    const {x,y,action:act,face}=motionRoute(a,elapsed);
    const type=a.kind==='rooster'?'walk':act==='walk'?'walk':act==='eat'||act==='graze'?'eat':'rest';
    const count=a.kind==='hen'&&type==='rest'?2:a.kind==='rabbit'&&type==='walk'?6:4;
    const i=act==='walk'||act==='eat'||act==='graze'?Math.floor(now/180+a.id*.7)%count:0;
    arr.push({y,draw:g=>{
        g.fillStyle='#26331b44';g.fillRect(Math.round(x-camera.x-3),Math.round(y-camera.y-1),6,2);
        lvDraw(g,a.kind+'_'+type+'_'+i,x,y,face,a.kind==='rabbit'?Math.max(.45,Math.min(1,.4+a.age/FAUNA.maturity)):1);
    }});
 }
 const state=(v,max)=>v<=1e-8?0:v<max*.65?1:2;for(const [key,site,value,max] of [['comedouro',LV_SITES.ration,l.ration.C,LV_CAP.ration],['bebedouro',LV_SITES.water,l.water,LV_CAP.water],['feno',LV_SITES.hay,l.hay.C,LV_CAP.hay],['nest',LV_SITES.nest,0,1]])arr.push({y:site.y,draw:g=>lvDraw(g,key==='nest'?key:key+'_'+state(value,max),site.x,site.y)});return arr;}
function draw() {
    const g=fieldContext,w=fieldCanvas.width,h=fieldCanvas.height;
    g.imageSmoothingEnabled=false;
    g.drawImage(groundLayer,camera.x,camera.y,w,h,0,0,w,h);
    if(newArt){drawNaturalDetail(g);drawPhenology(g);}
    drawBeds(g);
    drawSelection(g);
    if(activeRoom)fieldPaintRoom(g,activeRoom);
    const furniture=activeRoom?.objects.map(o=>({y:o.y,draw:g=>fieldFurniture(g,o)}))??[];
    const layers=[...furniture,...fieldGroundDetails(),...dcActors(),...lvActors(),
        ...rpActors(),...fwActors(),...pxActors(),{y:player.y,draw:()=>drawHero()}];
    for(const o of groundObjects){
        if(o.building===activeRoom)continue;
        if(o.building&&o.name!=='casa'&&o.name!=='celeiro'){
            if(Math.abs(o.x-camera.x-w/2)<w/2+90&&Math.abs(o.y-camera.y-h/2)<h/2+90)
                layers.push({y:o.y,draw:g=>fieldPaintOutbuilding(g,o.building)});
            continue;
        }
        const image=o.building?sceneImages[0]:scenery;
        const r=(newArt||o.building?NEW_REGIONS:REGIONS)[o.name==='tree'?'copa'+season+'_'+o.variant:o.name];
        const left=o.x-r[2]/2,top=o.y-r[3]+3;
        const x=Math.round(left-camera.x),y=Math.round(top-camera.y);
        if(x+r[2]<=0||x>=w||y+r[3]<=0||y>=h||!image.naturalWidth)continue;
        if(o.building)layers.push(...fieldBuildingLayers(o.building,image,r,left,top));
        else layers.push({y:o.y,draw:g=>worldSprite(g,image,r,x,y,r[2],r[3])});
    }
    layers.sort((a,b)=>a.y-b.y);
    for(const layer of layers)layer.draw(g);
    drawWeather(g);
}
function frame(time){
    request=0;
    const dt=Math.min(.08,(time-(lastTime||time))/1000);lastTime=time;
    const held=new Set([...directions.values(),...Array.from(keysHeld,k=>keyVectors[k])]);
    const dx=Number(held.has('right'))-Number(held.has('left'))+stickVector.x;
    const dy=Number(held.has('down'))-Number(held.has('up'))+stickVector.y;
    isRunning=touchRun||keysHeld.has('ShiftLeft')||keysHeld.has('ShiftRight');
    if(work){work.elapsed+=dt;if(work.elapsed>=work.duration)work=null;needsPaint=true}
    const wasMoving=isMoving;
    isMoving=Boolean((dx||dy)&&move(dx,dy,dt,isRunning));
    if(wasMoving!==isMoving)needsPaint=true;
    if(needsPaint){draw();needsPaint=false}
    if(lvMotion&&time-lvMotion.start>=MOTION_SECONDS*1000&&!lvMotion.finished){
        lvMotion.finished=true;
        element('next').disabled=false;
    }
    if(dx||dy||work||(lvMotion&&!lvMotion.finished))schedule();else lastTime=0;
}
function step(days=1) {
    if(!Number.isInteger(days)||days<1||days>365)throw Error('Intervalo inválido');
    if(days===1&&lvMotion&&!lvMotion.finished)return false;
    const prior=motionActors(farm);
    for(let i=0;i<days;i++)farm=liveStep(farm);
    lvMotion=days===1?{prior:motionDepartures(prior,farm),start:performance.now(),finished:false}:null;
    element('next').disabled=Boolean(lvMotion);
    updateGround();
}
function setAuto(on) {
    if(autoTimer!==null)clearInterval(autoTimer);
    autoTimer=on?setInterval(()=>{if(!document.hidden&&!work)step()},6000):null;
    element('auto').setAttribute('aria-pressed',String(on));
}
function restore(text) {
    const decoded=decodeFarmSave(text), p=decoded.player;
    if(decoded.farm.world.w!==COLS||decoded.farm.world.h!==ROWS||blocked(p.x,p.y))throw Error('Posição incompatível com o vale.');
    setAuto(false);keysHeld.clear();directions.clear();resetStick();work=null;isMoving=false;gait=0;touchRun=false;element('run').setAttribute('aria-pressed','false');
    farm=decoded.farm;lvMotion=null;player=p;activeRoom=fieldRoomAt(p.x,p.y);element('next').disabled=false;inspected=null;follow();updateGround();
}
for(const kind of ['water','hay','ration'])element('lv-'+kind).onclick=()=>{if(work)return;if(Math.hypot(player.x-LV_SITES.ration.x,player.y-LV_SITES.ration.y)>150){notice('Aproxime-se do pátio dos animais.');return}const r=lvRefill(farm,kind);farm=r.farm;notice(r.message);updateGround()};
setInterval(()=>{if(!document.hidden)schedule()},50);
element('next').onclick=()=>{if(!work)step()};
element('run').onclick=()=>{touchRun=!touchRun;element('run').setAttribute('aria-pressed',String(touchRun));schedule()};
element('auto').onclick=()=>setAuto(autoTimer===null);
element('weather-view').onclick=()=>{showWeather=!showWeather;element('weather-view').setAttribute('aria-pressed',String(showWeather));schedule()};
setInterval(()=>{if(!document.hidden&&showWeather&&environment().rainMm>0){weatherPhase=(weatherPhase+1)%10000;schedule()}},120);
element('zoom').onclick=()=>{zoomMode=zoomMode===1?2:1;element('zoom').setAttribute('aria-pressed',String(zoomMode!==1));resizeField()};
element('save').onclick=()=>{
    try{localStorage.setItem(slot,encodeFarmSave(farm,player));notice('Partida salva neste navegador.')}
    catch{notice('O navegador não conseguiu salvar. Use Exportar arquivo.')}
};
element('load').onclick=()=>{
    try{const raw=localStorage.getItem(slot);if(!raw)throw Error('Nenhuma partida salva.');restore(raw);notice('Partida carregada.')}
    catch(e){notice(e.message)}
};
element('export').onclick=()=>{
    const url=URL.createObjectURL(new Blob([encodeFarmSave(farm,player)],{type:'application/json'}));
    const a=document.createElement('a');a.href=url;a.download='Ilha_Viva_Vale_do_Amieiro.json';a.click();
    setTimeout(()=>URL.revokeObjectURL(url),1500);
};
element('import').onchange=async e=>{
    const file=e.target.files[0];
    if(!file)return;
    try{if(file.size>8000000)throw Error('Arquivo muito grande.');restore(await file.text());notice('Partida importada.')}
    catch(error){notice('Falha ao importar. '+error.message)}
    finally{e.target.value=''}
};
for(const b of document.querySelectorAll('[data-dir]')){
    b.onpointerdown=e=>{e.preventDefault();b.setPointerCapture(e.pointerId);directions.set(e.pointerId,b.dataset.dir);schedule()};
    b.onlostpointercapture=b.onpointercancel=b.onpointerup=e=>{directions.delete(e.pointerId);schedule()};
}
function handleKey(e,down) {
    if(!(e.code in keyVectors || e.code==='ShiftLeft'||e.code==='ShiftRight')||e.ctrlKey||e.metaKey||e.altKey)return;
    e.preventDefault();if(down)keysHeld.add(e.code);else keysHeld.delete(e.code);schedule();
}
window.addEventListener('keydown',e=>handleKey(e,true));window.addEventListener('keyup',e=>handleKey(e,false));
window.addEventListener('blur',()=>{keysHeld.clear();directions.clear();resetStick();schedule()});
const stick=element('stick'), knob=element('knob');
function resetStick(){stickPointer=null;stickVector={x:0,y:0};knob.style.transform='translate(0,0)';schedule()}
function updateStick(e){
    const r=stick.getBoundingClientRect(),radius=r.width*.36;
    let x=(e.clientX-r.left-r.width/2)/radius,y=(e.clientY-r.top-r.height/2)/radius;
    const len=Math.hypot(x,y);if(len>1){x/=len;y/=len}
    knob.style.transform='translate('+Math.round(x*radius)+'px,'+Math.round(y*radius)+'px)';
    stickVector=len<.18?{x:0,y:0}:{x,y};schedule();
}
stick.onpointerdown=e=>{if(stickPointer!==null)return;e.preventDefault();stickPointer=e.pointerId;stick.setPointerCapture(e.pointerId);updateStick(e)};
stick.onpointermove=e=>{if(e.pointerId===stickPointer)updateStick(e)};
stick.onpointerup=stick.onpointercancel=stick.onlostpointercapture=e=>{if(e.pointerId===stickPointer)resetStick()};
element('control-mode').onclick=()=>{resetStick();directions.clear();const show=stick.hidden;stick.hidden=!show;element('arrows').hidden=show;element('control-mode').textContent=show?'Setas':'Analógico';schedule()};

fieldCanvas.onpointerdown=e=>{
    const rect=fieldCanvas.getBoundingClientRect();
    inspected=cellAt(camera.x+(e.clientX-rect.left)*fieldCanvas.width/rect.width,camera.y+(e.clientY-rect.top)*fieldCanvas.height/rect.height);
    updatePanel();schedule();
};
function updateStock(){
    const {stock,plots}=farm.garden, index=selectedCell();
    const plot=plots.find(p=>p.index===index);
    const status=cropStatus(farm,index);const description=({outside:'Fora da horta',empty:'Canteiro disponível',ready:'Pronto para cortar',frozen:'Canteiro congelado',growing:'Em crescimento · '+Math.floor(status.progress*100)+'%'})[status.kind];
    element('growth').value=status.progress;element('growth').hidden=!plot||status.kind==='empty';
    element('water-total').textContent=formatted(farm.garden.manualWaterL??0)+' L de rega · '+formatted(farm.garden.mulchedC??0)+' kg C devolvidos ao solo';
    element('stock').textContent=description+' · '+stock.starts+' mudas · Colheita armazenada '+formatted(stock.cropC)+' kg C · Cisterna '+formatted((farm.world.steward?.tankMm??0)*100)+' L';
}
function drawBeds(g){
    for(const p of farm.garden.plots){
        const index=p.index, x=(index%COLS)*CELL_W+61-camera.x, y=Math.floor(index/COLS)*CELL_H+91-camera.y;
        if(x>fieldCanvas.width+30||y>fieldCanvas.height+20||x< -35||y< -25)continue;
        const soil=farm.world.cells[index].soil;
        const height=Math.max(2,Math.min(10,Math.round(2+soil.legumeCarbon*75)));
        for(let row=0;row<4;row++){
            const start=Math.round(x-23+row*2), yy=Math.round(y+row*4);
            g.fillStyle=soil.water>65?'#71614a':'#8c7150';g.fillRect(start,yy,43,4);
            g.fillStyle='#ae9165';g.fillRect(start+2,yy,39,1);
            if(p.plantedDay===null)continue;
            for(let j=0;j<6;j++){
                const xx=start+3+j*7;
                g.fillStyle='#41583b';g.fillRect(xx,yy-height+2,1,height);
                g.fillStyle='#66854e';g.fillRect(xx-2,yy-height+2,2,2);g.fillRect(xx+1,yy-height+1,2,2);
                g.fillStyle='#abb572';g.fillRect(xx,yy-height,2,1);
            }
        }
    }
}
function bedPoint(index){return {x:(index%COLS)*CELL_W+61,y:Math.floor(index/COLS)*CELL_H+91}}
function drawSelection(g){
    const index=selectedCell(),p=farm.garden.plots.find(p=>p.index===index);
    if(p){const point=bedPoint(index),x=point.x-camera.x,y=point.y-camera.y;g.strokeStyle=cropStatus(farm,index).kind==='ready'?'#e4ce78':'#faf1c3';g.lineWidth=1;g.strokeRect(Math.round(x-28),Math.round(y-12),56,30);}
}
function tend(operation,kind) {
    if(work){notice('Aguarde a animação terminar.');return}
    const index=selectedCell();
    if(index!==cellAt(player.x,player.y)){notice('Caminhe até a parcela observada para trabalhar.');return}
    const point=bedPoint(index);
    if(farm.garden.plots.some(p=>p.index===index)&&Math.hypot(player.x-point.x,player.y-point.y)>58){notice('Aproxime-se do canteiro.');return}
    const result=operation(farm,index);notice(result.message);
    if(!result.ok)return;
    farm=result.farm;work={kind,elapsed:0,duration:.64};gait=0;
    updateGround();
}
element('plant').onclick=()=>tend(plantFarm,'hoe');
element('harvest').onclick=()=>tend(harvestFarm,'sickle');
element('water').onclick=()=>tend(waterFarm,'water');
element('mulch').onclick=()=>tend(mulchFarm,'hoe');
element('collect').onclick=()=>{
 if(work)return;const x=riverX(player.y),distance=Math.abs(player.x-x);
 if(distance>riverWidth(player.y)+25){notice('Aproxime-se da margem do riacho.');return}
 const r=collectFarmWater(farm,cellAt(x,player.y));notice(r.message);if(r.ok){farm=r.farm;updateGround()}
};
window.Continental={
    snapshot:()=>structuredClone({world:farm.world,farm,player,camera,season:seasonNames[season],action:work?.kind??(isMoving?(isRunning?'run':'walk'):'idle')}),
    step,move,interior:()=>activeRoom?.id??null,spriteDiagnostics:()=>({...spriteAudit}),heroDiagnostics:()=>({...heroDiagnostics,ready:[...heroImages.values()].filter(i=>i.naturalWidth>0).length,total:Object.keys(HERO.images).length}),aquaticReport:()=>aqReport(farm.aquatic),predationReport:()=>pxReport(farm),forestReport:()=>fwReport(farm),reproductionReport:()=>rpReport(farm),decompositionReport:()=>dcReport(farm),livestockReport:()=>lvReport(farm.livestock),artMode:()=>newArt?'new':'original'
};
for(const [i,source] of [NEW_SCENE,SCENE_IMAGE].entries()){
    sceneImages[i].addEventListener('load',schedule);
    sceneImages[i].src=source;
}
// Preload original frames; preserve atlas and pivots.
for(const id of Object.keys(HERO.images))heroImage(id);
for(const image of [lvImage,fwImage,pxImage,rpImage,dcImage,phenoImage])image.addEventListener('load',schedule);
element('visual').onclick=()=>{
    if(work)return;
    const target=sceneImages[newArt?1:0];
    if(!target.naturalWidth)return;
    scenery=target;
    newArt=!newArt;
    element('visual').textContent=newArt?'Arte nova':'Arte anterior';
    element('visual').setAttribute('aria-pressed',String(newArt));
    schedule();
};
new ResizeObserver(resizeField).observe(fieldCanvas);
for(const name of ['farm','animals','map','journal'])element('tab-'+name).onclick=()=>setFieldTab(name);
resizeField();updateGround();

