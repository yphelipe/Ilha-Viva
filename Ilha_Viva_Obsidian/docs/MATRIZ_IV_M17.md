# Matriz de diretrizes IV | Ilha Viva

## Atualização PF-37 | 05/12/2026

Somente as frentes afetadas estão descritas aqui. [[checkpoints/CP-2026-12-05-PF37]] concentra as fontes, os positivos/negativos, CI, imagens e artefatos. Nenhuma nota, porcentagem, aprovação artística humana ou teste físico foi inferido.

| Diretriz | Evidência PF-37 | Estado técnico | Pendência |
|---|---|---|---|
| IV-11 vida rural | Orçamento inicial real, primeira entrega, cocho, venda/produção no modelo e save; 87/0 de modelos e cena dirigida final 23/0 local | Testado no escopo descrito | Rota espontânea da galinha, manejo sustentado e playtest sem roteiro |
| IV-12 experiência e IV-21 referência | Modal 90/0, ícone bovino distinto, sono 5/0, legendas da porta conferidas pelos estados | Correções técnicas; comparação qualitativa não verificada | Clareza, conforto, diversão e avaliação humana |
| IV-13 Android paisagem | 640/780 nos testes e 24 capturas finais do diagnóstico; APK ARM64, hash e manifesto `userLandscape` conferidos | Renderização Linux e configuração do APK separadas de aparelho | Toque, áudio, desempenho, instalação e uso no S23 |
| IV-14 engenharia | Provas negativas, save em disco, controle de sono, callbacks reais; integrado e diagnóstico de `3ff8d3c` concluídos com sucesso | Artefatos e 120 hashes de fonte conferidos; tentativas rastreadas separadamente | Preservar falhas intermediárias e limites das provas |
| IV-17 continuidade | Schema e saves válidos preservados; histórico aditivo e checkpoint | Testado/documentado | Save legado já inconsistente exige prova de recuperação, não inferência |
| IV-05/06/07/20 arte e escala | Reuso bovino de 51 px, nenhum PNG novo, zero crédito PixelLab | Sem alteração da arte nativa | Aprovação humana e pendências artísticas históricas |

As demais diretrizes mantêm seus estados anteriores. A PF-37 não encerra o M18 nem aprova a experiência por contagem de testes.

PF-37.V5 permanece aberta: “com sede” encobre parte da informação do cocho nas duas larguras. O layout já existia na base; a inspeção não aprova integralmente o HUD. Priorizar a correção junto do manejo PF-38.


## Histórico PF-36 | 05/12/2026

Esta seção registra somente as frentes afetadas nesta rodada. O snapshot [[checkpoints/CP-2026-12-05-PF36]] contém commits, testes, runs e limites. Nenhuma aprovação humana ou física foi concedida; os estados históricos abaixo permanecem nas versões indicadas.

| Diretriz | Evidência PF-36 | Estado técnico | Pendência |
|---|---|---|---|
| IV-11 vida rural | Reserva de compras, chegada no prazo, retirada parcial, cotação e vencimento de encomendas | Testado localmente e no CI, no modelo e na UI | Primeiro dia completo e playtest |
| IV-12 experiência e IV-21 referência Stardew | Informações/callbacks verificados; V1/V2 confirmadas nas dez capturas finais | Não verificado na avaliação qualitativa | V3/V4 abertas; primeiro dia completo, clareza, conforto e diversão exigem avaliação |
| IV-13 Android paisagem | Cinco capturas em 640×360 e cinco em 780×360 de `93baa61f`; manifesto do APK com `userLandscape` | Capturas Linux/Xvfb e orientação no APK conferidas | S23, toque real, áudio e desempenho físico |
| IV-14 engenharia | Pedidos 98/0, UI 42/0, áudio 9/0; negativos preservados; 52 guardas efetivas | Integrado `47589050259` e diagnóstico `47589050280` aprovados; APK/projeto e hashes conferidos | Preservar gates e provas; falha intermediária de `54f16db` documentada |
| IV-17 continuidade | Datas, caixas legadas, schema 3, checkpoint e documentos preservados | Testado e documentado | Conferir HEAD remoto antes de retomar |
| IV-05/06/07/20 arte, escala e personagens | Nenhum asset novo ou alterado, zero gasto PixelLab | N/A para alteração nesta rodada | Pendências visuais anteriores mantidas |

As demais diretrizes não tiveram alteração específica pela PF-36; esta rodada não promove nem encerra suas pendências. Não foi atribuída nota ou equivalência artística por testes automáticos.

## Histórico M17 | CP-67

Estados: não iniciado / em andamento / implementado / testado / aprovado. **Nenhum item está "aprovado"**: não houve revisão artística humana, playtest independente nem teste físico no Galaxy S23. "Testado" = teste automatizado local e/ou CI, não aprovação.

| IV | Estado | Evidência (código, teste, imagem) | Bloqueio / pendência |
|---|---|---|---|
| IV-01 mundo continental | em andamento | mundo 3072×1568 (2×2 regiões), `atlas_m17.json`, `qa/m17/` | só 4 regiões; expansão continental não iniciada |
| IV-02 geografia antes da implantação | testado | `tools/atlas_m17.py`, `atlas.gd`, `atlas_tests.gd` (M17_ATLAS_OK), camadas relevo/bacias/solos/habitats/circulação | modelo hidrológico simplificado (hipóteses no atlas) |
| IV-03 arquitetura funcional / acessos | em andamento | registro canônico de lote (`Layout.lot_foot/lot_door/lot_record`), remoção do `LOT_SETBACK` duplicado, `povoado_tests`, chegada física às 4 portas no smoke (`door_checks`, teste negativo de colisor), vídeo `--video-m17` | interiores do povoado: **fachada com serviço na porta declarada**, sem interior jogável; portal/histerese do cutaway não reescritos; galinheiro reimplantado (`reimplantacao_tests`) |
| IV-04 identidade regional | em andamento | solos PixelLab (4 tilesets) com overlay por região (`regioes_m17.py`) | composição de solos interina; sem revisão humana |
| IV-05 100% PixelLab | em andamento | ponte e 3 placas legadas **substituídas** (`pixellab_ponte_m17.py`, `paisagem_ground.py`), macieira trocada, `INVENTARIO_ARTE_M17.md` | auditoria completa de todos os recortes/fallbacks herdados não concluída; nada aprovado esteticamente |
| IV-06 régua/perspectiva | testado | `escala_tests`, `escala_ativos_tests`, ponte e placa geradas no canvas da régua | revisão visual humana |
| IV-07 refino de personagens/animais | não iniciado nesta rodada | — | sem gerações novas; rejeições anteriores (fauna) seguem pendentes |
| IV-08 água viva | testado (parcial) | `agua_viva.gd` em blocos, `agua_hero.gd` (deriva pela tangente do atlas), `agua_tests`, `qa/m17/agua_viva_blocos.png` | os efeitos visuais não seguem a tangente (só a deriva do herói); camada de profundidade do atlas não criada |
| IV-09 transição terra/água | testado | rampa de margem (smoothstep), histerese vau/nado, `agua_tests`; capturas `--agua` | vídeo novo de entrada/saída não regravado nesta rodada |
| IV-10 ecologia integrada | testado | `fauna_regional_tests` (conservação, determinismo, 5 anos), fauna por habitat do atlas nas regiões 2-4 | economia/água a jusante regionais não implementadas |
| IV-11 vida rural | em andamento | sistemas existentes preservados (`run_tests`, `--campaign --fluxo`) | sem mecânica nova nesta rodada além da previsão |
| IV-12 inspiração Stardew/Harvest Moon | em andamento | previsão + conselhos facultativos | avaliação humana |
| IV-13 Android paisagem | implementado | `orientation` paisagem, viewport 780, CI confere manifesto | **sem teste físico no S23** |
| IV-14 engenharia | em andamento | boot 18,9 s → 1,8 s (`agua_viva` em blocos), orçamento de boot no smoke (≤12 s), 42 suítes, correção de 3 causas de CI | `vale.gd` com 2,7 mil linhas (separar harness QA); CI do último commit a confirmar |
| IV-15 produção artística | em andamento | 13 gerações M17 (ver `ORCAMENTO_PIXELLAB_CONCILIADO_M17.md`) | acabamento de construções/personagens/animais não elevado |
| IV-16 licenças/transparência | não iniciado nesta rodada | — | checklist de procedência/IA |
| IV-17 continuidade | implementado | saves migrados (`reimplantacao.gd`, `layout_v`), nada recomeçado, adendos incorporados | — |
| IV-18 animação ambiental | em andamento | vento, chaminés, água viva, ambiente; chuva→lama/poças (M12) agora também no povoado e nas regiões 2–4 pela média regional da simulação (`solo_tests`, `qa/m17/chuva_povoado_seco_x_tempestade.png`, testado só em Linux); sem portas/portões animados | pendente: portas/portões animados, poças com ondulação de chuva |
| IV-19 previsão/conselhos/mundo autônomo | testado (parcial) | `previsao.gd` (hoje+3 dias, pura, incerteza determinística, cold_snap), conselhos ligados a `oportunidades.gd`, linha no HUD, ocultáveis (previsão e conselhos separados), `previsao_tests` (M17_PREVISAO_OK), `qa/m17/previsao_hud.png` | sem vento/geada/tempestade previsto (modelo não sustenta); sem boletim por rádio/diário; autonomia regional = fauna persistente, não economia/hidrologia; vídeo antes/depois não gravado |
