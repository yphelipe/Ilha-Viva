# Playtest #14 · carreiras separadas na branch de produção (`claude/producao-ilha-viva`)

Complementa (não substitui) [QA_JOGADOR_NOVATO_VETERANO.md](QA_JOGADOR_NOVATO_VETERANO.md), que observa a integração #36 em outra linha de código. Este relatório observa **a build da produção**: base `2bd3bb40` (CI verde, run 49645102103) + galinheiro novo em PixelLab + correções desta rodada (commit informado no fim do arquivo e em `STATUS_PRODUCAO.md`).

**Veredito do gate: CONDICIONAL.** O primeiro dia (criação → enxada → plantio → rega → galinheiro → casa → dormir → dia 2 → salvar/recarregar) é executável do início ao fim apenas com pistas na tela, e a primeira impressão visual é forte. Foram achados e corrigidos dois atritos reais (F-N1 P1, F-N2 P2). **Não aprovo** como experiência humana: não houve toque real, aparelho Android, conversa com morador, galinha viva nem semana de veterano. Nada aqui substitui aceite de Yan nem a auditoria de Jarbas.

## 1. Três camadas, mantidas separadas

| Camada | O que foi feito | O que NÃO prova |
|---|---|---|
| **Simulação Godot (headless)** | Espelho local dos 90 passos de `testes` do CI: todos rc=0 (rodado antes das correções F-N1/F-N2; `flow_touch_tests` reexecutado depois: 146 checagens, 0 falhas, FLUXO_CONTROLES_OK; controle negativo reprovou como esperado). Guardas de arte: ARQUITETURA_OK, ARTE_PROCEDENCIA_OK, ESCALA_OK, MUNDO_MM24_OK, base_costa_mm39 falhas=0, GALINHEIRO_ACESSO_OK. | Não prova percepção nem legibilidade para pessoas. |
| **Android** | CI run **49645102103** (head `2bd3bb40`): `testes` ✔, `MM49` ✔, `apk` ✔ (APK arm64 debug 40,5 MB + gate de boot isolado e frame real ✔), `MM43` ignorado. Esse APK **não contém** a arte nova do galinheiro nem as correções F-N1/F-N2. | **Nenhum aparelho físico testado.** Toque real (`InputEventScreenTouch`), analógico no polegar, desempenho e memória em celular: NÃO EXECUTADO. |
| **Experiência humana** | Nenhuma pessoa jogou. As “perspectivas” A/B/C abaixo são leitura do agente, rotuladas como tal. | Notas 0–5 não são notas de jogadores. |

## 2. Condições (reprodutíveis)

- Build: `2bd3bb40` + working tree (arte do galinheiro PixelLab, F-N1, F-N2). SHA de entrega no rodapé.
- Sistema: container Linux, Xvfb 1170×540, Godot 4.6.3 **gráfico** (janela, `opengl3` via llvmpipe = renderização por software; FPS **não medido**, só fluidez subjetiva de software, irrelevante para celular).
- Entrada: **real** via X11/XTEST (`tools/playtest/jogar.sh`): teclas WASD/Espaço/Q/1–7 e cliques do mouse na tela (botões, A/B virtuais, hotbar, diálogos). Sem teleporte, item injetado, comando de debug, chamada ao modelo de simulação, save pré-montado ou rota roteirizada. Cada carreira usa HOME isolado (`/tmp/pt_<nome>`), save próprio. O agente só viu capturas e só enviou entradas.
- Limites: o mouse **não gera toque**; o tap-to-walk no mundo é inacessível por XTEST (NÃO EXECUTADO). Arrasto no analógico virtual via mouse: inconclusivo (ficou preso no arbusto, ver F-N5).
- Durações (relógio de parede, inflado pela latência do agente; indicativas, não de engajamento): carreira 1 ≈ 9,5 min incluindo recarga; carreira 2 ≈ 4,5 min; veterano ≈ 3 min (196 s de vídeo). O agente conhece o projeto: **não é teste cego**.

## 3. Perspectiva A · novato (menu → 30 min)

Carreira 1 (`novato`, História, Clássico) e carreira 2 (`novato2`, repetição após diagnóstico).

| Hora/segundo | Tentativa | Resultado visível | Confusão | Evidência | Sev. |
|---|---|---|---|---|---|
| 21:31:57 | Tela de criação: nome, fazenda, cores, Feminino/Masculino, História/Vida livre, dificuldade, “Introdução: assistir”, Começar | Clique inicial em botão ignorado 3/3 vezes; o segundo clique funcionou | Possível artefato do xdotool (sem hover prévio); **hipótese**, precisa teste humano | `qa_jogador/01_criacao_fazenda.png` | P2 |
| +0:20 a +3:00 | 5 diálogos do Tio Almir, depois cena de chegada com Teo (~12 avanços por clique) | Controle liberado só após ≈3 min de relógio (clique a clique); “Pular” existe | Nenhuma dica de qual botão avança; longa para quem quer agir | `02_introducao_dialogo.png`, vídeo carreira 1 | P2 |
| ≈21:35 | HUD liberado: Primavera 1, Seg 08:20, 250 moedas, objetivo “A curva no mapa 0/1”, hotbar 1–7 | Legível, bonito | O objetivo não diz o que fazer | `03_primeiro_hud.png` | P2 |
| 21:35–21:36 | 4 usos da enxada (Espaço toque/segura, botão A) | **Nada acontece**, sem som nem texto | O jogador estava na linha de cima da roça, virado para grama; alvo inválido sem retorno | `04_enxada_sem_retorno_carreira1.png` | **P1** |
| (carreira 2) 21:37:48 | Primeira enxada válida ≈50 s após a tela de criação | Animação da enxada; canteiro escuro surge em ≈1 s (Wang) | — | `05_golpe_de_enxada.png` | ok |
| 21:38:55 / 21:39:18 | Plantio de nabo (sementes 12→11) e rega | Dica “Solo já úmido” ao regar de novo | Dica aparece longe do jogador (F-N8) | `06_plantio.png`, `07_rega_e_dica.png` | P2 |
| ≈21:40 | Andar até o galinheiro, Espaço | “Galinheiro vazio” / “Cocho vazio” | Coerente com o estado (sem galinhas ainda); sem pista de **como** obter galinhas | `08_galinheiro_vazio.png` | P2 |
| ≈21:40 | Voltar à casa | Preso à esquerda do arbusto de frutas ao lado da porta; recuperável com s,a,w. 2/2 carreiras | Parece colisão injusta | `16_bolsao_arbusto_porta.png` | P2 |
| ≈21:41 | Porta, Espaço | 280 moedas (+30), diálogo “A Volta da Lua” (2 páginas), objetivo “Semear 1/3” | Recompensa imediata boa | `09_interior_casa.png` | ok |
| ≈21:41 | Cama, dormir | “Primavera 2 – Chuva – salvo”, “Nova correspondência no Diário”; sem animação de deitar | Falta “peso” ao sono | `10_dia2_amanhecer.png`, `11_dia2_chuva_broto.png` | P2 |
| recarga | Fechar o jogo e reabrir com o mesmo HOME | Título com Continuar/Novo jogo; **segundo** clique restaurou Primavera 2 06:10, 280 moedas, 11 sementes, regador, posição interna | Mesmo “primeiro clique ignorado” (F-N3) | `12_recarga_save.png` | P2 |

Tempos até a primeira ação produtiva: **≈50 s** (carreira 2, só cliques de diálogo no meio); primeira rega ≈ 1 min 30 s; primeiro NPC visto (Teo na cena de chegada e andando na lagoa) ≈ 1 min; **primeira viagem/volta**: NÃO EXECUTADO (a vila não foi visitada); primeira recompensa 280 moedas ≈ 4 min; primeiro save automático ao dormir, primeira recarga bem-sucedida: confirmados. Intervenções do agente: 0 teleportes, 0 comandos; 3 recuperações do arbusto; softlock: 0; travamento/crash: 0 (log do Godot sem erro de script nas sessões; FPS e memória: não medidos).

## 4. Perspectiva B · veterano (primeira semana)

Carreira `vet` (Vida livre, pulando a introdução com “Pular”): HUD em ≈9 s (Seg 06:10). Em ≈40 s: três canteiros lavrados, plantados e regados pelos slots da hotbar com o mouse (sementes 12→9). Em seguida reconferi F-N1 (mensagem nova “Só a terra marrom da roça pode ser lavrada” na grama, **corrigido e visto na janela real**: `13_veterano_dica_nova_enxada.png`), `14_veterano_tres_canteiros.png`, margem da lagoa (corredor sem saída entre juncos e cerca, F-N6, `15_...`), o mesmo bolsão do arbusto, casa (300 moedas, objetivo “Bom dia, galinhas 0/1”) e dormir → Primavera 2 Chuva (mesmo clima da carreira 1: **repetição de chuva no dia 2, hipótese de pouca variação**).

**Semana completa de 7 dias: NÃO EXECUTADO** (só uma noite). Bloqueio: tempo/latência do agente, e a regra de não usar atalhos. Conversa com Teo, visita à mercearia, galinhas vivas, pesca e venda: NÃO EXECUTADO.

## 5. Perspectiva C · comprador potencial (inferência do agente, sem dados de compra)

Cinco razões para experimentar (evidência nas capturas): (1) casa e galinheiro dentro do mesmo traço escuro de telhas, chaminé e mansarda; (2) luz de entardecer e chuva no dia 2; (3) lagoa com peixes/juncos e vida na cena; (4) história de ilha (“A Volta da Lua”, barco, Diário) dá porquê; (5) plantio em ≈1 min com resposta visual. Cinco razões para esperar: (1) 3 min de introdução por clique; (2) objetivo inicial vago; (3) toque real e aparelho não verificados; (4) interiores esparsos e repetidos; (5) sem galinha ou NPC interativo observado no primeiro dia. **Intenção de compra: não medida, não inventada.**

## 6. Atritos (Top 10) e estado

| # | Atrito | Sev. | Estado |
|---|---|---|---|
| F-N1 | Enxada/semente/regador em alvo inválido não dá retorno nenhum | P1 | **Corrigido** (`main.gd` `_dica_solo`/`_agir`); teste de regressão em `flow_touch_tests.gd`; visto na janela real |
| F-N2 | Teclas 1–7 (numeradas na hotbar) não selecionam o slot | P2 | **Corrigido** (`slot_1..7` no InputMap); regressão em `flow_touch_tests.gd` com controle negativo; visto na janela real (3 → Sementes, 2 → Regador: `17_`, `18_`) |
| F-N3 | Primeiro clique em botão de menu ignorado | P2 | Aberto; hipótese de artefato do XTEST, validar em aparelho |
| F-N4 | Introdução padrão longa (5 diálogos + ~12 avanços) | P2 | Aberto; “Pular” existe, mas não é anunciado |
| F-N5 | Bolsão do arbusto ao lado da porta da casa (2/2 carreiras) | P2 | Aberto; mudar o layout dispara a cadeia de hashes (`planta_88`, `check_mundo_mm24`); precisa decisão |
| F-N6 | Corredor sem saída na margem da lagoa | P2 | Aberto |
| F-N7 | Objetivo inicial “A curva no mapa 0/1” não diz o que fazer | P2 | Aberto |
| F-N8 | Dicas de ação longe do jogador | P2 | Aberto |
| F-N10 | Interiores esparsos/repetidos (aviário, secagem; oficina/mercearia reutilizam mobília da casa_d) | P1 arte | Aberto; precisa arte PixelLab nova (ver §8) |
| F-N11 | Sem animação de deitar ao dormir | P2 | Aberto |
| F-N9 | Tap-to-walk e analógico por toque real | — | **NÃO EXECUTADO** (bloqueio: XTEST não gera `ScreenTouch`) |

## 7. Notas 0–5 (do agente, não de jogadores; só da build desktop)

Clareza 3 · Coerência de arte 4 (casa+galinheiro; interiores 2,5) · Movimento/animação 3,5 · Acolhimento 3 · Curiosidade 3,5 · Ritmo 3 (abertura lenta) · Relações 2 (não testadas) · Profundidade 2,5 (só 1 dia) · Vontade de continuar 3,5.

**Cinco oportunidades de encanto (propostas, não implementadas):** animação de deitar e de acordar; partículas de terra na enxada; fanfarra do primeiro broto/colheita; Teo cumprimentando junto à lagoa; chegada das primeiras galinhas como evento.

**Direção (primeira impressão para quem assiste):** a imagem de abertura (casa_d + galinheiro + lagoa + luz) comunica “fazenda de ilha acolhedora” em segundos; a identidade vem da lagoa/vida selvagem e do barco, ainda pouco visível em campo. Motivos para voltar observados: broto/chuva no dia 2, Diário com correspondência nova, objetivos em cadeia.

## 8. Evidências e regressões guardadas

- Imagens com HUD e vídeos curtos com entradas reais em `Obsidian/producao/qa_jogador/` (`01`–`18`, `novato_carreira1_entrada_real.mp4`, `veterano_dia1_entrada_real.mp4`, `atalhos_numericos_e_movimento_interior_real.mp4`). Em 2026-12-15, no movimento dentro da casa (zoom de jogo): protagonista de chapéu andando, sem deslizar. **Movimento ao ar livre junto da casa_d e do galinheiro** aparece nos dois outros vídeos; a rodada final de movimento externo não foi gravada.
- Roteiro e harness: `tools/playtest/jogar.sh`.
- Regressões automáticas: `flow_touch_tests.gd` (F-N1 e F-N2) e `galinheiro_acesso_p1.gd` (acesso/entrada/saída do galinheiro) no CI.
- Ainda abertos para a mesma tarefa: arte PixelLab dos interiores repetidos e demais fachadas no traço da casa_d; teste em aparelho físico; semana do veterano; conversa com NPC e galinhas.
