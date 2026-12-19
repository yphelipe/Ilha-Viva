# M09 · Terra, rega e desempenho

PR [42](https://github.com/yphelipe/Ilha-Viva/pull/42) · 17/12/2026 · jogo `b5ca9223` e acabamento sazonal `6fcc52d1` sobre `0e7bbce1`. [Entrega anterior](M09_SOLO_E_PLANTIO.md). Revisão parcial, sem iniciar a próxima missão.

## Onde olhar

Da varanda, desça até a primeira fileira. A terra livre é argila clara, com grama curta nas beiradas. A enxada deixa cristas claras e um lábio escuro. A rega escurece o mesmo relevo e deixa reflexos frios nos torrões. A semente tem contorno e dois pontos de luz. O broto vem após a primeira noite com água. As pedrinhas soltas aceitam a enxada e o texto explica isso antes de soltar. No dia de chuva a meta de aprender a usar o regador indica quando voltar.

[Filme do plantio](producao/m09r/plantio.mp4) · História, da criação à recarga depois da colheita. Gravado de novo no Godot 4.6.3 para Linux com a correção da cor da M09 e a nova terra. 1.426 quadros, 20 fps, 71,3 s, ampliação inteira 2×. O roteiro usa toques na janela com tempo de simulação fixo. As capturas PNG abaixo têm 585 × 270 pixels nativos e HUD. Abra os links em tamanho original para conferir 1×. Câmera, relógio e clima iguais dentro de cada par. Sem edição dos quadros.

| Ensaio em cena | 0e7bbce1 | 6fcc52d1 |
|---|---|---|
| Fileiras e diagonais ao meio-dia | ![Antes](producao/m09r/antes/fileiras.png) | ![Depois](producao/m09r/depois/fileiras.png) |
| Mesmas fileiras às 21h | ![Antes](producao/m09r/antes/noite.png) | ![Depois](producao/m09r/depois/noite.png) |
| Prévia no vizinho | ![Antes](producao/m09r/antes/vizinho.png) | ![Depois](producao/m09r/depois/vizinho.png) |
| Pedra na mira | ![Antes](producao/m09r/antes/pedra.png) | ![Depois](producao/m09r/depois/pedra.png) |
| Depois do toque | ![Antes](producao/m09r/antes/retirada.png) | ![Depois](producao/m09r/depois/retirada.png) |
| Seco, molhado, semente seca, semente regada e broto | ![Antes](producao/m09r/antes/faixas.png) | ![Depois](producao/m09r/depois/faixas.png) |
| Teste de contraste com luz de chuva | ![Antes](producao/m09r/antes/contraste_chuva.png) | ![Depois](producao/m09r/depois/contraste_chuva.png) |
| Meta sob chuva | ![Antes](producao/m09r/antes/chuva.png) | ![Depois](producao/m09r/depois/chuva.png) |
| Diário | ![Antes](producao/m09r/antes/diario_chuva.png) | ![Depois](producao/m09r/depois/diario_chuva.png) |
| Dia seco | ![Antes](producao/m09r/antes/dia_seco.png) | ![Depois](producao/m09r/depois/dia_seco.png) |
| 48 · antes da enxada | ![Antes](producao/m09r/antes/00048.png) | ![Depois](producao/m09r/depois/00048.png) |
| 66 · sulco | ![Antes](producao/m09r/antes/00066.png) | ![Depois](producao/m09r/depois/00066.png) |
| 96 · semente | ![Antes](producao/m09r/antes/00096.png) | ![Depois](producao/m09r/depois/00096.png) |
| 114 · rega | ![Antes](producao/m09r/antes/00114.png) | ![Depois](producao/m09r/depois/00114.png) |
| 235 · extensão da fileira | ![Antes](producao/m09r/antes/00235.png) | ![Depois](producao/m09r/depois/00235.png) |
| 522 · dia 2 | ![Antes](producao/m09r/antes/00522.png) | ![Depois](producao/m09r/depois/00522.png) |
| 1294 · maduros | ![Antes](producao/m09r/antes/01294.png) | ![Depois](producao/m09r/depois/01294.png) |
| 1425 · colheita recarregada | ![Antes](producao/m09r/antes/01425.png) | ![Depois](producao/m09r/depois/01425.png) |

As cinco primeiras vistas e o teste de contraste usam cenários de verificação. A fileira seca sob iluminação de chuva isola a diferença de material. Na partida a chuva rega de fato, como mostram o dia 2 e o teste da meta. Os oito últimos pares são do roteiro jogável, nos mesmos índices da gravação posterior à correção de cor da versão anterior.

## Correção sazonal após a CI de 9ba36749

Na [execução intermediária](https://github.com/yphelipe/Ilha-Viva/actions/runs/50054745575/job/154309947580) os ciclos passaram, mas a comparação de estações falhou após capturar as cenas. Na reprodução em Godot 4.6.3 a terra livre confundia-se com a trilha e com as folhas de outono. A luz foi ajustada apenas na argila sem sulco, preservando o atlas, as pedras do corredor, o contraste da rega e a luz de cada estação. Uma versão cinzenta apagava as pedras e foi descartada.

O teste original `tools/check_capturas_mm26.py` compara a mesma câmera às 10h, com sol. Exige mais do dobro de pixels quentes no campo no outono em relação à primavera. Reproduzido localmente em 1170 × 540, passou de 340.350 para 171.235 (razão 1,99) no primeiro ensaio e de 331.644 para 160.466 (2,07) após a correção. Houve 159.562 pixels verdes na primavera que ficaram quentes no outono. Lago, lagoa, fonte e campo passaram sem mudar os critérios. A CI agora publica também a leitura cromática em caso de falha e separa as medidas das novas texturas dos avisos das bases antigas.

## Direção e rastreio

Consultei o catálogo MM40B e a régua da ilha. Abri os originais 16, 24 e 76 do ZIP para comparar a separação entre plantas e solo, as pausas dos corredores e as franjas de relva. Usei a [casa do jogador](producao/m05/depois/varanda610.png) como régua de contorno, luz superior e contraste. A Wiki devolveu HTTP 403. Nenhum pixel ou imagem de terceiros enviado. API PixelLab, método /create-tileset standard de 16 × 16, um pedido por vez, corpos validados antes de pagar. A conta passou de 156,6 para 152,6 créditos. Quatro débitos unitários, sem compra. O valor no manifesto é por pedido inteiro.

| Pedido | Identificador | Saldo | Destino |
|---|---|---:|---|
| leira_m09 | d90d7b8f-be9b-4cc6-b773-15c77f4a5697 | 155,6 | Recusado na folha. Grama amarela e faixa lisa. |
| sulco_m09 | e2001421-c3da-4492-8eb6-333ad9a38c26 | 154,6 | 13 peças de terra lavrada. Diagonais independentes. |
| pousio_m09 | 0b3f4e62-777c-4b4d-a65b-bd73dc0c243e | 153,6 | 9 peças da terra livre. A grama de fundo é a da estação. |
| barro_m09 | 339df32e-6a8a-486b-b145-4f780272ee24 | 152,6 | Só o miolo texturado de barro molhado, combinado com o relevo do sulco. |

[Recibos](../godot/art/_respostas/) · [Originais](../art_candidatos/terrain/) · [Ledger](../ledger/pixellab_ledger.json) · [Manifesto com SHA-256](../godot/art/MANIFEST.json). Três conjuntos integrados, 23 PNGs no jogo. As chaves l/u foram invertidas conforme o conteúdo. O PNG de runtime tem os mesmos bytes do original. Os outros 41 ficam fora. Mantidos os seis ciclos de cultura, sprites, tons estáveis dos pés, custo e formato dos saves. O teste de contraste incluiu o próprio jogo, sem atribuir aceite pessoal a Yan.

## Exploração e regressão

[Partida exploratória, trecho final de 36 s](producao/m09r/exploracao_pedra.mp4). Esse trecho de exploração é anterior ao último ajuste sazonal da argila em 6fcc52d1. O filme do plantio e os 18 pares acima foram gravados novamente com o ajuste. Um agente usou cliques e arrastos no próprio HUD de desktop em 1170 × 540, a partir da criação. Jogou cinco dias, reabrindo o mesmo slot isolado entre revisões, sem injetar itens. Descobriu terra lavrável sob grama verde, pavimento que parecia fixo e uma meta impossível de concluir na chuva. No teste final a mira explicou a pedra, a enxada removeu só o trecho visado, o duplo toque consumiu uma semente, a chuva poupou água e a grama ao lado recusou a ação. Ao voltar pelo menu, a borda e os dois nabos estavam salvos, com 6 sementes, 87 de energia e 300 moedas. A exploração conhecia o objetivo geral. Falta uma pessoa jogar livremente no S23 físico.

Em projeto importado, rodar `xvfb-run -a bash tools/qa_solo_m09.sh`. As 13 provas passaram localmente. História e Vida Livre foram da criação ao dia 5 com três colheitas, nove regas manuais, seis recargas, 33 de energia gasta e 26 recusas por protagonista. O teste de chuva partiu de 2/3 regas manuais e 290 moedas. No dia seco a terceira rega custou uma água e confirmou 300 moedas. A malha manteve 48 emendas em dois eixos, quatro profundidades de recorte, o mesmo contorno ao regar e nenhum avanço na diagonal. O novo teste de centros detectou respingos verdes da lagoa em (26,15) e (26,16). A prioridade da terra só nos quadrantes do lote corrigiu a falha. Passaram 60, 70 e 80 centros de 4 × 4 pixels.

Repetidas as suítes de simulação, fluxo de controle, MM04, manejo, enxada, passagens, HUD, terreno, apoio, mata, pastagem, HUD e cultivos MM36. Conferidos escala e manifesto. O ícone SVG legado ainda aparece no relatório de procedência como pendência anterior.

## Desempenho e Android

Na comparação isolada antes de trocar a arte, as três texturas de terreno de 2048 × 1152 mantiveram o SHA-256 dos pixels. A composição passou de 1.512,5 / 1.790,5 para 947,2 / 1.117,6 ms de mediana / p95 em 18 repetições. A montagem reutiliza orientações da grama e evita buscas de margem onde o ruído já determina o resultado. Isso vale para carga e ampliação. No jogo aquecido, a visibilidade de 131 coletas e 12 aloés dependia dos mesmos dados a cada quadro. A revisão reavalia ao mudar dia, layout, pastagem, coletas ou sala. Os 2.506 controles de visibilidade passaram. Em Godot sem renderização, 360 quadros de caminhada por condição depois de 60 de aquecimento, o tempo de processamento do controlador caiu de 2,054 / 2,712 para 1,599 / 2,132 ms em Vida Livre e de 2,018 / 2,741 para 1,558 / 2,235 em História. Essas medidas isolam o código e não medem a tela do Android.

[PR 42 e resultados da revisão](https://github.com/yphelipe/Ilha-Viva/pull/42). Consultar o SHA da execução. O teste de Android verifica assinatura, ARM64, ausência de permissão de internet, duas carreiras e texturas importadas. O comparativo usa os APKs de d45bd058, 0e7bbce1 e desta revisão em ordem direta e inversa na mesma máquina Android 15 API 35, com tradução ARM e renderização por software. Uma carreira obtida pelos controles, três nabos regados e mesmo save por hash. Quatro aberturas por versão, portanto o p95 de abertura é o máximo observado. Os 120 quadros do título são separados da marcha. Após dez segundos e ida e volta de aquecimento, o log traz as medianas dos p50 e p95 de doze trechos de sete células por APK. Percentis de trechos não equivalem a um percentil global. Validar o resultado no PR antes de distribuir o pacote. Sem S23 no ADB. Aceite visual, teste humano e pendências anteriores permanecem abertos.
