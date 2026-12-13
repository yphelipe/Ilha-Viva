# MM48 | Casa das Redes

## Primeiro checkpoint de arte

Base 573f4c4, primeiro piloto 153db3f. Regra permanente de aceite por Jarbas. A planta prevê pegada de seis por três células entre (85,60) e (90,62). Frente para o sul, bancada em (88,62). Reservados para a outra frente x70–71, y64–67. Nenhuma fusão dos Serões.

H2 arquitetura, PixFlux, ID local H2_casa_redes_mm48:sync, 822,6 → 821,6 créditos, custo 1. O [original preservado](../art_rejeitados/mm48/casa_redes_mm48.png) tem 98 × 74 px e SHA-256 3d0a13265600b3f3c2e32ba8edcee37a49b04be53f7fee644cbfb84b93488e13. A posição frontal e os apoios são legíveis, mas a chapa uniforme no telhado não descreve fibras, o interior não mostra redes e a bancada não comunica o serviço. Reprovado na triagem. Sem série. A casa à esquerda é régua local de comparação, fora da composição jogável. Nenhuma imagem de outro jogo ou da casa foi enviada à API.

[1×](evidencias/mm48/casa_redes_mm48_1x.png) · [2×](evidencias/mm48/casa_redes_mm48_2x.png). Base MM47 assinada de 40.626.033 bytes, 27 destinos. A medição da nova entrega aguarda a integração jogável.

## Triagem por função

Jarbas, responsável delegado pelo aceite, confirmou a reprovação do galpão e do pórtico. A próxima abordagem é modular. Nenhum rejeito será recortado, reaproveitado como referência ou reenviado.

- [Pórtico 1×](evidencias/mm48/portico_redes_mm48_1x.png) · [2×](evidencias/mm48/portico_redes_mm48_2x.png). Apenas 48 dos 96 px da frente. H2, 821,6 → 820,6.
- [Cavalete 1×](evidencias/mm48/cavalete_redes_mm48_1x.png) · [2×](evidencias/mm48/cavalete_redes_mm48_2x.png). Base oblíqua incompatível com a bancada. Reprovado. H3, 820,6 → 819,6.
- [Cofo 1×](evidencias/mm48/cofo_redes_mm48_1x.png) · [2×](evidencias/mm48/cofo_redes_mm48_2x.png). Abertura, tramas e cinta distinguíveis. Com 28 px ocupa quase duas células, em avaliação para o canto da venda. H2, 819,6 → 818,6.

## Fachada por componentes

Jarbas aceitou o cofo como cesto grande de chão. [Encaixe a 1×](evidencias/mm48/encaixe_1x.png) e [2×](evidencias/mm48/encaixe_2x.png). O canto de venda ocupa x −48 a −21, y −28 a −1 em relação ao pé. A bancada começa em −5. O cesto termina antes do corredor y63 e não acrescenta colisões. Cavalete recusado também por Jarbas.

**Proposta externa** [1×](evidencias/mm48/modulos_1x.png) · [2×](evidencias/mm48/modulos_2x.png). Rede pendurada na baia direita, faixa superior da cobertura de fibra, dois pés e balcão do acervo e o cofo. Sem redimensionamento. A cobertura é mais baixa que a telha provisória. A barra continua visível nos dois extremos. Só o cesto foi aceito.

- [Malha 43 × 33](evidencias/mm48/malha_pendente_mm48_2x.png). A trama deixa aparecer o fundo. Em avaliação. H2, 818,6 → 817,6.
- [Apoio](evidencias/mm48/apoio_canto_mm48_2x.png). Delicado demais para a carga, sem escora. Reprovado. H2, 817,6 → 816,6.
- [Beiral](evidencias/mm48/beiral_fibra_mm48_2x.png). Avaliar só a fibra dos 14 px superiores a 1×. O térreo miniaturizado não serve. H2, 816,6 → 815,6.
- [Prensa](evidencias/mm48/prensa_marinha_mm48_2x.png). Perspectiva diagonal, manivela pouco legível. Reprovada. H2, 815,6 → 814,6.

Ferramenta exclusiva desta frente, `tools/vistas_redes_mm48.gd`. A variável MONTAGEM48 aponta para art_candidatos/mm48 apenas no ensaio externo. VISTA48 recebe a pasta de saída.

## Decisão delegada e prova em jogo

Após 4e0a30a Jarbas confirmou o cofo, aceitou a malha e a faixa superior de fibra na composição modular e recusou a prensa e o apoio. Na versão integrada, [1×](evidencias/mm48/pronta_1x.png) e [2×](evidencias/mm48/pronta_2x.png), a área da fachada (240,124,96,56 no quadro a 1×) coincide pixel a pixel em RGB com a aprovação nos dois tamanhos. A prova tools/fibra_redes_mm48.gd exige correspondência exata dos 92 × 14 pixels superiores. O arquivo de 92 × 27 fica no acervo externo. A melhoria funciona com o tabuleiro e cesto do acervo. A forma definitiva da prensa segue pendente.

[Terreno](evidencias/mm48/terreno_1x.png) · [obra](evidencias/mm48/obra_1x.png) · [aberta](evidencias/mm48/aberta_1x.png) · [secagem](evidencias/mm48/secando_1x.png) · [ampliação à noite](evidencias/mm48/ampliada_1x.png) · [passagem atrás](evidencias/mm48/atras_1x.png) · [mapa](evidencias/mm48/mapa.png) · [guia](evidencias/mm48/pronto.png)

### Lote externo de cais e feira

[Comparar 1×](evidencias/mm48/cais_1x.png) · [2×](evidencias/mm48/cais_2x.png). Em tools/vistas_redes_mm48.gd, VISTA48 indica a pasta de saída. PILOTOS_CAIS48 com o caminho absoluto para art_candidatos/mm48 ativa apenas a comparação externa. A montagem aprovada de 4e0a30a agora é a fachada do jogo, dispensando a antiga variável MONTAGEM48.

- [Moita](evidencias/mm48/moita_salina_mm48_2x.png) H3 814,6 → 813,6. Folhas legíveis no acesso sudeste, sem as flores conspícuas pretendidas. Não classificar a espécie pela imagem.
- [Moirão](evidencias/mm48/moirao_amarra_mm48_2x.png) H3 813,6 → 812,6. Amarra visível na enseada. Verificar a altura em relação ao jogador.
- [Embrulho](evidencias/mm48/embrulho_feira_mm48_2x.png) H3 812,6 → 811,6. Folhas atadas para o lote pronto. A diagonal concorre com o cavalete na vista frontal.

Os três estão em avaliação, sem promoção. Foram 11 chamadas PixFlux a 1 crédito, 822,6 → 811,6. H2 arquitetura 4 e objetos 3. H3 objetos 3 e vegetação 1. Sem séries ou compras, reserva 300. Cinco reprovados, três em avaliação, três com uso aceito incluindo o recorte. [Parâmetros](../ledger/redes_mm48.json) · [IDs síncronos locais, custos e hashes de originais e arquivos](../ledger/redes_mm48_resultados.json). Sem tarefa local pendente. A API síncrona não forneceu uma fila global consultável. O teste de procedência confere as respostas reais e a presença das três peças no arquivo Android.

## Percurso e regressão

[Vídeo com HUD](evidencias/mm48/percurso.mp4) · [protagonista feminina](evidencias/mm48/percurso/feminino.md) · [protagonista masculino](evidencias/mm48/percurso/masculino.md). Godot 4.6.3 com OpenGL em desktop, 1170 × 540. O vídeo reúne 510 quadros dos trechos de atendimento a 20 fps. Para reproduzir, usar tools/rota_mm48.gd com ROTA_AVATAR, REDES_OUT e opcionalmente REDES_FILME em pasta vazia.

- Cenário preparado no dia 12 com três bagres e material para as duas obras. Cinco idas pela passagem norte, retorno pelo sul, quatro noites, oito operações. Toque direto e botão A, gesto cancelado e repetição imediata. Contorno à noite com chuva. Uma venda a 18, duas entregas a 42, dois adubos, uma ração. A rota da MM47 também pesca de fato.
- Guia de 135 passos, corredor livre ao redor das 18 células da casa. Dois saves reais da MM47, quatro da MM45. Acesso à feira, viveiro e canções preservado. Testes de estoque, mês, maré e reabertura com 27 recusas seguras. 49/49 suítes, oito testes de auditoria de conteúdo, gesto 60/60 e 36 paradas. Regressão de costa e fazenda concluída para ambos os avatares. Após o aceite, os dois percursos da Casa das Redes foram repetidos com as três peças ativas.
- Sem novas músicas. Permanecem 40 pedidos, 15 técnicas e seis canções. A entrega de peixe usa a banca existente. Nenhum processamento de milho ou laranja foi adicionado.

### Régua executável

A primeira CI de 0fd3ca9 acusou três classes ausentes. Integração corrigida medindo a área alfa de cada peça. O cofo de chão de 28 × 28 ocupa até duas células, separado do pequeno cesto de isca de interior. A malha de 43 × 33 cabe na classe varal. A fibra tem 86 × 14 visíveis no corte de 92 × 14. Mantidas as margens transparentes do original e as faixas anteriores. ESCALA_OK, PERSONAGENS_ESCALA_OK, FLUXO_API_OK e REDES_ARTE_OK no reteste local.

### Medição de 0e5b2e3 antes do cais

Execução 49123612422, 40.626.033 → 40.655.867 bytes (+0,029834 MB). Arte 531.741 → 533.501, áudio 10.285.193 → 10.285.193, dados 45.509 → 45.928 e scripts 830.417 → 847.309. 27 → 28 destinos. Faltam 359.344.133 para 400 MB. O jogo abriu no emulador. Depois de parar em y=173,630 o gesto corretivo atingiu y=177,498, alvo (7,12). Houve save e edição dos caminhos, mas faltou ANDROID_CULTIVO_OK. APK retido. A revisão passa a aguardar confirmação do slot e o término da ação efetivamente aplicada antes do próximo toque no emulador de depuração. Sem repetir A ou alterar os critérios do nabo, do save ou da retomada.

### Encerramento da primeira entrega e revisão de Jarbas no cais

Em 13c1382 a execução [49124601782](https://github.com/yphelipe/Ilha-Viva/actions/runs/49124601782) recuperou o registro da falha anterior. O solo em (7,12) estava lavrado e molhado, mas sem cultura. O teste corrigido registrou as seis confirmações de ferramenta e ação e validou o nabo regado, a reabertura e ambos os prólogos no emulador em modo avião. APK assinado ARM64 de 40.655.867 bytes (+0,029834 MB sobre a MM47), SHA-256 af9761da332f05ecf11024f69a7bd3a0f364da7ebd53ab71180be5e4f1762b40. Arte 533.501, áudio 10.285.193, dados 45.928 e scripts 847.729. 27 → 28 destinos. Esse APK precede a integração da moita e da amarra.

**Decisão final do cais.** Jarbas aceitou a moita e o moirão para os pontos previstos. O embrulho diagonal foi reprovado por esconder a trama. A prova externa de três peças permanece no histórico de e7f3b65. A ferramenta atual já não carrega essas candidatas. A entrega fica em cinco aplicações aceitas de onze pilotos, seis reprovadas e nenhuma pendente para a cena. O restante da imagem de fibra segue fora do jogo. Zero créditos adicionais.

[Antes e depois, dois protagonistas](evidencias/mm48/cais/README.md). Nenhuma edição do mapa ou das colisões nesta revisão. O teste tools/passagem_redes_mm48.gd usa PASSAGEM_REDES para a pasta de saída. As imagens e o vídeo da seção anterior documentam a entrega anterior ao cais.

## APK com o cais

Versão jogável bafea327186a60e6ebb2628cfbf6554147c2e8cc. [Boot 49125841324](https://github.com/yphelipe/Ilha-Viva/actions/runs/49125841324) · [APK ARM64 de teste](https://github.com/yphelipe/Ilha-Viva/actions/runs/49125841324/artifacts/16681805484) · [evidências Android](https://github.com/yphelipe/Ilha-Viva/actions/runs/49125841324/artifacts/16681328256) · [regressão da costa](https://github.com/yphelipe/Ilha-Viva/actions/runs/49125841257/artifacts/16681022448).

Medidas físicas do arquivo assinado, excluindo o ZIP de transporte. SHA-256 331b943f2b63d18c4ca02c8b8eac5d97004d1b417a4db31c1bfa793dd5fe15dc. O teste no emulador x86_64 API 35 com suporte a ARM64, em paisagem e modo avião, passou pela abertura, cultivo com os três contatos confirmados, save com nabo regado, retomada e dois prólogos. Sem permissão INTERNET. Os percursos até a Casa das Redes e o [vídeo do cais](evidencias/mm48/cais/volta.mp4) foram registrados no Godot de desktop. Não houve teste físico.

| Grupo | MM47 | MM48 antes do cais | MM48 com cais | Variação desde MM47 |
|---|---:|---:|---:|---:|
| Arte | 531.741 | 533.501 | 534.589 | +2.848 |
| Áudio | 10.285.193 | 10.285.193 | 10.285.193 | +0 |
| Dados | 45.509 | 45.928 | 46.011 | +502 |
| Scripts | 830.417 | 847.729 | 848.494 | +18.077 |
| APK completo | 40.626.033 | 40.655.867 | 40.660.407 | +34.374 |

Saldo da revisão sobre 13c1382 de +0,004540 MB. Sobre a MM47, +0,034374 MB (+0,0846%). Os demais grupos e a estrutura do pacote respondem por +12.947 bytes da variação. Não atribuir essa diferença a conteúdo jogável. O hash do áudio permaneceu idêntico. Mapa 27 → 28 destinos, guia 29 → 30. Faltam 1.996.928 bytes para o ganho de 5%, 4.965.626 para o de 5 MB e 359.339.593 para 400 MB. Não houve enchimento, mudança de compressão ou compra.

Os nomes dos cinco sprites aceitos foram conferidos no APK pelo teste tools/auditar_redes_mm48.py. A faixa cortada é a única parte embarcada do piloto de cobertura. As imagens integrais externas, os rejeitos, os recibos e os vídeos de QA permanecem fora da exportação.

[CI 49125841257](https://github.com/yphelipe/Ilha-Viva/actions/runs/49125841257) concluída com sucesso nos quatro trabalhos de bafea32, incluindo abertura isolada e primeiro quadro. No reteste local, 49/49 suítes, oito testes de auditoria, sete de sincronização e o conjunto completo da costa passaram. O checkpoint seguinte contém apenas documentação e vídeo externo à exportação.
