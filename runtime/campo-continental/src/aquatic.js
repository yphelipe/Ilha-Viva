/* CP24 freshwater: water L, oxygen g, elemental C/N kg.
Synthetic rates; upstream catchment boundary separate from land ledger. */
const AQ_KEYS=['water','oxygen','detC','detN','algaeC','algaeN','minN'];
const aqClamp=(n,a,b)=>Math.min(b,Math.max(a,n));
const aqSaturation=t=>Math.max(0,14.62-.3898*t+.006969*t*t-.00005896*t*t*t);
const aqDO=s=>s.water>0?1000*s.oxygen/s.water:0;
function aqTotals(a){return a.reaches.reduce((v,s)=>({water:v.water+s.water,oxygen:v.oxygen+s.oxygen,C:v.C+s.detC+s.algaeC,N:v.N+s.detN+s.algaeN+s.minN}),{water:0,oxygen:0,C:0,N:0})}
function aqInit(day,count=7,pond=false){
 if(!Number.isInteger(day)||!Number.isInteger(count)||count<1||count>32)throw Error('Trechos inválidos');
 const reaches=Array.from({length:count},(_,i)=>{const water=pond?60000:20000,temp=12;return {water,temp,oxygen:water*aqSaturation(temp)/1000,detC:.3,detN:.02,algaeC:.08,algaeN:.01,minN:.025,shade:.35+.05*(i%4)}});
 const a={schema:1,day,pond,reaches,ledger:{waterIn:0,waterOut:0,evap:0,oxygenIn:0,oxygenOut:0,gas:0,photoO:0,respO:0,carbonIn:0,carbonOut:0,fixC:0,respC:0,nitrogenIn:0,nitrogenOut:0}};
 a.opening=aqTotals(a);return a;
}
function aqReport(a){const s=aqTotals(a),l=a.ledger,b=a.opening;return {stocks:s,residual:{water:b.water+l.waterIn-l.waterOut-l.evap-s.water,oxygen:b.oxygen+l.oxygenIn-l.oxygenOut+l.gas+l.photoO-l.respO-s.oxygen,C:b.C+l.carbonIn+l.fixC-l.carbonOut-l.respC-s.C,N:b.N+l.nitrogenIn-l.nitrogenOut-s.N},minDO:Math.min(...a.reaches.map(aqDO)),reaches:a.reaches.map(r=>({temp:r.temp,oxygen:aqDO(r),water:r.water,algaeC:r.algaeC,detC:r.detC,minN:r.minN}))}}
function aqValidate(a,day=a?.day,count=7){
 const nonneg=n=>Number.isFinite(n)&&n>=0;
 const ks=Object.keys(aqInit(0,1).ledger);
 if(!a||a.schema!==1||typeof a.pond!=='boolean'||a.day!==day||!Number.isInteger(day)||!Array.isArray(a.reaches)||a.reaches.length!==count||!a.reaches.every(s=>s&&AQ_KEYS.every(k=>nonneg(s[k]))&&Number.isFinite(s.temp)&&s.temp>=0&&s.temp<=35&&nonneg(s.shade)&&s.shade<=1)||!['water','oxygen','C','N'].every(k=>nonneg(a.opening?.[k]))||!ks.every(k=>k==='gas'?Number.isFinite(a.ledger?.[k]):nonneg(a.ledger?.[k])))throw Error('Estado aquático inválido');
 if(Object.values(aqReport(a).residual).some(n=>!Number.isFinite(n)||Math.abs(n)>1e-5))throw Error('Balanço aquático inválido');return true;
}
function aqStep(a,cl,day,forcing={}){
 if(day!==a.day+1||![cl.tempC,cl.rainMm,cl.light].every(Number.isFinite))throw Error('Tick aquático inválido');
 const next=JSON.parse(JSON.stringify(a)),l=next.ledger,temp=aqClamp(cl.tempC,0,35),rain=aqClamp(cl.rainMm,0,150),light=aqClamp(cl.light,0,1);
 const input=forcing.inflowL??((a.pond?750:4500)+rain*(a.pond?100:400)),organic=forcing.organicC??(.008+rain*.001);
 if(!Number.isFinite(input)||input<0||!Number.isFinite(organic)||organic<0)throw Error('Entrada aquática inválida');
 let incoming={water:input,oxygen:input*aqSaturation(temp)*.9/1000,detC:organic,detN:organic/20,algaeC:0,algaeN:0,minN:input*.0000003};
 l.waterIn+=input;l.oxygenIn+=incoming.oxygen;l.carbonIn+=organic;l.nitrogenIn+=incoming.detN+incoming.minN;
 for(const s of next.reaches){
  const oldWater=s.water;for(const k of AQ_KEYS)s[k]+=incoming[k];
  const mixed=s.water?(s.temp*oldWater+temp*incoming.water)/s.water:temp;
  s.temp=aqClamp(mixed+(temp-mixed)*(a.pond?.09:.23)*(1-.55*s.shade),0,35);
  const evap=Math.min(s.water,s.temp*light*(a.pond?18:5));s.water-=evap;l.evap+=evap;
  if(s.water>1e-9){
   const growth=Math.min(s.algaeC*.065*light*(1-s.shade)*aqClamp(s.temp/18,0,1),s.minN*8,.04);
   s.algaeC+=growth;s.algaeN+=growth/8;s.minN-=growth/8;l.fixC+=growth;s.oxygen+=growth*2670;l.photoO+=growth*2670;
   const death=s.algaeC*.012,deathN=s.algaeN*.012;s.algaeC-=death;s.algaeN-=deathN;s.detC+=death;s.detN+=deathN;
   const decay=Math.min(s.detC*.045*aqClamp(s.temp/18,0,1.5),s.oxygen/2670),dn=s.detC>0?s.detN*(decay/s.detC):0;
   s.detC-=decay;s.detN-=dn;s.minN+=dn;s.oxygen=Math.max(0,s.oxygen-decay*2670);l.respC+=decay;l.respO+=decay*2670;
   const exchange=(aqSaturation(s.temp)*s.water/1000-s.oxygen)*(a.pond?.08:.42);s.oxygen+=exchange;l.gas+=exchange;
  }else{l.gas-=s.oxygen;s.oxygen=0}
  const desired=a.pond?60000:20000,base=a.pond?.025:.23;
  const out=Math.min(s.water,Math.max(s.water-desired,0)+Math.min(s.water,desired)*base),fraction=s.water>0?out/s.water:0;
  incoming={water:out,oxygen:s.oxygen*fraction,detC:0,detN:0,algaeC:0,algaeN:0,minN:s.minN*fraction};
  for(const k of AQ_KEYS)s[k]-=incoming[k];
 }
 l.waterOut+=incoming.water;l.oxygenOut+=incoming.oxygen;l.carbonOut+=incoming.detC+incoming.algaeC;l.nitrogenOut+=incoming.detN+incoming.algaeN+incoming.minN;next.day=day;return next;
}
function aqFarmStep(f){return {...f,aquatic:aqStep(f.aquatic??aqInit(f.world.day-1),f.world.last.climate,f.world.day)}}
