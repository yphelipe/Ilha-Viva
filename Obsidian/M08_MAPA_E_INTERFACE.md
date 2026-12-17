# M08 · Encontrar a mercearia e voltar à fazenda

[PR 42](https://github.com/yphelipe/Ilha-Viva/pull/42) · base 3569c494 com as decisões posteriores a 423c171e · código 7c99318a · Godot 4.6.3 · 17/12/2026

## Em jogo

Toque em **Mapa**. O ponto azul indica a posição atual. Toque na loja para consultar a caminhada. **+** aproxima o bairro e depois a rua. **Aa** esconde os nomes para ver o terreno. **Eu** ou o retrato recentralizam a carta. Abrir a lista e voltar preserva o zoom, a posição da carta e o destino em análise. **Guiar** mostra a primeira curva no campo. Para inspecionar outro destino, abra o minimapa. **Desfazer** volta à rota que estava em uso. **Fechar** sai sem alterar o trajeto. **Parar** encerra a orientação. As salas usam a posição de retorno de sua própria porta.

A despensa apresenta quantidades de origem e destino antes de mover uma pilha parcial ou abreviada. Se o estoque mudar antes de confirmar, é preciso consultar de novo. Em **Diário**, **Ver prazo** abre o dia do pedido. A aba ativa e o dia selecionado recebem a moldura de madeira do painel. Com a carta aberta, controles inativos e partes do relógio já não aparecem cortados nas laterais.

## Comparações de cena

Capturas diretas do Godot em Linux com entradas sintéticas pela janela. À esquerda, 3569c494. À direita, a M08. Os pares usam os mesmos cenários, câmera, perfil, horário e tamanho de janela. A água e os personagens têm animação. A barra do campo está visível no par de navegação e dá lugar aos controles do menu quando há um painel aberto.

| Vista a 1× · 585 × 270 | Antes | Depois |
|---|---|---|
| Ilha | ![Antes](producao/m08/antes/ilha_feminino_585.png) | ![Depois](producao/m08/depois/ilha_feminino_585.png) |
| Bairro | ![Antes](producao/m08/antes/zoom_feminino_585.png) | ![Depois](producao/m08/depois/zoom_feminino_585.png) |
| Rua | ![Antes](producao/m08/antes/rua_feminino_585.png) | ![Depois](producao/m08/depois/rua_feminino_585.png) |
| Segundo protagonista | ![Antes](producao/m08/antes/ilha_masculino_585.png) | ![Depois](producao/m08/depois/ilha_masculino_585.png) |
| Guia da mercearia | ![Antes](producao/m08/antes/guia_585.png) | ![Depois](producao/m08/depois/guia_585.png) |
| Mochila | ![Antes](producao/m08/antes/mochila_585.png) | ![Depois](producao/m08/depois/mochila_585.png) |
| Diário | ![Antes](producao/m08/antes/diario_585.png) | ![Depois](producao/m08/depois/diario_585.png) |
| Calendário | ![Antes](producao/m08/antes/calendario_585.png) | ![Depois](producao/m08/depois/calendario_585.png) |
| Guardar | ![Antes](producao/m08/antes/despensa_585_guardar.png) | ![Depois](producao/m08/depois/despensa_585_guardar.png) |
| Retirar | ![Antes](producao/m08/antes/despensa_585_retirar.png) | ![Depois](producao/m08/depois/despensa_585_retirar.png) |

[16∶9 antes](producao/m08/antes/ilha_feminino_480.png) · [depois](producao/m08/depois/ilha_feminino_480.png) · [Mercearia a 2× antes](producao/m08/antes/loja_masculino_1170.png) · [depois](producao/m08/depois/loja_masculino_1170.png) · [Janela de 2340 × 1080](producao/m08/depois/ilha_feminino_2340.png) · [Pedido](producao/m08/depois/pedido_585.png)

## Direção e procedência

A [fachada da varanda](producao/m05/depois/varanda610.png) orientou os contornos escuros, a leitura de madeira, a luz nos cantos e a sombra das molduras. A aproximação mostra as próprias fachadas do mundo. Fora da carta, o minimapa recorta a textura da região e acompanha a curva do guia. A composição mantém as proporções dos edifícios ao mudar a escala cartográfica. O retrato de posição usa o quadro em repouso do avatar na resolução de origem. Painel, texturas da ilha, ícones e protagonistas provêm do [acervo PixelLab](../godot/art/MANIFEST.json). Pontos e linhas mostram dados da partida. Não foram criadas imagens novas ou usados pixels externos. Zero pedidos e zero débitos. GET de saldo pelo cliente do projeto retornou 156,6 em 17/12/2026 às 00h12 de Brasília.

Consultei o [catálogo](MM40B_83_REFERENCIAS.md) e a [régua](REGUA_VISUAL_83.md). Nos originais 19 e 82 do ZIP, vias e água organizam a orientação. Em 10, 16, 65 e 76, as ferramentas ficam à margem da ação. Apliquei esse princípio ao recorte junto ao relógio, com prioridade para o personagem e os avisos. A consulta direta ao [índice](https://stardewvalleywiki.com/Category:Images), [controles](https://stardewvalleywiki.com/Controls), [inventário](https://stardewvalleywiki.com/Inventory) e [mapa](https://stardewvalleywiki.com/Map) falhou com 403 do proxy. Nenhuma conclusão foi atribuída a páginas inacessíveis. [Revisão pendente fora da M08](REVISAO_VISUAL_EM_CENA.md).

## O que foi medido

- [Registro de cena](producao/m08/godot.txt) · 156 gestos de mapa por protagonista. Janelas de 480 × 270, 585 × 270, 1170 × 540 e 2340 × 1080. Na vista 585, os dois personagens consultaram os 50 destinos e as duas paradas de leitura, além de 16 fachadas. Conferência da origem e fim dos caminhos, das caixas de texto e dos botões, da posição de retorno da mercearia e da igualdade do estado salvo antes e depois da consulta.
- Em 585 × 270, os atalhos Mapa e Menu medem 32 × 20 unidades lógicas, as abas têm 20 de altura, Fechar mede 44 × 20, os controles laterais 28 × 28 e o minimapa 106 × 58. Os pontos do panorama são próximos. A lista e o zoom são alternativas à seleção precisa. Sem medição de alcance com a mão em aparelho físico.
- No campo, movimento nos dois sentidos, guia e centralização sem perder recursos. Minimapa oculto durante pesca, nos interiores e nos conflitos medidos. A transição para o diário, descobertas, memórias, Vigia e calendário retirava botões da árvore durante o toque. A nova prova de menu passou com 62 toques incluindo nomes de 14 caracteres, pedido, prazo, dia de vencimento e virada do ano.
- A despensa usou estados sintéticos perto do limite real, em saves isolados. Guardar 3 de 10 deixou 7 e retirar 2 de 6 deixou 4. Foram verificados os dois saldos, as unidades selecionadas, a desistência, a reconfirmação após alteração, a repetição e duas recargas por caso. Nenhum novo formato de save.
- Reproduzir com o bloco M08 de [ci.yml](../.github/workflows/ci.yml) em projeto importado. Para reproduzir a base, apontar os mesmos scripts externos à árvore 3569c494 com M08_BASE=1, MINI_M08_BASE=1, MENU_M08_BASE=1 ou M08_ANTES=1 conforme o ensaio. Não usar saves de produção.

## Android e fila

O [workflow de boot](../.github/workflows/android-boot.yml) exige assinatura, pacote ARM64 offline e emulador API 35 em modo avião. O percurso da M08 confere os gestos, os quadros, as duas ampliações e a troca de guia após a Vigia. A base assinada 423c171e mede 41.731.498 bytes. Os [resultados de execução e artefatos do SHA entregue](https://github.com/yphelipe/Ilha-Viva/pull/42) são publicados separadamente das capturas de desktop. A medição dos scripts usa membros comprimidos distintos do APK, exclui mídia, metadados e motor e não equivale à certificação de conteúdo útil.

M08 permanece parcial até verificação física no Galaxy S23 e revisão visual. Sem merge. A próxima inédita é M09. As demais pendências estão no [painel](00_MISSOES.md).

## Caminhar seguindo a carta

[Vídeo do Godot em Linux](producao/m08/percurso-godot.mp4) · [Percurso reproduzível](../tools/percurso_mapa_m08.gd) · [Volta à Casa das Redes](producao/m08/volta_mapa.png)

A protagonista em História e o protagonista em Vida Livre saíram de (7, 9). O teste lê a direção indicada pelo guia e arrasta o analógico virtual. Foram 54 células até a mercearia em (50, 18) e 55 até a soleira em (7, 8). A posição marcada coincidiu com os pés nos 732 passos de simulação de cada partida. Foram 26 partidas ou mudanças de rumo por pessoa. O dinheiro, a energia e a mochila ficaram intactos. O vídeo da protagonista mostra a janela de 1170 × 540 a 15 quadros por segundo, com pausas para ler os controles. A mesma caminhada integra a CI com os dois perfis.

A [primeira CI](https://github.com/yphelipe/Ilha-Viva/actions/runs/49965948152) expôs uma leitura prematura do teste da Casa das Redes. O botão voltava à carta depois do processamento do toque. A prova agora aguarda o mesmo quadro das demais telas e confere ainda escala, origem, seleção, último passo da rota de 135 células e estado salvo. O percurso passou localmente no Godot 4.6.3.

O [primeiro ensaio Android de 1d96c4d0](https://github.com/yphelipe/Ilha-Viva/actions/runs/49965948114) passou com o APK ARM64 assinado de 41.748.039 bytes, em modo avião no emulador API 35 x86_64 com suporte a ARM64. O pacote cresceu 16.541 bytes sobre 423c171e, dos quais 15.665 nos sete scripts exercitados, com arte e áudio idênticos. O emulador confirmou mercearia, duas aproximações, retorno, Vigia e troca de guia. Para o segundo ensaio, consultar os artefatos do último SHA no PR. Não houve alteração de jogo após essa primeira prova.

## Repetição e encerramento das cenas

A [segunda prova Android](https://github.com/yphelipe/Ilha-Viva/actions/runs/49967794417) passou em 8daaad57 com os mesmos 41.748.039 bytes. A [regressão da Casa das Redes](https://github.com/yphelipe/Ilha-Viva/actions/runs/49967794388/job/154018417940) também passou. Na etapa de interface, o processo terminou com falha. O proxy recusou a leitura do log detalhado do runner. Ao repetir o bloco em Linux, a caminhada chegou às duas portas, mas o Godot ainda retinha a música de primavera e o som dos passos ao sair. Os ensaios agora liberam os canais depois da última asserção e aguardam o encerramento do áudio antes de descartar a cena. A CI reprova também o aviso de instâncias retidas e identifica o ensaio nas anotações. Não mudou o áudio do jogo.

Em um ensaio adicional de desktop a 2340 × 1080, cada avatar executou 93 gestos com coordenadas inteiras na janela, incluindo seleção dos 52 alvos e 16 fachadas. Não se somam aos 156 do roteiro padrão. O teste de desempenho em Linux com renderização por software a 1170 × 540 passou com 3.956 nós antes e depois de 25 ciclos de menus. Em 100 ciclos, num ensaio separado, a diferença final foi de um nó e 52 objetos, dentro dos limites da suíte. Os números não medem o desempenho do telefone.
