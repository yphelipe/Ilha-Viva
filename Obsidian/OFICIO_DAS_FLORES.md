# Ofício das Flores

Experimento sobre 8e470ce da #27. Destino da flor e do saber de Tramas após entregar o primeiro cesto. O jogador escolhe um insumo recorrente da fazenda. Sem dinheiro, venda de intermediários, consumo de energia extra ou nova instalação Android. Permanece fora da promoção do #15.

## Para jogar

1. Entregue o cesto de Tramas no pomar ou na costa. No quadro da vila abra Tramas → Ofício das Flores. Os dois destinos antigos liberam o mesmo trabalho. A florada pode vir antes.
2. Siga o mapa para o cabo. Na areia, leia a placa junto ao pandano. Cruze o istmo até os hibiscos da encosta. Com a mão, leve pólen de um ao outro. O doador perde o destaque, o receptor fecha em botão e abre com duas flores na manhã seguinte.
3. Colha e visite Lúcia das 8 às 20h. No cesto central do balcão, gaste uma flor para tingir a vitrine. A colheita desbloqueia a encomenda. A flor é a silvestre comum da mochila, sem rastreamento de origem por unidade.
4. Em tempo seco, Lúcia confere o vaso depois das 20h, até 21h30, entre o banho e a tecelagem. Feira, agenda e Marés têm prioridade. Não é preciso esperar por ela. No dia seguinte tire fio no pandano da costa e teça a peneira no balcão.
5. Ao lado da casa, escolha onde fixar a trama. A ação é definitiva. Esquerda produz um adubo para plantar, direita produz duas rações para as aves. Aparas dão a primeira carga. Retire após uma noite. A peneira aceita mais uma flor três dias após a retirada e entrega na manhã seguinte. Lote cheio fica no lugar se a pilha não comportar tudo.

## Inventário acessível

| Região | Já disponível | Acréscimo testado |
|---|---|---|
| Cabo | istmo, par de hibiscos, guia | 1 placa contextual, estados de botão e abertura, pista no mapa |
| Vila | quadro, loja e moradora | 1 ficha de percurso, 1 posto interior com 2 serviços, vitrine tingida e visita de Lúcia |
| Costa | pandano de Tramas | 1 coleta de fio para a encomenda |
| Fazenda | dois arbustos | 1 peneira por save em 1 de 2 apoios, com reposição e retirada |

Mantidas 5.174 casas conectadas e 33 destinos cadastrados. Marcas temporárias não somam destinos. Nenhuma casa ou personagem novo. O posto ocupa o balcão existente sem substituir o catálogo lateral. Usa PixelLab próprio do pacote, incluindo cesto, malha, cofo, flores e placa. A malha e o cofo são aproximações visuais. Para separar uma tinturaria faltam fachada com porta e vitrine em escala 16 px, piso e paredes recortados para a planta, tear frontal, cuba, meadas seca e molhada e peneira rasa vazia, carregada e pronta. Não houve geração, gasto ou importação.

## Percurso e verificações

Godot 4.6.3, OpenGL, carreira livre clássica, 250 moedas e 12 sementes. Em tools/rota_oficio.gd o planejador conduz os trechos, a rotina orienta a mão, simula direcional e A e acelera passos de relógio. Sem injetar itens, saldo, posição ou dias. Duas carreiras independentes com entregas e polinizações inversas. D1 secagem, D2 cesto e cruzamento, D3 flor, banho e conversa às 20h40, D4 fio, tecelagem, escolha e reabertura, D5 retirada. Outra florada D6–7, bloqueio D7, reposição D8 e segunda retirada D9. Resultado incremental de duas retiradas por carreira, 2 adubos ou 4 rações. O adubo do primeiro cesto é separado. Não se mediu produtividade de uma safra.

A rotina compara inventário, progresso, posição e local após salvar. Também verifica ação dupla e contexto vencido. Dois saves da #27 carregaram no dia 2 junto à casa com uma flor. Em tools/limites_tramas.gd os negativos sintéticos cobrem loja fechada, falta de flor, pilha com só uma vaga para duas rações, repetição e datas inválidas. Regressão de borda de água, câmera e ida e volta em tools/rota_cabo.gd.

Inspeção visual de capturas automatizadas, sem sessão manual livre. Na primeira passagem a frase flutuava sobre o relógio e cortava à direita. A placa agora usa a faixa de leitura. O balcão usa a faixa inferior e a captura aguarda o fim da mensagem anterior. A leitura visual não substitui o aceite de arte nem um telefone físico.

[Placa 1×](evidencias/oficio/istmo_1x.png) · [2×](evidencias/oficio/istmo_2x.png) · [Botão](evidencias/oficio/fechado_1x.png) · [Colheita](evidencias/oficio/colher_1x.png) · [Balcão](evidencias/oficio/banho_oficio_1x.png) · [Visita](evidencias/oficio/visita.png) · [Vitrine](evidencias/oficio/vitrine_1x.png) · [Escolha](evidencias/oficio/instalar_oficio_1x.png) · [Adubo](evidencias/oficio/primeira_1x.png) · [Reposição](evidencias/oficio/repor_oficio_1x.png) · [Ração](evidencias/oficio/retirar_oficio_1x.png)

O ensaio Android usa a partida feminina de desktop no dia 5, modo avião e A no emulador. Consultar na PR o resultado da execução e os bytes físicos e úteis da 0.1.66-debug. Referência consecutiva 0.1.65-debug de 40.925.577 B. Referência fixa MM48 de 40.660.407 B.

## Diagnóstico de marcha

No [ABBA com o mesmo emulador](https://github.com/yphelipe/Ilha-Viva/actions/runs/49311436708) foram 20 trechos úteis por versão, 301 intervalos cada. Mediana dos p50 de 193,38 ms (#26) e 198,095 ms (#27). Chamadas de desenho de 218,5 para 244. A lentidão antecede a extensão e o trabalho de desenho cresceu. Ocultar os 34 objetos do cabo na sonda desktop da candidata reduziu 245 chamadas a 217. A solução mantém as plantas e une apenas os dois contornos de cada sombra local, chegando a 236 chamadas com todos os objetos visíveis. A prova tools/sombras_cabo.gd mostrou 20 → 10 chamadas em dez espécies, sem diferença RGB em llvmpipe. Resultados do novo par Android e limites na PR.
