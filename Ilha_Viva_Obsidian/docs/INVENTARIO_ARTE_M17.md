# Inventário de arte M17 (origem, job, status)

Gerado por `tools/inventario_m17.py` a partir de `godot/design/pixellab_ledger.json`. **Origem de toda peça listada: PixelLab** (endpoint e job no ledger). "Interina" = integrada e testada tecnicamente, **sem aprovação artística humana**.

| Peça | Uso | IDs do ledger | Job | Créditos | Arquivo | Estado | Evidência |
|---|---|---|---|---|---|---|---|
| macieira (substituta) | pomar, 2 árvores | m15_flora_macieira_c | m15_flora_ma | 1 | `godot/art_pixellab/m15/flora/macieira_v1.png` | integrada, interina (sem aprovação humana) | qa/m17/ + captura planta_quintal |
| macieira v1 cartunesca | — | m15_flora_macieira_a | m15_flora_ma | 1 | `godot/art_pixellab/m15/flora/_rejeitadas/macieira_v1_saturada.png` | REJEITADA: saturada, com base de chão, destoa da nogueira |  |
| macieira b escura | — | m15_flora_macieira_b | m15_flora_ma | 1 | `godot/art_pixellab/m15/flora/_rejeitadas/macieira_b_escura.png` | REJEITADA: acinzentada, maçãs ilegíveis |  |
| ponte | travessia do córrego (468,358) | m17_ponte_b | m17_ponte_b: | 1 | `godot/art_pixellab/m17/ponte/ponte_b.png` | integrada no chão composto (paisagem_ground.py), interina | qa/m17/ponte_pixellab_depois.png |
| ponte a isométrica | — | m17_ponte_a | m17_ponte_a: | 1 | `godot/art_pixellab/m17/ponte/ponte_a_rejeitada_isometrica.png` | REJEITADA: diagonal, incompatível com a estrada ortogonal |  |
| placa direcional | 3 placas (esquerda, direita, direita) | m17_placa_e | m17_placa_e: | 1 | `godot/art_pixellab/m17/ponte/placa_e.png` | integrada (espelhada nas duas da direita), interina | qa/m17/ponte_pixellab_depois.png |
| placas b, c, d | — | m17_placa_b, m17_placa_c, m17_placa_d | m17_placa_b:, m17_placa_c:, m17_placa_d: | 3 | `godot/art_pixellab/m17/ponte/placa_*_rejeitada*.png` | REJEITADAS: cruz sem leitura de seta (b, c) e escala 32 px grande demais (d) |  |
| solo pedregal | região 4 (mata alta) | m17_solo_solo_pedregal | 17a4eec7-66c | 1 | `godot/art_pixellab/paisagem/solo_pedregal/` | interino: composição por manchas ainda fraca |  |
| solo várzea | região 3 (campos baixos) | m17_solo_solo_varzea | e39547f3-eed | 1 | `godot/art_pixellab/paisagem/solo_varzea/` | interino |  |
| solo silte | margens do córrego | m17_solo_solo_silte | 13228e99-852 | 1 | `godot/art_pixellab/paisagem/solo_silte/` | interino |  |
| solo húmus b | região 2/4 | m17_solo_solo_humus_b | c0cbdd12-f60 | 1 | `godot/art_pixellab/paisagem/solo_humus_b/` | interino |  |
| solo húmus a | — | m17_solo_solo_humus | 4b1e1cf7-10a | 1 | `godot/art_pixellab/paisagem/solo_humus_a_rejeitado/` | REJEITADO: parecia grama oliva |  |

## Recortes legados eliminados da apresentação
- Ponte e 3 placas assadas em `ground_orig_*` (recortes preservados por `paisagem_ground.py`, `keep=[...]`): **removidos**; o gerador agora compõe `ponte_b.png` e `placa_e.png` (PixelLab).
- `ground_orig_s*.png` continua sendo o chão aprovado da região 1 (base do compositor, tiles PixelLab compostos por cima); não é recorte solto.

## Pendências de arte declaradas
- Revisão humana de beleza de TODAS as peças M17 (nenhuma aprovada).
- Solos por região: composição interina (manchas com ruído); refino em tileset contínuo por solo fica pendente.
- Acabamento de construções, personagens e animais acima do padrão Stardew: não executado nesta rodada (sem gerações novas além das listadas).
- Ícones/menus: já PixelLab (M15); fontes/efeitos por código não contam como ilustração.
