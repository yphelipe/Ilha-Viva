// Na raiz: node tools/inspecionar_rotas_salas.mjs > /tmp/salas.html
// Diagnóstico estático. Não simula alcance por toque, câmera, horários ou movimento de NPC.
import {readFileSync} from 'node:fs'
import assert from 'node:assert/strict'
const {salas} = JSON.parse(readFileSync('godot/data/farm_layout.json','utf8'))
const vizinhos = ([x,y]) => [[x-1,y],[x+1,y],[x,y-1],[x,y+1]]
function analisar(s) {
  const bloqueio = new Set(s.objetos.flatMap(o=>o.bloqueia).map(String))
  const livre = ([x,y]) => s.rows[y]?.[x]==='f' && !bloqueio.has(String([x,y]))
  const fila = livre(s.spawn) ? [s.spawn] : []
  const vistos = new Set(fila.map(String))
  for (const p of fila) for (const n of vizinhos(p)) {
    if(livre(n) && !vistos.has(String(n))) {
      vistos.add(String(n))
      fila.push(n)
    }
  }
  const alcanca = p => vistos.has(String(p))
  const falhas = []
  if(!fila.length) falhas.push('entrada bloqueada')
  for(const p of [...s.saida,...(s.residente?.lugares??[]),...(s.residente?.rotina??[]).map(r=>r.cell)]) {
    if(!alcanca(p)) falhas.push('sem rota para '+p)
  }
  const alvos = [...(s.leituras??[]).map(l=>l.cells),...(s.gatilhos??[]).map(g=>g.cells),
    s.conversar,s.balcao,s.encomendas].filter(a=>a?.length)
  for(const a of alvos) if(!a.some(p=>vizinhos(p).some(alcanca))) falhas.push('sem acesso lateral ao grupo '+a[0])
  return {fila,bloqueio,falhas:[...new Set(falhas)],grupos:alvos.length}
}
if(process.argv.includes('--test')){
  const s={rows:['fff','###','fff'],spawn:[0,0],saida:[[2,0]],objetos:[],leituras:[{cells:[[2,2]]}]}
  assert.deepEqual(analisar(s).falhas,['sem acesso lateral ao grupo 2,2'])
  s.objetos.push({bloqueia:[[1,0]]})
  assert(analisar(s).falhas.includes('sem rota para 2,0'))
  s.spawn=[1,0]
  assert(analisar(s).falhas.includes('entrada bloqueada'))
  for(const id of ['teo','oficina','mercearia']) assert.deepEqual(analisar(salas[id]).falhas,[],id)
  // Simulação isolada da bancada. A leitura em (10,6) precisa acompanhar o móvel.
  const piloto=structuredClone(salas.oficina)
  const bancada=piloto.objetos.find(o=>o.id==='bancada')
  bancada.bloqueia=bancada.bloqueia.filter(([x])=>x!==10)
  const leitura=piloto.leituras.find(l=>l.cells.some(([x,y])=>x===10 && y===6))
  leitura.cells=leitura.cells.filter(([x,y])=>x!==10 || y!==6)
  const depois=analisar(piloto)
  assert.deepEqual(depois.falhas,[])
  assert.equal(depois.fila.length,analisar(salas.oficina).fila.length+2)
  for(const y of [5,6]) assert(depois.fila.some(p=>String(p)==='10,'+y))
  console.error('Testes de rotas OK')
  process.exit(0)
}
console.log(`<!doctype html><html lang="pt-BR"><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1">
<title>Ilha Viva | Circulação</title><style>
body{background:#122123;color:#f3ebd9;font:16px system-ui;margin:24px auto;width:min(94%,860px)}
article{padding:14px;margin-top:20px;background:#203537;border-radius:12px}
h2{margin:0 0 10px}svg{display:block;max-width:100%;height:auto;margin:auto;image-rendering:pixelated}
label{display:inline-block;padding:8px}#b:not(:checked)~article .b,#r:not(:checked)~article .r,#p:not(:checked)~article .p{display:none}
</style><h1>Ilha Viva · Circulação</h1>
<p>Grade estática de 16 px. Sem HUD ou NPCs em movimento. Desmarque as camadas para ver a arte original.</p>
<input type=checkbox checked id=b><label for=b style="color:#ff948a">Objetos sólidos</label>
<input type=checkbox checked id=r><label for=r style="color:#76e4cc">Piso acessível</label>
<input type=checkbox checked id=p><label for=p style="color:#ffdb80">Entrada e saídas</label>`)
function caixa([x,y],c,cor){
  return '<rect class="'+c+'" x="'+(x*16+0.5)+'" y="'+(y*16+0.5)+'" width="15" height="15" fill="'+cor+'" fill-opacity=".22" stroke="'+cor+'" stroke-width=".6"/>'
}
for(const id of ['teo','oficina','mercearia']){
  const s=salas[id], a=analisar(s)
  const png=readFileSync('godot/art/'+s.arte+'.png')
  const w=png.readUInt32BE(16), h=png.readUInt32BE(20)
  console.error(id,w,h,a.fila.length,a.grupos,a.falhas)
  const nome=s.nome.replaceAll('&','&amp;').replaceAll('<','&lt;')
  console.log(`<article><h2>${nome}</h2><p>${a.fila.length} células acessíveis · ${a.grupos} grupos de interação · Arte ${w} × ${h} px · Grade ${s.w*16} × ${s.h*16} px</p>
  <svg viewBox="0 0 ${s.w*16} ${s.h*16}" width="${s.w*48}" height="${s.h*48}" style="height:auto" xmlns="http://www.w3.org/2000/svg">
  <image width="${w}" height="${h}" href="data:image/png;base64,${png.toString('base64')}"/>`)
  for(const k of a.bloqueio) console.log(caixa(k.split(','),'b','#ff5046'))
  for(const p of a.fila) console.log(caixa(p,'r','#4dfac2'))
  for(const p of [s.spawn,...s.saida]) console.log(caixa(p,'p','#ffcc20'))
  console.log('</svg><p>'+(a.falhas.join(' · ')||'Rotas estáticas verificadas')+'</p></article>')
  if(a.falhas.length) process.exitCode=1
}
console.log('</html>')
