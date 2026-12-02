# Planta territorial M16 (a partir da PLANTA_PROPRIEDADE_M15)
Mundo 3072×784 px (20,6 px/m → ≈ 149 × 38 m). Coordenadas de mundo; região 2 começa em x=1536.

| Região | Conteúdo | Origem dos dados |
|---|---|---|
| 1 propriedade (0–1536) | casa, celeiro, galinheiro, depósito, horta, pomar, pasto, córrego, mata | `layout_propriedade_m15.json` |
| 2 povoado (1536–3072) | estrada leste–oeste, praça (centro 2096,400, raio 62), poço (2176,440), consultório da Clara (x≈1866), venda da Helena (x≈2096), oficina do Tobias (x≈2426), mercado comunitário (x≈2732), mata ao redor, trilha ao norte, trilha e lagoa (centro 2636,610; rx 150, ry 64) | `povoado_planta_m16.json` (gerado por `tools/povoado_mapa.py`) |

Regras: prédios com pé 34 px ao norte do eixo da rua e porta voltada para ela (`LOT_SETBACK`); sólido de base com 80% da largura e 14 px de fundo; ramais de rua só até as portas; árvores só fora de `village_clearance` (estrada, ruas, praça, lotes, lagoa).
Distâncias a pé (moradores 26 px/min): casa do jogador → praça ≈ 1374 px ≈ 53 min de jogo; praça → lagoa ≈ 6 min.
Grafo de moradores v2 (`moradores_m07.json`): 16 nós novos (`v_*`, `venda`), migração de saves v1→v2 em `moradores.gd` (`_migrate_graph`), teste `povoado_tests.gd`.
Evidências: `qa/m16/territorio/planta_territorio.png`, `planta_povoado.png`, `planta_povoado_centro.png`; mapa `qa/m16/ui/ui_aba_mapa_povoado.png`.
