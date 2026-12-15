# Primeira pescaria e vida no galinheiro

Ramo independente de 0d03af1b. Acesso ao abrigo em (18,7), pela porteira do terreiro. A entrada de pessoas fica à esquerda e a portinhola das aves à direita. O cocho, o poleiro e o ninho leem o mesmo bando do lado de fora. A lagoa tem trapiche em (31,10). Com a mão, tente pescar e abra **Diário → Achar Teo**. O marcador segue a rotina dele. A vara vem de conversa a partir do segundo dia.

## Revisão da direção

Catálogo MM40B, régua visual e originais do ZIP das 17h12, mantidos fora do repositório. 03, 52 e 67 para largura do vão, escala do quintal e leitura do portão. 10, 62 e 70 para apoio das tábuas na água, vegetação da margem e intervalos livres. Comparação da base e desta versão com a mesma câmera, sol, 10h10 e HUD. As imagens fixas isolam enquadramento. O percurso de jogo é uma prova separada.

| Local | 0d03af1b a 1× | Revisão a 1× |
|---|---|---|
| Terreiro | ![](pesqueiro/antes/terreiro_1x.png) | ![](pesqueiro/depois/terreiro_1x.png) |
| Cocho | ![](pesqueiro/antes/cocho_1x.png) | ![](pesqueiro/depois/cocho_1x.png) |
| Água | ![](pesqueiro/antes/margem_1x.png) | ![](pesqueiro/depois/margem_1x.png) |
| Estacas | ![](pesqueiro/antes/cais_1x.png) | ![](pesqueiro/depois/cais_1x.png) |

[Antes em 2×](pesqueiro/antes) · [Depois em 2×](pesqueiro/depois)

| Vazio | Primeiro ovo | Ensaio de repouso |
|---|---|---|
| ![](pesqueiro/interior1_1x.png) | ![](pesqueiro/ninho_1x.png) | ![](pesqueiro/repouso_1x.png) |

![Custo da primeira ave](pesqueiro/masculino_orcamento.png)

## Produção e recibos

PixelLab síncrono, registro local H3_oficio_pesqueiro_ seguido da chave da peça. [Respostas originais](../ledger/oficios_exclusivos), [ledger](../ledger/pixellab_ledger.json), [hashes e destinos](../godot/art/MANIFEST.json). Cada PNG custou 1 crédito. Saldo inicial 479,6. Sem recarga.

| Lote | Em cena | Fora | Débito | Saldo |
|---|---|---|---:|---:|
| 1 | trapiche, papiro | poedeira sem portinhola, ninhada com aves fixas | 4 | 475,6 |
| 2 | parede, canico, nenufar | piso HTTP 500 sem débito, sem reenvio | 3 | 472,6 |
| 3 | capoeira, conves, poleiro, graos, veneziana | | 5 | 467,6 |
| 4 | palhada, cortica, truta, postura | | 4 | 463,6 |
| 5 | batente, respiro, bagre, carpa | feno em caixa diagonal | 5 | 458,6 |
| 6 | milheto, seixos | cama com silhueta de casa | 3 | 455,6 |

24 originais gerados, 20 incorporados, 4 descartados. Aves existentes animadas por apoio das patas e postura. A cumeeira diferencia a silhueta da oficina. A distância mínima passou de 0,077 para 0,094 no primeiro ajuste. O respiro final ocupa 18 × 17 px, com distância 0,088 na régua MM12, sem exceder a pegada no teste de opacidade. A avaliação em jogo é técnica e visual do executor.

## Percurso e controles

[Vídeo de 43,3 s com HUD](pesqueiro/primeira_volta.mp4) gravado no Godot desktop a 1170 × 540. São 433 quadros, com cortes entre os dias 2, 7 e 8 da mesma partida. [Ferramenta de gravação](../tools/filme_pesqueiro.gd). As capturas fixas do exterior usam coordenadas de câmera controladas. No percurso, os dois protagonistas atravessaram o portão, entraram e saíram por toque no dia 1 e pelo analógico nos dias 7 e 8.

![Teo no mapa](pesqueiro/masculino_procurar.png)
![Fisgada](pesqueiro/masculino_fisgada.png)

| Maré baixa | Maré alta | Abrigo ampliado |
|---|---|---|
| ![](pesqueiro/baixa_1x.png) | ![](pesqueiro/alta_1x.png) | ![](pesqueiro/ampliado_1x.png) |

[Noite](pesqueiro/noite_1x.png) · [Carpa](pesqueiro/carpa_1x.png) · [Truta](pesqueiro/truta_1x.png) · [Bagre](pesqueiro/bagre_1x.png). O ensaio de estados usa o bando de referência e configura a ampliação. Só a carpa foi capturada na prova econômica.

- Godot 4.6.3, carreira livre feminina e história masculina, ambas no modo clássico. Partidas criadas com o perfil real. A ferramenta roda a simulação, o planejador de caminhada, o analógico, os controles de tela e o duelo. Compras, remessa e confirmação de pedido usam as funções da economia no local, sem navegar por todos os botões dos menus.
- Com pesca, seis nabos plantados e regados, visita à casa de Teo na chuva, primeira carpa vendida por 28, segunda entregue por 39 e 40 de amizade, nabos vendidos por 240, compra de ave e ração por 324. Coleta do ovo por toque repetido e remessa de 12. Saldo final 395 no dia 9, com as recompensas existentes.
- Sem pesca, o pacote de ração primeiro deixa 226. Faltam 74 para a compra da ave de 300. Mesmo ciclo agrícola e primeiro ovo, saldo 298 no dia 9, sem vara. Nenhuma moeda, ave, isca ou semente injetada nas partidas.
- Testes de limite separados simulam pilha cheia de peixe e ovo, prioridade de Lúcia, reação única de Bento e colisões. Dois arquivos reais da rota anterior reabriram no dia 6 com 435 moedas, posição (808,302), inventário e progresso intactos. A regressão das mudas confere 32 posições antigas por carreira, duas marés, 5.425 células e 50 destinos.
- Revisão de encaixe. Vidro da fachada nova religa à noite, pássaros pousados ficam acima da travessa, a cortiça ganha água aberta e o atalho de Teo não cobre Aa. O selo de execução não substitui a apreciação artística da direção.
