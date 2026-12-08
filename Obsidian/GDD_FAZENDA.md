# GDD vivo — Fazenda YNOVIQ
Pilares: vida de fazenda, agricultura, animais, moradores e relações, clima/estações, progressão, narrativa, ecologia, mundo vivo. **Sem combate do jogador.**
Fatia 1: propriedade pequena (casa, galinheiro, vegetação, terreno, caminhos), interior funcional, UI mínima. Loop: andar → ferramenta (enxada/regador/sementes/mão) → lavrar → plantar → regar → dormir (cresce o que foi regado; vende a remessa; ovos) → salvar.
Energia 100 (enxada 4, regador 2, sementes 1); passar de 26:00 = desmaio (50% de energia no dia seguinte). Detalhes de números: `godot/scripts/sim/defs.gd`.

## Atualização MM02 — tempo, clima e economia rural (implementado e testado)
- **Calendário:** 4 estações × 28 dias (Primavera/Verão/Outono/Inverno), semana de 7 dias, ano. HUD: data, dia da semana, hora e clima; previsão de amanhã ao dormir.
- **Clima:** determinístico por dia (sem estado a salvar). Pesos por estação: primavera 55/15/30 (sol/nublado/chuva), verão 70/10/20, outono 45/25/30, inverno 35/30/35 (neve). Dia 1 sempre sol. Chuva rega o canteiro; neve congela o solo (não lavra).
- **Culturas:** nabo (primavera–outono). Plantio fora de época é recusado; na virada para uma estação fora da lista as plantas morrem e o jogador é avisado. Mais culturas dependem de arte (lote B).
- **Galinhas:** 1 ração/galinha/dia; só as alimentadas botam ovo na noite; ovos acumulam (2/vaga). Vagas 4 → 8 por ampliação (+2).
- **Catálogo da estrada (placa):** sementes ×5 (90), ração ×6 (24), galinha (300), ampliar galinheiro (600). Pagamento imediato, entrega na manhã seguinte; recusas não cobram.
- **Sem combate.** Pilares: vida na fazenda, ecologia e manejo não violento.
- **Pendente (precisa de arte aprovada):** moradores (personalidade, rotinas, diálogos, relações), pesca, mais culturas, reformas visuais, ícones de clima/estação, arte sazonal definitiva.
