# Checkpoint — Fazenda YNOVIQ (base limpa)

**Última atualização:** 08/12/2026 (MM04: integração Jarbas `5eccaff`, missões/história inicial, melhorias, fabricação, duelo de pesca, partida longa; antes MM03) · branch `claude/novo-rpg-base-limpa` (órfã) · estado: **fatia vertical em construção, NÃO aprovada** (nenhuma aprovação de Jarbas ou do Yan é alegada).

## Decisões vigentes
- Base limpa em branch órfã do mesmo repositório (Ilha Viva intacto). Pode migrar para repositório próprio sem perda. **Aguarda confirmação do Yan sobre a branch.**
- Estilo: top-down frontal 3/4, tile 16 px, viewport 480×270, protagonista ~28 px úteis; régua em `REGUA_ESCALA_E_CHECKLIST_PERMANENTE.md` (teste `check_escala.py` na CI).
- Sim pura (`FarmSim`) separada da cena; save JSON **v4** (migra v1–v3), validado, publicação atômica; arte só via `Art.tex()`.
- Sem combate. Arte final só PixelLab; efeitos de motor (sombra, gradação, paleta sazonal, chuva/neve) **não são arte** e estão marcados como provisórios onde substituem arte sazonal.

## Ledger (conciliado)
- Saldo real da API: **1267.4** (consultado). Saldo inicial 1357 − 1267.4 = **89.6** gastos no lote A.
- **Divergência de 2 créditos resolvida com evidência:** `A_pedra_a` e `A_arbusto_a` estavam registradas 2× (mesmo `job_id`, mesmos saldos). Causa: o laço de liquidação de `pl.py` substituía *todas* as entradas de mesmo id (a falha anterior de custo zero virava cópia da bem-sucedida). Corrigido (casa por `created`) e ledger deduplicado (87 entradas, soma real 89.6).
- **Teto 150 do lote A NÃO está aprovado pelo Yan.** `aceite_yan=false` no ledger e `pl.py` recusa qualquer geração (testado: TRAVA) até autorização explícita. **Nenhum crédito gasto na MM02.** Reserva 300 intacta.

## Integrado do Jarbas (`novo-rpg/qa-movimento-save` @ 15930bf)
Movimento por passos de 1 px com contato por bisseção, multitouch/joystick/slots nativos, proteção do save no título, publicação atômica, testes `continuity_tests` (16) e `flow_touch_tests` (73). Merge sem conflito (partiu do meu 8f65e09). **Executados localmente aqui pela primeira vez: 16/0 e 73/0.** Adaptação mínima: o ciclo agrícola por toque fixa `clima_forcado="sol"` (chuva/neve têm bateria própria em `sim_tests`).

## MM03 — o que entrou (com prova)
- **Jarbas `novo-rpg/mm03-manejo` @ 8f0d8ee integrado** (merge sem conflito): circulação do bando, chuva contínua, maturidade de culturas, `rural_state_tests` 20/0. CI verde no merge (`96a0c9b`).
- **Sim (S1):** perícias, comer, cozinhar (fogão no interior), coleta de flores, pesca determinista, pecuária (humor, chocar, pintinhos), moradores (Teo), save v3. `mm03_tests`: **159 checks** (positivos, negativos e integrados).
- **Cena/UI (S2):** Teo andando pela rotina (BFS, 34 px/s) com **arte provisória** (rig da protagonista recolorido por shader), diálogo/presentes, menu (mochila/perícias/amigos/opções), cozinha, mini-jogo de pesca, criação de personagem (nomes validados), botão de menu tátil. `ui_tests`: **51 checks** incluindo layout sem sobreposição/transbordo.
- **Áudio (S3):** 44 sons **sintéticos provisórios** (`tools/gen_audio.py`, manifesto com hash, sem terceiros, custo zero), `AudioManager` com passos por superfície, ambiências, música dia/noite, volumes persistidos. `audio_tests`: **33 checks** (arquivo-fonte: pico/DC/loop sem estalo/hash; eventos→som; passos; clima/hora/local; crossfade; volumes).
- **QA em cena real (sem teletransporte):** 104 PASS / 0 FAIL, 43 capturas (`Obsidian/evidencias/rodada4/`): anda até o Teo (chegada contínua: maior passo 2,04 px/quadro), conversa, colhe flor (some da cena), pesca no lago (mordida, fisga, +1 peixe), presenteia o peixe (+80, "adora"), cozinha omelete com ovos do galinheiro, abre o menu pelo botão tátil, come, vê perícias/amigos/opções, salva e recarrega.

## MM04 — o que entrou (com prova; commits `823709e` e `fbdebb4`)
- **Jarbas `novo-rpg/mm04-economia` @ 5eccaff integrado** (caixa de remessa seletiva, mochila paginada, save confirmado): `economy_tests` 38/0.
- **Progresso (`sim/progresso.gd`):** 20 missões encadeadas (história inicial + metas, no máx. 3 ativas, recompensa única), estatísticas por evento, introdução jogável de 4 páginas, aba **Diário**, objetivo no HUD, melhorias de ferramenta (regador/enxada/vara, 2 degraus, exigem perícia), catálogo dinâmico, fabricação (ração caseira, adubo) com abas na cozinha, adubo que acelera 1 dia. Saves antigos migram (missões de tutorial marcadas sem recompensa). `mm04_tests`: **1908 checks / 0 falhas** (mutação verificada em cadeia, recompensa única, save, melhorias, adubo, duelo).
- **Duelo da linha de pesca (`sim/pesca_duelo.gd`):** depois de fisgar, segurar **A** sobe a zona da vara e soltar desce; o peixe nada por espécie (carpa fácil, bagre lento e saltitante, truta rápida e difícil). Nível e vara aumentam a zona. Calibrado por bots: parado 0 % de vitória, segurar sempre 1–24 % (24 % só carpa com equipamento máximo), seguir o peixe com reflexo humano (0,25–0,45 s): carpa/bagre 87–100 %, truta 0–97 % conforme nível. Regra "só enche quem puxou a linha" provada por mutação. **Visual = primitivas do motor, PROVISÓRIO** (arte de barra/peixe/boia está no lote B).
- **Pente-fino por partida longa (`longrun_tests`, 63 checks, na CI):** 3 anos simulados por bot ativo (lavoura+pesca+compras) e bot preguiçoso (só galinhas), com custo de tempo por ação/andar/lançar; integridade do save a cada estação; salvar no dia 100 e continuar → futuro idêntico. **Achados reais e correção:** (1) a pesca rendia ~4× a lavoura (no inverno 11 mil/estação contra 3 mil) → lagoa com **limite de 6 lançamentos/dia** (ecologia, repõe ao dormir, salvo e validado) e preços de peixe reduzidos (carpa 28, truta 45, bagre 18); depois disso as quatro estações rendem ~8–10 mil para o bot ativo. (2) QA em cena tinha expectativas velhas de ração/catálogo (3 falhas) → ajustadas e QA **0 falhas**.
- **Achado que NÃO está resolvido (honesto):** o bot ativo compra tudo que existe (galinhas, ampliações, melhorias) até o dia ~22 e depois acumula ~100 mil de ouro sem destino → **faltam sumidouros de longo prazo** (novas construções, animais, decoração, melhorias de casa). Isso depende de conteúdo/arte (lote B) e fica como pendência de design. O bot é mais eficiente que um humano (sem hesitação, duelo perfeito), então o prazo real é maior, mas o teto existe. Missões não cumpridas pelo bot: vizinho, cozinhar, fabricar, adubar, amigo_teo, chef (dependem de ações que o bot não faz).
- **Eventos de amizade do Teo:** três cenas (conhecido/amigo/próximo) disparadas uma única vez ao cruzar o patamar, com recompensa única (carpa; 2 trutas+100; 2 truta com ervas+250), marcadas em `historia_vista` (salvo), fila para não abrir duas telas juntas; salto de amizade dispara todas em ordem. Testes: 1937 checks no `mm04_tests` com mutação (sem marcar como vista, 4 checks falham).
- **Criação de personagem — cor da roupa:** 6 paletas por recolor SELETIVO de matiz (só o azul da camisa/macacão; pele e cabelo intactos), prévia na criação, salvo em `roupa` (validado; saves antigos carregam com a cor original). **Provisório**: cabelo/rosto/corpo exigem arte (lote B). Capturas reais em `evidencias/rodada5/` (criação, introdução, cena de amizade, diário, amigos, jogo com roupa verde). Achado visual corrigido: campos da criação se sobrepunham ao texto de ajuda.
- **Plano do próximo lote PixelLab com custos reais do ledger:** `PLANO_LOTE_B_PIXELLAB.md` (P1 ≈ 45,5 créditos, P1+P2 ≈ 96, completo ≈ 156, com margem de 25 %; sugestão de teto 100). **Nada gerado; `pl.py` continua travado.**
- **QA em cena (xvfb) após o duelo:** 0 falhas, captura `36b_pesca_duelo`. Local: `perf_tests` e `flow_touch_tests` OK.

- **CI do commit `0de1d52`: testes ✔ (inclui `mm04_tests`, `longrun_tests`, QA em cena 0 falhas) e APK debug ARM64 ✔ (28,98 MB; run 48157440571; artefatos `Fazenda-APK-debug`, `qa-capturas`).** Lote 1 (`823709e`) estava vermelho por expectativas antigas do QA (ração/catálogo); corrigido no lote seguinte. **Sem teste em aparelho (S23).**

## Bugs reais achados por teste/QA e corrigidos nesta rodada
1. Recarregar o save zerava `falou_hoje` → repetia +20 de amizade (salvar/recarregar). Teste de regressão no mm03.
2. **Teo podia entrar na célula que o pé do jogador tocava, prendendo-o no colisor** (QA: "pé dentro de colisor"). Agora o morador não entra em célula ocupada e, após 0,6 s, **contorna**. Mutação comprovada: sem a proteção o teste falha (1393 quadros presos); sem o contorno também falha.
3. Fim da pesca emitia `terminou` duas vezes no mesmo quadro (duplicava resultado). Trava + teste.
4. Menu: abas "Opções"/"Fechar" sobrepostas e texto de dica vazando do painel (visto nas capturas). Teste de layout automático por tela; mutação comprovada.
5. Reconstruir aba no mesmo quadro renomeava botões (`queue_free` pendente); agora sai da árvore na hora.
6. Rotina do Teo: pontos da manhã (dentro da cerca) e do meio-dia (fora) obrigam a volta pela porteira leste (32 células ≈ 75 min de jogo). Passou a haver teste de dados: todo trecho da rotina cabe no intervalo ao ritmo do jogo.

7. **Crash no encerramento do jogo** (`corrupted size vs. prev_size`, SIGABRT): `Estilo.som_clique` era uma variável estática guardando um lambda que capturava o `main`. Achado pelo teste de desempenho; bisseção `cf21ea2`/`96a0c9b` limpos → `e8d12a8` com o crash → causa isolada trocando só essa linha. Corrigido (callable de método + limpeza em `_exit_tree`). **O CI não pegou** porque `tee` engolia o código de saída: agora `shell: bash` com `pipefail`.

8. **CI vermelha em `a4c4b42`** (passo "Fluxo rural"): testes 73/0, mas o Godot acusou 4 recursos de áudio em uso no encerramento e o grep por `ERROR:` derrubou o passo. Reproduzido localmente. Causa: o AudioServer solta os playbacks de forma **assíncrona**; em headless três quadros passam rápido demais. É corrida de encerramento (o e8d12a8 passou com o mesmo teste), não falha de lógica. Correção no teste: esperar 0,3 s de tempo real antes de encerrar (flow e perf); 3/3 execuções limpas. Testei também um `_exit_tree` no `AudioManager`: **não era necessário**, então não ficou. O passo de desempenho da CI agora também falha em `ERROR:`.

9. **Desempenho do terreno (não era bug, era custo):** a grama base eram ~1040 desenhos de 3 texturas intercaladas. Agora é composta uma vez numa textura (`_compoe_grama`). Medido no Linux/xvfb com software render (**NÃO é aparelho**): draw calls 561 → 316–319; quadro médio ocioso 22,9 → 17,0 ms, p95 27,2 → 20,5 ms; textura +1,3 MB. Trava no `perf_tests` (< 450 chamadas). **Prova de equivalência com limite:** no zoom 1 (jogo) as capturas `01_inicio` e `05_interior` têm 0 pixels de diferença contra o código antigo. No `00_mapa_geral` (zoom 0,72) há ~38,9 mil pixels diferentes, contra 489 entre duas execuções do código antigo, então é diferença real: a redução por vizinho mais próximo muda de fase (antes reiniciava a cada tile de 16 px, agora é contínua). Em grama pura só 6 de 8400 pixels no recorte. Visualmente equivalente; não verificado em aparelho.

## Aprendizados técnicos registrados (comprovados)
- Godot 4.6: **WAV importa comprimido (QOA) por padrão**; testes de integridade de áudio devem ler o arquivo-fonte, não `AudioStreamWAV.data`.
- Testes headless rodam o laço sem render; o relógio do jogo (5 min de jogo/s) corre durante esperas lentas da QA em xvfb: congelar `sim.minute` só nas esperas.
- `queue_free()` não remove o nó até o fim do quadro: nomes de filhos colidem ao reconstruir telas; usar `remove_child` antes.
- Ledger/arte: nenhuma geração feita; `pl.py` continua TRAVADO (`aceite_yan=false`). Saldo 1267.4, reserva 300.

## Evidência (Linux/xvfb; NÃO é aparelho)
- Desempenho (Linux/xvfb, render por software, **não é aparelho**): boot ≈ 0,2–0,3 s, quadro ≈ 20–25 ms (p95 < 30 ms), memória estática 34 MB, texturas 8–9 MB, **561–567 draw calls** (terreno desenhado por tile: candidato a otimização), 429 nós; abrir/fechar menu, diálogo e catálogo 25× não vaza nós (429 → 429). `perf_tests` na CI.
- Testes locais: `SIM_TESTES_OK`, `LAYOUT_TESTES_OK`, `CONTINUIDADE_OK` 16/0, `FLUXO_CONTROLES_OK` 73/0, `MANEJO_TESTES_OK` 20/0, `MM03_TESTES_OK` 159, `AUDIO_TESTES_OK` 33, `UI_TESTES_OK` 51, `ESCALA_OK`, `ARTE_PROCEDENCIA_OK`; QA em cena 104/0. CI e APK arm64: ver Actions. **Sem S23.** Áudio nunca foi ouvido por humano; só verificado por testes de sinal.

## Ainda inferior à referência Stardew (honesto, avaliação da cena completa)
Comparativo lado a lado: `evidencias/rodada4/comparativo_cena_stardew_vs_ilha.png` (acima `oficial_presskit/farm_day`, abaixo nossa cena do QA). **Saturação parecida não é qualidade equivalente.** Na cena completa:
- **Densidade e composição:** a referência enche cada região com leitura de uso (cultivos em fileiras com estágios, cerca, poço, caixa, vasos, tocos, pedras). A nossa é gramado quase uniforme com flores minúsculas espalhadas; as árvores formam uma muralha repetida do mesmo modelo nas bordas — **inferior**.
- **Arquitetura:** a casa de referência tem telhado com volume, varanda, degraus, chaminé e vasos; a nossa é pequena e plana, e o galinheiro tem outro acabamento — **inferior**.
- **Solo e vegetação:** a referência varia terra arada, grama sombreada, moitas e flores com tamanho/contorno diferentes; o nosso chão tem pouca variação e os caminhos são uma faixa marrom lisa — **inferior**.
- **Água:** lagoa azul chapada, sem margem com transição, juncos ou reflexo — **inferior**.
- **Escala de leitura:** a nossa câmera mostra bem mais mapa por tela; personagens e objetos ficam pequenos demais para ler detalhe no celular — **a verificar em aparelho (S23)**.
- Comparável: paleta geral e contraste do HUD de madeira. Nada aqui é aprovado para o Yan; melhorar exige arte PixelLab autorizada.
- **Personagens/NPC:** Teo é a protagonista recolorida (sem rosto/retrato/estilo próprio) — **inferior**; vizinhança de 1 morador contra dezenas.
- **Interface:** painéis planos sem ícones de itens, sem retrato no diálogo, tipografia pequena e sem animação de abertura — **inferior** (a ver em aparelho real).
- **Pesca:** agora tem espera, mordida e duelo da linha com dificuldade por espécie (jogabilidade comparável em estrutura ao Stardew), mas tudo desenhado por primitivas e sem animação de lançar/puxar — **visual inferior**.
- **Agricultura:** 1 cultura (nabo; a 2ª cultura depende de arte); melhorias e adubo dão profundidade mas o **fim de jogo não tem sumidouro de ouro** (ver partida longa).
- **Mundo:** mesmo mapa 40×26; sem exploração além; galinheiro e casa ainda com acabamento diferente; só 1 modelo de árvore/pedra/arbusto; galinhas/pintinho sem animação própria.
- **Áudio:** síntese simples (plucks, ruído filtrado): funcional, mas **inferior** a trilha/foley profissionais.
- Sem S23, sem métricas de boot/memória/frametime.

## Bloqueado por decisão do Yan
Geração de arte (aceite do lote A, teto 150) e proposta de lote B (≈ 55 créditos: galinheiro, vegetação, culturas, ícones, morador, animações de galinha, peixe) — agora acrescida de **retrato/arte do Teo, ícones de itens e aparência do personagem**. Nenhum crédito gasto.

## Próxima ação
1. Conferir CI/APK do commit atual. 2. Sem arte: eventos de amizade do Teo (diálogos contextuais), criação de personagem com variação provisória (recolor), sumidouros de longo prazo que não dependam de arte, polimento de UI/inventário. 3. Com aceite do Yan: lote B conforme `PLANO_LOTE_B_PIXELLAB.md` (P1: ícones, Teo, duelo de pesca).
