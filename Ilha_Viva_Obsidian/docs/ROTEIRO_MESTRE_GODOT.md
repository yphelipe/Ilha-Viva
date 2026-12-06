# Roteiro mestre | Ilha Viva em Godot

> **Leitura vigente: PF-41, 06/12/2026.** **TESTADO_LOCALMENTE_CI_PENDENTE**, fonte `cac4bfb8da1f9d3878f1853468c29ac15a443d64`, Godot 4.6.3, M18-PF41. Estado e provas em [[checkpoints/CP-2026-12-06-PF41]].

## Execução vigente PF-41

Retomar pelo snapshot PF41 e pelos relatórios de `qa/m18/pf41/`. Código de circulação, apresentação dos moradores, conversas, migração e composição de copas publicado. A cena dirigida chegou ao destino após salvar e carregar; as varreduras físicas cobrem os trajetos declarados, sem aprovação do grafo global.

Concluir o diagnóstico e o build nativo, conferir as fontes efetivamente usadas após regenerar os pisos e inspecionar as imagens. A recuperação dos quatro pisos originais a partir de `.import/.ctex` é restrita, valida RGBA e não gera arte nova.

CI da fonte publicada em execução: [nativo](https://github.com/yphelipe/Ilha-Viva/actions/runs/47685396738) e [diagnóstico gráfico](https://github.com/yphelipe/Ilha-Viva/actions/runs/47685396666). A conferência de capturas, projeto e APK PF41 ainda está pendente.

Manter abertas as 15 arestas globais com sólidos fora do corpus, PF40.A1 (assinatura e atualização preservando saves), PF39.L1/L2, marcha do cardeal, revisão humana/IV-21 e teste físico no S23. Zero gasto PixelLab; preservar Campo 20, escala, saves, artes aprovadas e a branch original do Claude.

> **Leitura histórica: PF-40, 06/12/2026.** Continuar `claude/chatgpt-m18-continuidade`, fonte `c8a4e2fa`, Godot 4.6.3, M18-PF40. Estado **VALIDADO_TECNICAMENTE_COM_PENDENCIAS** em [[checkpoints/CP-2026-12-06-PF40]].

## Execução vigente PF-40 e próximo gate

PF39.V1/V2 estão implementadas e testadas localmente. A fonte acrescenta reconciliação de runtime dos moradores na carga/início/novo jogo e reprovação de evidência vazia, inválida ou não persistida no QA de fachadas. Schema de save, limiares de oclusão e contratos temporais da PF39 foram preservados. Usar os [comandos e logs PF40](../../qa/m18/pf40/README.md), sem reapresentar passes históricos como execução da fonte atual.

<!-- PF40_CI_FECHADO -->
**PF40 validada tecnicamente com pendências.** CI nativo [47680466493](https://github.com/yphelipe/Ilha-Viva/actions/runs/47680466493) e diagnóstico [47680466540](https://github.com/yphelipe/Ilha-Viva/actions/runs/47680466540) concluídos para `c8a4e2fa`. Projeto, APK ARM64, hashes, fontes e paisagem `userLandscape` (11) conferidos; 43 logs distribuídos sem erros, 62 capturas reais catalogadas e fachadas com 309 pontos/zero defeitos. Evidências e limites no snapshot PF40 e em `qa/m18/pf40/ci-final/`. O certificado debug difere do PF39: atualização sobre a instalação anterior e preservação de dados no aparelho não foram validadas. Próxima frente: percurso dos moradores e copas sobrepostas; PF39.L1/L2, arte/IV-21, marcha do cardeal e S23 permanecem abertos.

Após esse fechamento, executar percurso completo dos moradores e localizar a queixa sob várias copas. Manter paridade coletiva/predação e desempenho com população ampliada como provas próprias, seguidas do aparelho físico. Nenhuma aprovação artística ou IV-21 foi produzida pelos testes locais.

> **Leitura histórica: PF-39, 06/12/2026.** Continuar `claude/chatgpt-m18-continuidade`, fonte `5eb1aa10b9c754f100b9fd070be6a03b3e9f4467`, base `23f6ac57`, Godot 4.6.3, M18-PF39. Estado **VALIDADO_TECNICAMENTE_COM_PENDENCIAS** em [[checkpoints/CP-2026-12-06-PF39]].

## Execução histórica PF-39 e gate registrado

O relógio autônomo passa por `world_time.gd`; animais, apresentação dos moradores e visitantes usam subpassos em minutos, preservando frações. Movimento varre o corpo por subpasso, passada acompanha distância e alimentação debita tempo/estoque reais. O modelo dos moradores usa ticks de dois minutos com resto; meia-noite foi exercitada. PF-38.L1 corrigida nos casos testados.

Provas: animais 47/0, negativo 47/22, NPC/visitante 43/0, cena 30/0 e preparo do primeiro dia 23/0. Regressões próprias PF39: manejo 31/0, modal 90/0, sono 5/0, smoke `M04_SMOKE_OK` e marcha `M05_GAIT_OK`, com esta última registrada no stdout local e no log independente do CI final. Baselines, comandos, hashes e correções das fixtures estão no índice QA do snapshot.

<!-- PF39_CI_FECHADO -->
CI nativo [47613971682](https://github.com/yphelipe/Ilha-Viva/actions/runs/47613971682) e diagnóstico gráfico [47613971666](https://github.com/yphelipe/Ilha-Viva/actions/runs/47613971666) **aprovados para `5eb1aa10`**. APK ARM64, projeto editável, hashes, manifesto `userLandscape` (11) e capturas finais foram conferidos. Cena temporal **33/0 por largura**, com três imagens em 640×360 e três em 780×360; manejo PF38 **37/0 por largura**. O [APK PF39](https://github.com/yphelipe/Ilha-Viva/releases/tag/godot-m05-5eb1aa10) é a entrega técnica vigente. Evidências, escopos e limites estão no snapshot PF39 e em `qa/m18/pf39/ci-final/`.

**Próxima implementação:** PF39.V1/V2, rótulo do botão na fixture de captura e truncamento visual do relógio na fronteira do minuto; depois, percurso completo dos moradores e oclusão. **PF39.L1** mantém aberta a paridade coletiva nas fronteiras de dia/atividade e predação observada/LOD. **PF39.L2** recebeu uma amostra da cena normal com 11 animais e três moradores: 19,565 ms/quadro em média, durante 120 quadros headless em 60×; população ampliada, renderização e S23 continuam pendentes. Arte humana e IV-21 permanecem **Não verificado**. Zero gasto PixelLab; preservar Campo 20, saves, escala, artes e a branch original do Claude.

> **Leitura histórica: PF-38, 06/12/2026.** Continuar `claude/chatgpt-m18-continuidade`, fonte `23f6ac57`, Godot 4.6.3, M18-PF38. Ler [[checkpoints/CP-2026-12-06-PF38]] antes dos marcos históricos abaixo.

## Execução histórica PF-38 e gate registrado

O manejo integra cocho externo, porta física, abrigo, rotas observadas e LOD com orçamento de minutos; refeições e save usam os recursos reais. O HUD PF-37.V5 foi corrigido. Testes locais de manejo, rota, HUD, primeiro dia e ciclos prolongados estão registrados com seus contrastes e limites no snapshot, sem nova arte ou expansão de produção.

<!-- PF38_CI_FECHADO -->
CI nativo [47610398565](https://github.com/yphelipe/Ilha-Viva/actions/runs/47610398565) **aprovado para `23f6ac57`** em 06/12/2026 às 02h16, horário de Brasília. APK ARM64, projeto editável, hashes e manifesto exportado em `userLandscape` (11) foram conferidos. O manejo renderizado passou com 37/0 e seis capturas em cada largura, 640×360 e 780×360. O fechamento e os limites dos logs estão em [[checkpoints/CP-2026-12-06-PF38]]. O diagnóstico da fonte `a6fc4406` e a primeira falha da comparação temporal permanecem preservados no histórico.

A prioridade de implementação seguinte é **PF-38.L1**, contrato de relógio, movimento e animação em 1× versus 10×/60×. Preservar Campo 20 e o trabalho original do Claude. O roteiro dirige herói/câmera e não substitui playtest livre; a comparação completa de predação observada/LOD, arte, oclusão e S23 permanece aberta. IV-21 continua **Não verificado**, sem promoção por quantidade de testes.

## Histórico preservado até PF-37

> **Leitura histórica: PF-37, 05/12/2026.** Estado da execução, evidências e próxima ação em [[checkpoints/CP-2026-12-05-PF37]]. As anotações de estado anteriores abaixo são históricas; não reiniciar o projeto a partir delas.

**Vigência CP-37 | Godot M05 implementado; CI do M04 verde (run 46661034918).** Godot 4.6.3 é a engine principal; Campo 20 é oráculo imutável. M05: marcha sem deslizamento (rig procedural com IK, fase por distância, vistas E/W/S/N, 6 espécies), ecologia sustentável (biomassa zero em ~701 dias explicada e corrigida; fenologia, decomposição, mastro, frutos, sementes, regeneração, capacidade de suporte, fronteiras ecológicas separadas de manejo), 65 sprites procedurais de cenário, lanternas e sombras. Relatório [[GODOT_M05_RELATORIO]]. Arte e cardeal sem revisão humana; Android físico pendente.
**Vigência CP-36 | Godot M04 implementado e validado localmente.** Godot 4.6.3 é a engine principal; Campo 20 é oráculo imutável de regressão. M04: relógio global, calendário, estações, dia/noite, clima determinístico, solo/flora/horta/inventário com paridade exata ao Campo 20, água no tick diário, fauna ligada aos estoques, saves versionados, correção medida da piscada. Relatório [[GODOT_M04_RELATORIO]]. CI/push bloqueados nesta sessão (403); testes, capturas, vídeo e APK gerados localmente com `tools/m04_local_pipeline.sh`. Android físico e avaliação visual pendentes. Vale do Amieiro, Apalaches fictícios. Não reiniciar o projeto.

## Evidências verificadas
M03: código 06f76e59cfb76450aa6a3dd5a28c272e3a5486da; Actions 46563471519 e regressão HTML 46563471368 aprovados. 135 PNGs originais, 127 texturas de protagonista, 319 camadas, 7 espécies/67 quadros, 10 animais em movimento, 1870 desenhos sem quadro faltante no smoke, 4 interiores. Água doce: 730 dias, 385 comparações JS/GDScript, erro máximo 7,28e-12. Oito capturas reais Linux/Xvfb, APK debug ARM64 29480369 bytes assinado e ZIP editável. Android físico e avaliação visual ainda pendentes. Release https://github.com/yphelipe/Ilha-Viva/releases/tag/godot-m03-06f76e59 .

## Backlog de produção e paridade
N = nativo testado no escopo indicado; P = parcial; H = existe no HTML, falta portar; F = falta criar. Os testes não substituem aprovação artística.
| Frente | Estado | Entrega restante |
|---|---|---|
| Engine e CI | N | Testar APK no S23, FPS, memória, bateria, assinatura de desenvolvimento persistente segura |
| Protagonista | P | Polir caminhada/corrida, ferramentas, sono, nado e transições da água, pivôs e colisões |
| Fauna visual | N/P | M05: rig procedural de 6 espécies com marcha sem deslizamento (testada), vistas E/W/S/N, sombras de contato, poses de comer/dormir/alerta/bote. Falta: cardeal, vistas S/N de comer e dormir, filhotes, beber, carcaça, aprovação humana e Android |
| Mapa | P | M05: vegetação em camadas por estação, margem do córrego, objetos, lanternas, sombras. Falta: TileMapLayer, chunks, navegação, biomas |
| Interiores | P | Casa, celeiro, galinheiro e depósito já acessíveis; polir móveis e interações, cama e armazenamento; demais edifícios |
| Tempo e clima | N | M04 feito: relógio, calendário, dia/noite, estações, chuva/neve, tick global. Falta: eventos extremos, previsão no HUD |
| Água doce | N/P | M04: no tick diário com clima real, balde para cisterna. Falta: acoplar escoamento terrestre ao córrego, lago, peixes e pesca |
| Solo, flora e microbiologia | N | M05: fenologia, decomposição de madeira e folhas, queda do dossel, mastro, frutos, sementes, regeneração, capacidade de suporte. Falta: calibração, raízes e pastagem manejada |
| Agricultura | N/P | M04: horta cercada, plantar/regar/colher/cobrir, cisterna, inventário. Falta: culturas e sementes adicionais, ferramentas, armazenamento |
| Fauna científica | N/P | M05: dietas específicas, resíduo de pasto, manejo separado de fronteiras ecológicas, sem compensação artificial, matriz de 11 cenários em até 6 anos. Falta: calibração, insetos e roedores, economia de ração |
| IA do mundo | P/F | Estados por espécie, percepção, memória, aprendizagem local limitada, autonomia sem jogador, LOD |
| Persistência | N/P | M04: save versionado com SHA-256, atômico, backup, validação e round-trip exato. Falta: importar save do Campo 20, slots |
| Arte | P | M05: 65 sprites procedurais de cenário e 392 quadros de rig; acervo Gemini ausente do repositório; nenhum crédito gasto. Falta: aprovação humana e interiores, NPCs, construções |
| Vila e NPCs | F | Moradores com horários, casas, profissões, relações, comércio e eventos |
| Economia e progressão | F | Inventário, fabricação, compras/vendas, construção, ferramentas, habilidades |
| História e pós-jogo | F | Arco principal original, escolhas, mundo persistente após final |
| Expansão regional | F | Ecorregiões fictícias dos EUA, conectividade, flora/fauna específicas, sem expandir antes de estabilizar piloto |
| Interface e áudio | P/F | HUD mobile, menus, acessibilidade, sons ambientes, efeitos e música original/licenciada |
| Lançamento | F | Regressão integrada, revisão de arte, Android físico, saves, desempenho, licença e release assinado |

## Ordem das missões (identificadores propostos)
1. M04 (feito localmente, CP-36): relógio global, clima, persistência, água no tick, solo/horta, fauna ligada a estoques, piscada medida. Publicar e rodar CI quando o acesso voltar.
2. M05 (feito, CP-37): locomoção sem deslizamento, ecologia sustentável, arte procedural, profundidade do mundo. Publicar e validar no S23.
3. M06: fisiologia e ciclos vitais de fauna, acoplamento aos estados comportamentais, cadeias alimentares e equilíbrio plurianual. Revisar extinção sem respawn mágico.
4. M07: polimento visual, mapa por regiões/chunks, colisões, interiores, ferramentas e lotes de sprites em paralelo desde M04. Revisar imagens reais e vídeos, não só contagem de testes.
5. M08+: vila, NPCs, relações, comércio, economia, história, progressão, expansão por ecorregiões, QA e Android. Desdobrar em marcos menores conforme dependências sem perder profundidade.
Sequência de integração é proposta técnica, ajustável mediante decisão registrada. Manter progressão alta, várias frentes coerentes por marco e não prometer data de lançamento.

## Gate obrigatório de cada entrega
- Conferir HEAD e alterações concorrentes; preservar baseline Campo 20 e artes aprovadas.
- Atualizar GDD, ROADMAP, DECISOES quando houver decisão, DIARIO, QA_SPRITES, ESTADO_ATUAL e checkpoint; este roteiro recebe status e próximo passo. Skills/AGENTS atualizados quando necessário.
- Registrar commit, escopo, arquivos, decisões, fontes, limitações, testes reais e falhas. Distinguir nativo, legado e planejado. VERSION histórico Campo 20 preservado; GODOT_VERSION registra versão nativa validada.
- Executar regressão direcionada e CI integrada; publicar ZIP, APK de teste se aprovado e capturas do jogo real. Não afirmar teste físico sem evidência. Guardar links e hash quando disponível.
- Não usar WebView como migração. Offline, Android prioritário, pixel art autoral top-down oblíqua, continuidade de escala, vida autônoma e história concluível com pós-jogo.


## M06 | Substituição total por PixelLab (ordem P0→P4)
P0 protagonista/raposa/vaca concluídos e promovidos; galinha, galo, coelho, esquilo, cardeal aguardam lote 1. P1 casa/galinheiro/depósito/celeiro/interiores; P2 móveis, cercas, portões, ferramentas, cochos, ninhos; P3 terreno, vegetação, água, árvores, flores, caminhos; P4 novos biomas e animais. Estado detalhado: `SUBSTITUICAO_ARTE_PIXELLAB.md`. Aprovação do usuário necessária antes do lote 1 (≤400).


## M06 rodada 2
Ordem mantida (P0→P4). Antes de abrir o lote 1: o usuário aprova visualmente (ou rejeita) protagonista v2, raposa e vaca na cena real (`qa/m06/evidencias/`). Em seguida: galinha/galo/coelho/esquilo/cardeal com a receita validada, construções/interiores, mobiliário na régua, vegetação e terreno.


## M06 rodada 3
Aprovação visual das bases m/f → animação (≈7 gerações por corpo) → corpos extras → galinheiro/depósito/celeiro e mobília restante → animais P0 restantes → exteriores/terreno/vegetação. Nada disso abre o lote de 400 sem decisão do usuário.


## M06 rodada 4
Próximos: (1) decidir novas gerações para os clipes de ferramenta/sono/nado/pesca e para os quatro corpos extras; (2) exteriores e construções em PixelLab; (3) terreno e vegetação; (4) mecânicas de pesca, enxada e derrubada; (5) outros animais de criação. Lote de 400 segue fechado.

## M07 (CP-56)
Concluído nesta janela: personalização rural (conjuntos, tecidos, chapéus, 2 penteados), cutscenes + piloto, estados visuais de construção (provisórios), CI/pipeline com as novas etapas. Ordem seguinte: (1) autorização do lote A/B/C (`PROPOSTA_PROXIMO_LOTE_M07.md`), (2) moradores e comércio (`ARQUITETURA_COMUNIDADE_FAUNA_M07.md`), (3) processamento/conservação de alimentos e múltiplos canteiros sem arte nova, (4) gate de lançamento (S23, ZIP limpo, revisão visual). Painel: `PAINEL_PRODUCAO_E_CONCLUSAO.md` (49,45%).

## M08 (CP-57)
Concluído: ferramentas, paisagem, estados de construção, IA/moradores/diálogos, menu/áudio, conservação de alimentos, CI. Próxima ordem: (1) aprovação visual do usuário; (2) restante do lote 2 (cercas/portões/pastagem com nova técnica, margens, interiores); (3) arte e profissões dos moradores (lote E), eventos sazonais; (4) sono/pesca/nado/transporte, penteados femininos/barba, cinco animais; (5) trilha final, inventário e acessibilidade; (6) gate de lançamento (S23, revisão humana). Painel: 59,64%.

## M14 | Identidade visual, estações e experiência (CP-64)
Concluído: paleta por material e estação (tokens), flora sazonal com 10 espécies PixelLab, mapa ilustrado, controles e acessibilidade, oportunidades v2 (9 geradores), cenas pessoais de Tobias e Clara, pintinhos com a mãe, passos sazonais, vídeo e capturas em `qa/m14/`. Próximos: pastagens e margens com arte (paisagem 11), tipografia própria, mais cenas opcionais, teste físico no S23 e avaliação humana de arte.

## M17 | Reconstrução territorial e excelência (CP-67)
Concluído nesta rodada: boot em etapas com tela de progresso e água preguiçosa (P0 do S23, medido só em Linux), pipeline de reimplantação e CI (incl. arte em `build/` ignorada pelo git), registro canônico de portas/colisores com `door_checks`, ponte/placas/macieira PixelLab, solo sem retângulos, previsão do tempo e conselhos (IV-19, `previsao_tests`), matriz IV, auditoria, inventário e orçamento conciliado, vídeo da travessia.
Próximos (ordem): (1) validar o boot no S23 (logcat e `boot_log.txt`); (2) portas/portões animados e chuva → lama/poças; (3) interiores navegáveis do povoado e histerese de portal; (4) efeitos de água pelo fluxo tangente + `agua_prof`; (5) elevação do acabamento de construções, personagens e animais dentro do orçamento autorizado (reserva 300 intocável); (6) autonomia regional completa e vídeo antes/depois do IV-19; (7) auditoria IV-05 de recortes legados; (8) separar o harness de captura de `vale.gd`.


## M18 | Reconstrução visual e excelência artística (CP-68 CONSOLIDADO COM PENDÊNCIAS)
Partiu do CP-67 (2f61fb8). Feito: oclusão/fatias Y-sort + fade + varredura CI; interiores com paredes de corte PixelLab; corredores porta→trilha; margens do rio PixelLab; costuras de piso e várzea sem placa chapada. Aberto: depósito/celeiro, entulho/cercas, ponte (teste de travessia), árvores/flores, padronização global, produção PixelLab intensiva, HUD, autonomia regional/IV-19, vídeos e inventário M18, APK/CI final. Ver checkpoint.

Lote 3 (41a62f4→): CI corrigido (smoke_m04), HUD em bloco único, fade de porta, recolor do personagem sem ruído (IV-20), família de arbustos PixelLab + banco, vídeo real de portas/interiores (presos=0), inventário e orçamento M18. Pendências: refino de personagens/animais por PixelLab, clima/iluminação/estações, folha de porta animada, redesenho de inventário/menus/controles Android, mundo vivo (feira, autonomia regional, consequências ambientais), S23 e aprovação humana. Ver CHECKPOINT_CONTINUIDADE.md (CP-68 itens 12–17).

## M18 | PF-36, compras e entregas, 05/12/2026

Fonte tecnicamente validada `93baa61f`, após gameplay inicial `fe0e41b` e artefatos anteriores `7b6005b`. Pedidos 98/0, UI 42/0, áudio 9/0, M04 e fluxo sem erros de limpeza; integrado `47589050259` e diagnóstico `47589050280` aprovados. APK/projeto e hashes conferidos, dez capturas finais com V1/V2 confirmadas. A reprovação intermediária de `54f16db` continua documentada, junto da causa e correção de encerramento. Evidências em [[checkpoints/CP-2026-12-05-PF36]].

Próximo passo: tratar PF-36.9/10 e examinar o primeiro dia completo em cena. Manter S23 e revisão humana como gates independentes. As missões antigas desta página são histórico, não ordem para repetir sistemas ou validações já concluídos.

## PF-37 | Marco M18 de continuidade, 05/12/2026

Retomar a fonte `3ff8d3c` e o snapshot [[checkpoints/CP-2026-12-05-PF37]]. O primeiro dia possui agora uma rota de modelos com recursos iniciais e uma rota de cena que atravessa a porta real, abastece o cocho, salva e recarrega. A segunda é dirigida: posiciona o herói e pausa a fauna. Os testes do modal usam física real e callbacks, inclusive cancelamento de obra durante o menu; o teste do sono reproduz dois toques na mesma animação.

O diagnóstico inicial passou tecnicamente, mas a inspeção revelou a legenda invertida da porta. A condição foi corrigida e os workflows passaram a exigir os dois rótulos corretos. Esse histórico permanece como evidência de que CI verde não substitui revisão visual. A próxima frente é o percurso espontâneo da galinha e a coerência entre observado e LOD, mantendo os demais gates do M18.

Integrado e diagnóstico da fonte final concluíram com sucesso, com APK e projeto verificados. PF-37.V5 permanece aberta: a segunda linha do painel de moedas encobre parte do cocho. Corrigir essa composição preexistente durante a continuidade PF-38; não repetir os gates PF-37 já encerrados sem risco concreto novo.
