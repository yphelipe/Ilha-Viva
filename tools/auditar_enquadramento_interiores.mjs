#!/usr/bin/env node
/**
 * Triagem estatica da composicao dos interiores separados no viewport base.
 * NAO prova barras pretas em dispositivo, qualidade artistica ou jogabilidade.
 * Uso: node tools/auditar_enquadramento_interiores.mjs [--json]
 */
import { readFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import { dirname, resolve } from 'node:path';

const ROOT = resolve(dirname(fileURLToPath(import.meta.url)), '..');

export function dimensoesProjeto(project) {
  const ler = (nome) => {
    const m = project.match(new RegExp('^\\s*window/size/' + nome + '\\s*=\\s*(\\d+)\\s*$', 'm'));
    if (!m || Number(m[1]) <= 0) throw new Error('Viewport invalido: ' + nome);
    return Number(m[1]);
  };
  return { w: ler('viewport_width'), h: ler('viewport_height') };
}

export function auditar(layout, viewport, worldView = '') {
  const tile = 16; // Base corrente do projeto Godot/REGUA_ESCALA.
  if (!Number.isFinite(viewport.w) || viewport.w <= 0 ||
      !Number.isFinite(viewport.h) || viewport.h <= 0) {
    throw new Error('Viewport invalido');
  }
  const salas = { casa: layout.interior, ...(layout.salas || {}) };
  const resultados = [];
  for (const [id, sala] of Object.entries(salas)) {
    if (!sala || sala.continua === true) continue;
    if (!Number.isInteger(sala.w) || sala.w <= 0 ||
        !Number.isInteger(sala.h) || sala.h <= 0) {
      throw new Error('Dimensoes invalidas da sala: ' + id);
    }
    const largura = sala.w * tile;
    const altura = sala.h * tile;
    const cobertura = Math.min(largura, viewport.w) * Math.min(altura, viewport.h) /
      (viewport.w * viewport.h);
    resultados.push({
      sala: id,
      grade: sala.w + 'x' + sala.h,
      arte: sala.arte || (id === 'casa' ? 'sprites/interior_casa_d' : null),
      largura_px: largura,
      altura_px: altura,
      cobertura_pct: Math.round(cobertura * 1000) / 10,
      area_externa_pct: Math.round((1 - cobertura) * 1000) / 10,
      margem_lateral_px: Math.max(0, (viewport.w - largura) / 2),
      margem_vertical_px: Math.max(0, (viewport.h - altura) / 2),
      risco: cobertura < 0.4 ? 'muito_alto' : cobertura < 0.6 ? 'alto' : 'revisar'
    });
  }
  return {
    base: { viewport_px: viewport.w + 'x' + viewport.h, tile_px: tile, salas_separadas: resultados.length },
    fundo_escuro_constatado_no_codigo:
      /fundo\.color\s*=\s*Color\(0\.06,\s*0\.045,\s*0\.04\)/.test(worldView),
    aviso: 'Estimativa geometrica para viewport base, nao pixels medidos em captura real. Aspect expand e HUD podem alterar a area percebida.',
    salas: resultados
  };
}

export function markdown(dados) {
  const linhas = [
    '# QA de enquadramento de interiores (triagem estatica)',
    '',
    'Viewport base: ' + dados.base.viewport_px + '; tile: ' + dados.base.tile_px +
      ' px; salas: ' + dados.base.salas_separadas + '.',
    '',
    '| Sala | Grade | Arte nativa | Cobertura | Area fora da arte | Margem lateral / superior por lado | Risco |',
    '|---|---|---|---:|---:|---:|---|'
  ];
  for (const s of dados.salas) {
    linhas.push('| ' + s.sala + ' | ' + s.grade + ' | ' +
      s.largura_px + 'x' + s.altura_px + ' px | ' +
      s.cobertura_pct + '% | ' + s.area_externa_pct + '% | ' +
      s.margem_lateral_px + '/' + s.margem_vertical_px + ' px | ' + s.risco + ' |');
  }
  linhas.push('', 'Fundo escuro identificado no renderer: ' +
    (dados.fundo_escuro_constatado_no_codigo ? 'sim' : 'nao confirmado pela busca estatica'),
    '', '> ' + dados.aviso, '',
    'Validar visualmente em Android 1x/2x com avatar, NPC, porta e HUD. Nao ampliar sprites, mudar zoom ou preencher artificialmente a tela para melhorar este indicador.');
  return linhas.join('\n');
}

if (process.argv[1] && resolve(process.argv[1]) === fileURLToPath(import.meta.url)) {
  try {
    const layout = JSON.parse(readFileSync(resolve(ROOT, 'godot/data/farm_layout.json'), 'utf8'));
    const project = readFileSync(resolve(ROOT, 'godot/project.godot'), 'utf8');
    const view = readFileSync(resolve(ROOT, 'godot/scripts/world/world_view.gd'), 'utf8');
    const resultado = auditar(layout, dimensoesProjeto(project), view);
    console.log(process.argv.includes('--json') ? JSON.stringify(resultado, null, 2) : markdown(resultado));
  } catch (e) {
    console.error('FALHA QA enquadramento: ' + e.message);
    process.exitCode = 1;
  }
}
