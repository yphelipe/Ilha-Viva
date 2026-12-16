# Ilha Viva | Da varanda à volta depois dos créditos

[Voltar às missões](00_MISSOES.md) · [Diário](00_DIARIO_DE_BORDO.md) · [GDD](GDD_FAZENDA.md) · [História e escolhas](HISTORIA_E_ESCOLHAS.md)

**16/12/2026 · Guia de execução da fila existente.** Para saber o que fazer agora, seguir o painel gerado por [tools/missoes.py](../tools/missoes.py). Cada seção abaixo explica critérios que já estão na [fonte da fila](../tools/escopo_ilha_viva.txt). Não abrir uma segunda fila nem dar baixa por leitura deste documento.

**Como ler a referência.** Partida editada enviada por Yan, “Fiz 100% de Stardew Valley... e perdi TODA a sanidade”, 360p, 03:06:54. Amostragem visual do início à cartela final em 03:06:53, com ampliações de cenas selecionadas. Os horários indicam posições no vídeo. Os cortes comprimem dias, o contador de conquistas e as metas sobrepostas pertencem à edição. Uma imagem de uma grade, por exemplo, mostra uma prévia. A verificação de saída livre é uma proposta nossa. Os testes descritos aqui ainda precisam ser jogados.

**Primeira entrega da M05.** Sair da casa inicial, encontrar o galinheiro e a trilha, reconhecer moinho e padaria antes de abrir os menus e voltar pela mesma porta. Registrar a viagem com os dois protagonistas e a interface do celular. Depois cobrir o restante dos edifícios. A M14 completa e mede a cadeia produtiva. Conferir o que já está integrado na ponta de [#40](https://github.com/yphelipe/Ilha-Viva/pull/40) antes de refazer peças.

## Vila

**M02, M04 e M05.** Em 00:02:45 e 00:03:00 a porta dá para o terreno de trabalho. Em 00:12:15 e 00:13:45 há interiores com separações e áreas de uso distintas. Em 00:20:15 a plantação é visível da entrada. Em 02:25:45 a posição das estantes, mesas e peças expostas diferencia áreas do mesmo prédio.

| Trecho a percorrer | Interação que identifica o lugar | Quando reprovar |
| --- | --- | --- |
| Varanda, canteiro e galinheiro | Localizar pela vista da porta a terra útil e o caminho para a água. Aproximar-se das duas entradas do galinheiro. | Vegetação obriga a limpar antes de plantar, o telhado corta a casa ou o personagem parece flutuar. |
| Mercearia, casa de Teo e oficina | Comprar e desistir no balcão, localizar redes e descanso, circular em volta da bancada de Bento. Testar as seis peças da M02 separadamente. | Sacos tapam a soleira, surge a antiga escada sob Teo ou as toras bloqueiam a frente de Bento. Conferir [o adendo da M04](M04_CIRCULACAO_E_COMANDOS.md) antes de interpretar a pendência histórica. |
| Moinho do Ribeirão e padaria | Identificar roda, moega e retirada dos sacos. Passar pelo vão até o forno e voltar à banca. | A cor é a única diferença, o móvel parece utilizável mas não responde, a porta da rua desemboca numa parede ou a saída reabre a sala. |
| Sobrado, ruína, anexos e demais serviços do inventário atual | Para cada estado, confrontar fachada, dimensão útil, pavimento, quintal, divisórias e destinos reais. Indicar o motivo de uma entrada indisponível. | Uma escada promete um piso sem destino, as paredes mudam sem explicação ou a troca de estado prende o jogador. |

Repetir ida e **volta** por toque e analógico, inclusive entre 12h30 e 14h na passagem de Teo. Esperar o morador se aproximar, interromper a rota, sair e retomar. Filmar os pés, a sombra e o instante de troca de cena. Comparar antes/depois com a mesma luz. Registrar à parte a segunda passagem à noite. Usar [referências de serviços e moradia](https://stardewvalleywiki.com/Carpenter%27s_Shop) para conferir a separação entre balcão e área privada.

## Paisagem

**M06, M07 e M26.** Às 00:09:15 há uma passagem estreita sobre a água. Às 00:45:15, 00:45:45 e 00:48:45 a pescaria ocupa um cais à noite, uma margem com plantas e um cais sob chuva. Em 01:16:30, 01:21:15 e 01:27:00 a fazenda muda com a folhagem, a chuva e a casa. Em 01:44:00 e 01:45:00 é possível ler caminhos e pontes no inverno. Em 01:58:15 marcas na areia orientam o deslocamento.

- Da fazenda à Lagoa, fazer a abertura da mata revelar a água. Alternar juncos rasos com pontos livres de pesca. Na Foz, conferir raízes, areia e apoio das duas pontas do tablado nas duas marés. Voltar pela trilha sem depender do minimapa.
- Repetir um enquadramento por estação. No outono, distinguir chão alaranjado, solo recém-cavado e trilha. No inverno, ler o limite do gelo e indicar um local de pesca disponível quando a Lagoa fechar. Não abrir caminho por acidente só porque mudou a textura.
- Anotar a previsão à noite e conferir no dia seguinte chuva, rega, vento, presença do morador e locais de pesca. Em 01:30:15 e 01:34:00 a luz ajuda a localizar vendedor e porta. No teste de Ilha Viva, manter legíveis a pessoa, a boia e a entrada sem clarear a tela inteira.
- Em M26, usar paleta por material da M01, duas origens, HUD visível e câmera 1×. Fixar primeiro ângulo, hora, estação e evolução do prédio. Depois variar um fator por vez. Registrar o que mudou com o [clima](https://stardewvalleywiki.com/Weather) e o que mudou pela reforma.

## Lavoura

**M08 e M09.** O baú e a mochila aparecem juntos em 00:30:15 e 01:19:15. A oferta de sementes mostra tempo e estação em 00:31:45 e 01:02:45. Às 01:24:45 uma ação é recusada com explicação. Em 02:02:00 há condições de espaço para a muda. Em 02:16:30 e 02:26:00 as informações distinguem colheita pronta de cultivo em andamento.

1. Na mercearia de Lúcia, conferir preço total, estoque, saldo restante, dias para produzir e última janela útil. Para cultivo recorrente, separar a primeira colheita das seguintes. Só mostrar condição de espaço, suporte ou adubo quando se aplicar ao item.
2. Na varanda, inspecionar com o dedo, cavar, semear e regar a mesma célula. Testar vizinho lateral, canto e diagonal. Confirmar borda contínua, solo úmido legível e nenhuma alteração na grama ao redor. Um toque inválido explica o requisito e mantém energia, saldo e inventário.
3. Plantar milho e abóbora em datas de limite. Comparar a previsão de colheita com o resultado após dormir, na chuva e na virada de estação. Repetir na estufa nas condições previstas para ela. Em 01:34:30 a 01:35:15 vê-se o percurso do baú ao cultivo interno.
4. Abrir baú com uma pilha quase cheia e os outros espaços ocupados. Transferir mais do que cabe. Somar quantidades antes e depois, conferir excedente e fechar sem repetir o toque no mundo. Abrir e fechar mapa, diário e mochila sem alterar o destino. Verificar PT-BR com nome comprido e zoom.

A consulta sobre [cultivos](https://stardewvalleywiki.com/Crops) orienta a previsão da colheita. Os [controles móveis](https://stardewvalleywiki.com/Mobile_Controls) orientam a comparação entre toque e analógico. Usar calendário, regras e controles da ilha.

## Obras

**M10 a M13.** Em 00:34:45 a 00:35:00 a escolha de construção antecede a grade de ocupação. Em 00:39:00 e 01:05:30 aparecem função, recursos e duração. Às 01:12:30 seleciona-se um prédio existente. Às 01:15:15 e 01:54:45 a 01:55:00 aparecem abrigo, identificação e ficha do animal. Em 02:51:00 a 02:51:15 a falta de material e a posição são visíveis antes da confirmação.

| Situação | O que mostrar antes | O que comprovar ao reabrir |
| --- | --- | --- |
| Galinha ou zebu com Lúcia | Nome do abrigo, custo, vaga livre já descontadas as reservas, alimentação e dia de chegada. | Cancelar preserva saldo. Comprar a última vaga bloqueia outra reserva. Na chegada há um animal no abrigo certo, com o vínculo e o nome quando aplicável. |
| Cuidado das aves | Cocho, ninho, poleiro e pátio consultam o mesmo lote. | Servir dentro, conferir fora, recolher ovo e tentar de novo no outro espaço. As contagens de alimento e produto fecham. |
| Reforma com Bento | Distinguir prédio a reformar, materiais faltantes, prazo, capacidade atual e futura. | Na ampliação do galinheiro conferir a reserva de lenha da oficina. Quando as toras saírem, seu obstáculo também precisa sair. |
| Instalação nova | Quando a posição for livre, indicar a área ocupada por células, conflito, porta e percurso até a trilha. Em local fixo, revisar a implantação existente. | Recusar obra que cabe mas isola a porta. Cancelar sem débito. Confirmar outra vez e obter uma única construção utilizável. |
| Casa e cozinha | Mostrar o ganho concreto do colchão, quarto, ampliação e cozinha. Distinguir móvel, cômodo e conjunto. | Testar sono, acesso aos móveis, ingredientes, prato e energia depois da reforma. Comparar fachada e interior com a planta e o nível adquirido. |

Exemplo reproduzível da rota inicial em [aves_sem_vara.gd](../tools/aves_sem_vara.gd) na base estudada. Das 250 moedas, gastar 24 com ração deixa 226. Para a galinha de 300 ainda faltam 74. Calcular pelo catálogo atual e não cobrar outra ração já comprada. Conferir as variantes da carreira separadamente. Na referência de [ampliações da casa](https://stardewvalleywiki.com/Farmhouse), observar como o uso do espaço muda. Conservar as reformas próprias da ilha.

## Pesca

**M15 e M18, com M08, M16 e M17.** Em 00:10:30 o pedido informa item e recompensa. Em 00:12:30 a linha é lançada de uma margem à noite. Às 00:38:00 o painel distingue itens já entregues. Em 01:12:15, 01:13:15 e 01:14:30 muda o ambiente de pesca. Em 02:17:45 a coleção pode ser consultada no local. Às 02:44:45 é possível identificar o pedido de um morador antes de aceitar.

**Preservar a sequência que já existe.** Conferir [primeiros_oficios.gd](../godot/scripts/sim/primeiros_oficios.gd) e [farm_sim.gd](../godot/scripts/sim/farm_sim.gd), em especial `encomenda`, `_atualiza_pedido`, `pedido_viavel` e `entregar_pedido`. Releitura feita em `bed73de4`. Revalidar a ponta antes de alterar regras.

| Ponto da partida | Ação e resposta esperada |
| --- | --- |
| Dia 1, sem vara | Interagir com a mão no trapiche. Pelo diário e pelo mapa, usar **Achar Teo** e conferir o destino real dele. A pista informa o dia de obtenção da vara. Voltar à lavoura sem travar a carreira. |
| A partir do dia 2 | Conversar com Teo, obter a vara uma vez e sair. Se a partida já tem vara, preservar o acesso. Testar lançar, cancelar, falhar e tentar com a mochila cheia. Uma tentativa recusada não pode retirar um peixe da reserva. |
| Primeira captura | Registrar a espécie, consultar a coleção e voltar ao mesmo lugar. Separar descoberta de venda. Mostrar a remessa e explicar quando entra o dinheiro. |
| Dormir e receber | Depositar, cancelar o sono, depois dormir e conferir o crédito único. Só buscar o pedido introdutório depois de haver captura e receita. Preservar a vaga ocupada e a prioridade dos quatro nabos de Lúcia na primeira semana, quando elegível. |
| Há vaga na atualização de pedidos | Solicitar uma unidade de carpa, bagre ou truta que o jogador já pescou **e** vendeu. O quadro consulta o pedido existente. Abrir e fechar quadro e diário não gera outro contrato, não muda a espécie e não reinicia o prazo. |
| Entregar a Teo | Usar outro exemplar da espécie, inclusive um que já esteja guardado. Mostrar horário, lugar, quantidade, prazo e retorno. Tentar com o morador errado, depois com Teo por interação normal. Reabrir e repetir. Conferir uma baixa, uma recompensa e um ganho de amizade. |

**Risco a testar.** Se falta o exemplar, a verificação de peixe em `pedido_viavel` usa prazo positivo e pesca liberada. Isso não comprova disponibilidade antes da data limite. Esgotar a Lagoa, cruzar uma virada de estação e verificar estoque, reposição e acesso ao destinatário. Se não houver oportunidade real de captura e entrega, adiar a oferta sem perder a primeira encomenda. Se houver, indicar uma margem e um período válidos. Preservar o exemplar que já está na mochila. Relacionar [habitat e condições de pesca](https://stardewvalleywiki.com/Fish) ao calendário próprio da ilha.

**Três caminhos da semana.** Repetir pelas duas origens, mantendo a carta de Almir e as pistas de [As duas margens e Receita de porta em porta](../godot/scripts/sim/capitulos_origem.gd). Cultivar sem vara, vender peixe sem usar as sementes iniciais e iniciar as aves sem pescar. Conferir Vida livre sem impor o capítulo. Manter separados o pedido introdutório e as missões posteriores do barco e da maré.

## Economia

**M14 e M16.** Em 00:28:00, 01:24:00 e 02:39:30 há totais por categoria. Em 00:31:15, 00:54:15 e 02:11:00 a escolha de especialização explicita efeitos. Em 00:52:45 o prato tem preço e energia. Em 01:57:15 e 02:52:15 a receita informa materiais e quantidades.

- Para cada melhoria oferecida, mostrar o efeito mensurável e repetir a mesma tarefa antes/depois. Registrar minutos, energia, produção ou valor líquido. Conservar o resultado ao reabrir. Não criar uma árvore de profissões só para reproduzir o menu.
- Em [broa.gd](../godot/scripts/sim/broa.gd), na base consultada, três milhos rendem dois fubás. Comparar o forno simples com a fornada de duas broas usando mel da própria produção. Obter os insumos jogando, medir espera, liberar espaço na mochila e vender pela lateral da banca. Conferir saída única após reabrir cada etapa.
- Manter dois registros de caixa. No instante da entrega, o pagamento direto aparece uma única vez. No sono, somar ao saldo já atualizado apenas remessas e outros ajustes noturnos identificados. Reabrir a mesma manhã e comparar diário, itens vendidos, estoque, valores das categorias e saldo. Testar uma feira com bônus e o dia seguinte sem bônus.
- Comparar os dias e as ações até a primeira compra útil por ofício. Registrar o motivo de espera, a alternativa visível e o que muda depois da melhoria. Se o jogador fica sem caminho por causa do clima, identificar a primeira data em que a rota quebra.

## Vizinhos

**M17, M19, M22 e M24.** Em 01:00:30 e 01:00:45 moradores falam sobre a festa. Em 01:10:45 e 02:21:45 o aniversário muda a reação. Em 02:15:00 a lista separa conversa, presente e vínculo. A praça ocupada aparece em 01:32:15 e 02:13:45. Em 02:29:30 há um aviso dentro de casa. Em 02:32:45 a cerimônia reúne moradores. Em 02:46:30 a contribuição culinária recebe uma avaliação.

- Encontrar o mesmo morador no trabalho, em trânsito e em casa. Mudar a hora, a chuva e o dia de festa. O diário, o mapa, a fala e o retrato devem corresponder ao encontro real. Testar presente comum e de aniversário, confirmar uma reação por entrega e preservar a rotina pessoal depois de mudança familiar. Usar a relação entre [vínculo e conversa](https://stardewvalleywiki.com/Friendship) como referência.
- Pular uma cena antes da escolha e conferir que ela continua disponível. Depois de confirmar, reabrir sem repetir o benefício. Encerrar fala, recuperar câmera e andar pela saída em ambos os sentidos. Repetir ao fim de um evento coletivo, observando o retorno dos moradores.
- Para a Feira das Sementes, Festa da Pescaria, Feira da Colheita e Mercado de Inverno, usar as datas e categorias de [defs.gd](../godot/scripts/sim/defs.gd). Conferir aviso fora da praça com hora e lugar, circulação entre barracas e retorno para casa. Na Colheita, testar a reação a um prato local e a conversa de quem apenas veio visitar.
- Reentrar no mesmo ano sem duplicar inscrição nem prêmio. Faltar, verificar o próximo dia de atendimento de uma entrega e repetir no segundo ano. Distinguir participação do bônus automático da remessa. Os horários de [festas](https://stardewvalleywiki.com/Festivals) e os prazos de [pedidos](https://stardewvalleywiki.com/Quests) precisam caber na mesma agenda.

## Ilha

**M20, M21 e M23.** Em 00:52:30 uma contribuição está associada a um reparo. Às 01:31:30 há uma etapa concluída dentro de um objetivo maior. Às 01:36:45 o diário distingue contexto e ação. Em 01:51:15 e 01:51:45 cartas reconhecem ajuda e informam um novo destino. Em 02:06:45 uma pista desenhada usa marcos da costa. Em 02:24:00 a 02:24:15 e 02:34:15 a entrega parcial fica visível. Em 02:49:45 há propostas alternativas com prazo.

Conferir primeiro [História e escolhas](HISTORIA_E_ESCOLHAS.md). **A última travessia segue como hipótese de roteiro.** Se aprovada, usar a marca na garrafa e a semana sem assinatura para conduzir as duas origens à mesma pergunta por pistas distintas. Permitir contribuir com a cozinha ou reconhecer a corrente sem criar animais. Fazer a pista coincidir com algo que ainda se enxerga no terreno em outra estação.

| Escolha do protótipo | O que a pessoa deve poder verificar |
| --- | --- |
| Ponto de coleta coberto | Onde Lúcia recebe os produtos, qual rotina encurtou e quem ainda precisa esperar a maré. |
| Embarcadouro | Onde Teo divulga as partidas, quem consegue visitar a ilha e qual trabalho continua com o produtor. |
| Adiar | Onde retomar a conversa, como continuar entregando e quais contribuições já estão registradas. |

Jogar as duas origens com cada uma das três opções. Em cada combinação registrar a fala, a rotina, a aparência do local e o serviço no dia seguinte, após sete dias, na festa e na próxima estação. Entregar parte do material e reabrir antes de completar. Só a etapa já paga fica marcada. Na conclusão, mostrar o beneficiário usando o espaço.

Para destinos aprovados na M23, avisar antes da escolha, permitir adiamento e provar que um pedido aberto encontra destinatário ou sucessor. Ausência, pobreza, deixar dias passarem ou pular uma fala não podem decidir um destino irreversível. Preservar Vida livre.

## Continuidade

**M25, M27 e M28.** O fim da gravação permite distinguir os seguintes momentos.

| Posição | Evidência visual | Aplicação a Ilha Viva |
| --- | --- | --- |
| 01:27:45 e 02:32:00 | Histórico de atividades e depois medidor geral em 43%, com pesca em 100% e culinária em 3%. | Distinguir faltas por categoria, sem esconder o próximo passo atrás de uma média. |
| 02:56:00 | Total em 88%, culinária em 87% e contador externo em 43/49. | Indicar o que ainda vale a pena experimentar, sem obrigar todos a seguir a mesma profissão. |
| 02:58:30 a 02:59:00 | Virada para o terceiro ano, avaliação e fazenda novamente sob controle. | Salvar, reabrir, conferir data e uma única avaliação. Permitir continuar mesmo com objetivos pendentes. |
| 03:01:31 e 03:04:00 | O medidor chega a 100% com 48/49 na sobreposição. O contador só chega a 49/49 no cume. | Separar conclusão narrativa, histórico de atividades e metas opcionais. Não importar os pesos nem a quantidade de conquistas. |
| 03:04:30 a 03:04:44 | Conversa e créditos que registram uma escolha da partida. | Mostrar na cena uma consequência do percurso daquele protagonista e da obra de fato escolhida. |
| 03:06:30 a 03:06:53 | A fazenda reaparece com relógio e barra de ações antes da cartela do canal. | Retomar a mesma partida, visitar o serviço alterado, concluir uma tarefa, dormir e reabrir sem repetir o final ou o prêmio. |

Distinguir [coleções](https://stardewvalleywiki.com/Collections) e [metas de longo prazo](https://stardewvalleywiki.com/Perfection). Para cada registro antigo, conservar o que pode ser demonstrado pela partida. Ter um item na mochila não comprova que já foi vendido ou entregue. Não inventar um resultado ao migrar.

Executar [#14](https://github.com/yphelipe/Ilha-Viva/issues/14) como iniciante sem pistas externas e depois como veterano. Registrar onde foi preciso abrir o diário, o que o jogador entendeu e que ação tentou depois. Voltar ao mesmo ponto após o ajuste e comparar. O aceite do projeto depende das evidências de produção, independentemente dos objetivos opcionais da personagem.

## Provas

**Aplicável à fila inteira, especialmente M29 a M32.** As cenas servem para escolher o que testar. A evidência de entrega vem da própria Ilha Viva.

- **M29.** No S23 físico em paisagem e offline, usar o mesmo APK identificado pelo hash. Testar toque no alvo estreito, baú cheio, texto longo, chuva e pesca. Suspender antes de entregar e depois do sono. Registrar tempo de resposta, quadros, memória, foco, áudio e estado ao voltar. Separar aparelho, emulador, Godot e simulação.
- **M30.** Ligar cada lote à cena acessível, autoria, licença e recibos. Comparar o mesmo tipo de APK e arquitetura. Separar crescimento total, conteúdo útil sem música e materiais repetidos. Confrontar a meta de 400 MB sem enchimento. Manter o vídeo, o ZIP de referências e as capturas de QA fora do pacote.
- **M31.** No mesmo candidato, conciliar versão, commit, CI, hash, instalação limpa, atualização de uma partida antiga e recuperação. Repetir porta ocupada, remessa, obra parcial, feira e retorno após créditos. Resolver M02 e M04 antes do aceite final.
- **M32.** Guardar notas, limitações, provas de cada missão, revisão das ferramentas, pacote e teste de restauração. Preservar o aceite visual de Yan e a autorização separada para publicação externa.

**Base de comparação.** Cruzar o [índice visual](https://stardewvalleywiki.com/Category:Images) com as [83 referências](MM40B_83_REFERENCIAS.md) segundo a [diretriz permanente](DIRETRIZ_PERMANENTE_STARDEW_WIKI_IMAGENS.md). Na produção, registrar o link consultado, a observação, a solução original para a ilha e o resultado antes/depois. Usar apenas arte original PixelLab. Nenhum quadro, sprite, áudio, mapa ou texto de terceiros deve ser incorporado ao jogo.

**Limites desta revisão.** Foram conferidos o vídeo por amostragem, as páginas de texto vinculadas e a lógica relevante no repositório. O ZIP original e a comparação artística em aparelho não foram reavaliados nesta rodada. [pesca_sem_roca.gd](../tools/pesca_sem_roca.gd), [aves_sem_vara.gd](../tools/aves_sem_vara.gd) e [rota_pesqueiro.gd](../tools/rota_pesqueiro.gd) são pontos de partida para regressão. O último chama a entrega diretamente. Repetir o encontro pelo controle normal. Esta revisão não executou o jogo, não alterou a carreira, não gerou artes e não concedeu aceite.
