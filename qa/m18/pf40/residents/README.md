# PF40: retomada dos moradores ao carregar

## Falha reproduzida

O callback real `Vale._load()` substituía `sim.state`, mas mantinha o relógio
`npc_acc` e a apresentação dos moradores da sessão anterior. Um save adiantado
era tratado como tempo ainda não simulado. Um save anterior corrigia o relógio
somente no próximo passo, enquanto os nós ainda exibiam posição, visibilidade,
fase e quadro antigos.

A fixture gravou e carregou pelo SaveStore real, com envelope e validação
normais. No caso do dia 65 às 09:00:30, o relógio antigo estava no dia 64 às
08:00. O primeiro passo reaplicava 1.500 minutos sobre o estado já salvo.
A energia de Helena, salva em 0,65, terminava em 0,9024 após a retomada de dois
minutos. Corrigida, termina em 0,6484, exatamente como dois minutos novos.

`baseline.log`, `baseline.json` e `baseline-source-sha256.json` preservam a
execução anterior à alteração dos blocos de moradores. Os quatro blocos
relevantes também estão em `baseline-resident-code.txt`. Essa execução fez
61 verificações e detectou 20 falhas, com saída 1. A fixture usa o grafo e o
layout de interiores reais, mas substitui somente o desenho de mundo e a
seleção de texturas por registros observáveis. As posições dos casos isolados
são preparadas explicitamente; a cena completa abaixo tem rotinas autônomas.

## Correção

`Vale._restore_resident_runtime()` passa a ser a fronteira comum de carga,
novo jogo e criação dos nós. O relógio de moradores começa no instante
efetivamente carregado. `Npc.snap(true)` usa a posição visual correspondente ao
estado, inclusive a estação interna de trabalho, restaura visibilidade e quadro
inicial e reinicia os integradores de apresentação. Uma rota conserva o modelo
e ganha o quadro de caminhada orientado ao próximo ponto.

O `snap()` sem argumento continua com seu comportamento anterior para as
cinemáticas e os roteiros existentes. O schema de save permanece 3. O teste
também carrega um estado antigo sem o bloco `moradores`, inicializando-o pelas
definições atuais. Uma tentativa de carga sem arquivo preserva estado, relógio
e apresentação atuais.

Os restos fracionários anteriores continuam sendo runtime, conforme PF39.
Eles não existem no arquivo atual, portanto não são reconstruídos nem
acrescentados como tempo anterior. Depois da carga, 1,5 minuto novo permanece
pendente e o passo de 2 minutos avança a rotina exatamente uma vez.

## Verificação local em Godot 4.6.3

| Execução | Verificações | Falhas | Saída |
| --- | ---: | ---: | ---: |
| Baseline antes da correção | 61 | 20 | 1 |
| Carga corrigida | 61 | 0 | 0 |
| Controle negativo de runtime antigo | 61 | 18 | 1 |
| Regressão temporal PF39 de NPCs/visitantes | 43 | 0 | 0 |
| Cena completa headless | 56 | 0 | 0 |
| Controle negativo da cena completa | 56 | 19 | 23 |

Nos dois controles negativos, a carga real ocorre primeiro; a fixture repõe
somente o runtime anterior. O mesmo conjunto de verificações então rejeita a
posição/atividade antigas e a reexecução de minutos. Os controles não alteram
o código de produção e não apresentaram erro de parser ou execução GDScript.

Na cena completa, salvar e carregar emitem `pressed` dos botões reais da aba
Status. O mundo avança pelo modelo normal e pelos passos reais dos moradores.
Não há posição, atividade ou rota imposta para os NPCs. A câmera e o herói são
posicionados para a inspeção, a fauna é pausada e o tempo é dirigido em passos
de dois minutos.

A rota usada surgiu no dia 101 às 08:02: Clara ia trabalhar, com 35 pontos
restantes. As cargas verificadas foram:

| Caso | Relógio anterior, em minutos absolutos | Instante do save |
| --- | ---: | ---: |
| Trabalho, voltando no tempo | 144562 | 144542 |
| Rota, voltando no tempo | 145934 | 145922 |
| Novo jogo seguido de carga futura | 144390 | 145922 |

Todos os casos preservaram byte a byte o modelo completo imediatamente após
carregar, alinharam o relógio e retomaram apenas dois minutos novos. O teste
também verifica os três nós reais, suas texturas, estações, visibilidade e
quadros. O layout de interiores é carregado no boot e não é refeito por
`_sync_regional_layout` ou `_refresh_world_visuals`; a ordem da reconciliação
não depende de um layout persistido no save.

## Comandos

Executar a partir da raiz do repositório. Usar Godot **4.6.3** e um
`XDG_DATA_HOME` isolado para cada execução. Os comandos escrevem no caminho
normal de save da aplicação, dentro dessa pasta isolada.

```bash
PF40_GODOT=/workspace/scratch/ab16ca583daf/runtime/Godot_v4.6.3-stable_linux.x86_64

XDG_DATA_HOME=/tmp/pf40-resident-positive "$PF40_GODOT" --headless --path godot --script res://scripts/tests/resident_load_tests.gd

XDG_DATA_HOME=/tmp/pf40-resident-negative "$PF40_GODOT" --headless --path godot --script res://scripts/tests/resident_load_tests.gd -- --negative-retain-runtime

XDG_DATA_HOME=/tmp/pf40-resident-scene "$PF40_GODOT" --headless --path godot -- --campaign --resident-load --qa-no-images --capture-dir=/tmp/pf40-resident-scene-output

XDG_DATA_HOME=/tmp/pf40-resident-scene-negative "$PF40_GODOT" --headless --path godot -- --campaign --resident-load --qa-no-images --negative-retain-runtime --capture-dir=/tmp/pf40-resident-scene-negative-output
```

Para o gate gráfico, executar com display real ou Xvfb, removendo `--headless`
e `--qa-no-images`. São esperadas 59 verificações, o marker
`PF40_RESIDENT_LOAD_SCENE_OK`, o relatório `pf40_resident_load_scene.json` e:

- `pf40_01_carga_trabalho.png`
- `pf40_02_carga_rota_anterior.png`
- `pf40_03_carga_rota_futura.png`

O pacote local contém apenas a execução headless, sem aprovação visual. A
cobertura não fecha colisões completas das rotas, campanha prolongada,
aprovação artística ou aparelho físico. Hashes, engine e resultados estão
em `manifest.json`.
