# MM33 | O trabalho de Vola e os abrigos de Tovo

A branch novo-rpg/mm22c-codex partiu de 9c242cb e avançou por ancestralidade para 4f563680c7285710d896afd0f8511742ef410a00 após [CI da consolidação](https://github.com/yphelipe/Ilha-Viva/actions/runs/49023350298). Produção PixelLab em 124774e e implementação em e41b50e. Mantidos receitas flexíveis, lotes mistos, iluminação, família e estados da MM32. Sem alterações no planejamento agrícola e nas previsões de Jarbas.

## Como jogar

Em uma carreira, abra **Planejar → Rotas → Vola e Tovo** ou **Diário → Hoje → Vila → Trilhas de Ria**. Escolha Guiar para seguir a orientação no HUD. A até duas casas do alvo, o menu volta ao caderno uma vez. A ação exige confirmação pelo botão do lugar. Após uma visita, Feito permite voltar ao destino se estiver longe. Os circuitos são independentes, sem reinício na virada da estação. As quatro primeiras paradas aceitam qualquer ordem.

|[Ronda de Vola](evidencias/mm33/vola.png)|[Abrigos de Tovo](evidencias/mm33/tovo.png)|
|---|---|
|Casa, separar uma espiga|Nascente, ouvir a rã-tomate das 17h às 23h|
|Pasto, preparar a base do saleiro com duas pedras|Lago, seguir o mergulho da ave das 6h às 11h|
|Pomar, testar uma laranja|Clareira, procurar o fody das 6h às 10h|
|Rancho, ajustar o cocho com duas madeiras|Enseada, observar a garça das 14h às 19h|
|Cozinha da praça, entregar das 8h às 18h|Acampamento, entregar das 6h às 20h|

Aves se abrigam na chuva e neve. O último horário de cada intervalo é exclusivo. As observações e obras de campo são narradas. Os efeitos persistem em progresso.stats. Não há nova construção física ou sprite de fauna nessas ações.

- Vola abre a [debulha](evidencias/mm33/debulha.png) no ponto exterior da cozinha. Uma espiga da mochila por três sementes, uma vez por dia no horário de atendimento. O custo de oportunidade na tabela base é 70 de venda contra 84 para comprar três sementes. Testar o equilíbrio em várias estações.
- Na varanda, a ronda usa exatamente a ração pendente de aves, pintos e zebus. Recalcula a quantidade antes de debitar. Se faltar, nada é debitado. Não usa silo nem substitui leite da bezerra, escova ou ordenha.
- Tovo libera descanso em qualquer dos quatro habitats, até 15 de energia uma vez por dia no conjunto. Mialy maior participa no texto. Há duas cartas, além de comentários contextuais da vila durante quatro dias.
- A caminhada usa deslocamento físico, com ciclos de 38 e 36 pixels para os protagonistas, 22 para Teo, 24 para Bento e 18 para Lúcia. Manter os pivôs e eventos de ferramenta. A velocidade de navegação continua independente. São decisões de ajuste para avaliar em dispositivo.

## Dez comparações

Mesma resolução de 960×540, câmera fixa, meio-dia de sol, primavera, mesma iluminação regional. Esquerda antes da intervenção visual, direita com a MM33. A montagem preserva o tamanho nativo de ambas as capturas. As manchas quadradas da base deram lugar a variação contínua. O mato ganha densidade por ambiente. Plantas baixas se agrupam ao pé das copas. A borda visual das trilhas incorpora trechos de gramado, sem apagar a grade lógica de caminho. Preservar a malha, a horta, os gatilhos, soleiras e pisos de serviço.

[Fazenda](evidencias/mm33/par_fazenda.png) · [Pasto](evidencias/mm33/par_pasto.png) · [Vila](evidencias/mm33/par_vila.png) · [Nascente](evidencias/mm33/par_nascente.png) · [Mata dos Baobás](evidencias/mm33/par_mata_baobas.png) · [Riacho](evidencias/mm33/par_riacho.png) · [Acampamento](evidencias/mm33/par_acampamento.png) · [Vale do Sul](evidencias/mm33/par_vale_sul.png) · [Rancho](evidencias/mm33/par_rancho.png) · [Costa](evidencias/mm33/par_costa.png)

[Elenco sem nomes](evidencias/mm33/elenco_south.png) e caminhada [frontal](evidencias/mm33/passo_south.png), [lateral direita](evidencias/mm33/passo_east.png), [esquerda](evidencias/mm33/passo_west.png) e [costas](evidencias/mm33/passo_north.png). Ensaio de quadros do acervo por tools/elenco_mm32.gd, separado das rotinas do mapa. A leitura dos dois protagonistas ainda é próxima. A marcha por distância não substitui a revisão dos rostos ou novos gestos.

## Avaliação de Yan

![Estudos externos dos irmãos e objetos](evidencias/mm33/irmãos.png)

Vola mede as coisas com as mãos e reconhece o moinho pelo som. Conferir cabelo curto, farinha nas maçãs do rosto, avental índigo e distinção de Ria. Tovo observa as margens em silêncio antes de falar, com rosto alongado e cachecol ferrugem. Propostas de espaços próprios continuam sendo o depósito seco do moinho e a varanda de reparos do pomar. Serviço, correio e horários estão ativos. Faltam sprites, caminhadas, rotinas residenciais e retratos em diálogo. Pilão e cípero devem ser avaliados pela escala e função. Conferir a [areia clara em cena](evidencias/mm33/ensaio_areia.png) contra a [costa atual](evidencias/mm33/costa.png), especialmente brilho e continuidade. A chave llll corresponde à areia neste retorno.

[Ledger](../ledger/pixellab_ledger.json) e [manifesto](../godot/art/MANIFEST.json). Saldo 856,6 → 844,6. Doze créditos, reserva 300. Uma chamada recusada por área mínima custou zero. Nove sprites e três famílias de dezesseis tiles. Os três jobs assíncronos foram consultados por ID e concluídos. Totais acumulados H2 personagens 38,2/40, objetos 6/20, H3 vegetação e terreno 11/30, fauna 6/30. Nenhuma arte promovida.

- Candidatas externas, dois retratos, dois objetos vegetais ou de trabalho e dezesseis peças de areia.
- Rejeições, ravinala e pandano sem anatomia reconhecível, fody amarelo e grande demais, nassa semelhante a cabana, bloco de laterita alto. [Ferralita rejeitada](evidencias/mm33/ensaio_ferralita.png) por contorno magenta e centro uniforme. Restolho rejeitado por seis cores comuns nas extremidades. As duas famílias rejeitadas somam 32 tiles.
- Preservar a trava de interiores e fachadas, o tratamento individual por ambiente e os pilotos separados. Ria, Soa e Mialy permanecem sem nova implantação física. Aprovação visual, teste em aparelho físico e ajustes de fauna animada continuam pendentes.

## Reproduzir

Godot 4.6.3. A CI executa scripts/tests/mm33_tests.gd com MM33_OUT, verificando as dez áreas, cartas, custos, etapas e recarga. Localmente 426 verificações gráficas. Para repetir os pares, usar as capturas congeladas em evidencias/mm33/antes e a mesma pasta de saída com MM33_RAIZ apontando para a raiz do repositório. Executar tools/revisao_mm33.gd com caminho absoluto e --path godot. O ensaio de ferralita foi retirado após a rejeição. O teste de oclusão verificou 1010 grupos. Os resultados de procedência e automação não concedem aprovação artística. Conferir CI e boot Android do checkpoint.

## Regressão do corredor da nascente

Após 498c4f8, o percurso físico adicional reproduziu quatro bloqueios com horário mantido às 10h nos dias 1 e 85. Teo ocupa a célula (65,9). O guia de 96 células não encontrava o desvio até (71,19), que exige visitar 345 células. O limite passa a 480 quando faltam mais de oito passos. A busca curta permanece junto ao destino. Nenhuma posição de morador, colisão ou porta foi alterada. O teste percurso_mm33_tests.gd percorreu as dez paradas em quatro estações com o relógio avançando e com a hora mantida. Foram 948 e 1004 passos respectivamente, sem falha ou entrada involuntária. Usar o APK do commit da correção.
