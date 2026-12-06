# Diagnóstico PF39: renderização e contrato temporal

**Diagnóstico concluído com sucesso** no [run 47613971666](https://github.com/yphelipe/Ilha-Viva/actions/runs/47613971666), job `145969764987`, para a fonte publicada `5eb1aa10b9c754f100b9fd070be6a03b3e9f4467`. A API registrou a última atualização do run em 06/12/2026 às 02h42min03s, horário de Brasília (`2026-12-06T05:42:03Z`). Todas as etapas deste job terminaram com sucesso.

Este workflow usa Godot 4.6.3 em Linux/Xvfb e reaproveita dados e recursos importados do APK PF38 verificado. Ele não exporta um APK PF39 nem substitui a importação completa e a exportação do CI nativo. Nenhuma aprovação artística humana ou teste físico no S23 é inferida deste diagnóstico.

## Proveniência e integridade

| Item | Valor conferido |
|---|---|
| Artifact | `Ilha-Viva-PF39-tempo`, ID `15972093810` |
| ZIP Actions | 18.067.901 bytes |
| SHA-256 do ZIP | `906bbdb206637fe93a490110229ece977d74e79efecf269b8ac4a46a445afd54` |
| Árvore da fonte publicada | `b6b3995e70f807c6c30b6c1da7cfcf47160e6b7b` |
| Commit local imutável com a mesma árvore | `6190e28d7318607092db21087c1e3b9e85d55e37` |
| Fontes comparadas | 130 arquivos: `project.godot` e todos os scripts `.gd` rastreados |
| Recursos recuperados do APK PF38 | 20 dados, 9.232 recursos importados e 9.232 metadados de importação |
| Catálogo gráfico | 42 PNG decodificados, dimensões e hashes conferidos |

O SHA e o tamanho do ZIP baixado coincidem com os [metadados da API](metadata/github-metadata.json). A [identidade da fonte](metadata/source-identity.json) foi confirmada pelo commit remoto imutável e pela igualdade integral das árvores. Os 130 hashes do manifesto arquivado foram comparados aos bytes dos blobs Git, sem usar os arquivos mutáveis da árvore de trabalho. O workflow também verifica que a extração de recursos do APK não alterou esses arquivos. Isso não é um hash independente de todos os dados/cenas nem de cada fonte após cada gate. Detalhes em [source-verification.json](metadata/source-verification.json) e no [manifesto original de importação](metadata/imports-and-source.json).

## Gates efetivamente executados

As contagens são asserções dos ensaios, não defeitos independentes. Os 17 processos arquivados terminaram com exit 0, marcador esperado presente e lista de linhas inválidas vazia. [Gates e resultados](metadata/gates.json).

| Ensaio | Resultado |
|---|---:|
| Animais, tempo/distância/fase/colisão | 47/0 |
| Moradores e visitantes | 43/0 |
| Cena temporal 640×360 | 33/0, três PNG |
| Cena temporal 780×360 | 33/0, três PNG |
| Manejo PF38, por largura | 37/0, seis PNG, quatro fases, sete rotas LOD livres |
| Primeiro dia PF37, por largura | 30/0, sete PNG |
| Pedidos PF36, por largura | `PF36_CAPTURE_OK`, cinco PNG |
| Manejo de modelo e rota física | 133/0 e 97/0 |
| HUD e modal | 314/0 e 90/0 |
| Primeiro dia de modelo, sono e ícones | 87/0, 5/0 e 17/0 |

O resultado temporal passa de 30 asserções locais sem imagens para 33 neste diagnóstico porque acrescenta três capturas reais. A regressão de manejo mantém os requisitos PF38 de cocho observado, retomada após ameaça, porta fechada e entrada no abrigo. O residual C/N máximo absoluto nos relatórios de manejo é aproximadamente `1,22186e-12`. Os [relatórios completos](reports/) preservam as cenas e seus preparos sem imagens adicionais.

### Comparação temporal

Nas duas larguras, cada ritmo percorre **44,0510342121124 px** durante 16 minutos de jogo, termina em **(1265,00317382812; 349,249206542969)** no estado de comer e debita **0,00197666666667962 kg C** e **0,00012550264550288 kg N**. Foram preservados saldo de 463 moedas, 9 kg de ração no inventário e zero quadros ausentes.

| Ritmo exercitado | Quadros físicos | Máximo de subpassos/quadro | Minuto final registrado |
|---|---:|---:|---:|
| 1× | 960 | 1 | 375,999999999985 |
| 10× | 96 | 10 | 376,000000000002 |
| 60× | 16 | 60 | 376,0 |

Reservas C permanecem dentro do gate `1e-7 kg`, com diferença de aproximadamente `2,74e-8 kg` entre 1× e 60×. Não há alegação de igualdade binária integral. A cena continua usando a mesma galinha comprada em clones do save, herói/câmera dirigidos e outras espécies pausadas. Os tempos de execução destes relatórios incluem o ambiente gráfico de CI e não constituem uma medida de desempenho Android ou de jogo completo.

Relatórios: [640×360](reports/tempo-mundo-640x360/pf39_world_time_scene.json) e [780×360](reports/tempo-mundo-780x360/pf39_world_time_scene.json).

## Inspeção das imagens e duas limitações do HUD

Foram abertas individualmente as **seis imagens temporais originais** e quatro imagens de manejo, manhã/cocho e abrigo/noite nas duas larguras. O [catálogo](metadata/captures-verification.json) registra hashes/dimensões dos 42 PNG; o [registro visual](metadata/visual-inspection.json) distingue os dez arquivos efetivamente inspecionados. Cenário, controles e a posição da ave são visíveis nos quadros temporais.

| Registro | Observação e causa verificável | Interpretação |
|---|---|---|
| `DIAG-HUD-CLOCK` | 1× mostra **06:15**, enquanto 10×/60× mostram **06:16**, nas duas larguras. `world_sim.gd` deriva hora/minuto por `int(state.minute)`, truncando `375,999999999985`; o HUD apresenta esses campos. | Diferença visual de formatação na fronteira do minuto. Os relatórios não mostram uma diferença física de um minuto. |
| `DIAG-HUD-RATE-LABEL` | O botão mostra **1×** nas seis capturas. A fixture atribui `speed_index` diretamente; `speed_button.text` é atualizado em `_toggle_speed()`, que esse percurso não chama. `_pause()` só pausa a fauna. | Rótulo desatualizado no roteiro dirigido. Usar JSON, contagem de quadros/subpassos e logs como prova dos multiplicadores. |

As duas limitações foram comunicadas durante a inspeção e ficam registradas **sem alteração da produção ou dos critérios de aceite**. Os PNG comprovam renderização e posição, com os limites acima. Não foi confirmada perda de glifos no título, previsão ou objetivo.

Duas cópias originais prioritárias foram mantidas aqui, permitindo comparar diretamente o relógio: [1× em 640×360](captures/640x360_pf39_tempo_1x.png) e [60× em 640×360](captures/640x360_pf39_tempo_60x.png). Os demais arquivos continuam identificados por caminho e hash no [catálogo integral do artifact](metadata/archive-files.json); o ZIP completo não foi duplicado no repositório.

## Logs e limites da conclusão

Os **17 logs distribuídos estão completos** em [logs/](logs/), com gzip sem perda para arquivos maiores que 32 KiB. [logs-storage.json](metadata/logs-storage.json) registra o hash original, o hash armazenado e a correspondência após descompressão.

A busca nos 17 arquivos encontrou **oito avisos de VSync não suportado**, um por execução gráfica, e zero ocorrências dos padrões verificados de erro de script/parse/recurso ou vazamento. [Detalhes por arquivo](metadata/logs-verification.json). Esta afirmação se limita aos logs distribuídos; não declara ausência de todo warning possível e não equivale à revisão do log integral do job GitHub.

**PF39.L1/L2 continuam abertas:** paridade coletiva nas fronteiras de dia/atividade, predação observada versus LOD e custo do jogo completo em 60×/S23. Percurso completo do morador, oclusão relatada, marcha do cardeal e revisão humana continuam fora deste aceite. Nenhum código, critério ou workflow foi alterado durante esta auditoria; zero gasto PixelLab.
