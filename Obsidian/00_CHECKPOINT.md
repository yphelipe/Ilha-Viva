# Checkpoint — Fazenda YNOVIQ (base limpa)

**Última atualização:** 08/12/2026 (MM02: integração Jarbas + composição + estações/clima + catálogo) · branch `claude/novo-rpg-base-limpa` (órfã) · estado: **fatia vertical em construção, NÃO aprovada** (nenhuma aprovação de Jarbas ou do Yan é alegada).

## Decisões vigentes
- Base limpa em branch órfã do mesmo repositório (Ilha Viva intacto). Pode migrar para repositório próprio sem perda. **Aguarda confirmação do Yan sobre a branch.**
- Estilo: top-down frontal 3/4, tile 16 px, viewport 480×270, protagonista ~28 px úteis; régua em `REGUA_ESCALA_E_CHECKLIST_PERMANENTE.md` (teste `check_escala.py` na CI).
- Sim pura (`FarmSim`) separada da cena; save JSON **v2** (migra v1), validado, publicação atômica; arte só via `Art.tex()`.
- Sem combate. Arte final só PixelLab; efeitos de motor (sombra, gradação, paleta sazonal, chuva/neve) **não são arte** e estão marcados como provisórios onde substituem arte sazonal.

## Ledger (conciliado)
- Saldo real da API: **1267.4** (consultado). Saldo inicial 1357 − 1267.4 = **89.6** gastos no lote A.
- **Divergência de 2 créditos resolvida com evidência:** `A_pedra_a` e `A_arbusto_a` estavam registradas 2× (mesmo `job_id`, mesmos saldos). Causa: o laço de liquidação de `pl.py` substituía *todas* as entradas de mesmo id (a falha anterior de custo zero virava cópia da bem-sucedida). Corrigido (casa por `created`) e ledger deduplicado (87 entradas, soma real 89.6).
- **Teto 150 do lote A NÃO está aprovado pelo Yan.** `aceite_yan=false` no ledger e `pl.py` recusa qualquer geração (testado: TRAVA) até autorização explícita. **Nenhum crédito gasto na MM02.** Reserva 300 intacta.

## Integrado do Jarbas (`novo-rpg/qa-movimento-save` @ 15930bf)
Movimento por passos de 1 px com contato por bisseção, multitouch/joystick/slots nativos, proteção do save no título, publicação atômica, testes `continuity_tests` (16) e `flow_touch_tests` (73). Merge sem conflito (partiu do meu 8f65e09). **Executados localmente aqui pela primeira vez: 16/0 e 73/0.** Adaptação mínima: o ciclo agrícola por toque fixa `clima_forcado="sol"` (chuva/neve têm bateria própria em `sim_tests`).

## O que entrou na MM02 (com prova)
- **Composição sem gerar arte:** trilhas curvas por pincel com ruído (sem blocos retangulares), estrada ondulada, lagoa irregular, mata de profundidade variável + árvores soltas/bosquetes (copa nunca cobre o canteiro), buquês de 3–6 flores, variação por espelho/tom/deslocamento (sem escalar pixels), halo verde da lagoa removido (grama embutida nos tiles vira transparente em tempo de carga), água mais profunda.
- **Calendário/estações/clima (sim):** 4 estações × 28 dias, ano, dia da semana; clima determinístico (sol/nublado/chuva/neve por pesos sazonais, previsão de amanhã); chuva rega sozinha; neve só no inverno e solo congelado (não lavra); plantio fora de época recusado; virada de estação mata culturas fora de época (contadas e avisadas).
- **Pecuária funcional:** ração (1/galinha/dia); só alimentadas botam; ovos acumulam (limite 2/vaga); compra de galinhas; ampliação do galinheiro (+2 vagas, até 8).
- **Economia:** catálogo da estrada (placa): sementes, ração, galinha, ampliação; paga na hora, **entrega na manhã seguinte**; menu tocável (toque nativo) em estilo plano na paleta.
- **Visual de estação:** shader de paleta sazonal só em terreno e folhagem (culturas/animais/casa intocados): primavera/verão **calibrados por medição contra a referência** (grama H 0,273 S 0,72 V 0,72 vs ref H 0,270 S 0,73 V 0,69), outono (grama dourada-oliva, copas ferrugem), inverno (neve azulada, flores ocultas); chuva e neve em pixels; luz por clima. **Marcado provisório até haver arte sazonal PixelLab.**
- **Bug encontrado e corrigido:** `COLOR` já chega multiplicado pela textura no Godot 4; meu shader multiplicava de novo e deixava terreno/árvores ao quadrado (mais escuros; inverno quase sem efeito). Teste renderizado `estacao_tests.gd` (identidade no modo neutro + direção de cor por estação + copa) agora na CI.

## Evidência (Linux/xvfb; NÃO é aparelho)
- Testes: `SIM_TESTES_OK` (calendário, distribuição de clima em 10 anos, chuva/neve, virada de estação, ração/ovos, catálogo, entrega, vagas, save v2/migração/inválidos), `LAYOUT_TESTES_OK`, `CONTINUIDADE_OK` 16/0, `FLUXO_CONTROLES_OK` 73/0, `ESTACAO_TESTES_OK` 8/0, `ESCALA_OK`, `ARTE_PROCEDENCIA_OK`.
- **QA em cena sem teletransporte:** o jogo é movido pelo mesmo canal do joystick (`touch.vetor`) com rota BFS: 599 quadros / 1034 px andados, 527 px só pela estrada até a placa passando pela porteira; lavra/planta/rega 6 canteiros com as ações reais; dorme andando até a cama; ração e ovos; compra por toque; entrega no dia seguinte; pé nunca dentro de colisor. Capturas: `Obsidian/evidencias/rodada3/`.
- CI: ver Actions (testes + APK arm64). Sem S23.

## Ainda inferior à referência (honesto)
Galinheiro em perspectiva/acabamento diferente da casa (precisa arte); só 1 modelo de árvore/pedra/arbusto (variação é de motor); galinhas só com movimento procedural; sem 2º cultivo (verão/inverno ficam sem cultura nova); sem moradores, pesca, exploração além do mapa, ícones de clima/estação, interior maior/mais móveis; animações de ferramenta com leve cintilação a oeste; sem S23, sem métricas de boot/memória/frametime.

## Bloqueado por decisão do Yan
Geração de arte (aceite do teto do lote A). Proposta de lote B (custo estimado ≈ 1 crédito por sprite estático via pixflux; personagens ≈ 1,05/direção): galinheiro reformado (2), 3 modelos de árvore + 2 de pedra/arbusto (5), 3 culturas × 4 estágios + ícones (15), ícones de clima/estação/HUD (8), 1 morador com 4 direções + caminhada (≈10), animações de galinha andar/bicar (≈8), peixe + vara (≈6) ⇒ **≈ 55 créditos**, saldo ficaria ≈ 1212 (reserva 300 intacta).

## Próxima ação
Aguardar CI da MM02; depois, sem arte: métricas de boot/memória/frametime, estados de construção/reformas que dispensam arte, interação ambiental (lagoa: coleta de água já existe). Com aceite: lote B na ordem galinheiro → vegetação → culturas → morador.
