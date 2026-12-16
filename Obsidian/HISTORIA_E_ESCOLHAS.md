# Ilha Viva | História, escolhas e vida na ilha

Estudo de 16/12/2026. Direção de Yan: conectar manejo, obras, cenas e destinos pessoais. As cenas, nomes e regras abaixo são propostas para protótipo. Nenhuma morte ou relação familiar foi fixada no cânone.

## O que sustenta a experiência de referência

Leitura estrutural com spoilers, não um catálogo de cada fala ou evento. A ilha tem geografia, história e cultura próprias.

| Momento em Stardew Valley | O que mantém o interesse | Aplicação original |
|---|---|---|
| A carta do avô e o emprego na Joja dão sentido à mudança para a fazenda | Objetivo pessoal antes de aprender sistemas | Manter a carta do tio Almir e a chegada de Teo. Revelar aos poucos por que a família deixou de fazer a travessia. |
| A rotina alterna plantio, animais, pesca, coleta, minas e ofícios, com estações e festivais | Um plano para amanhã e outro para a estação | Fazer as marés mudarem o destino de uma entrega e a agenda de quem recebe. Exploração sem combate. |
| A recuperação do Centro Comunitário por conjuntos de itens ou os projetos pagos da Joja recuperam serviços e rotas | O trabalho individual muda a cidade | Dar a um espaço duas funções públicas defensáveis. Cada obra muda quem trabalha ali, quando e para quê. |
| Amizades abrem eventos pessoais. Namoro, casamento, filhos e separação coexistem com a vida da fazenda | Descobrir necessidades que a rotina esconde | Conservar projetos pessoais depois de morar junto. Um vínculo de amizade também permite conhecer o passado do morador. |
| A avaliação do avô no terceiro ano permite reavaliação. Há projetos posteriores como cinema e melhorias comunitárias | Revisitar o começo e dar destino a recursos acumulados | Reunir testemunhos na festa anual. Mostrar quem mudou de rotina por causa do jogador, sem nota única. |
| Barco de Willy, Ilha Gengibre, desafios de Qi, Perfeição e Cume. A versão 1.6 acrescenta maestria e festivais | Novos usos para habilidades antigas após os grandes marcos | Abrir rotas entre povoados, formar aprendizes e manter a fazenda jogável após o desfecho. |

## Críticas convertidas em testes

Relatos individuais indicam riscos, sem representar todos os jogadores. A versão 1.6 já ampliou diálogos e eventos.

| Origem | Resposta de projeto | Como verificar |
|---|---|---|
| Barone considerou a escolha entre as duas rotas moralmente óbvia | Dois grupos defendem necessidades reais. Nenhum esconde um prêmio superior em tudo. | Antes de decidir, o jogador consegue explicar o ganho e a perda de cada opção? |
| Jogadores questionam a utilidade do Centro após a restauração | Vincular cada obra a um uso recorrente, um horário e um morador. | Voltar depois de sete dias e da virada de estação. A atividade continua útil? |
| Uma avaliação na GOG relata que tarefas repetidas tomam o tempo de explorar | Melhorias reduzem tarefas repetidas. Cuidado manual permanece útil para vínculo. | Medir uma manhã equivalente antes e depois. Sobra tempo para sair e encontrar alguém? |
| Há relatos de perda de interesse na convivência após casar | Moradores preservam trabalho, amizades e conflitos próprios. | Depois da mudança, conferir agenda fora de casa e pelo menos uma cena que depende da decisão da família. |

## Ponto de partida verificado no código em 4d11b8ab

- godot/scripts/sim/farm_sim.gd já inclui encomendas de galinha e zebu e verificações de vagas. godot/scripts/sim/defs.gd contém colchão novo, quarto reformado, casa ampliada e cozinha. Não duplicar o catálogo. Validar o acesso em carreira normal antes de considerar cada fluxo pronto.
- godot/data/cenas/chegada_teo.json já descreve câmera, movimento e falas. godot/scripts/sim/capitulos_origem.gd registra As duas margens e Receita de porta em porta. Preservar escolhas, diário e compatibilidade dos saves. Conferir os gatilhos reais antes de ligar o novo capítulo.

## Protótipo proposto | A última travessia

**Abertura.** No dia em que a maré devolve uma caixa de garrafas vazias, Teo reconhece o desenho do casco no fundo da madeira. Lúcia reconhece a caligrafia de Almir na etiqueta. As garrafas levavam leite para famílias da outra margem. No livro de entregas há uma semana inteira sem assinatura. Por que o serviço parou?

**Duas entradas.** Em As duas margens, o mapa do jogador prova que o canal antigo ainda dá passagem em certos horários. Em Receita de porta em porta, quem recebeu o primeiro convite reconhece a marca de uma antiga cozinha coletiva. As duas origens chegam à mesma decisão por pistas e conversas diferentes. Manter a origem na cena de encerramento.

**Descoberta jogável.** Levar uma primeira encomenda com ovos ou leite. Quem não cria animais pode pescar para a cozinha ou ajudar Teo a mapear a corrente. Bento revela que a cobertura disponível só serve para um dos dois projetos nesta estação. Usar um local cuja disponibilidade e acesso estejam verificados. Não substituir a função de uma ruína já comprometida.

| Escolha em cena | Manhã seguinte | Sete dias depois | Na festa da estação |
|---|---|---|---|
| Abrir um ponto de coleta coberto | Lúcia recolhe produtos cedo. A travessia ainda é irregular. | Ovos e leite entram em encomendas conjuntas. Um produtor distante ainda depende da maré. | Mesa comunitária e relato de quem conseguiu permanecer na ilha. |
| Abrir um embarcadouro | Teo publica horários. O transporte até o cais fica com cada produtor. | Visitantes trazem encomendas e notícias. A manhã de feira exige mais deslocamento. | Chega uma família que não conseguia voltar. Uma banca local fica sem atendimento durante a viagem. |
| Adiar | Diário guarda os custos, as duas posições e onde retomar. | Acordo provisório de entregas individuais. | O convite volta sem perda irreversível. |

**Cena curta antes da decisão.** Lúcia vira uma garrafa sobre a mesa. “Na quinta, eu tinha leite pra seis casas. Na sexta, eu tinha seis garrafas pra lavar.” Teo abre o mapa molhado. “E eu tinha seis famílias esperando na outra margem.” O jogador pode ouvir os dois, visitar o lugar e decidir depois.

**Obras e manejo.** Vincular uma cena de reorganização da cozinha à primeira reforma compatível, inclusive se já concluída. Mostrar a ampliação do abrigo por dentro e por fora. Ao encomendar animal, exibir vaga, custo, alimentação e prazo. Se faltar vaga, indicar a obra necessária. Só expandir o elenco de espécies após verificar a cadeia compra, chegada, cuidado, produção e venda.

**Destinos e perdas.** Proposta para um arco posterior: uma antiga barqueira pode se aposentar, partir ou morrer durante uma travessia perigosa. Separar esse arco da votação de obra. Antes de risco irreversível, apresentar avisos claros, chance de adiar a viagem e alternativas de ajuda acessíveis às duas origens. Nunca disparar morte por pobreza, ausência, cena pulada ou passagem de dias. Exigir decisão explícita e persistir uma vez. Se ela viver, pode ensinar a rota. Se partir, envia cartas. Se morrer, o aprendiz assume o serviço, os moradores reagem e a festa inclui uma lembrança. Preservar acesso a serviços e missões. Não aplicar em Vida livre por padrão. Destino e personagem aguardam definição criativa.

## Ordem de execução e prova

1. Após estabilizar a vila, testar compra e reforma atuais em carreira separada. Registrar o que o jogador consegue descobrir, valores, prazo e alteração visual. Preservar saves.
2. Prototipar entrega, conversa, escolha, consequência da manhã seguinte e retorno em sete dias. Guardar origem, opção, data e efeitos aplicados. Abrir o diário não escolhe. Pular a animação para na escolha ainda pendente.
3. Testar duas origens × três opções, recarregar antes e depois da escolha e cruzar a estação. Garantir uma única cobrança e um único morador por horário. Conferir modo livre e partida antiga. Capturar as duas versões da mesma praça e diálogos diferentes.
4. Só depois ampliar para família, novas espécies e destinos irreversíveis. Separar proposta, implementação, validação em cena e Android no checkpoint.

## Fontes consultadas

- [Início e avaliação](https://stardewvalleywiki.com/Grandpa) e [rotas de recuperação](https://stardewvalleywiki.com/Community_center)
- [Atualização 1.5](https://www.stardewvalley.net/stardew-valley-1-5-update-full-changelog/) e [atualização 1.6](https://www.stardewvalley.net/stardew-valley-1-6-update-full-changelog/)
- [Barone sobre as rotas](https://www.gamesradar.com/games/simulation/if-i-made-stardew-valley-again-i-would-try-to-be-a-little-more-nuanced-eric-barone-says-the-community-center-versus-jojamart-battle-was-too-black-and-white/)
- [Utilidade do centro](https://www.reddit.com/r/StardewValley/comments/1j5jdo0), [rotina](https://www.gog.com/en/game/stardew_valley?page=15) e [convivência](https://www.reddit.com/r/StardewValley/comments/1robq9l/i_regret_my_marriage_and_kids/)
