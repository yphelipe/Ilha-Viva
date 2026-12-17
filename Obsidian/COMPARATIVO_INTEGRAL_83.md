# Stardew Valley e Ilha Viva | Comparação da experiência inteira

Base do Ilha Viva `2dd63507`. Comparação documental entre as [cenas da partida de referência](REFERENCIA_JORNADA.md), o [catálogo](MM40B_83_REFERENCIAS.md), o [GDD](GDD_FAZENDA.md) e o [painel de provas](00_MISSOES.md). Os tempos são do vídeo editado, não do relógio do jogo. Faltam capturas pareadas e sessões equivalentes para emitir notas visuais. Não inferir velocidade real, pixel nativo ou arquitetura interna de um vídeo editado a 360p.

## O que a pessoa vê, faz e leva para o dia seguinte

| Stardew Valley no vídeo de Yan | Ilha Viva na revisão de base | Diferença a resolver ou medir |
|---|---|---|
| 00:02:45 e 00:20:15 · área de trabalho reconhecível da porta | M05 registra correção de 28 interseções da interface com a saída | Visibilidade da saída não prova orientação. Medir tempo até encontrar água e solo sem abrir o mapa. |
| 00:12:15 e 02:25:45 · mobiliário separa usos | M02 registra três fachadas diferentes, interiores dominados por madeira e sacos a conferir | Separar usos por planta, piso, cor e utensílios. Testar reconhecimento sem letreiro e circulação com morador na passagem. |
| 00:09:15 e 00:48:45 · travessia estreita e cais na chuva | M06 registra dez pares de margens. M07 registra 112 previsões conferidas | Comparar contorno de água, contato de pilares, reflexos e acesso sob chuva, noite e gelo. Validar o caminho de volta. |
| 00:30:15 e 01:19:15 · baú e mochila juntos | M08 registra sobras de 7 e 4, cancelamento e recargas | Exibir destino e excedente antes de soltar. Verificar se o polegar cobre o saldo. |
| 00:31:45 e 01:24:45 · estação, duração e motivo de recusa | M09 registra 17 provas no Godot e dois ciclos completos | Simular compra no fim da estação. Ver se o jogador entende a última data viável e por que a ação falhou sem perder dinheiro ou energia. |
| 00:34:45 e 01:05:30 · ocupação, material e prazo da obra | M10 prova compra de duas espécies. Reformas e instalações M12 e M13 seguem sem aceite | Ensaiar construção bloqueando a saída, cancelar, mudar posição e concluir. Conferir acesso e custo após recarga. |
| 00:10:30 e 00:38:00 · pedido e entregas parciais | M15 e M18 abertas. M07 já considera estoque e vara | Tentar pescar com estoque vazio. Entregar parte do pedido, dormir e verificar saldo e prazo. |
| 00:28:00 e 00:31:15 · receita por categoria e efeito de especialização | M10 confirma compra e saldo. M14 e M16 abertas | Comparar sete dias de lavoura, criação e atividade mista por renda líquida, tempo de cuidado e energia. Identificar estratégia dominante. |
| 01:00:30 e 01:10:45 · festa e aniversário alteram a reação | M17, M19, M22 e M24 abertas | Cruzar dois níveis de afinidade, dia comum e especial. Conferir fala, retrato, agenda e memória depois da festa. |
| 00:52:30 e 01:36:45 · contribuição, reparo e objetivo no diário | M20, M21 e M23 abertas | Recarregar antes da escolha. Medir diferença na rota, serviço disponível e fala de quem depende da obra. |
| 02:32:00 · progresso por atividade | M25 e M28 abertas | Expor o objetivo restante por categoria e uma pista contextual sem obrigar uma única carreira. |
| 02:58:30 a 02:59:00 · avaliação seguida de controle da fazenda | M03 registra sete saves relidos. M25 e M27 abertas | Salvar antes e depois do final. Reabrir, confirmar evento único e jogar o primeiro dia posterior. |

## Engenharia a verificar em todas as áreas

| Camada | Instrumentação ou caso limite | Critério proposto |
|---|---|---|
| Pixel e importação | PNG nativo, importação Godot, atlas, escala, zoom e câmera em movimento | Sem vazamento de textura, tremor de borda ou borrão. Inspecionar contorno, sombras e tamanhos relativos em 1:1. |
| Composição | Mesma câmera em manhã, chuva e noite, com e sem interface | Distinguir caminho, obstáculo, objeto utilizável e fundo em todas as luzes. Registrar onde a leitura falha. |
| Animação | Marcar apoio, antecipação, contato, efeito e recuperação por quadro | Conferir pés, casco, sombra, ferramenta, partícula e áudio sincronizados. Medir deslocamento no mundo. |
| Controle e simulação | Registrar toque, alvo, início da ação, colisão, custo e resultado com taxa variável de quadros | Uma intenção produz um efeito. Cancelamento sem débito. Mesma lógica em toque e analógico. |
| Relógio e agentes | Virar dia durante entrega, festa, obra e troca de estação | Cada evento ocorre uma vez. Nenhum morador atravessa porta fechada ou desaparece sem destino. |
| Economia e inventário | Registrar todas as entradas e saídas por item, pilha, moeda e dia | Reconciliação exata antes e depois de cancelamento, mochila cheia, pausa e recarga. |
| Narrativa | Matriz de origem, escolha, agenda, afinidade e capítulo | Conferir cenas incompatíveis, ordem, ausência de personagens e devolução do controle. |
| Som e acessibilidade | Comparar fone, alto-falante e mudo. Verificar foco, contraste, texto longo e pistas sem cor | Ação crítica compreensível sem áudio ou distinção exclusiva de cor. Sem som duplicado ao retomar. |
| Persistência | Cópias de saves antigos, interrupção de gravação em ambiente isolado e migração repetida | Recuperação íntegra, sem duplicar prêmio nem apagar estado válido. |
| Android | Mesma versão, aparelho, save e rota. Registrar carregamento frio, retomada, memória, p50, p95, p99 e pior quadro | Publicar medidas brutas e variação em três repetições. Separar aparelho físico e emulador. |
| Entrega | Relacionar versão, SHA, APK, recursos PixelLab, licenças e resultado de CI | Teste e binário da mesma revisão. Distinguir orçamento de tamanho de qualidade percebida. |

## Índice das 83 referências por área

Cada linha reproduz a nota interna do catálogo e aponta uma missão principal para testar. São 81 arquivos distintos. Há ilustrações e material modificado. A situação da missão não é um julgamento da imagem. Para cada linha anexar depois a cena equivalente, versão, diferença observada, correção e parecer. Ver [critérios das 32 missões](DIRECAO_DE_ARTE_INTEGRAL.md).

| Referência | Observação e aplicação sugerida no catálogo | Correspondência no Ilha Viva |
|---|---|---|
| 01 **Estufa de vidro** · Peça isolada | A estrutura continua legível contra o vidro claro. Usar travessas para separar painéis e deixar a entrada livre. | M13 · Obras rurais · A FAZER |
| 02 **Uma casa com duas alas** · Planta | A cozinha articula a passagem entre áreas de estar e quartos. Simular o trajeto cama, fogão e saída antes de mobiliar. | M12 · Casa e cozinha · A FAZER |
| 03 **Pátio das aves** · Cena | Porta humana e abertura baixa têm escalas diferentes. Alinhar a passagem das aves, o cocho e a porteira com o percurso do jogador. | M11 · Criação e diversidade · A FAZER |
| 04 **Variação de figurino** · Mod identificado | A comparação muda cabelo e roupa mantendo o corpo legível de lado. Testar a identidade do elenco por silhueta e sem nomes. | M18 · Origens e primeira semana · A FAZER |
| 05 **Quartos e corredores** · Planta | As cores mudam entre alas e os corredores têm função. Reservar uma rota limpa entre o quarto, o espaço comum e a saída. | M12 · Casa e cozinha · A FAZER |
| 06 **Jardim com varanda** · Cena | A casa recua da via principal e ganha um pátio próprio. Usar esse intervalo para receber alguém sem bloquear a horta. | M05 · Arquitetura restante · PARCIAL |
| 07 **Entrada habitada** · Cena | O degrau, o banco e os vasos explicam onde termina a parede. Testar a passagem sobre a soleira e a oclusão pela árvore lateral. | M02 · Vila de Lúcia, Bento e Teo · PARCIAL |
| 08 **Estufa dentro da casa** · Planta | A ala de cultivo se distingue pelas bancadas e vasos. Fazer a reforma abrir uma atividade nova e conservar o percurso anterior. | M12 · Casa e cozinha · A FAZER |
| 09 **Clareira no bosque** · Cena | Dois caminhos convergem no centro e árvores altas fecham o perímetro. Fazer o jogador enxergar a saída entre as copas. | M06 · Terreno e regiões · PARCIAL |
| 10 **Margem coberta de capim** · Cena com interface | O capim aparece em manchas e recua perto da água. Reservar uma área acessível para abastecer e pescar. | M06 · Terreno e regiões · PARCIAL |
| 11 **Canto de leitura com plantas** · Planta | A mesa, as janelas e o tapete formam um conjunto. Diferenciar recantos de descanso de corredores de trabalho. | M12 · Casa e cozinha · A FAZER |
| 12 **Ilhas de luz na fazenda** · Vista geral | A circulação permanece iluminada entre lotes escuros. Marcar portas e bifurcações à noite e conservar trechos de sombra. | M07 · Estações, clima e luz · PARCIAL |
| 13 **Eixo de serviço e produção** · Vista geral | Animais, horta e água têm áreas próprias ligadas por uma trilha. Medir a caminhada diária e incluir atalhos úteis. | M13 · Obras rurais · A FAZER |
| 14 **Duas formas de mobiliar** · Montagem | A mesma planta aceita usos diferentes sem perder a posição das portas. Comparar rotas antes e depois de mover os móveis. | M12 · Casa e cozinha · A FAZER |
| 15 **Pátio sob luz baixa** · Cena recortada | Pontos luminosos guiam até o fundo do lote. Conferir se ainda se vê onde começa cada fileira à noite. | M07 · Estações, clima e luz · PARCIAL |
| 16 **Primeiros canteiros** · Cena com interface | Há espaço de manobra entre mudas e área ainda intocada. Comparar terra livre, sulco seco, rega e primeiro broto. | M09 · Solo e plantio · PARCIAL |
| 17 **Terraço para encontros** · Cena | A transição de tábuas para terra marca o uso do pátio. Deixar lugar ao redor da mesa para sentar e servir. | M24 · Festivais e calendário · A FAZER |
| 18 **Curva sob o barranco** · Cena com interface | A trilha contorna a base das rochas. Encostar arbustos no relevo, poupando os pontos de virada. | M06 · Terreno e regiões · PARCIAL |
| 19 **Vila entre margens** · Vista geral | O rio organiza os bairros e as pontes revelam por onde cruzar. Conferir se o mapa e o guia indicam os mesmos acessos. | M06 · Terreno e regiões · PARCIAL |
| 20 **Duas formas de mobiliar** · Cópia exata | Arquivo idêntico ao 14. Usar o mesmo estudo de circulação e de reforma na casa. | M12 · Casa e cozinha · A FAZER |
| 21 **Reforma vista por dentro e por fora** · Diagrama | O aumento de volume acompanha novos ambientes. Na ampliação, mostrar qual área ganhou abrigo e qual uso foi liberado. | M13 · Obras rurais · A FAZER |
| 22 **Festa ao entardecer** · Vista oblíqua | A luz agrupa mesas, visitantes e entrada. Estudar a iluminação de evento e manter a perspectiva ortogonal do nosso jogo. | M24 · Festivais e calendário · A FAZER |
| 23 **Transição para a ala privada** · Planta | Tapetes e uma passagem estreita separam o quarto. Reservar espaço suficiente para duas pessoas trocarem de lugar. | M12 · Casa e cozinha · A FAZER |
| 24 **Produção avançada** · Vista geral | Canteiros, estufa e pomar têm percursos próprios. Avaliar a fazenda avançada com carga de trabalho e caminhos completos. | M14 · Ferramentas e ofícios · A FAZER |
| 25 **Leitura das quatro estações** · Montagem | Mudam a folhagem, o solo e a luz em regiões distintas. Repetir a nossa câmera no mesmo lugar em quatro épocas. | M07 · Estações, clima e luz · PARCIAL |
| 26 **Cozinha em uso** · Cena recortada | A pessoa em pé ajuda a ler a profundidade da bancada. Verificar se a ação ocorre diante do fogão, sem atravessar a mesa. | M12 · Casa e cozinha · A FAZER |
| 27 **Obra sob chuva** · Cena com interface | As tábuas na fachada comunicam o estado da obra sob luz fria. Verificar se o acesso e a fase da reforma continuam reconhecíveis. | M07 · Estações, clima e luz · PARCIAL |
| 28 **Conjunto de moradores** · Prancha | A leitura à distância varia com penteado, porte e roupa. Ver os moradores originais lado a lado no mesmo chão e sem nomes. | M17 · Elenco e rotinas · A FAZER |
| 29 **Estoque por categorias** · Planta | Ícones e materiais distinguem grupos de itens. Organizar o depósito para recuperar um produto sem abrir todos os recipientes. | M08 · Mapa e interface móvel · PARCIAL |
| 30 **Sob as copas** · Cena recortada | A mata densa quase engole o personagem. Atenuar só o que cobre sua posição e manter a base das árvores visível. | M04 · Circulação e comandos · PARCIAL |
| 31 **Terreno antes do manejo** · Vista geral | Duas lagoas criam clareiras desiguais. Testar quanto do caminho ganha espaço após retirar um obstáculo. | M09 · Solo e plantio · PARCIAL |
| 32 **Sala de leitura** · Planta | Livros e poltronas voltadas para o centro indicam o uso. Dar aos moradores locais de pausa que caibam na rotina. | M12 · Casa e cozinha · A FAZER |
| 33 **Corredor de produção** · Cena recortada | Fileiras de recipientes deixam uma passagem no meio. Conferir alcance das duas laterais e acesso à peça no fundo. | M14 · Ferramentas e ofícios · A FAZER |
| 34 **Fazenda atravessada pelo rio** · Vista geral | Construções seguem as faixas de terra entre canais. Planejar caminhos alternativos para a época de chuva. | M06 · Terreno e regiões · PARCIAL |
| 35 **Oficina ligada à sala** · Planta | O piso e os objetos mudam de acordo com o trabalho. Marcar a passagem da residência para a área de produção. | M02 · Vila de Lúcia, Bento e Teo · PARCIAL |
| 36 **Margem coberta de capim** · Cópia exata | Arquivo idêntico ao 10. Manter só uma ocorrência na avaliação de densidade vegetal. | M06 · Terreno e regiões · PARCIAL |
| 37 **Expressões e caminhada** · Prancha | Olhos, boca e inclinação da cabeça mudam de acordo com a emoção. Testar a continuidade entre retrato e figura em cena. | M17 · Elenco e rotinas · A FAZER |
| 38 **Luz noturna interna** · Cena | O canto de repouso tem luz mais fria e a área de trabalho é distinta. Refazer o teste após entrar com chuva e sair pela manhã. | M07 · Estações, clima e luz · PARCIAL |
| 39 **Clareira no terreno bruto** · Vista geral | Uma construção ocupa só uma parte do terreno. Usar a imagem pequena para comparar massas e vazios, sem medir pixels de objetos. | M06 · Terreno e regiões · PARCIAL |
| 40 **Canais entre canteiros** · Vista geral | A água cria áreas menores ligadas por passagens. Verificar a legibilidade das travessias quando o mapa está reduzido. | M09 · Solo e plantio · PARCIAL |
| 41 **Mesa e janela da cozinha** · Cena | Uma janela orienta a área de preparo e a mesa deixa passagem dos dois lados. Conferir circulação, fogão e louça no mesmo quadro. | M12 · Casa e cozinha · A FAZER |
| 42 **Ilhas produtivas** · Vista geral | As pontes chegam a pátios com destinos distintos. Manter o retorno por uma rota alta quando o atalho estiver alagado. | M06 · Terreno e regiões · PARCIAL |
| 43 **Saída na penumbra** · Cena | A escada surge numa área iluminada entre sombras. Aplicar esse contraste à saída de uma gruta e conferir a volta ao ar livre. | M07 · Estações, clima e luz · PARCIAL |
| 44 **Quarto junto à lareira** · Planta | A troca de piso comunica o limite dos ambientes. Distinguir o espaço de brincar do calor da lareira e da passagem até a cama. | M12 · Casa e cozinha · A FAZER |
| 45 **Entrada no paredão** · Cena anotada | O recorte da rocha indica um destino entre as árvores. Desconsiderar o destaque vermelho e testar se a entrada se entende sozinha. | M04 · Circulação e comandos · PARCIAL |
| 46 **Tronco na bifurcação** · Cena | Tronco, curva e telhado verde orientam a travessia. Variar o volume das copas na borda e deixar visível o próximo desvio. | M04 · Circulação e comandos · PARCIAL |
| 47 **Estufa junto ao bosque** · Cena | A madeira cria um corredor de trabalho entre as colmeias. Fazer a rota de coleta chegar a cada caixa sem pisar na florada. | M13 · Obras rurais · A FAZER |
| 48 **Fauna vista em conjunto** · Prancha | A postura distingue os animais mesmo sem cenário. Comparar a ave e o mamífero no mesmo plano do jogador antes de definir escala. | M11 · Criação e diversidade · A FAZER |
| 49 **Da floresta à praia** · Vista geral | O verde fechado e a areia aberta formam áreas vizinhas. Reduzir a densidade vegetal ao se aproximar da passagem para a costa. | M06 · Terreno e regiões · PARCIAL |
| 50 **Segunda vista da trilha** · Recorte relacionado | Retoma a bifurcação da 46. Conferir se o tronco e a curva ainda orientam quando o enquadramento corta a borda da mata. | M04 · Circulação e comandos · PARCIAL |
| 51 **Divisórias do estábulo** · Cena | O feno, as divisórias e os animais organizam o serviço. Planejar um acesso ao cocho e um retorno que permaneça livre com o bando inteiro. | M11 · Criação e diversidade · A FAZER |
| 52 **Horta ao lado das aves** · Cena | A cerca separa os usos do terreno e orienta a chegada ao abrigo. Testar a leitura da porteira com o canteiro pronto para colher. | M11 · Criação e diversidade · A FAZER |
| 53 **Subida entre patamares** · Vista geral | A escada se encaixa na quebra de altura. Fazer a trilha apontar para o início da subida antes de o jogador chegar ao paredão. | M04 · Circulação e comandos · PARCIAL |
| 54 **Encontro na praia** · Montagem | A mesa é o ponto comum entre os participantes. Reservar posições para conversar e servir, sem tomar a legenda como interface de jogo. | M19 · Cenas e persistência · A FAZER |
| 55 **Mata cortada pelo rio** · Vista geral | A água faz curvas e os caminhos reaparecem nas clareiras. Escolher um marco identificável perto de cada travessia. | M06 · Terreno e regiões · PARCIAL |
| 56 **Lote sob a neve** · Vista geral | O gelo muda a leitura da superfície e as árvores perdem volume. Conferir a mesma rota em duas estações e indicar onde ainda se obtém água. | M07 · Estações, clima e luz · PARCIAL |
| 57 **Contorno do lote** · Imagem anotada | O limite do terreno acompanha a lagoa. Verificar a divisa caminhando e omitir as marcações gráficas da análise de cor. | M08 · Mapa e interface móvel · PARCIAL |
| 58 **Progresso e objetos** · Painel | Ícones e fileiras separam os tipos de conquista. Mostrar a habilidade em evolução e o benefício seguinte em um toque. | M08 · Mapa e interface móvel · PARCIAL |
| 59 **Salão com jogos** · Cena | Mesas, balcão e jogos formam focos de encontro. Distribuir horários entre esses pontos para evitar que todos parem na porta. | M24 · Festivais e calendário · A FAZER |
| 60 **Cerimônia no jardim** · Composição | O arco e os convidados deixam o centro livre. Ensaiar a entrada, a pausa e a dispersão sem bloquear a câmera. | M22 · Amizade e família · A FAZER |
| 61 **Prévia do personagem** · Painel | O personagem permanece à vista durante a escolha das cores. Conferir a figura em movimento nas quatro direções antes de confirmar. | M18 · Origens e primeira semana · A FAZER |
| 62 **Píer ao lado do moinho** · Cena | O espaço aberto diante da margem permite ler a aproximação. Manter visíveis o pé do jogador e o ponto de abastecimento. | M15 · Pesca, coleta e exploração · A FAZER |
| 63 **Queda entre paredões** · Cena | A parede, a espuma e a água calma separam alturas. Concentrar a animação na queda e conservar uma faixa tranquila a jusante. | M06 · Terreno e regiões · PARCIAL |
| 64 **Fundo raso junto à areia** · Cena | A cor muda entre a areia, os objetos submersos e o fundo. Fazer a profundidade crescer a partir da margem e preservar a leitura da boia. | M15 · Pesca, coleta e exploração · A FAZER |
| 65 **Pomar planejado** · Cena com interface | As curvas entre grupos de árvores quebram a repetição. Testar a leitura dos frutos quando a barra de ferramentas muda de posição. | M09 · Solo e plantio · PARCIAL |
| 66 **Passagem do trem** · Cena | O trilho cruza o cenário e o veículo ocupa só parte do percurso. Sinalizar uma chegada pelo som e liberar novamente a passagem após o evento. | M19 · Cenas e persistência · A FAZER |
| 67 **Outro recorte da colheita** · Recorte relacionado | A cena também aparece na 52. Estudar o enquadramento do abrigo e desconsiderar o texto editorial como evidência de mecânica. | M09 · Solo e plantio · PARCIAL |
| 68 **Salão abandonado** · Cena | Luz pelo teto, tábuas partidas e plantas contam o abandono. Fazer a reforma remover um obstáculo e abrir um uso concreto do cômodo. | M20 · História principal · A FAZER |
| 69 **Pracinha junto à encosta** · Cena | O limite da área de brincar separa o encontro do fluxo da rua. Integrar uma parada de moradores ao trajeto entre escola e casa. | M02 · Vila de Lúcia, Bento e Teo · PARCIAL |
| 70 **Pedra e madeira no píer** · Cena | O contraste entre a borda irregular e o acesso reto indica onde chegar. Agrupar folhagem fora do alcance de uso do regador. | M15 · Pesca, coleta e exploração · A FAZER |
| 71 **Travessia em reparo** · Cena com interface | O trecho faltante explica a interrupção do caminho. Mostrar o custo na aproximação e fazer a rota mudar quando a obra termina. | M21 · Escolhas e obras da vila · A FAZER |
| 72 **O lote antes da limpeza** · Vista geral | A vegetação ocupa áreas de tamanhos diferentes ao redor da casa e da lagoa. Planejar uma primeira limpeza que revele um atalho. | M09 · Solo e plantio · PARCIAL |
| 73 **Conversa diante do prédio** · Cena com diálogo | O retrato e a fala ocupam a parte inferior, deixando a fachada como contexto. Validar texto comprido e a posição de quem fala no celular. | M19 · Cenas e persistência · A FAZER |
| 74 **Oficina iluminada** · Cena | A entrada e o chão ficam quentes contra a noite fria. Usar luz localizada nas janelas e na chegada à porta. Comparar no mesmo horário com a luz apagada. | M07 · Estações, clima e luz · PARCIAL |
| 75 **Encontro no salão** · Cena | O tapete separa a passagem central dos grupos junto às paredes. Ensaiar uma chegada tardia sem atravessar os participantes. | M24 · Festivais e calendário · A FAZER |
| 76 **Primeira saída da cabana** · Cena com interface | Pedras e árvores cercam o terreno ainda bruto. Garantir espaço para a primeira ação e deixar clara a diferença entre chão livre e solo lavrado. | M05 · Arquitetura restante · PARCIAL |
| 77 **Acesso à estrada** · Cena | A estrada tem borda firme e a trilha de terra se divide em manchas. Fazer o caminho desgastado afunilar ao se afastar do destino principal. | M04 · Circulação e comandos · PARCIAL |
| 78 **Gestos e retratos** · Prancha | A figura pequena e o rosto compartilham cores e cabelo. Conferir a identidade entre a caminhada, a surpresa e a conversa cotidiana. | M17 · Elenco e rotinas · A FAZER |
| 79 **Rosto com bigode** · Retrato isolado | A sobrancelha e o bigode definem a expressão mesmo de longe. Testar traços distintos nos rostos do elenco em escala de diálogo. | M17 · Elenco e rotinas · A FAZER |
| 80 **Visita à fazenda** · Cena com diálogo | A construção continua visível durante a conversa. Fazer o assunto da visita corresponder ao estado real da reforma no cenário. | M19 · Cenas e persistência · A FAZER |
| 81 **Estufa em corte** · Vista isométrica | A transparência mostra áreas de cultivo e circulação. Usar para pensar a função da planta interna e conservar nossa perspectiva quando o telhado sumir. | M13 · Obras rurais · A FAZER |
| 82 **Da serra ao mar** · Mapa ilustrado | O rio e a costa orientam antes dos nomes dos lugares. Fazer o mapa reduzido sinalizar a posição atual, a ponte e a próxima saída verificável. | M06 · Terreno e regiões · PARCIAL |
| 83 **Varanda de outono** · Peça isolada | A inclinação do telhado, a chaminé e a lenha sugerem uso. Diferenciar a silhueta das casas e conferir degrau, sombra e altura da porta com o jogador em pé. | M05 · Arquitetura restante · PARCIAL |

## Ordem de execução

1. Capturar uma manhã completa da saída de casa até a venda, com os dois protagonistas. Usar o mesmo percurso para arte, navegação, economia, áudio e perfil de desempenho.
2. Repetir com mudança de clima, visita à vila, cuidado dos animais e recarga. Corrigir primeiro problemas compartilhados de escala, câmera, contato e controles.
3. Estender a semana a profissões, obras, relações e festival. Registrar antes e depois de cada consequência.
4. Repetir a passagem de estação e o pós-final com partida antiga e nova. Usar a fila existente, sem mudar o estado das missões por documentação.

Veredito por critério e por cena deve ser abaixo, atende, supera, diferença intencional ou sem evidência. Identidade da ilha, personagens originais e ausência de combate são escolhas do projeto. Não usar semelhança de pixels entre jogos como nota de qualidade.
