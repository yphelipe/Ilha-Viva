#!/usr/bin/env node
import assert from 'node:assert/strict';
import { auditar, dimensoesProjeto, markdown } from './auditar_enquadramento_interiores.mjs';

const p = '[display]\nwindow/size/viewport_width=480\nwindow/size/viewport_height=270\n';
const viewport = dimensoesProjeto(p);
assert.deepEqual(viewport, {w:480, h:270});
const layout = {interior:{w:16,h:12},salas:{
  teo:{w:11,h:9},oficina:{w:15,h:10},
  outra_continua:{continua:true,w:16,h:12}
}};
const r = auditar(layout, viewport, 'fundo.color = Color(0.06, 0.045, 0.04)');
assert.equal(r.base.salas_separadas, 3);
assert.equal(r.fundo_escuro_constatado_no_codigo, true);
assert.deepEqual(r.salas.map(x => x.sala), ['casa','teo','oficina']);
assert.equal(r.salas[0].cobertura_pct, 37.9);
assert.equal(r.salas[0].margem_lateral_px, 112);
assert.equal(r.salas[0].margem_vertical_px, 39);
assert.equal(r.salas[1].cobertura_pct, 19.6);
assert.equal(r.salas[1].margem_lateral_px, 152);
assert.equal(r.salas[2].cobertura_pct, 29.6);
assert.equal(r.salas[2].margem_vertical_px, 55);
assert.match(markdown(r), /oficina/);
assert.throws(() => dimensoesProjeto('window/size/viewport_width=480'), /viewport_height/);
assert.throws(() => auditar({interior:{w:-1,h:12}}, viewport), /invalidas/);
assert.equal(auditar({interior:{w:30,h:20}}, viewport).salas[0].cobertura_pct, 100);
console.log('QA enquadramento: testes positivos e negativos OK');
