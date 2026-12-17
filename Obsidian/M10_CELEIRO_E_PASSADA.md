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
