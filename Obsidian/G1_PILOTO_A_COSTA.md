# G1 | Da restinga à Vigia

[Missão #18](https://github.com/yphelipe/Ilha-Viva/issues/18) · [briefing da direção na PR #16](https://github.com/yphelipe/Ilha-Viva/blob/40c3a38872e3ee6544381a8990f0e05ba6c14dac/Obsidian/G1_REFERENCIAS_E_MISSAO_VISUAL_CODEX.md) · [vídeo com HUD](evidencias/g1/servico.mp4)

**Primeiro piloto, aguardando avaliação visual humana.** A branch `novo-rpg/g1-piloto-a-costa` sai de [c6c5d92](https://github.com/yphelipe/Ilha-Viva/commit/c6c5d92), ponta remota da MM60 conferida antes de editar. O encerramento técnico da MM60 teve CI e boot verdes. A revisão visual da [#12](https://github.com/yphelipe/Ilha-Viva/issues/12) continua aberta. Nenhuma fusão com as PRs documentais e de auditoria. A vila abaixo é controle de câmera. Os pilotos B e C não foram iniciados.

## Para conferir a pé

Vindo da Casa das Redes, siga para leste até a placa sob o coqueiro. A trilha termina em dois braços. Ao norte, procure o par de mourões e a bandeira no cais. Ao sul, a última placa fica sob a ravenala. Leia as três com a mão. O diário mostra a rota para a Vigia. No apoio (112,52), de frente para o mar, marque a baixa. Em outro dia leve duas madeiras e um aloé a Bento. Conclua a entrega das Redes, registre a alta no dia seguinte à obra entre meio-dia e 18h e procure Teo. A Vigia aberta repõe até 12 de energia uma vez por dia.

## Mesma câmera no Godot

As imagens pequenas abrem o PNG a 2×. As duas escalas foram renderizadas separadamente no Godot 4.6.3, 576 × 324 e 1152 × 648. Não há montagem de sprites nas capturas. Dia 7 de primavera, 10h, sol, protagonista feminina, mão, sem HUD. Os dois últimos pares do clima usam o protagonista masculino no mesmo dia com o estado da Vigia aberta. O deslocamento da água é animado.

| Vista e foco | MM60 | G1 |
|---|---|---|
| Restinga (110,60) | [![restinga antes](evidencias/g1/antes/restinga_1x.png)](evidencias/g1/antes/restinga_2x.png) | [![restinga depois](evidencias/g1/depois/restinga_1x.png)](evidencias/g1/depois/restinga_2x.png) |
| Vigia aberta (112,55) | [![aberta antes](evidencias/g1/antes/aberta_1x.png)](evidencias/g1/antes/aberta_2x.png) | [![aberta depois](evidencias/g1/depois/aberta_1x.png)](evidencias/g1/depois/aberta_2x.png) |
| Chegada e oclusão (103,60) | [![caminho antes](evidencias/g1/antes/caminho_1x.png)](evidencias/g1/antes/caminho_2x.png) | [![caminho depois](evidencias/g1/depois/caminho_1x.png)](evidencias/g1/depois/caminho_2x.png) |
| Praia leste (118,57) | [![margem antes](evidencias/g1/antes/margem_1x.png)](evidencias/g1/antes/margem_2x.png) | [![margem depois](evidencias/g1/depois/margem_1x.png)](evidencias/g1/depois/margem_2x.png) |
| Bosque (110,65) | [![bosque antes](evidencias/g1/antes/bosque_1x.png)](evidencias/g1/antes/bosque_2x.png) | [![bosque depois](evidencias/g1/depois/bosque_1x.png)](evidencias/g1/depois/bosque_2x.png) |
| Baixa marcada | [![marca antes](evidencias/g1/antes/marca_1x.png)](evidencias/g1/antes/marca_2x.png) | [![marca depois](evidencias/g1/depois/marca_1x.png)](evidencias/g1/depois/marca_2x.png) |
| Madeira sobre o cais | [![obra antes](evidencias/g1/antes/obra_1x.png)](evidencias/g1/antes/obra_2x.png) | [![obra depois](evidencias/g1/depois/obra_1x.png)](evidencias/g1/depois/obra_2x.png) |
| Livro de registro | [![livro antes](evidencias/g1/antes/livro_1x.png)](evidencias/g1/antes/livro_2x.png) | [![livro depois](evidencias/g1/depois/livro_1x.png)](evidencias/g1/depois/livro_2x.png) |
| Controle da mata (95,14) | [![mata antes](evidencias/g1/antes/mata_1x.png)](evidencias/g1/antes/mata_2x.png) | [![mata depois](evidencias/g1/depois/mata_1x.png)](evidencias/g1/depois/mata_2x.png) |
| Controle da vila (60,19) | [![vila antes](evidencias/g1/antes/vila_1x.png)](evidencias/g1/antes/vila_2x.png) | [![vila depois](evidencias/g1/depois/vila_1x.png)](evidencias/g1/depois/vila_2x.png) |
| Tempo de chuva, 15h | [![chuva antes](evidencias/g1/antes/chuva_1x.png)](evidencias/g1/antes/chuva_2x.png) | [![chuva depois](evidencias/g1/depois/chuva_1x.png)](evidencias/g1/depois/chuva_2x.png) |
| Luz do posto, 20h50 | [![noite antes](evidencias/g1/antes/noite_1x.png)](evidencias/g1/antes/noite_2x.png) | [![noite depois](evidencias/g1/depois/noite_1x.png)](evidencias/g1/depois/noite_2x.png) |

### Partida com controles

Câmera do jogo a 1170 × 540. Partidas independentes com a mesma rota, hora e personagem. As vistas fixas acima isolam os estados da obra. Aqui os serviços e os estoques passam pelas regras de carreira.

| Marco | MM60 | G1 |
|---|---|---|
| Placa de entrada | ![nota_1 antes](evidencias/g1/antes/feminino_nota_1.png) | ![nota_1 depois](evidencias/g1/depois/feminino_nota_1.png) |
| Dia 1, 11h40 | ![vigia_baixa antes](evidencias/g1/antes/feminino_vigia_baixa.png) | ![vigia_baixa depois](evidencias/g1/depois/feminino_vigia_baixa.png) |
| Dia 3, 12h | ![vigia_alta antes](evidencias/g1/antes/feminino_vigia_alta.png) | ![vigia_alta depois](evidencias/g1/depois/feminino_vigia_alta.png) |
| Dia 4, 10h50 | ![vigia_pausa antes](evidencias/g1/antes/feminino_vigia_pausa.png) | ![vigia_pausa depois](evidencias/g1/depois/feminino_vigia_pausa.png) |

[Alta com o segundo protagonista](evidencias/g1/depois/masculino_vigia_alta.png) · [Vídeo de 10,95 s](evidencias/g1/servico.mp4) em desktop, 219 quadros reais a 20 fps. A primeira sequência sai da placa sul e marca a baixa no dia 1. Aos 6,6 s há um corte para o retorno após a ceifa e a pausa da manhã do dia 4. A rota da suíte verifica os dias entre os dois trechos. O vídeo não é uma gravação Android.

## O que mudou

| Estudo do [catálogo MM40B](MM40B_83_REFERENCIAS.md) | Problema observado | Intervenção no jogo | Conferência |
|---|---|---|---|
| 09, 10, 46 e 50 · copas e clareiras | Relva uniforme entre a entrada e a margem norte | Grama alta em trechos abrigados, arbustos e flores em grupos desiguais, vazios preservados na bifurcação | A copa da entrada perde opacidade quando a personagem passa atrás e volta ao normal na frente |
| 49 · vegetação fechada e praia aberta | Recortes duros entre terra, grama e praia | Dois perfis de duna, solo seco nas transições, bolsões nas raízes e caminho de largura variável que se perde na areia | A trilha tem solo visível nas 160 colunas entre x98 e x107 |
| 64 · leitura de margem e lâmina de água | Uma borda uniforme em torno da Ponta | Faixa úmida de grãos do atlas coral, com largura local variável, e rochas com diferentes imersões | Pedras apoiadas apenas em água bloqueada. A faixa norte e o eixo do posto continuam desimpedidos |
| 70 · transição do chão para o cais | Três placas idênticas competiam com o serviço | Entrada sob o coqueiro, madeira do cais como apoio na placa norte e folhagem baixa junto à do bosque | Mesmos textos, gatilhos e recompensas. Estados da Vigia visíveis de dia e com luz local à noite |

A revisão de trabalho descartou uma copa sobre a pervinca atravessável e retirou folhagem da frente das placas. O desenho final usa as texturas PixelLab já ativas da MM60, sem redimensionar peças. O piso é composto na montagem do terreno. Não há geração por quadro, alteração de colisões, troca de IDs ou revisão do formato de save. Nenhuma compra, chamada paga, imagem nova de gerador ou reativação da MM58. **0 crédito** e nenhuma movimentação no ledger. A reserva de 300 foi preservada. Não houve consulta de saldo para esta tarefa de distribuição.

### Limites da comparação

A caixa de 150 × 68 px em (104,82) na vista restinga 1× cobre a mancha gramada a oeste. Pixels com R de 105 a 135, G de 170 a 210 e B de 70 a 112 caíram de 7.840 para 5.061, de 76,9% para 49,6% do recorte. É uma medida da presença desse verde claro na imagem. Não classifica a qualidade da arte. O atlas da costa continua compartilhado e os três pontos usam a mesma tabuleta como base. Revisar a clareza dos dois braços na areia e a leitura dos apoios a 1× com uma pessoa jogando.

O estudo usou a seleção de referências da direção e o catálogo local. O ZIP bruto não estava montado. O proxy respondeu HTTP 403 ao acesso direto à mídia oficial e à página Farmhouse. Nenhum arquivo externo foi inserido no projeto.

## Provas locais

- [Resultado das 29 provas](evidencias/g1/qa.txt) de `bash tools/qa_costa_mm60.sh` no Godot 4.6.3 com perfis isolados. Foram 3.310 verificações de apoio, 137 de controles, 348 de leitura do HUD, 130 de memórias e 24 da Ponta, sem falhas. O teste da Vigia verifica as 15 memórias, a mudança da maré ao meio-dia, chuva, mudança de estação, datas inválidas e materiais insuficientes.
- Cada avatar percorreu quatro dias em 4.796 passos de simulação no exterior. Pesca, entrega, serviço, Bento, Teo, portões, duplicação de toque, sono, recarga e retorno (7,9) passaram. Um segundo percurso por avatar fez 1.449 passos, três leituras e bônus de 15. O teste masculino usou toque no alvo e o feminino usou A. Duas partidas de teste reais da MM58, uma por avatar, abriram, foram salvas em cópias e relidas com igualdade de estado por `tools/legado_costa_mm60.gd`.
- [Amostragem por pixel](evidencias/g1/pegada.gd) e [hashes](evidencias/g1/pegada.txt). Fora dos corpos móveis, 71.168 de 124.416 posições livres por avatar tanto em c6c5d92 quanto em 30559ba. Mesma máscara de pés a cada pixel em x97–123 e y51–68, inclusive, e mesmo SHA-256 do chão estático exterior a essa caixa. A animação da água muda entre fotos de controle.
- [PR #17](https://github.com/yphelipe/Ilha-Viva/pull/17) em worktree separada, 490af19. Os cinco cenários Node passaram. O auditor leu os dois layouts com resultado idêntico. A zona C tem 1.470 células de terra, 1.293 de grama de base, 156 plantas e 20 espécies. A ferramenta não vê a camada visual composta pelo Godot.
- Desempenho local de `perf_tests.gd` com renderização por software Mesa llvmpipe, 1170 × 540. Inicialização medida em 4.134 ms, 394 chamadas de desenho, 27,2 MB em texturas e 3.498 nós antes e depois dos ciclos de interface. Tempo médio andando de 42,32 ms e p95 de 56,43 ms. A suíte passou, mas a medição não sustenta promessa de 60 fps nem extrapolação para aparelho físico.

### Reprodução

Importar o projeto com Godot 4.6.3, rodar a suíte com DISPLAY e perfis separados. Para repetir as comparações, usar o mesmo caminho absoluto dos scripts nas duas revisões e diretórios distintos de saída. Os ensaios de clima e pegada estão aqui junto das provas. As coordenadas forçadas servem apenas à câmera e à análise de colisão.

```bash
godot --headless --path godot --import
OUT60="$PWD/qa_out/g1" bash tools/qa_costa_mm60.sh
godot --headless --path godot -s "$PWD/Obsidian/evidencias/g1/pegada.gd"
export VISTA49="$PWD/qa_out/g1/tempo" COSTA_OUT="$PWD/qa_out/g1/video" ROTA_AVATAR=feminino
mkdir -p "$VISTA49" "$COSTA_OUT"
godot --path godot --resolution 1152x648 -s "$PWD/Obsidian/evidencias/g1/tempo.gd"
godot --path godot --resolution 1170x540 -s "$PWD/tools/filmagem_costa_g1.gd"
```

## Build de teste e rastreabilidade

Código do cenário [15b86b1](https://github.com/yphelipe/Ilha-Viva/commit/15b86b1). Revisão executada e empacotada [30559ba](https://github.com/yphelipe/Ilha-Viva/commit/30559bae631bbe5393d39e45ee5363e5ed45fe82). A publicação dos resultados e das provas adicionais em Obsidian não muda a build.

- [CI geral](https://github.com/yphelipe/Ilha-Viva/actions/runs/49197690942) passou nas suítes gerais, nos percursos da fazenda, costa e feira e na exportação com abertura isolada. O job legado de filme MM43 é condicional por branch e foi omitido pelo próprio workflow. A gravação G1 foi feita localmente. O APK indicado abaixo é especificamente o do job de boot Android.
- [CI da costa](https://github.com/yphelipe/Ilha-Viva/actions/runs/49197690935) passou com as novas verificações de terreno e a rota da MM60. [Capturas e logs](https://github.com/yphelipe/Ilha-Viva/actions/runs/49197690935/artifacts/16711038502).
- [Android](https://github.com/yphelipe/Ilha-Viva/actions/runs/49197690996) passou. [APK de teste assinado](https://github.com/yphelipe/Ilha-Viva/actions/runs/49197690996/artifacts/16711806021) e [provas do emulador](https://github.com/yphelipe/Ilha-Viva/actions/runs/49197690996/artifacts/16710779807) disponíveis como artefatos temporários do GitHub Actions. Versão 0.1.61-debug de `com.ynoviq.fazenda.ilha51` em paisagem, sem permissão de internet. APK ARM64 no emulador x86_64 com suporte a arm64-v8a, API 35, perfil Pixel 5 e modo avião. Verificação de assinatura, boot, abertura dos prólogos, retomada, toques no diário e rota da Vigia, lavrar, plantar e regar. O gesto inicial parou em y=176,029. A continuação prevista no teste chegou a y=186,238. Não se alterou o teste.
- A rota costeira completa foi percorrida no Godot desktop. A validação Android vem do job e das anotações do GitHub. O armazenamento do artefato respondeu 403 à tentativa de baixar as imagens Android neste ambiente. Não houve inspeção visual local dessas imagens nem teste em aparelho físico.
- SHA-256 do APK, sem o ZIP de transporte, `cf6a3154823923f312704dc5d225e5d3f5adc174f651214acb6ed2c48b806e32`.

| Medida | [MM60](https://github.com/yphelipe/Ilha-Viva/actions/runs/49186141183) | G1 | Variação |
|---|---:|---:|---:|
| APK físico assinado | 40.887.236 B | 40.891.495 B | +4.259 B (+0,004259 MB) |
| Arte no pacote | 543.811 B | 543.811 B | 0 B |
| Áudio | 10.285.193 B | 10.285.193 B | 0 B |
| Dados | 49.006 B | 49.006 B | 0 B |
| Scripts | 1.013.646 B | 1.017.735 B | +4.089 B |
| Destinos do mapa / guia | 32 / 34 | 32 / 34 | 0 / 0 |

Os hashes agregados de arte e áudio continuam iguais aos da MM60. Permanecem 49 pedidos, 30 técnicas e seis canções da MM46. É um marco parcial de composição. Frente à base fixa da MM48, 40.660.407 → 40.891.495 bytes (+0,231088 MB). Faltam 19.768.912 bytes físicos até 60.660.407 e 359.108.505 até 400.000.000. A auditoria de conteúdo estima 180.875 bytes incrementais e uma lacuna útil mínima de 19.819.125 bytes. Uso integral não certificado.
