# PF-37: evidências locais

Referência atual: `3ff8d3c8e9f5c9dfe662cb63074be16295a1e719`, tree `33ef05076dd04cb949e1a24073e9f518b81021c2`, conferidas no checkout. As evidências anteriores permanecem associadas à fonte `1d9b87bdaaf7cd5a2bcdbedee1726f1c4ca133e9`, tree `251a8b19825286d77a17a631e06726868704ea36`. Godot **4.6.3**, ambiente Linux, execuções headless.

Os arquivos são cópias integrais dos logs locais. `resultado_local.json` registra origem, tamanho, SHA-256, comandos conhecidos, variantes e limites. Os ensaios ocorreram durante a preparação da rodada; a referência publicada reúne as correções, e não significa que todas as variantes foram executadas sobre a mesma árvore final.

| Evidência | Resultado | Interpretação |
|---|---:|---|
| `modal-ui-final.log` | 90/0 | Modal em 640/780, gesto, física, fade, obras, sono e restauração |
| `modal-ui-baseline.log` | 70/17 | Negativo com menu/touch de `c2834dc` e hook novo do Vale |
| `modal-ui-cancel-before.log` | 90/4 | Negativo do cancelamento antes da sincronização imediata |
| `modal-cancel-before.log` | 0,0416667 px | Reprodução medida do mesmo cancelamento; fonte preservada no probe |
| `pedidos-ui.log` | 42/0 | Regressão de controles e callbacks da loja/pedidos/encomendas |
| `animal-icons-positive.log` / `animal-icons-negative.log` | 17/0 e 17/4 | Mapeamento bovino e contraste com o agrupamento antigo |
| `sleep-positive.log` / `sleep-before.log` | 5/0 e 5/2 | Uma noite com o guard; duas noites no negativo anterior |
| `flow-headless.log` | `M08_FLUXO_OK` | Fluxo real, com confirmação pelo callback do botão do criador |
| `first-day-scene-headless.log` + `pf37_first_day_scene.json` | 21 aprovadas | Segunda manhã, 463 moedas, 1 galinha e ração 9 kg no estoque + 1 kg no cocho |
| `door-label-before.log` | 18/2, exit 23 | Negativo dos rótulos invertidos com a porta real |
| `door-label-after.log` + `door-after/pf37_first_day_scene.json` | 23/0, exit 0 | Rótulos coerentes, bloqueio fechado e travessia aberta |

A notação das suites é **verificações/falhas**. Os negativos preservam a prova de que os testes detectam as causas corrigidas. Suas asserções reprovadas não são uma contagem de bugs adicionais ou pendências do HEAD final. O baseline modal usa a suite anterior ao caso de cancelamento: eram 80 verificações no positivo, mas dez medições de geometria são puladas quando o backdrop não existe.

## Adendo: legenda da porta

A captura renderizada revelou uma condição invertida na composição do texto em `CampaignScene.actions_here`. O negativo local registrou **Fechar porta** quando fechada e **Abrir porta** quando aberta. O bloqueio físico da porta fechada passou; a reprovação foi dos dois rótulos, sem evidência de defeito na colisão. O harness encerrou com exit 23 após registrar essas duas falhas.

Na fonte `3ff8d3c`, a porta fechada oferece **Abrir porta**, a aberta oferece **Fechar porta**, e o roteiro passou 23 verificações, incluindo a travessia física após a abertura. A correção alterou a condição do texto, sem mudança de geometria. O JSON novo está em `door-after/`; o par anterior de 21 verificações continua intacto e associado a `1d9b87b`.

Ambas as reproduções deste adendo são headless, com `rendered=false` e zero imagens. O achado visual foi informado pela raiz; os logs aqui não substituem essa captura.

## Limites

A cena do primeiro dia tem `rendered=false`, `images=0`, `resources_granted=false` e `positions_scripted=true`. O marcador legado `M04_CAPTURE_OK` não transforma essa execução em evidência visual. O roteiro confirma bloqueio pela porta fechada, abertura contextual, passagem física, manejo e save/reload, mas não comprova o trajeto espontâneo da galinha até o cocho.

A suite de sono substitui a apresentação por uma fixture; o fluxo do criador emite o sinal do botão real. Nenhum desses registros equivale a toque físico, aprovação artística ou teste no S23. O comando completo do negativo de sono não foi recuperado e permanece explicitamente desconhecido no manifesto.

Os runs **47593851194** (integrado) e **47593851325** (diagnóstico) estavam em andamento quando este pacote foi solicitado. Não há resultado ou aprovação desses CIs neste diretório.
