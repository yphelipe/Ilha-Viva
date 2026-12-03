# Orçamento PixelLab conciliado M17

Ledger: 332 entradas (303 liquidadas, 29 falhas sem custo). Saldo verificado no início do ciclo: 2000; saldo após a última entrada: **1584.0**; **reserva de 300 intacta** (saldo livre acima da reserva: 1284).

Gerações M17 (desde a retomada): **13** créditos — 5 solos (1 rejeitado), 2 macieiras (1 rejeitada), 2 pontes (1 rejeitada), 4 placas (3 rejeitadas), 1 tentativa recusada pela API (422, custo 0). As rejeitadas ficam arquivadas como evidência e contam como gasto (sem reembolso).

Nenhuma geração foi usada para corrigir boot, portas, colisões, CI ou previsão (código). Proposta de 800 créditos **não autorizada e não usada**.

## Por fase/categoria (créditos realmente gastos)

| Fase | Categoria | Entradas | Créditos |
|---|---|---|---|
| lot2 | buildings | 30 | 16 |
| lot2 | terrain_flora | 42 | 40 |
| lot2 | tool_animations | 12 | 24 |
| lot3 | actions | 8 | 13 |
| lot3 | characters | 10 | 19 |
| lot3 | fauna | 29 | 40 |
| lot4 | actions | 8 | 24 |
| lot4 | buildings | 6 | 6 |
| lot4 | contingencia | 9 | 9 |
| lot4 | fauna | 17 | 32 |
| lot4 | furniture_objects | 23 | 21 |
| lot4 | terrain_flora | 36 | 35 |
| lot4 | ui | 15 | 15 |
| pilot | buildings | 3 | 3 |
| pilot | characters | 34 | 51 |
| pilot | fauna | 44 | 62 |
| pilot | furniture_objects | 6 | 6 |

## Teto da autorização vigente (M15, lote 4)
Lote 4: 260 gerações em gates; guard `pixellab_budget_m06.mjs` bloqueia acima do teto por categoria. `terrain_flora/lot4` usado nesta rodada: ver tabela. Reserva de 300 e lote de 400 permanecem fechados.
