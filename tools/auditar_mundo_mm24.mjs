#!/usr/bin/env node
// MM24: auditoria estática de mapa autoral. Não modifica arquivos nem simula o Godot.
// node tools/auditar_mundo_mm24.mjs [caminho do farm_layout.json]
import { readFileSync } from 'node:fs';
function auditarMapa(d){
  const w=d.w,h=d.h,dirs=[[1,0],[-1,0],[0,1],[0,-1]],key=(x,y)=>`${x},${y}`;
  if(d.rows.length!==h||d.rows.some(r=>r.length!==w)||new Set(d.objects.map(o=>o.id)).size!==d.objects.length)throw Error("layout inconsistente");
  // Condições verificadas em Layout.ativo, FarmSim._cond_layout e ObrasProp.cond.
  // Somente cenário inicial, obras ausentes, irrigação 0, recursos não coletados, ampliação do galinheiro ainda não entregue (reserva de toras do Bento, M04 adendo 2).
  const active=d.objects.filter(o=>!o.cond||o.cond==="!obra:reforma_cabana"||o.cond==="ampliacao_pendente"||o.cond.startsWith("livre:")||o.cond.startsWith("recurso:"));
  const unsupported=[...new Set(d.objects.filter(o=>o.cond).map(o=>o.cond))].filter(c=>c!=="irrigacao"&&c!=="!obra:reforma_cabana"&&c!=="ampliacao_pendente"&&!["livre:","recurso:","margem:","obra:","andamento:"].some(p=>c.startsWith(p)));
  if(unsupported.length)throw Error("Condição nova exige revisão: "+unsupported.join(", "));
  const block=new Set(active.flatMap(o=>(o.bloqueia||[]).map(([x,y])=>key(o.x+x,o.y+y))));
  const inside=(x,y)=>x>=0&&y>=0&&x<w&&y<h;
  const walk=(x,y)=>inside(x,y)&&d.rows[y][x]!=="w"&&!block.has(key(x,y));
  function flood(x,y,pred){const seen=new Map(),q=[];if(!pred(x,y))return seen;q.push([x,y]);seen.set(key(x,y),0);for(let i=0;i<q.length;i++){const [a,b]=q[i];for(const [dx,dy] of dirs){const c=a+dx,e=b+dy,k=key(c,e);if(pred(c,e)&&!seen.has(k)){seen.set(k,seen.get(key(a,b))+1);q.push([c,e]);}}}return seen;}
  const reach=flood(...d.spawn,walk);let free=0,tiles={};for(let y=0;y<h;y++)for(let x=0;x<w;x++){if(walk(x,y))free++;const t=d.rows[y][x];tiles[t]=(tiles[t]||0)+1;}
  const selected=["casa","galinheiro","mercearia","casa_teo","oficina","ruina","vmesa","vbarco","mb_placa_218","mb_placa_220","mb_placa_221","mb_placa_222","mb_barril_213","vs_posto","vs_nascente","vs_curva","vs_foz"];
  const points=active.filter(o=>selected.includes(o.id)).map(o=>{const candidates=(o.gatilhos||[]).flatMap(g=>[[o.x+g.dx,o.y+g.dy],...dirs.map(([dx,dy])=>[o.x+g.dx+dx,o.y+g.dy+dy])]);const dist=Math.min(...candidates.map(([x,y])=>reach.get(key(x,y))??Infinity));return {id:o.id,tile_distance:Number.isFinite(dist)?dist:null,ideal_seconds:Number.isFinite(dist)?+(dist*16/70).toFixed(1):null};});
  const waterSeen=new Set(),waters=[];
  for(let y=0;y<h;y++)for(let x=0;x<w;x++){if(d.rows[y][x]!=="w"||waterSeen.has(key(x,y)))continue;const c=flood(x,y,(a,b)=>inside(a,b)&&d.rows[b][a]==="w");const counts={},bounds=[w,h,0,0];for(const k of c.keys()){waterSeen.add(k);const [a,b]=k.split(",").map(Number),habitat=d.mundo.corpos[d.mundo.agua[b][a]].habitat;counts[habitat]=(counts[habitat]||0)+1;bounds[0]=Math.min(bounds[0],a);bounds[1]=Math.min(bounds[1],b);bounds[2]=Math.max(bounds[2],a);bounds[3]=Math.max(bounds[3],b);}waters.push({size:c.size,bounds,habitats:counts});}
  const east=active.filter(o=>o.x>=80),types={};for(const o of east)types[o.tipo]=(types[o.tipo]||0)+1;
  const rooms=[["casa",d.interior],...Object.entries(d.salas||{})].map(([id,s])=>({id,width:s.w,height:s.h,objects:(s.objetos||[]).length,declared_structure:!!s.estrutura,conditional:!!s.condicional}));
  return {width:w,height:h,tiles,objects:d.objects.length,active:active.length,active_east:east.length,walkable:free,reachable:reach.size,isolated:free-reach.size,ratio:reach.size/free,points,waters:waters.sort((a,b)=>b.size-a.size),east_interaction_counts:east.filter(o=>o.gatilhos?.length).length,east_interaction_types:[...new Set(east.flatMap(o=>(o.gatilhos||[]).map(g=>g.tipo)))].sort(),east_resource_objects:east.filter(o=>o.recurso).length,east_types:types,rooms,base_model:"sem obras, irrigacao 0, recursos nao coletados; BFS cardinal, sem atores dinamicos; distancias ideais de acesso geometrico, nao prova de interacao ou caminhada Godot"};
}
const d=JSON.parse(readFileSync(process.argv[2] || 'godot/data/farm_layout.json','utf8'));
console.log(JSON.stringify(auditarMapa(d),null,2));
