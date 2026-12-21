# Ilha Viva | Fila de produção

**Próxima missão: Redesenho integral do acervo existente · novas missões em espera**

[A mente do jogo](MENTE_DO_JOGO.md) · Antes de cada tarefa, registre no diário com `--nota` e `--revisao` o plano abaixo. Ao encerrar, registre o resultado observado.

Referência e fonte | Acerto a preservar | Problema ou oportunidade local | Solução original | Teste antes/depois e critério de sucesso

2 OK · 15 parcial · 15 a fazer · 32 no total

A numeração M01–M32 organiza a produção daqui em diante. Os códigos MM antigos permanecem como histórico. A fazer significa que falta conferir o conjunto, mesmo quando parte do código já existe.

## Pendências preservadas

- **M02 · Vila de Lúcia, Bento e Teo** · Liberar a soleira de Lúcia, verificar a escada de Teo e a cobertura de Bento, comparar interiores e fachadas em condições iguais e provar ida e volta e testes por peça.
- **M04 · Circulação e comandos** · Teste físico em aparelho, aceite visual do Yan, tamanhos APK/ZIP das revisões novas
- **M06 · Terreno e regiões** · Revisar também cachoeira, relevo, praia e demais áreas abertas, com Wiki acessível e prova visual.
- **M05 · Arquitetura restante** · Aceite visual e prova física no S23. Wiki direta indisponível. Sobrado continua proposta sem pavimento jogável.
- **M07 · Estações, clima e luz** · Revisão visual no aparelho físico e confirmação dos materiais sazonais, com Wiki acessível.
- **M08 · Mapa e interface móvel** · Verificar no S23 físico a leitura, o recorte de câmera e o alcance do polegar. Revisão visual em aberto. Acesso direto à Wiki retornou 403.
- **M09 · Solo e plantio** · Aceite visual do Yan e partida livre com uma pessoa no S23 físico. Medir fluidez e picos no aparelho. Manter pendências anteriores.
- **M10 · Compra de animais** · Parecer de Yan sobre o novo celeiro e movimento. Revisar troca de projeção em curvas e encontro de contornos. S23 físico opcional, sem medição. CI e Android registrados por SHA no PR 42. Diversidade reservada para M11.
- **M11 · Criação e diversidade** · Diversidade com arte própria, revisão de rotinas e animação por espécie. Aceite visual e pendências anteriores. Zero débito sem nova autorização expressa.
- **M12 · Casa e cozinha** · Aceite visual da casa e cozinha e acompanhamento do p95 na lavoura. Sem medição física no S23.
- **M13 · Obras rurais** · Revisão visual dos encaixes, plantas e fachadas. Preservar os 12 ajustes da M11.
- **M14 · Ferramentas e ofícios** · Medir também o ciclo de reabastecimento com irrigação no campo e concluir revisão visual das máquinas.
- **M15 · Pesca, coleta e exploração** · Repetir em cena com mudança de estação em todos os habitats e fechamento de prazo. Aceite de leitura da margem.
- **M16 · Comércio e equilíbrio** · Comparar mais áreas e estratégias de inverno antes de mudar a economia. Teste de leitura em tela pequena e revisão visual.
- **M17 · Elenco e rotinas** · Revisar expressões e trajeto físico de todo o elenco sob cada clima, festa e mudança de residência. Aceite visual pendente.

## Direção e diagnóstico

### M01 · Direção da ilha e paleta · OK

- A. Registrar universo fictício e diretrizes de arte original
- B. Publicar amostra por material e inventário de divergências com limitações

Registro de 2026-12-16 · 4d11b8ab

- A. GDD_FAZENDA.md e REVISAO_VISUAL_EM_CENA.md registram a ilha fictícia e a direção de arte.
- B. PALETA_STARDEW_MEDIDA.md e AUDITORIA_PALETA_JOGO.md registram a amostra de 28 das 83 referências e as limitações. A aplicação global está em M26.

### M02 · Vila de Lúcia, Bento e Teo · PARCIAL

- A. Comparar fachadas e interiores mobiliados com câmera e luz equivalentes. Reconhecer balcão de Lúcia, redes de Teo e bancada de Bento pelo uso do espaço.
- B. Validar entradas, quintais, sombra e seis peças individualmente em cena. Provar que sacos e toras não tampam entradas e que a soleira térrea de Teo coincide com a saída. [Referência](REFERENCIA_JORNADA.md#vila)

Registro de 2026-12-16 · Lote 21 em avaliação, revisão 4d11b8ab

- A. grade3.png mostra três fachadas distintas. lucia_antes e lucia_depois têm enquadramentos diferentes. int3.png ainda apresenta madeira predominante.
- B. A sobreposição dos sacos exige teste. Falta comprovar o conjunto dos seis testes individuais.

### M03 · Estabilidade da partida · OK

- A. Reproduzir o passo 6 de caminhar, plantar e dormir, corrigir a causa ou demonstrar resolução
- B. Passar a sequência após recarga e confirmar CI da revisão sem afrouxar testes

Registro de 2026-12-16 · a3d36350 (prova em 30bf9d0a)

- A. Passo 6 reproduzido e corrigido na causa (trilha do pátio e critério chegada contínua). CI 49844621922 de 30bf9d0a verde: MM49 passo 6 com os dois avatares, PARTIDA_SETE_DIAS_OK saves_relidos=7, QA em cena real QA_FIM falhas=0, quatro PASS recarregou.
- B. Recarga provada nos quatro PASS recarregou e nos sete saves relidos; testes não afrouxados nos limiares de colisão e recarga. Ressalva divulgada: na 03B o critério chegada contínua trocou quadros_andando>60 (oscilava 91/68/59) por distância >90 px e salto <12 px; medido 108,1 px, maior passo 1,13 px/quadro (margem fina). Pendências visuais e físicas seguem separadas em M02/M29.


## Mundo e controles

### M04 · Circulação e comandos · PARCIAL

- A. Percorrer vila, ruína, costa e fazenda nos dois sentidos com toque e analógico. Repetir o retorno à porta ocupada entre 12h30 e 14h e com a vila em festa.
- B. Testar portas com moradores, cancelar toque e eliminar bloqueios e pés flutuantes. Interromper uma rota com toque manual e sair de cada interior sem reentrar nem prender o morador. [Referência](REFERENCIA_JORNADA.md#vila)

Registro de 2026-12-16 · a3d36350+adendo2 (CI 7782b194 verde)

- A. Rotas por avatar e controle (simulação): M04_ROTA_OK x4 (feminino/masculino x analógico 2224 quadros / toque 2604) em vila, ruína, costa e fazenda nos dois sentidos; portas com moradores em posições distintas (543 casos), cancelamento/retomada do toque, troca de comando, saída e recarga (447 casos); saída ocupada por morador libera em 0,05 a 0,30 s, ave/zebu 4,10 s, após recarga 0,05 a 0,10 s sem teleporte; bugs reproduzidos e corrigidos na causa (porta muda, paredes invisíveis nos cantos de telhado, saída bloqueada por animal); pés flutuantes: 608 quadros, <=1 px, nenhum encontrado. Adendo 2: casa do Teo assentada no chão (derivado de arte PixelLab, candidato), reserva de lenha do Bento na lateral livre, antes/depois com interface móvel visível ao meio-dia e à noite nos dois avatares. CI 7782b194 verde; espelho local do CI 86 passos OK.
- B. Falta, sem prova: teste físico em aparelho Android com toque real (issue #14), aceite visual do Yan nas fachadas do Teo e da oficina, classificação do toque corretivo e células inalcançáveis da tinturaria. Tudo acima é simulação em Godot sem cabeça, não teste físico. Gasto PixelLab: 0.

### M05 · Arquitetura restante · PARCIAL

- A. Diferenciar casa inicial, padaria, moinho e demais serviços por silhueta e função. Da varanda localizar canteiro, trilha e galinheiro. Demonstrar a função de cada prédio por fora e por dentro, inclusive roda do moinho e forno da padaria.
- B. Conferir plantas, escadas, anexos, quintais, portões e acesso em cena. Nos dois avatares, levar milho ao moinho e fubá à padaria, contornar balcões e voltar. Comparar entrada, volume e piso a 1× de dia e à noite. [Referência](REFERENCIA_JORNADA.md#vila)

Registro de 2026-12-16 · PR #42 · 9eab04ed, 8d98a2a5 e prova final dos anexos

- A. [Casa e ofícios](M05_ARQUITETURA.md). Três capacidades do galinheiro, moinho, padaria, casas e nove anexos nas duas luzes. 28 interseções do HUD com a saída caíram a zero.
- B. Quatro rotas do milho à venda, quatro na vila. 144 passagens, 6 recusas, 558 células conectadas, 26 ações, 18 recargas dos anexos e três estados da ruína.

### M06 · Terreno e regiões · PARCIAL

- A. Revisar trilhas, relevo, rio, cachoeira, praia, lagoa e áreas abertas por habitat. Orientar pela abertura da mata até a Lagoa e pela mudança de vegetação até a Foz.
- B. Verificar margens, transições, repetição e rotas sem obstáculos invisíveis. Ir e voltar nas duas marés, verificar apoios das passarelas e lançar a linha em cada margem pescável sem atravessar juncos. [Referência](REFERENCIA_JORNADA.md#paisagem)

Registro de 2026-12-16 · Rota das margens · PR #42

- A. [10 pares da Lagoa à Foz](M06_M07_MARGENS_E_CLIMA.md). Trilha até o trapiche, beira oeste, desembarques e vegetação salina, sem alterar a malha caminhável.
- B. Quatro voltas pelos dois avatares nas duas marés. 5.052 quadros, 8 lances, 9 apoios e 4 tabuleiros. Varredura isolada de 927 e 928 pares de pesca.

### M07 · Estações, clima e luz · PARCIAL

- A. Mostrar quatro estações, outono alaranjado e lago congelado no inverno. Repetir a vista da varanda e da água em cada estação com a mesma câmera.
- B. Validar previsão, chuva, vento, transição dia/noite e leitura das interações. Comparar previsão com o amanhecer, rega e pesca disponíveis. Conferir porta iluminada, morador, boia e indicação de gelo. [Referência](REFERENCIA_JORNADA.md#paisagem)

Registro de 2026-12-16 · PR #42 · 8d98a2a5 e inspeção da agenda

- A. [Quatro estações, acessos e gelo](M06_M07_MARGENS_E_CLIMA.md). Varanda, água, porta e alcova com o mesmo morador. Aviso conforme uso, vara, cota e estoque.
- B. 112 previsões confirmadas, 25 chuvas, vento, quatro viradas com recarga, boia e gelo. Nas quatro segundas de sol, Teo voltou à porta às 19h20 e às 21h30 estava em casa.

### M08 · Mapa e interface móvel · PARCIAL

- A. Testar minimapa, zoom, mochila, diário e menus com textos longos. No toque, inspecionar alvo sem gastar e voltar do mapa ao mesmo ponto. Indicar o que cabe ao transferir entre baú e mochila.
- B. Conferir alcance dos botões e legibilidade com HUD no S23. Com pilhas quase cheias, conferir excedente, saldo dos dois lados, cancelamento e retomada. Manter nomes e prazos legíveis em PT-BR. [Referência](REFERENCIA_JORNADA.md#lavoura)

Registro de 2026-12-17 · PR 42 · 7c99318a

- A. [Mapa e interface móvel](M08_MAPA_E_INTERFACE.md). Dois protagonistas, 52 alvos, 16 fachadas, minimapa, lista, volta ao mesmo local e inspeção sem gasto. Diário, mochila, prazos e saldos.
- B. Godot 4.6.3 em 16∶9 e 19,5∶9. Mapa até 2340 × 1080. Sobras 7 e 4, cancelamento, duas recargas por cenário e saldos conferidos.


## Fazenda e economia

### M09 · Solo e plantio · PARCIAL

- A. Cavar, regar, plantar e colher com bordas contínuas e solo coerente. Destacar só a célula sob a ferramenta e informar umidade, estágio e prazo. Recusar ação inválida sem consumir item ou energia.
- B. Recarregar canteiros e conferir crescimento e virada de estação. Comparar milho e abóbora dentro e fora da janela de colheita, incluindo chuva, cantos, diagonais e transição para a estufa quando disponível. [Referência](REFERENCIA_JORNADA.md#lavoura)

Registro de 2026-12-17 · PR 42 · 66ac5007 e 11d8ab3c

- A. M09_DESEMPENHO.md · revisão dos 18 pares, chuva e outono, mira e vídeo novo. As 17 provas passaram no Godot com dois ciclos completos e seis reaberturas cada.
- B. Seis pares de perfil e dez pares de abertura no desktop. P95 do título 73,38 → 18,56 ms e da marcha 55,36 → 54,24 ms. Resultados da CI, APK e emulador no PR #42.

### M10 · Compra de animais · PARCIAL

- A. Encomendar galinha e zebu em carreira normal com custo, prazo e vaga visíveis. Com Lúcia, mostrar abrigo e vaga antes de pagar. Cancelar sem débito e indicar quanto falta no saldo real.
- B. Testar entrega, falta de vaga, saldo insuficiente e recarga sem duplicação. Verificar reserva da última vaga e chegada única ao abrigo correto, inclusive após reabrir na véspera. [Referência](REFERENCIA_JORNADA.md#obras)

Registro de 2026-12-17 · 4f451fce

- A. M10_CELEIRO_E_PASSADA.md · Celeiro nas três cenas, porta dupla e entrega única nas duas carreiras. Dia 147 com seis aves e duas baias ocupadas após reabrir.
- B. Passada por distância, apoio mediano aparente 7,07 → 0 px, p95 8,50 → 1,50. Percurso casa, horta, cocho, silo, pasto e retorno noturno. Cinco artes integradas.

### M11 · Criação e diversidade · PARCIAL

- A. Conferir espécies previstas no GDD, abrigo, alimentação, crescimento e vínculo. Conferir o mesmo animal no pasto e no abrigo, respeitando seu estado e identidade.
- B. Validar produção, reprodução aplicável, venda, rotinas e animações por espécie. Alimentar dentro, conferir fora e recolher o produto uma vez. Testar a rota de aves sem obter a vara. [Referência](REFERENCIA_JORNADA.md#obras)

Registro de 2026-12-18 · 4c884d5e

- A. M11_VISITAS.md · 8 aves no poleiro. Nos dois saves M10, galinha adulta no dia 82 e bezerra adulta no 91, com quatro e cinco recargas respectivamente.
- B. Gestação, cinco mamadas e vaga reservada. Caixa de remessa por toque. Nove ovos e 24 leites com cancelamento, retomada e pagamento único nas duas carreiras. Android por versão no PR 42.

### M12 · Casa e cozinha · PARCIAL

- A. Comprar cada reforma com efeito útil e mudança visível dentro e fora. Distinguir colchão, quarto, ampliação e cozinha. Mostrar custo, prazo e ganho antes de confirmar.
- B. Testar cama, fogão, portas, móveis e persistência por nível. Comparar a mesma porta antes e depois. Cozinhar com ingredientes da partida e conferir consumo e energia ao comer. [Referência](REFERENCIA_JORNADA.md#obras)

Registro de 2026-12-19 · cb813b7e

- A. Casa ampliada com 22 células livres adicionais, colheitas em lote, orçamento e repouso após entrega. Obsidian/M12_ALA_DESPENSA.md.
- B. Quatro percursos em carreira, 60 recargas, quatro saves legados, Teo em seis horários, dia e noite a 1×, 36 medições de caminhada. Boot ARM64 offline v80. Evidências Android no PR 42.

### M13 · Obras rurais · PARCIAL

- A. Conferir galinheiro, celeiro, silo, estufa e demais instalações previstas. Distinguir reforma de obra nova. Mostrar materiais, prazo e capacidade. Em obra posicionável, prever área ocupada, acesso à porta e rota de saída.
- B. Provar custo, construção, uso recorrente e capacidade após recarga. Cancelar sem cobrar. Testar a última vaga, canteiros da estufa e a remoção simultânea das toras e da colisão na ampliação do galinheiro. [Referência](REFERENCIA_JORNADA.md#obras)

Registro de 2026-12-19 · 733777e5

- A. Bento e lotes do sul. Prévia de reforma e construção, materiais, prazo, capacidade, pegada e saída. Reserva e pagamento com reversão em caso de falha. Obsidian/M13_OBRAS_E_ROTINAS.md.
- B. 300 verificações. Cancelar, confirmar duas vezes, recarregar e passar de seis para oito vagas. Estufa e celeiro nos três lotes, silo, toras e colisões. Vídeo de desktop.

### M14 · Ferramentas e ofícios · PARCIAL

- A. Validar progressão de ferramentas, irrigação e processamento. Expor efeitos dos avanços antes da escolha e medir o ganho na próxima tarefa equivalente.
- B. Comparar tempo de trabalho antes e depois e uso dos produtos. Produzir e vender a broa simples e a fornada com mel com insumos obtidos em jogo. Reabrir durante moagem, centrifugação e forno, inclusive com mochila cheia. [Referência](REFERENCIA_JORNADA.md#economia)

Registro de 2026-12-19 · 6d1b83d8

- A. Oficina mostra consumo e reserva, desconto, retirada e ferramenta provisória. Enxada em três células, 12 → 9 de energia com os mesmos 117 quadros a 60 Hz.
- B. Duas carreiras até o dia 7 em cena. Compra de sementes, moagem, mel, forno, limite de pilha e recarga. Broa simples 360, fornada de mel 720, encomenda 900 em ramos separados.

### M15 · Pesca, coleta e exploração · PARCIAL

- A. Testar habitats, reposição da lagoa e rotas de coleta sem combate. Guiar até Teo, obter a vara a partir do dia 2 e separar captura, remessa, pagamento e encomenda. Quadro e diário consultam o mesmo pedido.
- B. Demonstrar alternativas sazonais para progresso sem especialização obrigatória. Sem plantar, vender o primeiro peixe, entregar outro exemplar válido uma vez e retomar. Testar lagoa esgotada, pedido ativo, prazo e pista de reposição. [Referência](REFERENCIA_JORNADA.md#pesca)

Registro de 2026-12-19 · 733777e5

- A. Aviso de cota e previsão para a margem em repouso. Diário, mapa, posição de Teo, pedido e pagamento por remessa.
- B. Dois avatares sem plantar chegaram ao terceiro dia com 337 moedas. Seis limites da lagoa e circuitos nas oito regiões.

### M16 · Comércio e equilíbrio · PARCIAL

- A. Validar estoques, entregas, preços, feira e encomendas. Antes da compra mostrar preço, saldo, época e primeira colheita possível. Separar remessas de pagamentos diretos.
- B. Simular iniciante e veterano por estações, corrigir travas e falta de objetivos tardios. Conciliar o caixa ao amanhecer e após recarga. Comparar dias até a primeira melhoria por cultivo, pesca e criação, inclusive sob chuva e feira. [Referência](REFERENCIA_JORNADA.md#economia)

Registro de 2026-12-19 · 6d1b83d8

- A. Ficha no ícone do saco com estoque, saldo, prazo, safra e janela. A estrada entrega amanhã, Lúcia entrega hoje.
- B. 2.688 combinações de plantio. Primeira manhã com 600 moedas em 12 simulações anuais, dia 6 pela pesca, 25 ou 26 pela lavoura e 33 por aves com coleta. Feiras e caixa após recarga.


## Moradores e narrativa

### M17 · Elenco e rotinas · PARCIAL

- A. Diferenciar moradores por retratos, expressões, profissão e agenda. Localizar Teo pelo diário e encontrá-lo em rota. Distinguir conversa, presente e reação de aniversário.
- B. Verificar conversa, horários, chuva, trabalho e retorno para casa sem duplicação. Conferir mudança de destino ao fechar a loja e presença única em casa, na rua ou na festa. [Referência](REFERENCIA_JORNADA.md#vizinhos)

Registro de 2026-12-19 · v84

- A. Amigos informa local, expediente e aniversário. Perfis sem truncamento. Primeiro ovo pronto agora indica recolha em História e preserva o modo livre.
- B. Duas carreiras, HUD de dia e à noite, seis linhas medidas na fonte, agenda e portas dos moradores, 467 verificações da interface.

### M18 · Origens e primeira semana · A FAZER

- A. Jogar os dois inícios com pistas próprias, carta e diário. Preservar a carta de Almir e as pistas próprias de As duas margens e Receita de porta em porta sem impor um ofício.
- B. Concluir semana sem teleporte e verificar independência do modo livre. Comparar percursos de lavoura, pesca sem plantio e aves sem vara. Voltar ao diário após dormir sem perder a próxima pista. [Referência](REFERENCIA_JORNADA.md#pesca)

### M19 · Cenas e persistência · A FAZER

- A. Validar câmera, caminhada, fala, retrato e devolução do controle. Fazer pedido, encontro, entrega e reação coincidirem com o diário.
- B. Pular cena sem escolher pelo jogador e recarregar sem repetir efeitos. Interromper antes e depois da decisão ou entrega. Verificar controle, baixa e recompensa única. [Referência](REFERENCIA_JORNADA.md#vizinhos)

### M20 · História principal · A FAZER

- A. Definir capítulos originais, conflito, pistas, condições e desfechos no GDD. Associar uma pista a um marco reconhecível no mapa e no terreno. Tratar o argumento em discussão como proposta até aprovação.
- B. Jogar cada capítulo por ambas as origens com alternativa para quem não cria animais. Distinguir descoberta, contribuição e obra concluída e permitir retomar a pista sem depender de uma festa já passada. [Referência](REFERENCIA_JORNADA.md#ilha)

### M21 · Escolhas e obras da vila · A FAZER

- A. Provar duas decisões defensáveis e opção de adiar com efeitos diferentes. Mostrar motivo, destino, materiais e progresso da obra. Permitir contribuição parcial e explicar o que falta.
- B. Conferir rotina, diálogo e serviço no dia seguinte, após sete dias e na festa. Cruzar as duas origens com as três opções e conferir também a próxima estação. Recarregar sem descontar de novo e mostrar a mudança no lugar atendido. [Referência](REFERENCIA_JORNADA.md#ilha)

### M22 · Amizade e família · A FAZER

- A. Validar amizade, romance, convivência, adoção e separação conforme GDD. Separar conversa, presente e vínculo. Dar ao aniversário uma reação própria que reconheça quem presenteou.
- B. Conservar agenda e projetos próprios após mudança e testar recarga. Conferir limites e memória do encontro ao reabrir, sem repetir ganho ou apagar projetos pessoais. [Referência](REFERENCIA_JORNADA.md#vizinhos)

### M23 · Destinos dos moradores · A FAZER

- A. Definir e testar permanência, partida, sobrevivência e perdas conforme roteiro aprovado. Distinguir aviso, escolha confirmada e consequência. Pobreza, falta a uma festa ou cena pulada não decidem sozinhas um destino irreversível.
- B. Sinalizar consequências irreversíveis e garantir sucessão de serviços e missões. Com pedido já aceito, verificar destinatário, serviço e pista após a mudança, inclusive no diário. [Referência](REFERENCIA_JORNADA.md#ilha)

### M24 · Festivais e calendário · A FAZER

- A. Verificar festas sazonais e participação dos moradores conforme escolhas. Avisar hora e lugar fora da praça. Em cada uma das quatro festas, prever visitante, participante e quem faltou.
- B. Testar segundo ano, ausências, mudanças e retomada de eventos. Percorrer barracas, sair e voltar sem duplicar inscrição ou prêmio e manter uma alternativa para entregas com comércio fechado. [Referência](REFERENCIA_JORNADA.md#vizinhos)

### M25 · Desfechos e continuidade · A FAZER

- A. Completar cada final previsto e mostrar efeitos da origem e decisões. Na cena final reconhecer uma decisão real da partida. Separar conclusão narrativa de coleções e metas opcionais.
- B. Continuar jogando após os créditos com projetos de longo prazo. Retomar a mesma fazenda, dormir e reabrir. Conferir rotina da vila, marcos anteriores e prêmio único sem exigir coleção completa. [Referência](REFERENCIA_JORNADA.md#continuidade)


## Validação e lançamento

### M26 · Revisão visual global · A FAZER

- A. Revisar cada conjunto da auditoria por referência e cena com origem PixelLab. Repetir varanda, rua, margem e interiores com HUD nas mesmas condições e variar uma dimensão de cada vez.
- B. Fechar divergências de ambientes, elenco, animações, efeitos e interface com provas. Comparar em 1× a leitura de portas, pés, bancadas, solo e boia antes e depois da reforma, na chuva e à noite, com ambos os protagonistas. [Referência](REFERENCIA_JORNADA.md#paisagem)

### M27 · Partidas e migração · A FAZER

- A. Carregar partidas antigas e novas nos modos e dificuldades disponíveis. Preservar vara e inventário antigos. Distinguir visto, capturado, vendido, entregue e premiado quando houver registro.
- B. Testar interrupção, retomada, transição de ano e proteção contra perdas. Fechar e reabrir antes e depois da remessa, contribuição parcial, festa e créditos. Só indicar gravação concluída após sucesso. [Referência](REFERENCIA_JORNADA.md#continuidade)

### M28 · Experiência completa · A FAZER

- A. Executar roteiro da issue 14 como iniciante e veterano registrando limitações. Da varanda até o retorno após os créditos, medir hesitações, quando o próximo objetivo se perde e o tempo sem decisão útil.
- B. Resolver ou retestar achados e concluir carreira normal de ponta a ponta. Repetir os desvios sem cultivo e sem pesca. Relatar separadamente final, metas opcionais, falhas e provas de partida real. [Referência](REFERENCIA_JORNADA.md#continuidade)

### M29 · Android real · A FAZER

- A. Instalar e abrir offline em S23 físico, validar toque, áudio e retomada. Repetir caminho apertado, texto longo, troca de pilhas e pesca na chuva com HUD em paisagem.
- B. Medir desempenho, memória e falhas em sessão longa com clima e vila. Suspender durante uma entrega e após o sono, conferir áudio, foco, saldo e toque. Identificar versão e aparelho da medição. [Referência](REFERENCIA_JORNADA.md#provas)

### M30 · Conteúdo e distribuição · A FAZER

- A. Auditar origem, licenças, créditos, conteúdo útil e tamanho sem música frente à meta de 400 MB. Vincular cada lote ao local ou ação acessível na partida e ao respectivo recibo.
- B. Comparar APKs equivalentes e eliminar arquivos inúteis, segredos e recursos de teste. Separar bytes úteis, áudio, duplicatas e variação total. Excluir mídia de referência e manter o histórico de origem. [Referência](REFERENCIA_JORNADA.md#provas)

### M31 · Candidato final · A FAZER

- A. Conferir todas as pendências anteriores, CI e regressões na mesma revisão. Repetir no candidato as passagens de maior risco, da primeira porta à retomada depois dos créditos.
- B. Gerar pacote assinado, verificar hash, instalação, atualização e plano de recuperação. Vincular hash, versão, instalação limpa e atualização com partida anterior às provas da mesma compilação. [Referência](REFERENCIA_JORNADA.md#provas)

### M32 · Encerramento do jogo · A FAZER

- A. Conferir aceite final, versão, notas, documentação e evidências de todas as missões. Relacionar cada entrega à versão jogada e separar conquistas opcionais do aceite do projeto.
- B. Arquivar pacote validado e checkpoint recuperável. Publicação externa depende de autorização própria. Conferir restauração da partida e do pacote arquivado e deixar rastreáveis decisões e evidências sem distribuir o vídeo. [Referência](REFERENCIA_JORNADA.md#provas)

## Como atualizar

Na raiz, rode `python3 tools/missoes.py` para consultar. Registre a entrega no mesmo commit do painel e do histórico. Use `--revisao` para identificar a versão avaliada e indique testes, imagens ou documentos em cada resultado. A avaliação é humana. O script verifica os campos e organiza a fila.

Modelo de registro, substituindo os valores entre sinais de menor e maior.

```sh
python3 tools/missoes.py <numero> PARCIAL --revisao "<versão>" --a "<resultado A>" --b "<resultado B>" --falta "<ação pendente>"
python3 tools/missoes.py <numero> OK --revisao "<versão>" --a "<prova A>" --b "<prova B>"
```

OK exige 100% dos critérios, com testes e aceite aplicáveis. Em caso de falha ou bloqueio, marcar PARCIAL, explicar o que falta e seguir. Enquanto o redesenho estiver ativo, seguir para o próximo lote do acervo existente. Após a revisão, a fila passa pelas inéditas e depois retoma as parciais por ordem do último registro. Corrigir pendências antes se necessário. Se uma regressão invalidar uma entrega, registrar PARCIAL sem apagar o OK anterior. M31 e M32 não fecham com lacunas anteriores.

[Diário](00_DIARIO_DE_BORDO.md) · [GDD](GDD_FAZENDA.md) · [Checkpoint](00_CHECKPOINT.md) · [Histórico](missoes.jsonl) · [Escopo](../tools/escopo_ilha_viva.txt)
