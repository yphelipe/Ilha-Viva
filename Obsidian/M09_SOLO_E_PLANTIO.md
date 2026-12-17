# M09 · Onde a enxada cai

[PR 42](https://github.com/yphelipe/Ilha-Viva/pull/42) · d45bd058 → 8e39a6b3 · [vídeo de uma partida](producao/m09/plantio.mp4) · [registros e hashes](producao/m09/godot.txt) · 17/12/2026

## Para jogar

Na roça logo abaixo da varanda, fique ao lado da terra. Selecione a enxada e pressione o quadrado vizinho. Confira as quatro quinas, depois solte no mesmo lugar. Para desistir, arraste para fora. Selecione sementes, toque no sulco e depois use o regador. A faixa mostra a espécie, a fase, a umidade e a previsão em noites com água. A chuva poupa a rega. Use a mão na planta madura.

O toque lateral consulta o próprio alvo antes de mudar a direção do personagem. O botão A continua atuando para a frente. Arrastar o dedo mais de quatro pixels lógicos ou cruzar a borda cancela a operação, mesmo que o dedo volte. O analógico flutuante acompanha o arrasto depois da desistência. O contato da ferramenta confirma o custo uma vez.

## O defeito reproduzido

Com os pés em (8,12), pressionar (143,138) e soltar em (145,136) atravessava uma quina. Na base, a tolerância de quatro pixels aceitava a soltura em (9,12) e escavava (8,13). Em ambos os avatares, a energia caía de 100 para 96. Agora continua em 100, sem célula lavrada nem comando pendente. A indicação de lavrar após cancelar é a ação disponível em frente.

| Mesmo gesto às 11h | Antes | Depois |
|---|---|---|
| História | ![Antes](producao/m09/antes/quina_feminino.png) | ![Depois](producao/m09/depois/quina_feminino.png) |
| Vida Livre | ![Antes](producao/m09/antes/quina_masculino.png) | ![Depois](producao/m09/depois/quina_masculino.png) |

## Da criação à colheita

Godot 4.6.3, cena real a 585 × 270, HUD em 1×. Cada par usa o mesmo quadro do roteiro em História. O vídeo preserva os 1.426 quadros a 20 fps em ampliação inteira 2×. Os PNGs são a referência para inspecionar os pixels.

| Partida | d45bd058 | M09 |
|---|---|---|
| 48 · apontar sem cobrir a terra | ![Antes](producao/m09/antes/mira.png) | ![Depois](producao/m09/depois/mira.png) |
| 66 · solo preparado | ![Antes](producao/m09/antes/preparado.png) | ![Depois](producao/m09/depois/preparado.png) |
| 96 · semente seca sob o regador | ![Antes](producao/m09/antes/semente.png) | ![Depois](producao/m09/depois/semente.png) |
| 114 · semente regada | ![Antes](producao/m09/antes/regado.png) | ![Depois](producao/m09/depois/regado.png) |
| 235 · dois sulcos úmidos e um seco | ![Antes](producao/m09/antes/fileira.png) | ![Depois](producao/m09/depois/fileira.png) |
| 522 · dia 2, rega recusada na chuva | ![Antes](producao/m09/antes/chuva.png) | ![Depois](producao/m09/depois/chuva.png) |
| 1294 · dia 5, colher à mão | ![Antes](producao/m09/antes/colheita.png) | ![Depois](producao/m09/depois/colheita.png) |

[Após Continuar](producao/m09/depois/reaberto.png) · [Colheita em Vida Livre](producao/m09/depois/livre.png)

## Leitura e material

Cenas preparadas separadamente para medir emendas, estágio e limites da estufa. A prévia lateral deve mostrar o broto úmido, mesmo com o regador voltado para uma semente seca. Ao soltar fora, volta a informação da semente. A estufa tinha uma interseção de 50 × 6 px entre abóbora e Fechar. As posições são estáveis, os vasos indicam quando colher e os controles inativos do campo saem da tela.

| Ensaio | Antes | Depois |
|---|---|---|
| Cotovelos e vãos às 12h | ![Antes](producao/m09/antes/fileiras.png) | ![Depois](producao/m09/depois/fileiras.png) |
| Dedo à direita | ![Antes](producao/m09/antes/vizinho.png) | ![Depois](producao/m09/depois/vizinho.png) |
| Mesma posição às 21h | ![Antes](producao/m09/antes/noite.png) | ![Depois](producao/m09/depois/noite.png) |
| Estufa com cinco vasos ocupados | ![Antes](producao/m09/antes/estufa.png) | ![Depois](producao/m09/depois/estufa.png) |

[Seis vasos em 480 × 270](producao/m09/depois/estufa480.png). Referência de luz e traço na [casa do jogador](producao/m05/depois/varanda610.png). Do ZIP das 83 referências, as imagens 16, 24 e 76 orientaram a leitura das plantas individuais, o acesso entre fileiras e os limites irregulares do terreno. A Wiki retornou HTTP 403. Nenhuma imagem externa entrou no projeto.

Cada junta de terra mantém os quadrantes que lhe pertencem. Nas margens retas, a silhueta do atlas úmido recorta também o seco, com luz e sombra locais. A rega mantém o perímetro. O grão recebe luz própria no plantio. Os dois atlas, os quatro estágios do nabo e o painel da mira já estavam ativos em d45bd058. Conferidos 37 PNGs originais PixelLab contra o manifesto. A marca histórica de candidato permanece. Sem promoção, arquivo artístico novo ou débito.

## Correção após a primeira CI

Na [primeira execução](https://github.com/yphelipe/Ilha-Viva/actions/runs/50040238651), a MM36 detectou que o realce da semente alterava o tom estável atribuído à planta. Na reprodução local houve 90 divergências ao crescer e 16 ao recriar. A correção conserva a variação de cada pé da criação à colheita. Só o grão recebe luz temporária e a sombra mantém a iluminação do chão. A verificação anterior continua intacta. A M09 passou a verificar também a retirada da luz ao brotar.

Após corrigir, HUD_MM36_OK, CULTIVOS_MM36_OK e QUINTAL_MM36_OK no Godot com seis culturas e as duas cenas sazonais. Na região da roça de x=96 a 255 e y=112 a 214, as comparações RGB com os quadros publicados em d9a072c1 deram zero pixels diferentes ao meio-dia, na prévia lateral e às 21h. A água animada fora da roça pode mudar entre execuções.

## Como repetir e limites

- Com o projeto importado, execute `GODOT=/caminho/godot xvfb-run -a bash tools/qa_solo_m09.sh`. Cada prova usa dados isolados. O script exige resultados e falha em erro do motor ou vazamento.
- `ciclo_m09.gd` usa toques pela janela, desde a criação até colher. Sem teleporte nem insumos injetados. História e Vida Livre somam, **por partida**, 597 passos, seis recargas pelo título, quatro noites, três sementes, nove doses de água, 33 de energia gasta e três nabos. Restam nove sementes e 330 moedas. Três tentativas na chuva não consomem água. Para filmar, use tela 585 × 270, `FILME_M09` apontando para uma pasta vazia e `ROTA_AVATAR=feminino` ou `masculino`.
- `toque_m09.gd` confere 26 recusas por avatar, incluindo porteira, distância, diagonal, cancelamento, falta de energia, semente e água. Custos de enxada 4/3/2/1. A pedra removida é apenas a atingida. `quina_m09.gd` grava o gesto em `ENXADA_OUT`. Use `M09_BASE=1` só para as fotos anteriores em d45bd058.
- `canteiro_m09.gd` mede 48 posições contínuas em cada eixo e quatro profundidades da borda. Na transição e ao final, só muda a célula regada. `horta_mm45.gd` confere três tamanhos de roça. A suíte de enxada mantém as 81 combinações de quadrante.
- `janelas_m09.gd` usa estados de simulação para testar 10 janelas, 22 chuvas, 46 regas de calendário, 6 colheitas, 4 perdas previstas, 4 vasos de inverno e 112 recargas incluindo cantos e diagonais dos três lotes. Milho dos dias 26 e 50 chega à colheita, o do dia 51 perde a estação. Abóbora do dia 76 chega ao dia 84, a de 77 não sobrevive ao inverno. `estufa_m09.gd` cobre toque, recarga e área dos controles em 480 × 270, 585 × 270 e 1170 × 540.
- Simulação geral, fluxo de toque (146), MM04 (2.037), manejo (47), MM32, leitura do HUD (348) e HUD MM36 (546) passaram no desktop.
- Conferir no [PR 42](https://github.com/yphelipe/Ilha-Viva/pull/42) o resultado da CI e o APK 0.1.75-debug desta revisão. A prova Android verifica início do cultivo, custos, pixels e save no emulador em modo avião. A partida até colher foi executada no Godot desktop. Base assinada M08 com 41.748.039 bytes. Pendentes o teste físico em S23, a leitura por um jogador sem roteiro e o aceite visual. A fila preserva as revisões anteriores.
