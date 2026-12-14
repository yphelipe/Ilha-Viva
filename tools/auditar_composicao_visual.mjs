#!/usr/bin/env node
/**
 * Ilha Viva | Auditoria de composicao e proporcao visual.
 * Leitura do layout apenas. Nunca altera assets, mapa, save ou ledger.
 * Uso: node tools/auditar_composicao_visual.mjs [layout.json] [--json]
 *
 * Numeros de diversidade, grama e interiores sao sinais para inspecao em
 * screenshots reais, NAO notas de qualidade ou aprovacao automatica.
 */
import { readFileSync } from "node:fs";

export function auditar(d) {
  const plantas = new Set([
    "acacia","aloe","arbusto","bambu","bananeira","baoba","buganvilia",
    "cafeeiro","capim_alto","coqueiro","flamboyant","flor","flor2",
    "frangipani","galhada","girassol","hibisco","jacaranda","junco",
    "mangueira","palmeira_rafia","pandano","pervinca","pinheiro",
    "pomar","ravenala","samambaia","taboa","tamarindo","toco"
  ]);
  const { w, h } = d;
  const zonas = d.mundo.zonas;
  const agua = d.mundo.agua;
  if (![d.rows, zonas, agua].every(a => Array.isArray(a) &&
      a.length === h && a.every(s => typeof s === "string" && s.length === w))) {
    throw new Error("Mapa, zonas e agua devem ter as mesmas dimensoes");
  }
  const porZona = {};
  for (const [id, r] of Object.entries(d.mundo.regioes)) {
    porZona[id] = {
      id, nome: r.nome, celulas: 0, terra: 0, agua: 0,
      grama_base: 0, caminhos: 0, plantas: 0, especies: {}
    };
  }
  for (let y=0; y<h; y++) for (let x=0; x<w; x++) {
    const p = porZona[zonas[y][x]];
    if (!p) throw new Error("Zona desconhecida em " + x + "," + y);
    const terreno = d.rows[y][x];
    p.celulas++;
    if (terreno === "w") p.agua++; else p.terra++;
    if (terreno === "g") p.grama_base++;
    if (terreno === "p") p.caminhos++;
  }
  const suspeitas = [];
  const ids = new Set();
  for (const o of d.objects) {
    if (ids.has(o.id)) throw new Error("ID duplicado: " + o.id);
    ids.add(o.id);
    if (o.x<0 || o.y<0 || o.x>=w || o.y>=h)
      throw new Error("Objeto fora do mapa: " + o.id);
    if (!plantas.has(o.tipo)) continue;
    const regiao = zonas[o.y][o.x], z = porZona[regiao];
    z.plantas++;
    z.especies[o.tipo] = (z.especies[o.tipo] || 0) + 1;
    if ((o.tipo === "junco" || o.tipo === "taboa") && regiao === "C") {
      let pertoMar = false, pertoDoce = false;
      for (let dy=-3; dy<=3; dy++) for (let dx=-3; dx<=3; dx++) {
        const xx=o.x+dx, yy=o.y+dy;
        if (xx<0 || yy<0 || xx>=w || yy>=h) continue;
        const corpo=agua[yy][xx];
        if (corpo === "S") pertoMar = true;
        if (["L","N","R"].includes(corpo)) pertoDoce = true;
      }
      if (pertoMar && !pertoDoce)
        suspeitas.push({objeto:o.id,tipo:o.tipo,celula:[o.x,o.y],
          motivo:"Perto do mar e sem agua doce no raio analisado"});
    }
  }
  const zonasResumo = Object.values(porZona).map(z => {
    const especies = Object.entries(z.especies)
      .sort((a,b) => b[1]-a[1] || a[0].localeCompare(b[0]));
    const freq = especies.map(([,n]) => n/z.plantas);
    const efetivas = z.plantas
      ? Math.exp(-freq.reduce((a,f) => a + f*Math.log(f),0)) : 0;
    return {
      id:z.id,nome:z.nome,celulas:z.celulas,terra:z.terra,agua:z.agua,
      grama_base:z.grama_base,caminhos:z.caminhos,plantas:z.plantas,
      especies:especies.length,especies_efetivas:+efetivas.toFixed(2),
      especie_dominante:especies[0]?.[0] || null,
      participacao_dominante_pct:z.plantas
        ? +(especies[0][1]/z.plantas*100).toFixed(1) : 0,
      principais:especies.slice(0,5).map(([tipo,n]) => ({tipo,n}))
    };
  });
  const tile=16, vw=480, vh=270;
  const salas = Object.entries({casa:d.interior,...d.salas}).map(([id,s]) => {
    const largura=s.w*tile, altura=s.h*tile;
    return {
      id,dimensoes_tiles:[s.w,s.h],pixels:[largura,altura],
      fundo_fora_planta_pct:+(100*Math.max(0,vw*vh-largura*altura)/(vw*vh)).toFixed(1),
      aviso:"Area calculada, nao margem necessariamente visivel no Android"
    };
  });
  return {
    base:{mapa:[w,h],tile_px:tile,viewport_base:[vw,vh],
      objetos:d.objects.length,regioes:zonasResumo.length,
      natureza:"Triagem estatica, nao validacao artistica"},
    habitats:zonasResumo,
    plantas_umidas_que_exigem_inspecao:suspeitas,
    interiores:salas,
    limitacoes:[
      "O terreno g pode ser sobreposto por materiais do renderer do Godot.",
      "Diversidade numerica nao certifica composicao, perspectiva ou beleza.",
      "Comparar screenshots 1x e gameplay Android antes de aprovar.",
      "O fundo externo calculado nao prova falha visual sem capturar a sala."
    ]
  };
}

function tabelaMarkdown(analise) {
  const lines = [
    "# Auditoria de composicao visual | Ilha Viva",
    "",
    "Triagem automatizada. NAO certifica arte ou gameplay.",
    "",
    "| Zona | Terra | Grama base | Flora | Especies | Diversidade efetiva | Dominante |",
    "| --- | ---: | ---: | ---: | ---: | ---: | --- |"
  ];
  for (const z of analise.habitats) {
    lines.push("| " + z.nome + " (" + z.id + ") | " + z.terra +
      " | " + z.grama_base + " | " + z.plantas +
      " | " + z.especies + " | " + z.especies_efetivas +
      " | " + (z.especie_dominante || "n/a") + " (" +
      z.participacao_dominante_pct + "%) |");
  }
  lines.push("", "## Proporcao das salas no viewport base 480x270", "",
    "| Sala | Pixels | Area de fundo fora da planta |",
    "| --- | --- | ---: |");
  for (const s of analise.interiores) {
    lines.push("| " + s.id + " | " + s.pixels.join("x") + " | " +
      s.fundo_fora_planta_pct + "% |");
  }
  lines.push("", "Candidatos de plantas umidas junto ao mar: " +
    analise.plantas_umidas_que_exigem_inspecao.length,
    "", "## Limites", "");
  for (const m of analise.limitacoes) lines.push("- " + m);
  return lines.join("\n");
}

if (process.argv[1] && process.argv[1].endsWith("auditar_composicao_visual.mjs")) {
  const caminho = process.argv.find((v,i) => i>1 && !v.startsWith("--")) ||
    "godot/data/farm_layout.json";
  const a = auditar(JSON.parse(readFileSync(caminho,"utf8")));
  if (process.argv.includes("--json")) console.log(JSON.stringify(a,null,2));
  else console.log(tabelaMarkdown(a));
}
