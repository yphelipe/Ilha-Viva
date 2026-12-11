// Laboratory only: no runtime changes. Run from repository root:
// node tools/lab_balanco_cultivo_mm19.mjs > /tmp/balanco.json
import { readFileSync } from 'node:fs';
function audit(defs, farm) {
  function assert(v,msg){if(!v)throw new Error(msg);}
  const section=(name)=>{const m=defs.match(new RegExp("const "+name+" := \\{\\n([\\s\\S]*?)\\n\\}"));assert(m,"section "+name);return m[1];};
  function records(name){const entries={};for(const ln of section(name).split("\n")){const m=ln.match(/^\s*"([^"]+)":\s*(\{.*\}),\s*(?:#.*)?$/);assert(m,"unrecognized record in "+name);entries[m[1]]=JSON.parse(m[2]);}return entries;}
  const crops=records("CROPS"),items=records("ITENS");
  assert(Object.keys(crops).length===6,"expected audited six crops; review scope if changed");
  const num=(name)=>{const m=farm.match(new RegExp("const "+name+": float = ([\\d.]+)"));assert(m,"market constant "+name);return Number(m[1]);};
  const demandMatch=farm.match(/const MERCADO_LIVRE := \{([^\n]+)\}/);assert(demandMatch,"market categories");
  const market={livre:JSON.parse("{"+demandMatch[1]+"}").cultura,queda:num("MERCADO_QUEDA"),piso:num("MERCADO_PISO"),decai:num("MERCADO_DECAI")};
  const seasonMatch=defs.match(/const DIAS_ESTACAO: int = (\d+)/);assert(seasonMatch,"calendar");const days=Number(seasonMatch[1]);assert(days===28,"review calendar");
  const season=d=>Math.floor((d-1)/days)%4;
  const survives=(c,first,last)=>{for(let d=first;d<=last;d++)if(!c.estacoes.includes(season(d)))return false;return true;};
  const marginal=(price,sat)=>Math.max(1,Math.floor(price*Math.max(market.piso,1-market.queda*Math.max(0,sat-market.livre))));
  const quote=(price,sat,n)=>{let total=0;for(let i=0;i<n;i++)total+=marginal(price,sat+i);return total;};
  function simulate(id,start,duration,plots,regrow=0,quality=0) {
    const c=crops[id], price=items[c.item].venda, end=start+duration-1;
    let due=0, seeds=0, harvests=0, watered=0, revenues=0,sat=0,activeDays=0;
    const harvestDays=[];
    // Perfect-water policy, one unit per plot, immediate sale each harvest.
    // Never plant a cycle which cannot mature by the horizon. No capital, stock, energy, fair, XP or soil effects.
    for(let d=start;d<=end;d++){
      if(due && !c.estacoes.includes(season(d)))due=0;
      if(due===d){
        harvests+=plots;harvestDays.push(d);
        // quality scenario: a hypothetical fraction at +20%, no new item ID or independent demand.
        // Normal lots sold first, premium second; this is a fixed sensitivity, not actual quality RNG.
        const premium=Math.floor(plots*quality);
        revenues+=quote(price,sat,plots-premium)+quote(Math.round(price*1.2),sat+plots-premium,premium);
        sat+=plots;
        const next=d+regrow;
        due=regrow>0&&next<=end&&survives(c,d,next)?next:0;
      }
      if(!due&&d+c.dias<=end&&survives(c,d,d+c.dias)){
        due=d+c.dias;seeds+=plots;
      }
      if(c.estacoes.includes(season(d)))activeDays++;
      if(due>d)watered+=plots;
      sat=Math.floor(sat*market.decai);
    }
    return {id,start,duration,plots,regrow,quality,seed_units:seeds,harvest_units:harvests,harvest_days:harvestDays,watering_tile_days:watered,active_days:activeDays,revenue:revenues,seed_cost:seeds*c.semente,margin:revenues-seeds*c.semente};
  }
  for(const [id,c] of Object.entries(crops))assert(items[c.item]?.venda===c.venda&&items[c.item].tipo==="cultura"&&Number.isInteger(c.dias)&&c.dias>0,"catalog mismatch "+id);
  assert(marginal(40,10)===40&&marginal(40,11)<40,"full price inclusive boundary");
  assert(quote(40,0,11)===440&&quote(40,0,12)<480,"quote boundary");
  const base=simulate("tomate",29,56,1);
  assert(base.harvest_units===9&&base.seed_units===9&&base.margin===423,"tomato baseline");
  assert(simulate("tomate",29,56,1,3).harvest_units===17,"regrowth case");
  assert(simulate("tomate",85,28,1).harvest_units===0,"winter boundary");
  assert(simulate("tomate",51,6,1).seed_units===0,"season boundary");
  const rows=[],scenarios=[];
  for(const id of Object.keys(crops))for(const start of [1,29,57,85])for(const duration of [28,112,336])for(const plots of [1,12,48]){
    rows.push(simulate(id,start,duration,plots));
    for(const regrow of [3,5,7,10])scenarios.push(simulate(id,start,duration,plots,regrow));
    scenarios.push(simulate(id,start,duration,plots,0,.25));
  }
  const annual=rows.filter(r=>r.start===1&&r.duration===112&&r.plots===12).map(({id,margin,harvest_units,watering_tile_days})=>({id,margin,harvest_units,watering_tile_days})).sort((a,b)=>b.margin-a.margin);
  const tomato=scenarios.filter(r=>r.id==="tomate"&&r.start===1&&r.duration===112&&r.plots===12&&r.regrow>0).map(({regrow,margin,harvest_units,seed_units,watering_tile_days})=>({regrow,margin,harvest_units,seed_units,watering_tile_days}));
  const quality=rows.filter(r=>r.start===1&&r.duration===112&&r.plots===12).map(r=>{const q=scenarios.find(s=>s.id===r.id&&s.start===r.start&&s.duration===r.duration&&s.plots===r.plots&&s.quality===.25);return {id:r.id,base:r.margin,scenario:q.margin,delta:q.margin-r.margin};});
  return {schema:1,source:"Ilha Viva Defs.CROPS/ITENS + FarmSim market, no Stardew values",assumptions:["perfect watering","no capital/stock/energy constraints","seed cost from CROPS","single unit per harvest","no profession/fair/soil/fertilizer","sell harvest immediately, same base demand","premium fixed 25% of each harvest at +20%, rounded down in unit count, not game mechanic","regrowth candidates do not replace current behavior"],market,crops,baseline_count:rows.length,scenario_count:scenarios.length,annual_12_plots:annual,tomato_regrowth_12_plots:tomato,quality_12_plots:quality,baseline:rows,scenarios};
}
const result = audit(readFileSync('godot/scripts/sim/defs.gd','utf8'),readFileSync('godot/scripts/sim/farm_sim.gd','utf8'));
console.log(JSON.stringify(result,null,2));
