# Orçamento PixelLab conciliado | CP-64
Saldo real após as 10 gerações de flora: **1.748** (1.758 no início do M14). Reserva de 300 intacta; lote de 400 fechado; lote de 260 aguarda autorização. Ajustes gratuitos de paleta, composição e renderização foram feitos e avaliados ANTES de gerar.
| Categoria | Autorizado (restante no início do M14) | Gasto no M14 | Restante |
|---|---:|---:|---:|
| Fauna | 11 | 0 | **11** |
| Moradores | 5 | 0 | **5** |
| Ações | 1 | 0 | **1** |
| Paisagem | 21 | 10 (girassol, tulipa, margarida, papoula, lavanda, áster, abóbora, cogumelos, campânula, folhas secas; 1 geração cada, sem falhas) | **11** |
| Construções | 0 | 0 | **0** |
| **Total** | **38** | **10** | **28** |
Fase no ledger: paisagem usa a fase `lot2` (as sobras de paisagem do lote 2 não migraram para `lot3`); guard `tools/pixellab_budget_m06.mjs` bloqueou a primeira tentativa em `lot3` sem custo. Ferramenta: `tools/pixellab_flora_m14.py`. Entradas no ledger: `paisagem_flora_<espécie>_v1`.
