#!/usr/bin/env node
import assert from "node:assert/strict";
import {auditar} from "./auditar_composicao_visual.mjs";

const base={
  w:3,h:3,
  rows:["ggg","gpg","ggw"],
  objects:[
    {id:"f1",tipo:"flor",x:1,y:1},
    {id:"j1",tipo:"junco",x:2,y:1}
  ],
  mundo:{
    zonas:["FFF","FVC","CCC"],
    agua:["...","...","..S"],
    regioes:{F:{nome:"Fazenda"},V:{nome:"Vila"},C:{nome:"Costa"}}
  },
  interior:{w:2,h:2},
  salas:{oficina:{w:2,h:2}}
};

const saida=auditar(base);
assert.deepEqual(saida.base.mapa,[3,3]);
assert.equal(saida.base.objetos,2);
assert.equal(saida.habitats.length,3);
assert.equal(saida.habitats.find(x=>x.id==="V").caminhos,1);
assert.equal(saida.habitats.find(x=>x.id==="C").plantas,1);
assert.equal(saida.plantas_umidas_que_exigem_inspecao.length,1);
assert.equal(saida.interiores.length,2);

const doce=structuredClone(base);
doce.mundo.agua[0]="..N";
assert.equal(auditar(doce).plantas_umidas_que_exigem_inspecao.length,0);

const duplicado=structuredClone(base);
duplicado.objects[1].id="f1";
assert.throws(()=>auditar(duplicado),/duplicado/);

const invalido=structuredClone(base);
invalido.rows[0]="gg";
assert.throws(()=>auditar(invalido),/dimensoes/);

const fora=structuredClone(base);
fora.objects[0].x=4;
assert.throws(()=>auditar(fora),/fora do mapa/);

console.log("COMPOSICAO_VISUAL_QA_OK 5 cenarios");
