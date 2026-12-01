// CP-46: manifest QA, no generation, no automatic artistic approval.
import {readFileSync} from "node:fs";
import {pathToFileURL} from "node:url";
export function auditSprites(manifest, facts){
 const errors=[],warnings=[],seen=new Set(),paths=new Set();
 const fail=(id,msg)=>errors.push(`${id}: ${msg}`);
 const pair=(v)=>Array.isArray(v)&&v.length===2&&v.every(Number.isFinite);
 const inside=(p,w,h)=>pair(p)&&p[0]>=0&&p[1]>=0&&p[0]<w&&p[1]<h;
 const safePath=p=>typeof p==="string"&&/^[A-Za-z0-9_./-]+\.png$/i.test(p)&&!p.startsWith("/")&&!p.split("/").some(x=>x===".."||x==="."||x==="");
 if(!manifest||manifest.schema!==1||!Array.isArray(manifest.assets))return {ok:false,errors:["manifesto schema 1/assets obrigatorio"],warnings,checked:0};
 if(!facts||typeof facts!=="object")return {ok:false,errors:["fatos dos PNGs ausentes"],warnings,checked:0};
 if(manifest.assets.length===0)errors.push("manifesto vazio");
 for(const a of manifest.assets){
  if(!a||typeof a!=="object"){errors.push("asset invalido");continue;}
  const id=a.id;
  if(typeof id!=="string"||!id.trim()||seen.has(id))fail(id,"ID ausente ou duplicado");else seen.add(id);
  if(!["candidate","approved"].includes(a.status))fail(id,"status invalido");
  if(a.status==="approved"&&(!a.review||typeof a.review.by!=="string"||!a.review.by.trim()||a.review.visual!==true))fail(id,"aprovacao visual humana ausente");
  if(typeof a.source!=="string"||!a.source.trim()||typeof a.license!=="string"||!a.license.trim())fail(id,"origem/licenca ausente");
  if(a.source==="procedural"&&a.status==="approved")fail(id,"procedural nao permitido como arte definitiva");
  if(!pair(a.canvas)||!a.canvas.every(x=>Number.isInteger(x)&&x>0&&x<=4096)){fail(id,"canvas invalido");continue;}
  const [w,h]=a.canvas;
  if(!inside(a.ground_pivot,w,h))fail(id,"pivo fora do canvas");
  if(!Number.isFinite(a.world_scale)||a.world_scale<=0)fail(id,"escala invalida");
  if(!Array.isArray(a.frames)||!a.frames.length){fail(id,"quadros ausentes");continue;}
  const clips=new Map();
  for(const f of a.frames){
    if(!f||typeof f!=="object"){fail(id,"quadro invalido");continue;}
    const p=f.file;
    if(!safePath(p)){fail(id,"caminho PNG inseguro");continue;}
    if(paths.has(p))fail(id,"arquivo de quadro duplicado; reutilizacao deve ser explicita");else paths.add(p);
    const q=Object.prototype.hasOwnProperty.call(facts,p)?facts[p]:null;
    if(!q){fail(id,"PNG ausente "+p);continue;}
    if(q.width!==w||q.height!==h)fail(id,"dimensao diferente "+p);
    if(q.alpha!==true||q.transparent!==true||q.visible!==true)fail(id,"alfa/transparencia/conteudo invalido "+p);
    if(typeof f.sha256!=="string"||!(/^[0-9a-f]{64}$/.test(f.sha256))||q.sha256!==f.sha256)fail(id,"hash ausente/divergente "+p);
    if(!inside(f.pivot,w,h)||!pair(a.ground_pivot)||f.pivot.some((x,i)=>x!==a.ground_pivot[i]))fail(id,"pivo inconsistente "+p);
    if(typeof f.state!=="string"||!f.state.trim()||!["N","S","E","W","NE","NW","SE","SW","none"].includes(f.direction)||!Number.isInteger(f.index)||f.index<0||!Number.isFinite(f.duration_ms)||f.duration_ms<=0)fail(id,"metadados de animacao invalidos "+p);
    const k=`${f.state}|${f.direction}`;if(!clips.has(k))clips.set(k,[]);clips.get(k).push(f.index);
    if(q.edge===true)warnings.push(`${id}: pixels tocam margem ${p}; revisar recorte`);
    if(!Array.isArray(q.bbox)||q.bbox.length!==4||!q.bbox.every(Number.isFinite)||q.bbox[0]<0||q.bbox[1]<0||q.bbox[2]>w||q.bbox[3]>h||q.bbox[2]<=q.bbox[0]||q.bbox[3]<=q.bbox[1])fail(id,"bbox invalida "+p);
    if(f.contacts!==undefined){if(!Array.isArray(f.contacts)||f.contacts.some(c=>!c||typeof c.limb!=="string"||!inside(c.point,w,h)||typeof c.planted!=="boolean"))fail(id,"contatos invalidos "+p);}
  }
  for(const [k,indices] of clips){indices.sort((x,y)=>x-y);if(indices.some((x,i)=>x!==i))fail(id,"indices nao consecutivos "+k);}
  for(const state of (Array.isArray(a.required_states)?a.required_states:[])){
    for(const d of (Array.isArray(a.required_directions)&&a.required_directions.length?a.required_directions:["none"]))if(!clips.has(`${state}|${d}`))fail(id,"estado/direcao ausente "+state+"/"+d);
  }
 }
 return {ok:errors.length===0,errors,warnings,checked:manifest.assets.length,frames:paths.size,note:"Valida metadados e fatos de imagem; nao aprova anatomia, estilo ou movimento."};
}
function selfTest(){
 const h="a".repeat(64),p="candidate/fox.png";
 const fixture=()=>({m:{schema:1,assets:[{id:"fox",status:"candidate",source:"PixelLab",license:"verified-by-operator",canvas:[64,64],ground_pivot:[32,54],world_scale:1,required_states:["walk"],required_directions:["E"],frames:[{file:p,sha256:h,pivot:[32,54],state:"walk",direction:"E",index:0,duration_ms:100,contacts:[{limb:"front",point:[25,54],planted:true}]}]}]},f:{[p]:{width:64,height:64,alpha:true,transparent:true,visible:true,bbox:[5,8,58,56],sha256:h,edge:false}}});
 let passed=0,count=0;const failures=[];
 const check=(name,mutate,expected=false)=>{count++;const {m,f}=fixture();mutate(m,f);if(auditSprites(m,f).ok===expected)passed++;else failures.push(name);};
 check("valid",()=>{},true);check("empty",m=>m.assets=[]);check("duplicate id",m=>m.assets.push(m.assets[0]));check("unreviewed approval",m=>m.assets[0].status="approved");check("reviewed",m=>Object.assign(m.assets[0],{status:"approved",review:{by:"reviewer",visual:true}}),true);check("procedural final",m=>Object.assign(m.assets[0],{status:"approved",source:"procedural",review:{by:"reviewer",visual:true}}));check("license",m=>m.assets[0].license="");check("canvas",m=>m.assets[0].canvas=[0,64]);check("pivot",m=>m.assets[0].ground_pivot=[64,54]);check("frame pivot",m=>m.assets[0].frames[0].pivot=[31,54]);check("scale",m=>m.assets[0].world_scale=0);check("missing",(_,f)=>delete f[p]);check("dimensions",(_,f)=>f[p].width=63);check("alpha",(_,f)=>f[p].alpha=false);check("opaque",(_,f)=>f[p].transparent=false);check("blank",(_,f)=>f[p].visible=false);check("hash",(_,f)=>f[p].sha256="b".repeat(64));check("traversal",m=>m.assets[0].frames[0].file="../fox.png");check("absolute",m=>m.assets[0].frames[0].file="/fox.png");check("index",m=>m.assets[0].frames[0].index=1);check("duration",m=>m.assets[0].frames[0].duration_ms=0);check("direction",m=>m.assets[0].frames[0].direction="X");check("required direction",m=>m.assets[0].required_directions=["N"]);check("required state",m=>m.assets[0].required_states=["sleep"]);check("contacts",m=>m.assets[0].frames[0].contacts[0].point=[64,54]);check("bbox",(_,f)=>f[p].bbox=[0,0,70,64]);check("edge warning",(_,f)=>f[p].edge=true,true);check("duplicate file",m=>m.assets[0].frames.push({...m.assets[0].frames[0],index:1}));check("missing frames",m=>m.assets[0].frames=[]);
 return {count,passed,failures};
}
if(process.argv[1]&&import.meta.url===pathToFileURL(process.argv[1]).href){try{const args=process.argv.slice(2);if(args[0]==="--self-test"){const r=selfTest();console.log(JSON.stringify(r,null,2));process.exitCode=r.failures.length?1:0;}else if(args.length===2){const r=auditSprites(JSON.parse(readFileSync(args[0],"utf8")),JSON.parse(readFileSync(args[1],"utf8")));console.log(JSON.stringify(r,null,2));process.exitCode=r.ok?0:1;}else{console.error("Usage: node tools/sprite_manifest_qa_m06.mjs --self-test | manifest.json facts.json");process.exitCode=2;}}catch(e){console.error(e.message);process.exitCode=2;}}
