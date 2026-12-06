# Evidências PF39: relógio, movimento e alimentação

Testes locais em **Godot 4.6.3**, Linux headless, física fixa de 60 Hz. As contagens abaixo são asserções dos respectivos testes, não números de defeitos independentes. O snapshot de continuidade é [CP-2026-12-06-PF39](../../../Ilha_Viva_Obsidian/docs/checkpoints/CP-2026-12-06-PF39.md).

| Frente | Resultado local | Prova e escopo |
|---|---:|---|
| Baseline animal, produção `23f6ac57` | 10 verificações, 4 falhas | [Log](baseline/run.log), [resultado](baseline/result.json) e [fixture original](baseline/fixture.gd). Uma galinha percorreu 43,221848 / 4,289040 / 0,684151 px na mesma janela de seis minutos em 1× / 10× / 60×. |
| Matriz animal final | **47/0**, exit 0 | [Log](models/world_time.log) e [resultado](models/world_time.json). Três espécies, distância e passada, pausa, troca de ritmo, parede fechada e passagem aberta com física real. Corredores e destinos são fixtures explícitas. |
| Negativo sem multiplicador | **47/22**, exit 1 | [Log](models/negative_clock.log) e [resultado](models/negative_clock.json). `--negative-no-clock` mantém o adaptador em 1×; a mesma matriz reprova. Não altera a produção. |
| NPCs e visitantes | **43/0** | [Log final](npc/final.log). Modelo de rotina, apresentação, trabalho, visita, pausa, troca de ritmo e virada de dia. O [baseline 29/25](npc/baseline.log) usava a versão inicial do teste, de escopo menor; não são contagens diretamente comparáveis. |
| Cena real de manejo | **30/0**, exit 0 | [Log](scene/run.log) e [relatório](scene/pf39_world_time_scene.json). Primeiro dia real [23/0](scene/first_day_setup.json), seguido de três recargas do mesmo estado. Galinha comprada e destino espontâneo; herói/câmera dirigidos e demais espécies pausadas. |
| Smoke integrado local | **M04_SMOKE_OK**, exit 0 | [Log](regressions/smoke.log) e [comando/metadata](regressions/smoke.json). 8 salas, 14 animais, 4 em movimento, 8.512 frames e nenhum clipe curto no ensaio. |
| Regressão de manejo PF38 na produção PF39 | **31/0**, exit 0 | [Log](regressions/continuity/husbandry.log), [relatório](regressions/continuity/pf38_husbandry_scene.json) e [execução](regressions/continuity/husbandry-execution.json). Quatro fases observadas, sete rotas LOD varridas, alimentação, abrigo, sono e save; zero imagens headless. |
| Regressão de modal e sono | **90/0** e **5/0**, exits 0 | [Modal](regressions/continuity/modal.log), [sono](regressions/continuity/sleep.log) e [resumo com comandos/hashes](regressions/continuity/regression-summary.json). Executados nesta revisão, não reaproveitados da PF38. |
| Sintaxe dos workflows | Validação estática aprovada | [Registro](workflows/static_validation.json). YAML, Bash e Python incorporados analisados; 13 e 10 gates históricos preservados. Não executa o workflow, exportação ou CI remoto. |
| Marcha PixelLab | M05_GAIT_OK, zero falhas, relatado no stdout | O agente executor registrou exit 0 na ferramenta, mas não salvou log independente dessa chamada local. O CI final preservou seu próprio `gait.log` no [pacote nativo](ci-final/README.md). O waiver histórico do cardeal permanece. |

## Igualdade na cena

A mesma galinha percorreu **44,051034 px** e consumiu **0,001976666667 kg C** e **0,000125502646 kg N** em cada ritmo. Corpo e relógio consumiram dezesseis minutos; posição final, saldo de 463 moedas e 9 kg de ração no inventário foram preservados. O consumo confere com o débito do cocho e não recebe o multiplicador duas vezes. O save após 60× foi serializado e recuperado integralmente.

Na última execução, o trecho a 60× usou sessenta subpassos por quadro e levou 38,420 ms em dezesseis quadros, média de 2,401 ms/quadro. É custo **headless, uma ave ativa**, sem renderização e sem prova de desempenho Android.

## Diagnóstico gráfico e cena ativa

O [diagnóstico gráfico](diagnostico/README.md) da fonte `5eb1aa10` concluiu com sucesso no [run 47613971666](https://github.com/yphelipe/Ilha-Viva/actions/runs/47613971666). O pacote preserva os 17 logs distribuídos, relatórios de cena, verificação de 130 fontes e catálogo de 42 PNG. A cena temporal passou com **33/0 e três imagens em cada largura**, 640×360 e 780×360; o manejo PF38 permaneceu em **37/0 por largura**. Os seis quadros temporais foram abertos individualmente. O diagnóstico usa recursos do APK PF38 e não substitui a importação/exportação nativa da nova fonte.

As imagens mantêm duas limitações documentadas: a fixture não atualiza o rótulo do botão, que continua mostrando 1× nos três ritmos, e o truncamento do valor `375,999999999985` mostra 06:15 em 1×, contra 06:16 nos demais casos. Os JSONs e logs comprovam os multiplicadores e a janela de dezesseis minutos dentro da tolerância. Os PNGs são originais; as observações correspondem a **PF39.V1/V2** no checkpoint.

A [sonda do laço normal](runtime-probe/README.md) executou **120 quadros em 60×**, com 11 animais iniciais e três moradores ativos, sem aves compradas ou visitantes. Durante a amostra, o relógio normal avançou de 18:59 a 20:59, sem avanço manual da simulação; o horário inicial foi dirigido. Resultado válido, zero falhas, maior resíduo C/N absoluto final de **8,93e-12**. Intervalos de host: média **19,565 ms**, p95 **26,890 ms**, máximo **32,663 ms**. A medição inclui a coleta e usa passo fixo em Linux headless; não mede FPS gráfico, população ampliada ou desempenho no S23. **PF39.L1/L2 permanecem abertas.**

## Reproduzir

Executar da raiz do repositório com o binário Godot 4.6.3. Usar `XDG_DATA_HOME` exclusivo para cada comando para preservar saves pessoais. Os comandos históricos exatos, inclusive caminhos temporários, estão em [execution.json](execution.json) e [smoke.json](regressions/smoke.json). Esses caminhos são registros do ambiente original; os logs e relatórios persistentes estão nas pastas relativas acima.

```bash
"$PF39_GODOT" --headless --audio-driver Dummy --path godot --fixed-fps 60 -s res://scripts/tests/world_time_tests.gd
"$PF39_GODOT" --headless --audio-driver Dummy --path godot --fixed-fps 60 -s res://scripts/tests/world_time_tests.gd -- --negative-no-clock
"$PF39_GODOT" --headless --audio-driver Dummy --path godot --fixed-fps 60 -s res://scripts/tests/npc_time_tests.gd
"$PF39_GODOT" --headless --audio-driver Dummy --path godot --fixed-fps 60 -- --campaign --tempo-mundo --qa-no-images --capture-dir="$PF39_OUTPUT"
```

O negativo deve sair com código 1. Para repetir o baseline animal, usar a fonte `23f6ac57` em checkout separado e sua fixture preservada; o arquivo original `animal.gd` é recuperável pelo Git e não foi duplicado aqui. Para capturas, remover `--headless`/`--qa-no-images` e usar o ambiente gráfico do CI. São esperados `pf39_tempo_1x.png`, `pf39_tempo_10x.png` e `pf39_tempo_60x.png`.

## Rastreamento e correções das fixtures

[execution.json](execution.json) registra SHA-256 das fontes antes/depois dos três comandos finais de animal, negativo e cena, sem alterações durante cada execução. O [manifesto](manifest.json) distingue esses hashes das fontes observadas no empacotamento e registra eventuais mudanças posteriores. Os logs NPC confirmam seus marcadores; não foi criado retrospectivamente um hash de execução ausente.

Preservados os diagnósticos das próprias fixtures: [limiar de distância](fixture_diagnostics/threshold.log), [contato da parede](fixture_diagnostics/contact_query.log) e [metadados do relógio](fixture_diagnostics/clock_metadata.log). O mínimo inicial de 80 px não correspondia ao forrageio de 7,21 px/min; foi corrigido antes do baseline oficial. A sonda de recuperação com deslocamento zero reportava tangência numérica de 0,00087 px; o critério passou a medir a parede analítica, exigindo profundidade abaixo de 0,01 px. A pausa compara estado do corpo, excluindo os metadados do multiplicador deliberadamente alterado.

<!-- PF39_CI_FECHADO -->
**CI integrado e APK PF39 conferidos para `5eb1aa10`.** [Fechamento nativo](ci-final/README.md), com importação, regressões, projeto, APK, hashes, fontes, manifesto e capturas. O diagnóstico gráfico está conferido acima. Nenhum teste equivale a aprovação artística, playtest livre ou teste no S23. A comparação entre ritmos isola uma ave; a sonda da cena ativa não compara 1×/10×/60× nem fecha a paridade de predação observada/LOD. Demais pendências históricas permanecem fora deste aceite.
