# Orçamento PixelLab (M18) | auditoria do ledger

Saldo verificado histórico: **1407** em 2026-12-08T12:32:36.417691+00:00. Último saldo registrado em uma entrada: **1392**. Não são uma consulta à API atual.
Reserva de 300 intocável. Saldo não equivale a autorização; o guard e a consulta atual à API continuam obrigatórios.

Total de custos registrados (todos os estados): **608**. Custos de jobs liquidados: 607. Falhas com custo zero conhecido: 32. Falhas cobradas: 1 (1 créditos). Gasto das peças M18 inventariadas: 25.
Entradas sem custo válido: 0. IDs duplicados: 0. Divergências entre custo e diferença de saldos: 2. Não corrigir saldos históricos sem recibo; conciliar antes de novas chamadas pagas.

| Fase | Custos registrados |
|---|---:|
| lot2 | 80 |
| lot3 | 72 |
| lot4 | 168 |
| lot5 | 166 |
| pilot | 122 |

| Categoria | Custos registrados |
|---|---:|
| actions | 97 |
| buildings | 31 |
| characters | 156 |
| contingencia | 9 |
| fauna | 134 |
| furniture_objects | 54 |
| terrain_flora | 88 |
| tool_animations | 24 |
| ui | 15 |

## Pendências da conciliação
- IDs duplicados: nenhum.
- Custo ausente/inválido: nenhum.
- Diferença de saldo: hero_walk8_v1, hero_run8_v1.
- Falha cobrada: m15_flora_gelo_borda_a (1 créditos).

## Autorizações e gates registrados (não são novas permissões)
- lot2: autorizado no ledger = True; gate = não registrado; custo contabilizado = 80.
  - Registro de autorização: Autorização do usuário (M07 produção do mundo, 2026-12-01): até 80 gerações = construções 16 + animações de ferramentas 24 + paisagem/vegetação/terrenos 40. Tetos, não obrigação. Lote de 400 fechado; reserva de 300 intocável.
- lot3: autorizado no ledger = True; gate = não registrado; custo contabilizado = 72.
  - Registro de autorização: Autorização do usuário (M09.2, 2026-12-02): até 78 novas gerações = renovação dos 5 animais 40 + aparência de Helena/Tobias/Clara 24 + sono/pesca/natação 14; mais as 29 que sobraram do lote 2 (construções 8, paisagem 21), sem duplicar. Teto combinado 107. Reserva 300 intocável; lote de 400 fechado.
- lot4: autorizado no ledger = True; gate = 2; custo contabilizado = 168.
  - Registro de autorização: Autorização do usuário (M15, 2026-12-02): até 260 novas gerações, substituindo (sem duplicar) a proposta antiga de 260: fauna 75, paisagem 55, construções+interiores+equipamentos 40, moradores 30, ações 25, interface 15, correções/contingência 20; sublotes 80/100/80 liberados por gate técnico (lot4_gate). Mais as 28 sobras anteriores nas fases lot2/lot3. Reserva 300 intocável.
- lot5: autorizado no ledger = True; gate = 2; custo contabilizado = 166.
  - Registro de autorização: Autorização do usuário (03/12/2026, AUTORIZACAO_LOTE_QUALIDADE_800.md, branch planejamento/m06-propriedade-abandonada, commit 761b2e49 e mensagem direta na sessão): até 800 créditos ADICIONAIS: personagens/customização 170, construções 160, interiores/mobília 130, fauna/animações 120, vegetação/terreno/água 80, ferramentas/ações/portas 60 (categoria actions), interface 30, contingência/correções 50. Tetos, não metas. Gates operacionais lot5_gate: 1=piloto até 80 cumulativos; 2=até 300 após evidência comparativa de personagem/customização e casa completa em cena real; 3=até 800 após repetir o padrão em famílias, teste integrado e conciliação. Reserva 300 intocável. Substituição de artes antigas autorizada com rollback (fontes e versão anterior preservadas). | 03/12/2026 (adendo deformacoes dos corpos, PF-15): 5 creditos de characters em 5 amostras de andar do masc_robusto (norte r1-r3, sul r1-r2) para tentar reduzir a diferenca de ombros costas/frente; nenhuma superou a arte vigente (norte 0.71-0.72 contra 0.76); candidatos arquivados fora do pipeline. Categorias lot5 ao fim: actions 60/60, characters 38, furniture_objects 20.

Auditoria somente de registros. Não prova aprovação de arte, saldo atual, nem liberação de nova geração.
