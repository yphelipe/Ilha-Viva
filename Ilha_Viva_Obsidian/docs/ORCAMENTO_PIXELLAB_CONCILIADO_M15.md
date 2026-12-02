# Orçamento PixelLab conciliado | CP-65 (M15)
Saldo real verificado no ledger: **1612** (1.748 no início do M15). Reserva de 300 intacta; lote antigo de 400 fechado; o lote de 260 do M15 substitui a proposta antiga (sem duplicar) e soma só as 28 sobras anteriores. Sublotes 80/100/80 liberados por gate (`lot4_gate` no ledger).

| Autorização | Teto | Gasto (inclui falhas cobradas) | Restante |
|---|---:|---:|---:|
| Fauna e animações (lot4 75) | 75 | 20 | 55 |
| Paisagem e vegetação (lot4 55) | 55 | 22 | 33 |
| Construções + interiores + equipamentos (lot4 grupo 40) | 40 | 27 | 13 |
| Moradores (lot4 30) | 30 | 0 | 30 |
| Ações do protagonista (lot4 25) | 25 | 24 | 1 |
| Interface e ícones (lot4 15) | 15 | 15 | 0 |
| Correções e contingência (lot4 20) | 20 | 9 | 11 |
| Sobra: paisagem (lot2, de 21; 10 já gastos no M14) | 21 | 21 | 0 |
| Sobra: fauna (lot3, de 11) | 11 | 11 | 0 |
| Sobra: moradores (lot3, de 5) | 5 | 0 | 5 |
| Sobra: ações (lot3, de 1) | 1 | 0 | 1 |

Total gasto no M15 (lot4 + sobras): **149** de 288 autorizados. Falhas cobradas registradas: m15_equip_lampiao_a, m15_equip_tronco_caido_a, m15_flora_gelo_borda_a.
Observação: o teto por fase vem do guard `tools/pixellab_budget_m06.mjs` (auditável offline); a conciliação por categoria acima usa o ledger. Arte rejeitada ou não integrada não conta como conteúdo concluído (ver INVENTARIO_ATIVOS_M15).
