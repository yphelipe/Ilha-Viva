// Ilha Viva CP-45 | Offline PixelLab budget guard. No network or generation.
import { readFileSync } from "node:fs";
import { pathToFileURL } from "node:url";

export function auditBudget(ledger, request=null){
  // 2026-12-03 (lote qualidade 800, AUTORIZACAO_LOTE_QUALIDADE_800.md): tetos mensais por categoria elevados SOMENTE pelo valor autorizado ao lot5 (fauna 120, construcoes 160, personagens 170, interiores/mobilia 130, vegetacao/terreno/agua 80, acoes/ferramentas/portas 60, interface 30, contingencia 50). Os tetos das fases antigas nao foram somados de novo: cada fase segue limitada pelo proprio teto.
  const caps={fauna:770,terrain_flora:430,buildings:410,characters:420,furniture_objects:280,ui:80,tool_animations:24,actions:100,contingencia:70,reserve:300};
  const pilot={fauna:62,buildings:3,furniture_objects:6,characters:51}; // 2026-12-01: usuario autorizou +14 geracoes SO para os dois protagonistas (teto do piloto 106); fauna congelada em 62 // diretriz do usuario 2026-12-01: protagonista no P0; reequilibrio M06 (construcoes/moveis ja gastos 3+3): teto total do piloto continua 100; 2026-12-01 (missao integrada): +16 geracoes SO para personalizacao visual dos protagonistas (categoria characters: 35 + 16 = 51), teto acumulado 122
  const lot1={fauna:225,terrain_flora:75,buildings:60,furniture_objects:40};
  // 2026-12-01 (M07 producao do mundo): usuario autorizou um lote controlado de ate 80 geracoes: construcoes e estados de reforma 16, animacoes das ferramentas 24, paisagem/vegetacao/terrenos 40.
  // Sao tetos, nao obrigacao. Lote de 400 segue fechado; reserva de 300 intocavel (bloqueio abaixo).
  const lot2={buildings:16,tool_animations:24,terrain_flora:40};
  // 2026-12-02 (M09.2): NOVA autorizacao de 78 geracoes (fauna 40: galinha, galo, coelho, esquilo, cardeal; moradores 24: Helena, Tobias, Clara; sono/pesca/natacao 14).
  // As 29 geracoes que sobraram de construcoes (8) e paisagem (21) continuam na fase lot2 (nao duplicam). Teto combinado M09: 29+78=107. Reserva de 300 e lote de 400 intactos.
  const lot3={fauna:40,characters:24,actions:14};
  // 2026-12-02 (M15): NOVA autorizacao de ate 260 geracoes (substitui a proposta antiga de 260, sem duplicar): fauna 75, paisagem 55, construcoes+interiores+equipamentos 40
  // (grupo), moradores 30, acoes 25, interface 15, correcoes e contingencia 20. Sublotes internos 80/100/80 liberados por gate tecnico (ledger.lot4_gate 1..3, cumulativo 80/180/260).
  // As 28 sobras anteriores continuam nas fases lot2 (paisagem 11) e lot3 (fauna 11, moradores 5, acoes 1); nao somam duas vezes. Reserva de 300 intocavel.
  const lot4={fauna:75,terrain_flora:55,buildings:40,furniture_objects:40,characters:30,actions:25,ui:15,contingencia:20};
  // 2026-12-03 (lote qualidade 800): NOVA fase lot5 de ate 800 geracoes ADICIONAIS, liberada em gates operacionais por qualidade (ledger.lot5_gate 1..3, cumulativo 80/300/800).
  // Gate 1 = piloto (personagem/customizacao + casa completa em cena real); gate 2 = apos evidencia comparativa; gate 3 = apos repetir o padrao em familias, teste integrado e conciliacao. Reserva 300 intocavel.
  const lot5={characters:170,buildings:160,furniture_objects:130,fauna:120,terrain_flora:80,actions:60,ui:30,contingencia:50};
  const errors=[],blocks=[],ids=new Set(),jobs=new Set();
  const used={pilot:0,lot1:0,lot2:0,lot3:0,lot4:0,lot5:0},byCategory={},byPhase={pilot:{},lot1:{},lot2:{},lot3:{},lot4:{},lot5:{}};
  const limitOf=ph=>ph==="pilot"?pilot:(ph==="lot2"?lot2:(ph==="lot3"?lot3:(ph==="lot4"?lot4:(ph==="lot5"?lot5:lot1))));
  let charged=0,pending=0,activePending=0;
  const isNum=n=>typeof n==="number"&&Number.isFinite(n)&&n>=0&&Math.round(n*1000)===n*1000;
  const milli=n=>Math.round(n*1000);
  if(!ledger||typeof ledger!=="object"||Array.isArray(ledger)) return {ok:false,errors:["ledger invalido"]};
  if(ledger.schema!==1) errors.push("schema deve ser 1");
  if(typeof ledger.period!=="string"||!ledger.period.trim())errors.push("periodo da franquia ausente");
  if(!isNum(ledger.balance_verified))errors.push("saldo verificado invalido ou ausente");
  if(!Array.isArray(ledger.entries))errors.push("entries deve ser array");
  function record(e,i,proposal=false){
    const prefix=proposal?"pedido":"entrada "+i;
    if(!e||typeof e!=="object"){errors.push(prefix+": invalida");return;}
    if(typeof e.id!=="string"||!e.id.trim()||ids.has(e.id))errors.push(prefix+": ID ausente/duplicado");else ids.add(e.id);
    if(e.job_id!=null){if(typeof e.job_id!=="string"||!e.job_id.trim()||jobs.has(e.job_id))errors.push(prefix+": job_id invalido/duplicado");else jobs.add(e.job_id);}
    if(!Object.prototype.hasOwnProperty.call(used,e.phase)){errors.push(prefix+": fase nao liberada");return;}
    const phase=e.phase,limit=limitOf(phase);
    if(!Object.prototype.hasOwnProperty.call(limit,e.category)){errors.push(prefix+": categoria nao permitida nesta fase");return;}
    if(!["reserved","submitted","settled","cancelled","failed"].includes(e.status)){errors.push(prefix+": status invalido");return;}
    if(["submitted","settled","failed"].includes(e.status)&&!e.job_id)errors.push(prefix+": job_id obrigatorio para chamada enviada");
    if(!isNum(e.estimate)||!isNum(e.actual??0)){errors.push(prefix+": custo invalido");return;}
    if(["settled","failed","cancelled"].includes(e.status)&&!isNum(e.actual))errors.push(prefix+": custo real obrigatorio ao fechar");
    if(["reserved","submitted"].includes(e.status)&&e.estimate<=0)errors.push(prefix+": reserva deve ser positiva");
    if(e.status==="reserved"&&e.job_id)errors.push(prefix+": reserva ainda nao enviada nao deve ter job_id");
    if(["reserved","submitted"].includes(e.status)&&(e.actual??0)!==0)errors.push(prefix+": custo real somente ao fechar");
    if(proposal&&e.status!=="reserved")errors.push(prefix+": pedido deve estar reservado");
    const open=["reserved","submitted"].includes(e.status);
    const amount=milli(open?e.estimate:e.actual??0);
    if(open){pending+=amount;activePending++;}else charged+=amount;
    used[phase]+=amount;
    byCategory[e.category]=(byCategory[e.category]??0)+amount;
    byPhase[phase][e.category]=(byPhase[phase][e.category]??0)+amount;
    if(phase==="lot1"&&ledger.pilot_approved!==true)blocks.push(prefix+": lote 1 exige aprovacao visual");
    if(phase==="lot3"&&ledger.lot3_authorized!==true)blocks.push(prefix+": lote M09 (lot3) exige autorizacao registrada no ledger (lot3_authorized)");
    if(phase==="lot4"&&ledger.lot4_authorized!==true)blocks.push(prefix+": lote M15 (lot4) exige autorizacao registrada no ledger (lot4_authorized)");
    if(phase==="lot5"&&ledger.lot5_authorized!==true)blocks.push(prefix+": lote qualidade 800 (lot5) exige autorizacao registrada no ledger (lot5_authorized)");
    if(phase==="lot2"&&ledger.lot2_authorized!==true)blocks.push(prefix+": lote 2 exige autorizacao registrada no ledger (lot2_authorized)");
  }
  (Array.isArray(ledger.entries)?ledger.entries:[]).forEach((e,i)=>record(e,i));
  if(request!==null){
    if(activePending>0) blocks.push("reconciliar reservas/jobs pendentes antes de nova chamada");
    record(request,"",true);
  }
  for(const phase of ["pilot","lot1","lot2","lot3"]){
    const cap=phase==="pilot"?122:(phase==="lot2"?80:(phase==="lot3"?78:(phase==="lot4"?260:400)));   // piloto 106 por autorizacao do usuario (2026-12-01); lote 1 segue 400 e fechado
    if(used[phase]>cap*1000)blocks.push("teto da fase "+phase+" excedido");
    const limits=limitOf(phase);
    for(const [k,v] of Object.entries(byPhase[phase]))if(v>limits[k]*1000)blocks.push("teto "+phase+"/"+k+" excedido");
  }
  if(used.lot4>0||(request&&request.phase==="lot4")){
    const gate=Number(ledger.lot4_gate??1),capGate=[80,180,260][Math.min(Math.max(gate,1),3)-1];
    if(used.lot4>capGate*1000)blocks.push("sublote M15 "+gate+" excedido (cumulativo "+capGate+"); validar tecnica e liberar o proximo gate no ledger");
    const grp=(byPhase.lot4.buildings??0)+(byPhase.lot4.furniture_objects??0);
    if(grp>40000)blocks.push("grupo construcoes+interiores+equipamentos do lot4 excede 40");
  }
  if(used.lot5>0||(request&&request.phase==="lot5")){
    if(used.lot5>800000)blocks.push("teto da fase lot5 (800) excedido");
    for(const [k,v] of Object.entries(byPhase.lot5))if(v>lot5[k]*1000)blocks.push("teto lot5/"+k+" excedido");
    const gate5=Number(ledger.lot5_gate??1),cap5=[80,300,800][Math.min(Math.max(gate5,1),3)-1];
    if(used.lot5>cap5*1000)blocks.push("gate "+gate5+" do lot5 excedido (cumulativo "+cap5+"); validar a evidencia comparativa e liberar o proximo gate no ledger");
  }
  for(const [k,v] of Object.entries(byCategory))if(v>caps[k]*1000)blocks.push("teto mensal de "+k+" excedido");
  if(charged+pending>2000000)blocks.push("franquia mensal de 2000 excedida");
  if(2000000-charged-pending<300000)blocks.push("reserva de 300 geracoes violada (gasto+reservas deixariam menos de 300 da franquia)");
  if(isNum(ledger.balance_verified)&&pending>milli(ledger.balance_verified))blocks.push("reservas excedem saldo verificado (conservador; reconciliar cobrancas pendentes)");
  if(typeof ledger.balance_verified_at!=="string"||!Number.isFinite(Date.parse(ledger.balance_verified_at)))errors.push("data da verificacao de saldo ausente/invalida");
  const display=o=>Object.fromEntries(Object.entries(o).map(([k,v])=>[k,v/1000]));
  return {ok:errors.length===0&&blocks.length===0,errors,blocks,charged:charged/1000,pending:pending/1000,committed:(charged+pending)/1000,phase:display(used),categories:display(byCategory),note:"Estimativas locais, nao consultam MCP. Revalidar saldo imediatamente antes da chamada. Reservas pendentes bloqueiam nova chamada por seguranca."};
}

function selfTest(){
 const base=()=>({schema:1,period:"ciclo-teste",balance_verified:2000,balance_verified_at:"2026-12-01T12:00:00Z",pilot_approved:false,entries:[]});
 const req=(o={})=>({id:"r1",phase:"pilot",category:"fauna",estimate:1,status:"reserved",...o});
 const done=(o={})=>req({job_id:"j1",status:"settled",actual:1,...o});
 let count=0;const failures=[];const check=(name,condition)=>{count++;if(!condition)failures.push(name);};
 const valid=(b,r=null)=>auditBudget(b,r).ok;
 check("empty",valid(base()));check("request",valid(base(),req()));check("exact cap",valid(base(),req({estimate:62})));check("category cap",!valid(base(),req({estimate:63})));check("unknown phase",!valid(base(),req({phase:"future"})));check("blocked category",!valid(base(),req({category:"ui"})));check("lot gate",!valid(base(),req({phase:"lot1"})));check("lot approved",valid({...base(),pilot_approved:true},req({phase:"lot1"})));check("lot cap",!valid({...base(),pilot_approved:true},req({phase:"lot1",estimate:226})));check("negative",!valid(base(),req({estimate:-1})));check("nan",!valid(base(),req({estimate:NaN})));check("no balance",!valid({...base(),balance_verified:null},req()));check("no time",!valid({...base(),balance_verified_at:null},req()));check("no period",!valid({...base(),period:""}));check("low balance",!valid({...base(),balance_verified:0},req()));check("equal balance",valid({...base(),balance_verified:1},req()));check("duplicate request",!valid({...base(),entries:[done()]},req()));check("duplicate job",!valid({...base(),entries:[done(),done({id:"r2"})]}));check("pending blocks",!valid({...base(),entries:[req()]},req({id:"r2"})));check("submitted blocks",!valid({...base(),entries:[req({status:"submitted",job_id:"j"})]},req({id:"r2"})));check("settled then request",valid({...base(),entries:[done()]},req({id:"r2"})));check("settled missing actual",!valid({...base(),entries:[done({actual:null})]}));check("settled missing job",!valid({...base(),entries:[done({job_id:null})]}));check("cancelled zero",auditBudget({...base(),entries:[req({status:"cancelled",actual:0})]}).charged===0);check("failed charged",auditBudget({...base(),entries:[done({status:"failed",actual:3})]}).charged===3);check("overrun detected",!valid({...base(),entries:[done({actual:80})]}));check("fraction",auditBudget(base(),req({estimate:0.125})).pending===0.125);check("reserved zero",!valid(base(),req({estimate:0})));check("reserved job",!valid(base(),req({job_id:"j"})));check("open actual",!valid(base(),req({actual:1})));check("invalid entries",!valid({...base(),entries:null}));check("unknown category",!valid(base(),req({category:"constructor"})));check("lot2 gate",!valid(base(),req({phase:"lot2",category:"terrain_flora"})));check("lot2 authorized",valid({...base(),lot2_authorized:true},req({phase:"lot2",category:"terrain_flora",estimate:40})));check("lot2 category cap",!valid({...base(),lot2_authorized:true},req({phase:"lot2",category:"terrain_flora",estimate:41})));check("lot2 tools cap",valid({...base(),lot2_authorized:true},req({phase:"lot2",category:"tool_animations",estimate:24}))&&!valid({...base(),lot2_authorized:true},req({phase:"lot2",category:"tool_animations",estimate:25})));check("lot2 buildings cap",!valid({...base(),lot2_authorized:true},req({phase:"lot2",category:"buildings",estimate:17})));check("lot2 total 80",!valid({...base(),lot2_authorized:true,entries:[done({id:"a",job_id:"ja",phase:"lot2",category:"terrain_flora",actual:40}),done({id:"b",job_id:"jb",phase:"lot2",category:"tool_animations",actual:24}),done({id:"c",job_id:"jc",phase:"lot2",category:"buildings",actual:16})]},req({id:"z",phase:"lot2",category:"buildings",estimate:1})));check("reserve protected",!valid({...base(),entries:[done({id:"x",job_id:"jx",actual:1701,category:"fauna"})]}))&&check("reserve edge",valid({...base(),lot2_authorized:true,entries:[done({id:"y",job_id:"jy",phase:"pilot",category:"fauna",actual:60})]}));check("lot3 gate",!valid(base(),req({phase:"lot3",category:"fauna"})));check("lot3 caps",valid({...base(),lot3_authorized:true},req({phase:"lot3",category:"fauna",estimate:40}))&&!valid({...base(),lot3_authorized:true},req({phase:"lot3",category:"fauna",estimate:41}))&&!valid({...base(),lot3_authorized:true},req({phase:"lot3",category:"actions",estimate:15}))&&!valid({...base(),lot3_authorized:true},req({phase:"lot3",category:"characters",estimate:25})));check("phase actual sum",auditBudget({...base(),entries:[done({actual:2})]},req({id:"r2",estimate:3})).phase.pilot===5);
 // lot5 (qualidade 800)
 const l5=(o={})=>({...base(),lot5_authorized:true,lot5_gate:3,...o});
 const r5=(o={})=>req({id:"q1",phase:"lot5",category:"characters",estimate:1,...o});
 const d5=(o={})=>done({id:"q0",job_id:"jq0",phase:"lot5",category:"characters",actual:1,...o});
 check("lot5 exige autorizacao",!valid(base(),r5()));
 check("lot5 autorizado",valid(l5(),r5()));
 check("lot5 teto characters 170",valid(l5(),r5({estimate:170}))&&!valid(l5(),r5({estimate:171})));
 check("lot5 teto buildings 160",valid(l5(),r5({category:"buildings",estimate:160}))&&!valid(l5(),r5({category:"buildings",estimate:161})));
 check("lot5 teto furniture 130",valid(l5(),r5({category:"furniture_objects",estimate:130}))&&!valid(l5(),r5({category:"furniture_objects",estimate:131})));
 check("lot5 teto fauna 120",valid(l5(),r5({category:"fauna",estimate:120}))&&!valid(l5(),r5({category:"fauna",estimate:121})));
 check("lot5 categoria nao autorizada",!valid(l5(),r5({category:"tool_animations"})));
 check("lot5 gate 1 limita a 80",valid(l5({lot5_gate:1}),r5({estimate:80}))&&!valid(l5({lot5_gate:1}),r5({estimate:81})));
 check("lot5 gate 1 cumulativo",!valid(l5({lot5_gate:1,entries:[d5({actual:79})]}),r5({id:"q2",category:"buildings",estimate:2})));
 check("lot5 gate 2 limita a 300",valid(l5({lot5_gate:2,entries:[d5({actual:150}),d5({id:"q3",job_id:"jq3",category:"buildings",actual:80})]}),r5({id:"q4",category:"furniture_objects",estimate:70}))&&!valid(l5({lot5_gate:2,entries:[d5({actual:150}),d5({id:"q3",job_id:"jq3",category:"buildings",actual:80})]}),r5({id:"q4",category:"furniture_objects",estimate:71})));
 const todo=[["characters",170],["buildings",160],["furniture_objects",130],["fauna",120],["terrain_flora",80],["actions",60],["ui",30],["contingencia",50]].map(([c,v],i)=>d5({id:"t"+i,job_id:"jt"+i,category:c,actual:v}));
 check("lot5 total 800 fechado",valid(l5({entries:todo}))&&auditBudget(l5({entries:todo})).phase.lot5===800&&!valid(l5({entries:todo}),r5({id:"q9",category:"contingencia",estimate:1})));
 check("lot5 dupla cobranca: id repetido",!valid(l5({entries:[d5()]}),r5({id:"q0"})));
 check("lot5 dupla cobranca: job repetido",!valid(l5({entries:[d5()]}),r5({id:"q8",job_id:"jq0"}))||!valid(l5({entries:[d5(),d5({id:"q7"})]})));
 check("lot5 reserva pendente bloqueia",!valid(l5({entries:[r5()]}),r5({id:"q5"})));
 check("lot5 rejeicao paga conta no teto",!valid(l5({entries:[d5({status:"failed",actual:170})]}),r5({id:"q6"})));
 const cheio=[done({id:"p1",job_id:"jp1",phase:"pilot",category:"fauna",actual:60}),...todo];
 check("reserva 300 protegida com lot5",valid(l5({entries:cheio})));
 const cheio2=[done({id:"c0",job_id:"jc0",phase:"pilot",category:"fauna",actual:62}),done({id:"d1",job_id:"jd1",phase:"pilot",category:"characters",actual:51}),done({id:"d2",job_id:"jd2",phase:"lot2",category:"terrain_flora",actual:40}),done({id:"d3",job_id:"jd3",phase:"lot2",category:"tool_animations",actual:24}),done({id:"d4",job_id:"jd4",phase:"lot2",category:"buildings",actual:16}),done({id:"d5",job_id:"jd5",phase:"lot3",category:"fauna",actual:40}),done({id:"d6",job_id:"jd6",phase:"lot3",category:"characters",actual:24}),done({id:"c1",job_id:"jc1",phase:"lot1",category:"fauna",actual:225}),done({id:"c2",job_id:"jc2",phase:"lot1",category:"terrain_flora",actual:75}),done({id:"c3",job_id:"jc3",phase:"lot1",category:"buildings",actual:60}),done({id:"c4",job_id:"jc4",phase:"lot1",category:"furniture_objects",actual:40}),done({id:"c5",job_id:"jc5",phase:"lot4",category:"fauna",actual:75}),done({id:"c6",job_id:"jc6",phase:"lot4",category:"terrain_flora",actual:55}),...todo];
 const r_ok=auditBudget(l5({pilot_approved:true,lot2_authorized:true,lot3_authorized:true,lot4_authorized:true,lot4_gate:3,entries:cheio2}));
 check("soma historica + lot5 sem violar reserva",r_ok.ok&&r_ok.committed<=1700&&r_ok.committed>1500);
 const r_bad=auditBudget(l5({pilot_approved:true,lot2_authorized:true,lot3_authorized:true,lot4_authorized:true,lot4_gate:3,entries:cheio2}),req({id:"zz",phase:"lot1",category:"fauna",estimate:200}));
 check("reserva 300: pedido que passa de 1700 bloqueia",!r_bad.ok&&r_bad.blocks.some(b=>b.includes("reserva de 300")));
 return {count,passed:count-failures.length,failures};
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
  try {
    const args = process.argv.slice(2);
    if (args[0] === "--self-test") { const r = selfTest(); console.log(JSON.stringify(r,null,2)); process.exitCode = r.failures.length ? 1 : 0; }
    else if (args.length === 1 || args.length === 2) { const ledger=JSON.parse(readFileSync(args[0],"utf8")); const req=args[1]?JSON.parse(readFileSync(args[1],"utf8")):null; const r=auditBudget(ledger,req); console.log(JSON.stringify(r,null,2)); process.exitCode=r.ok?0:1; }
    else { console.error("Usage: node tools/pixellab_budget_m06.mjs --self-test | ledger.json [request.json]"); process.exitCode=2; }
  } catch(e) { console.error(e.message); process.exitCode=2; }
}
