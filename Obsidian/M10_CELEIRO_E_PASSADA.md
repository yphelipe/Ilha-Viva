# M10 · Da varanda ao pasto

[Jogo 4f451fce](https://github.com/yphelipe/Ilha-Viva/commit/4f451fce) · [PR 42, CI, APK e emulador](https://github.com/yphelipe/Ilha-Viva/pull/42) · [Rotina em vídeo](producao/m10r/rotina/rotina.mp4) · [Marcha lado a lado](producao/m10r/filme/marcha.mp4) · [Câmera lenta 0,25×](producao/m10r/filme/marcha_lenta.mp4)

A fazenda se organiza pelo trabalho do dia. Na saída de casa, siga a curva dos canteiros até a porteira. Entre pelo vão, sirva o cocho e desça até as portas do celeiro para abastecer o silo. A leste, o caminho gasto leva ao pasto. Volte ao anoitecer e observe as duas posições de descanso ao lado da entrada. A planta e as 50 marcações do mapa continuam disponíveis.

## O que mudou na cena

![Porteira, entrada, escovação e noite, sem reescala](producao/m10r/rotina/cortes.png)

[Referências por cena, problema observado e correção](producao/m10r/rotina/README.md) · [Trajeto e lotação](producao/m10r/rotina/ensaios.txt). Originais 03 e 52 para as portas e a horta, 48 para o porte relativo, 51 para o serviço com lotação máxima, 12 para o acesso à noite e 24 para o percurso produtivo. A prancha 48 mostra animais isolados. A régua humana vem da partida. Comparações visuais a partir do ZIP do catálogo e da [direção da ilha](DIRECAO_DE_ARTE_INTEGRAL.md), sem enviar suas imagens à geração.

| Critério | Resultado desta revisão |
|---|---|
| Conseguir chegar ao cocho com seis aves | Atende no Godot. Antes a entrada em (20,8) parava em (20,10). O corredor de manejo agora permanece livre. |
| Identificar a zebu durante a escovação | Atende no percurso gravado. Dois girassóis perdem opacidade só durante o encontro e voltam ao sair. |
| Ver a lateral e a entrada do celeiro ao entardecer | Abaixo na versão antiga. Às 18h a mediana de luminância no recorte do telhado [85,40,101,49) passou de 29 a 56 e na lateral [77,60,87,74) de 37 a 77. Mesma câmera, sem clarear o campo inteiro. Parecer artístico em aberto. |
| Movimento sem arrasto | A mediana atingiu a meta inicial de até 1 px em apoio. O p95 do contorno ainda excede 1 px. As trocas de vista estão na prancha de curvas. |
| Equivalência estética e benefício frente à referência comercial | Sem evidência de superioridade. O vídeo mede a melhora sobre a versão anterior do Ilha Viva. |

## A mesma fachada na encomenda e na fazenda

Comparação de 2dd63507 com 4f451fce. O sucessor dedf5060 trouxe os documentos e o piloto regional separado da partida. Todas as capturas têm 585 × 270 pixels com HUD e clima nublado. A mercearia fecha à noite. A prova das 21h usa a mesma interface pelo catálogo da estrada. As cópias de inspeção fixam relógio e lote. A rotina em vídeo usa a passagem normal do tempo.

| Cena | Antes | Revisão |
|---|---|---|
| Prévia 08h10 | ![antes em História](producao/m10r/antes/feminino_previa_zebu_dia.png) [Vida Livre 1×](producao/m10r/antes/masculino_previa_zebu_dia.png) | ![depois em História](producao/m10r/depois/feminino_previa_zebu_dia.png) [Vida Livre 1×](producao/m10r/depois/masculino_previa_zebu_dia.png) |
| Confirmação 08h10 | ![antes em História](producao/m10r/antes/feminino_recibo_zebu_dia.png) [Vida Livre 1×](producao/m10r/antes/masculino_recibo_zebu_dia.png) | ![depois em História](producao/m10r/depois/feminino_recibo_zebu_dia.png) [Vida Livre 1×](producao/m10r/depois/masculino_recibo_zebu_dia.png) |
| Prévia 21h | ![antes em História](producao/m10r/antes/feminino_previa_zebu_noite.png) [Vida Livre 1×](producao/m10r/antes/masculino_previa_zebu_noite.png) | ![depois em História](producao/m10r/depois/feminino_previa_zebu_noite.png) [Vida Livre 1×](producao/m10r/depois/masculino_previa_zebu_noite.png) |
| Confirmação 21h | ![antes em História](producao/m10r/antes/feminino_recibo_zebu_noite.png) [Vida Livre 1×](producao/m10r/antes/masculino_recibo_zebu_noite.png) | ![depois em História](producao/m10r/depois/feminino_recibo_zebu_noite.png) [Vida Livre 1×](producao/m10r/depois/masculino_recibo_zebu_noite.png) |
| Fazenda 12h | ![antes em História](producao/m10r/antes/feminino_fachada_dia.png) [Vida Livre 1×](producao/m10r/antes/masculino_fachada_dia.png) | ![depois em História](producao/m10r/depois/feminino_fachada_dia.png) [Vida Livre 1×](producao/m10r/depois/masculino_fachada_dia.png) |
| Fazenda 18h | ![antes em História](producao/m10r/antes/feminino_fachada_tarde.png) [Vida Livre 1×](producao/m10r/antes/masculino_fachada_tarde.png) | ![depois em História](producao/m10r/depois/feminino_fachada_tarde.png) [Vida Livre 1×](producao/m10r/depois/masculino_fachada_tarde.png) |
| Fazenda 21h10 | ![antes em História](producao/m10r/antes/feminino_fachada_noite.png) [Vida Livre 1×](producao/m10r/antes/masculino_fachada_noite.png) | ![depois em História](producao/m10r/depois/feminino_fachada_noite.png) [Vida Livre 1×](producao/m10r/depois/masculino_fachada_noite.png) |

Régua do traço, nas mesmas horas da fazenda · [Casa às 12h](producao/m10r/regua/feminino_casa_d_dia.png) · [18h](producao/m10r/regua/feminino_casa_d_tarde.png) · [21h10](producao/m10r/regua/feminino_casa_d_noite.png).

O celeiro mede 144 × 88, com 128 × 86 ocupados. Teto em duas alturas, beirais sombreados, portas de travessa e ferragens, ripas com gradação de luz, pedra na base e janela com quatro vidros iluminados. A emenda das folhas está a meio pixel do eixo de passagem. Um fardo marca o limite sólido à esquerda. Na prévia e no recibo, 8.768 de 10.947 pixels diferem da base, inclusive 884 de 897 na área interna do telhado. [28 medições sobre 14 pares](producao/m10r/recortes.json) com a ferramenta do PR 43. A contagem por si só indica mudança.

## Quatro apoios

[Inspeção dos 640 quadros dos filmes anteriores](producao/m10r/analise/LEITURA_M10.md) · [Medição por casco e curvas](producao/m10r/analise/COMPARACAO_M10.md) · [Recortes RGB 1× sem perdas](producao/m10r/filme/chao_1x.mp4) · [Diferença de horários de chegada](producao/m10r/filme/trajetos.txt)

Os cascos antigos viajavam com o corpo, e na parada a altura saltava. A revisão usa três originais de repouso PixelLab. A lateral espelha para oeste e o Godot articula as quatro patas em coordenadas inteiras, preservando a escala. A fase vem do deslocamento efetivo antes do arredondamento. Em 10 px há quatro pousos espaçados de 2,5 px. Cada apoio dura 5,25 px. Na parada o ciclo congela e as pernas assentam em pares. As viradas preservam a fase e mudam a projeção. A passada mantém dois ou mais apoios nas 3.486 observações do trajeto.

| Deslocamento do centro do contorno em relação ao chão | Mediana antes → depois | p95 antes → depois | Pico antes → depois |
|---|---:|---:|---:|
| Apoios integralmente visíveis, 67 → 100 | 7,07 → 0 px | 8,50 → 1,50 | 8,56 → 2,00 |
| 44 intervalos no mesmo casco e instante | 3,08 → 0 px | 5,50 → 1,50 | 5,59 → 2,00 |

A medição desconta a câmera por marcos fixos no terreno. A âncora fica imóvel durante o contato na mesma vista. As silhuetas podem se tocar e alterar o centro visível da sola. A mudança brusca de projeção a 90° chega a 11,18 px no vídeo e 13,04 px no teste isolado. Os números de apoio contínuo excluem essa troca e as oclusões. Os vídeos mostram 732 pares nas mesmas posições, 20 quadros por segundo e 5 na versão lenta.

O ambiente bloqueou o [capítulo 25 de Game AI Pro](https://www.gameaipro.com/GameAIPro/GameAIPro_Chapter25_Animation-Driven_Locomotion_with_Locomotion_Planning.pdf) e a [página em português](https://docs.godotengine.org/pt-br/4.x/classes/class_animatedsprite2d.html). Foi possível conferir [o texto oficial do Godot](https://github.com/godotengine/godot/blob/4.6-stable/doc/classes/AnimatedSprite2D.xml) sobre preservar a fase ao mudar de animação e evitar meio pixel. A implementação é própria e usa Sprite2D com recortes.

## Compra, entrega e limites da prova

Godot 4.6.3, desktop. A suíte `tools/qa_animais_m10.sh` começa pelo menu em História e Vida Livre, com dados separados. Cancelamento, saldo e vaga insuficientes, reserva, toque duplo, reabertura na véspera e após entrega. Duas compras, 1.652 → 1.352 → 252 moedas, uma ave e uma zebu no dia 72. Outra partida compra ração, preserva três nabos regados e verifica as baias na volta. A lotação plena chega ao dia 147 com seis galinhas, duas zebus e 12 porções no silo. A recarga antiga reabria no pasto até os animais já recolhidos. Só salvamos o índice da baia ocupada, sem persistir a rota intermediária.

As duas carreiras somam 24 entradas e saídas pelos três lotes, passando pela soleira e pelo toque em cada folha. No retorno sem a jogadora por perto, 984,3 px em 70,75 s, uma chegada às 21h10, zero colisões. O vídeo com observação de perto inclui a espera pela passagem do jogador. O ensaio isolado a 4, 10, 20 e 60 Hz verificou 3.779 contatos e 624 solas em 156 quadros renderizados.

A suíte Android confere compra, entrega e acessos no APK por emulação. As medições de casco e os filmes deste documento são do Godot desktop. [Verificar o resultado do SHA no PR](https://github.com/yphelipe/Ilha-Viva/pull/42). Nenhuma medição física no S23. Aceite de Yan e pendências anteriores preservados. Ampliação das espécies reservada para M11.

## PixelLab

[Sete recibos, IDs, origem e hashes](../ledger/verificacao/m10_revisao.json) · [Originais](../art_candidatos/m10) · [Validação das texturas no pacote](../tools/texturas_m10.py). O guia de traço permitido foi a própria casa. Sem compra ou recarga.

| Pedido | Créditos | Saldo | Uso |
|---|---:|---:|---|
| celeiro_empena | 6 | 146,6 | Fachada na fazenda, prévia e confirmação |
| zebu_tres | 5 | 141,6 | Descartado por pernas fundidas |
| zebu_perfil | 5 | 136,6 | Leste e oeste |
| feno_baia | 5 | 131,6 | Canto do anexo |
| zebu_frente | 5 | 126,6 | Sul e par interno no norte |
| zebu_dorso | 5 | 121,6 | Descartado por apoios indistintos |
| zebu_norte | 1 | 120,6 | Norte, pedido síncrono sem UUID externo |

Saldo inicial 152,6. Consumo medido 32. Cinco originais em cena. Os 36 PNGs da zebu anterior e a fachada reprovada ficam fora da nova exportação. Sem música nova ou alteração de compressão. O APK de referência de 2dd63507 mede 41.810.600 bytes.

## Verificação do pacote e regressões

[Boot de 675e5f48](https://github.com/yphelipe/Ilha-Viva/actions/runs/50142719464/job/154624735385) · [Medições de importação e assinatura](https://github.com/yphelipe/Ilha-Viva/actions/runs/50142719464/artifacts/17156234822) · [APK de teste ARM64](https://github.com/yphelipe/Ilha-Viva/actions/runs/50142719464/artifacts/17156888897). O arquivo assinado de teste mede **41.810.600 → 41.787.672 bytes**, diferença −22.928 bytes, −0,022928 MB e −0,0548%. Cinco texturas distintas ocupam 8.896 bytes comprimidos. Conferência de remapeamentos, SHA e pixels no pacote passou. SHA-256 do APK extraído `017629a0162d8a68ed5a987fec747ae83993c02ddbee3930d05677e492787b80`. O PR mantém o resultado das compras e do perfil de desempenho do emulador separado do boot.

O [primeiro ensaio Android](https://github.com/yphelipe/Ilha-Viva/actions/runs/50142719464/job/154619071298) confirmou o protagonista, mas faltou a resposta ao gesto sobre Vida Livre. No Godot, em 1170 × 540, o toque (905,124) fica a um pixel físico do centro e foi confirmado. A repetição da etapa no emulador passou pelos três gestos no mesmo código, sem reenviar toques nem relaxar as asserções. A causa da intermitência segue em aberto.

A [regressão da praça](https://github.com/yphelipe/Ilha-Viva/actions/runs/50142719275/job/154619070311) exercitava uma copa fora da árvore da cena. A oclusão no jogo respeita a visibilidade da camada. A prova agora monta a copa no mundo, mantém as asserções anteriores e testa também a camada oculta, reaberta e novamente oculta. O ensaio local passou de 1 falha em 723 para 726 verificações sem erro em 336 dias. A correção da prova fica em `scripts/tests`, excluída pelo preset do APK. Nenhuma mudança na lógica de oclusão publicada em 4f451fce.

### Desempenho no desktop

Godot 4.6.3 em 1170 × 540, OpenGL por software, VSync desligado. Seis pares com ordem AB, BA, BA, AB, AB, BA após um aquecimento por versão. Mesmo save, 720 quadros de título e 1.260 de caminhada por versão. As duas cópias de 2dd63507 e 675e5f48 foram importadas do zero em diretórios irmãos. Tempos em milissegundos.

| Etapa | Base · mediana / p95 | Revisão · mediana / p95 |
|---|---:|---:|
| Montagem até o primeiro quadro | 1.301,39 / 1.697,36 | 1.476,21 / 1.838,72 |
| Continuar | 101,47 / 133,44 | 105,03 / 143,36 |
| Título | 7,68 / 17,96 | 8,11 / 23,89 |
| Caminhada | 29,76 / 53,97 | 29,11 / 54,62 |

A abertura ficou mais lenta nas duas séries, com apenas seis observações por versão em cada série e p95 igual ao máximo. No primeiro ensaio, com os caches de trabalho, a caminhada passou de 28,68 / 51,36 para 29,08 / 49,49. O sentido da diferença de caminhada se inverteu entre séries. Não há ganho consistente demonstrado. Investigar o carregamento inicial em uma medição dedicada.

[Compra por toque nas duas carreiras no emulador](https://github.com/yphelipe/Ilha-Viva/actions/runs/50142719464/job/154631996405) · [Capturas e saves](https://github.com/yphelipe/Ilha-Viva/actions/runs/50142719464/artifacts/17161130408). O Android em modo avião usou o mesmo APK do boot. A partir das partidas conquistadas até o balcão no Godot, confirmou cancelamentos, cobrança única mesmo no toque duplo, reabertura antes e depois de dormir, uma ave e uma zebu, saldo 252 e a mesma nova fachada nas três cenas. A telemetria no pasto registrou a pose de repouso voltada para o norte. Só o ensaio no Godot desktop mede os apoios e a volta noturna.

O perfil de desempenho ficou incompleto em duas execuções porque o ADB saiu com código 255 durante a leitura do log. O coletor agora pode reler o mesmo buffer até duas vezes dentro do prazo original. Saída parcial, ausência de marcador, erro de script ou falha persistente continuam reprovando o ensaio. Nenhum gesto é reenviado. A medição isolada usa o APK de 675e5f48 e o mesmo save, com hashes fixos. Ver os resultados finais no [PR 42](https://github.com/yphelipe/Ilha-Viva/pull/42).
