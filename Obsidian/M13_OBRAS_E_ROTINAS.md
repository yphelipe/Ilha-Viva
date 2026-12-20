# Da primeira safra às obras rurais • M13 a M16

[PR 42](https://github.com/yphelipe/Ilha-Viva/pull/42) · [Vídeo da oficina à entrega](producao/m13/obra.mp4) · [Câmeras](producao/m13/cameras.csv) · [Pares e hashes](producao/m13/comparacoes.csv) · [Regressões](producao/m13/testes.txt)

Base da despensa `c0968480`. Jogo e imagens em `b9acf191`, `807ac284` e `733777e5`. Percurso de produção e simulação anual em `6d1b83d8`. O vídeo usa o Godot desktop, HUD e controles dirigidos por eventos, 740 quadros a 20 Hz. As esperas foram condensadas. A carreira foi retomada na oficina, já com o dinheiro ganho.

## O que fazer no jogo

1. **Obras.** Na oficina de Bento, toque em Ampliar galinheiro. Confira saldo, vagas atuais, livres e futuras, prazo e quem fornece a madeira. Voltar mantém o caixa. Confirmar grava o pedido imediatamente. As toras do pátio saem junto com seu bloqueio, as vagas chegam na manhã seguinte. Nas placas dos lotes do sul, compare estufa e celeiro. A área prevista e os acessos vêm das colisões e portas do próprio projeto. O orçamento impede encomenda sem saída livre.
2. **Ofícios.** Na oficina confira energia por uso, capacidade de água, irrigação ou área adicional, prazo, desconto e perícia antes de investir. Durante o serviço continue com a ferramenta básica e retire a melhoria em Bento. Um exemplo no começo da carreira é pagar 340 pela enxada e passar de quatro a três de energia por uso após retirar. A [prévia de veterano](producao/m13/oficina/feminino_enxada.png) já inclui a redução por experiência.
3. **Pesca.** Vá à margem sem vara e consulte Teo no diário. A partir do segundo dia é possível aprender, vender um peixe por remessa e atender o pedido com outro. Quando a lagoa para de render, o retorno agora distingue cota, falta de peixes e previsão para a manhã seguinte. Uma previsão vazia recomenda dar descanso àquela água.
4. **Comércio.** Toque no saco de sementes para consultar o lote. O botão de preço continua sendo a compra. A ficha mostra quantidade na mochila, a caminho, disponibilidade, saldo, janela e primeira colheita com rega diária. Lúcia entrega no ato e a estrada entrega na manhã seguinte. No verão 24, o milho já perde a janela e o tomate ainda chega ao outono 2. No outono 24, o nabo retirado hoje pode chegar ao dia 28, enquanto um dia de espera muda a previsão. A estufa tem regra própria.

### Imagens de uso

| Ação | Antes ou preparação | Depois ou efeito |
|---|---|---|
| Obra | [Oficina](producao/m13/oficina/feminino_obras.png) · [Orçamento](producao/m13/oficina/feminino_ampliacao.png) | [Recibo](producao/m13/oficina/feminino_pago.png) · [Pátio](producao/m13/oficina/masculino_canteiro.png) · [Entrega](producao/m13/oficina/masculino_entregue.png) |
| Lote e uso | [Estufa](producao/m13/oficina/masculino_estufa.png) · [Milho](producao/m13/ensaios/milharal_1x.png) | [Moagem](producao/m13/ensaios/moendo_1x.png) · [Extração](producao/m13/ensaios/extracao_1x.png) |
| Processamento | [Simples](producao/m13/ensaios/simples_1x.png) · [Segundo avatar](producao/m13/ensaios/masculino_simples_1x.png) | [Mel](producao/m13/ensaios/venda_mel_1x.png) · [Encomenda](producao/m13/ensaios/encomenda_1x.png) |
| Lagoa | [Sem estoque](producao/m13/antes/repouso.png) · [Cota](producao/m13/antes/cota.png) · [Retorno](producao/m13/antes/retorno.png) | [Sem estoque](producao/m13/depois/repouso.png) · [Cota](producao/m13/depois/cota.png) · [Retorno](producao/m13/depois/retorno.png) |
| Lotes | [Primavera](producao/m13/antes/sementes1.png) · [Verão](producao/m13/antes/sementes52.png) · [Outono](producao/m13/antes/sementes82.png) | [Saco](producao/m13/depois/saco1.png) · [Verão](producao/m13/depois/saco52.png) · [Outono](producao/m13/depois/saco82.png) |

## Inspeção visual independente

Referências consultadas para as cenas, de acordo com o catálogo MM40B e a régua visual. 03, 52 e 67 orientam a ligação de telhados, chão e acessos do abrigo. 12 orienta a leitura à noite. 24 e 51 guiam os intervalos entre produção, trilha e vegetação. 26 e 41 orientam profundidade do comércio e das bancadas. 70 orienta margem e equipamento de pesca. A qualidade de referência de Stardew Valley aqui é poder ler uma rotina no espaço, antecipar uma perda de safra e voltar à vila com um destino claro. Nenhum pixel externo foi aproveitado.

A régua do próprio jogo é [casa_d de dia](producao/m13/depois/varanda610.png) e [à noite](producao/m13/depois/varanda1250.png), mais [interior_casa_d de dia](producao/m13/depois/sala_casa610.png) e [à noite](producao/m13/depois/sala_casa1250.png). A fachada tem tela de 128 × 104, corpo útil de 106 × 87 e porta de duas folhas. O interior ocupa 256 × 192. Comparei o apoio dos pés, a linha do beiral, os espaços entre madeira, sombra e reflexos, e a hierarquia da porta. Mantive o tamanho nativo dos sprites.

Godot 4.6.3, 585 × 270 com HUD, protagonista feminina, dia 11, sol e maré baixa. Os sufixos 610 e 1250 indicam minutos do dia, 10h10 e 20h50. São 56 pares espaciais em 14 exteriores e 14 interiores, mais seis pares de interface. Quando os arquivos são idênticos, o índice aponta para o mesmo PNG. São enquadramentos controlados de inspeção. As caminhadas têm testes próprios.

### Primeiro foco • a vizinhança do moinho

| Cena | Base 10h10 | Jogo 10h10 | Base 20h50 | Jogo 20h50 |
|---|---|---|---|---|
| Conjunto | [Antes](producao/m13/antes/moinho610.png) | [Depois](producao/m13/depois/moinho610.png) | [Antes](producao/m13/antes/moinho1250.png) | [Depois](producao/m13/depois/moinho1250.png) |
| Azul, Teo | [Antes](producao/m13/antes/teo610.png) | [Depois](producao/m13/depois/teo610.png) | [Antes](producao/m13/antes/teo1250.png) | [Depois](producao/m13/depois/teo1250.png) |
| Clara, Entreposto | [Antes](producao/m13/antes/entreposto610.png) | [Depois](producao/m13/depois/entreposto610.png) | [Antes](producao/m13/antes/entreposto1250.png) | [Depois](producao/m13/depois/entreposto1250.png) |

- **Entreposto** em (82,15). O acesso acabava visualmente antes da estrada. A trilha passa pela soleira até a linha 19. Duas copas vinham da mesma substituição forçada na camada final de desenho. Removi essa sobreposição para deixar aparecer o café e o hibisco previstos pelo habitat. Não movi os obstáculos. O vermelho liso continua destoando.
- **Casa de Teo** em (60,11). O cesto de interior parecia um disco suspenso. Usei o cofo de chão já autorizado, sob o varal, fora do eixo de entrada. A sombra acompanha a base. Ajustei a posição após verificar que a primeira montagem encobria a rede. A folha escura e o azul continuam distintos do moinho.
- **Moinho** em (75,7). Arquivo `moinho_1812.png`, tela de 96 × 96 e silhueta de 88 × 92. O arco, a roda e o encontro com a água continuam identificáveis. Nenhuma porta, roda ou máscara de colisão foi redimensionada.

### Fila de desenho e composição por região

Caminhos relativos a `godot/art/sprites/`. P1 significa conflito de leitura do objeto central. P2 significa acabamento a reavaliar antes de outro lote. Nenhuma linha constitui autorização de geração ou aceite.

| Região e imagem | Arquivos | Parecer e próxima ação |
|---|---|---|
| [Nascente, leste](producao/m13/depois/entreposto610.png) | `oficio_rota_alfandega.png` 108 × 71, `oficio_rota_claraboia.png` 38 × 34 | P1. Refazer telhas com fiadas, espessura do beiral e sombra própria do guichê. O realce da claraboia compete com a porta. Manter reboco claro e cobertura vermelha. |
| [Ligação Vila–Nascente](producao/m13/depois/teo1250.png) | `fachada_casa_teo_p21_chao.png` 108 × 76, `oficio_rua_arrasto.png`, `cofo_redes_mm48.png` | P2. Tábuas e linha contínua do telhado azul pedem mais relevo e luz lateral. Preservar soleira térrea, cofo e varal. |
| [Fazenda](producao/m13/depois/varanda1250.png) e [ninho](producao/m13/ensaios/ninho_1x.png) | `galinheiro_casa_poedeiras.png` 92 × 67 | P2. A frente triangular perde separação junto à rampa à noite. Manter portinhola independente. Ninho e ação legíveis, a mensagem matinal ainda compete com o objetivo de recolher. |
| [Vila](producao/m13/depois/vila610.png) e [Bento](producao/m13/depois/bento1250.png) | `venda_verde_1712.png`, `fachada_oficina_p21.png`, `padaria_1812.png` | Preservar coberturas próprias e aberturas. P2 no [piso da mercearia](producao/m13/depois/sala_mercearia610.png), `oficio_mercearia_piso_ceramico.png`. A grade alaranjada compete com o estoque. |
| [Mata](producao/m13/depois/mata610.png) e [apiário](producao/m13/depois/sala_apiario610.png) | `baoba_duplo_1712.png`, `apiario_1812.png`, `oficio_serra_caixa.png` | P2. As caixas gêmeas sob a mesma luz confundem as etapas. Variar o conteúdo e a silhueta em futuro desenho mantendo a entrada livre. |
| [Serra](producao/m13/depois/serra610.png) | `escarpa_1712.png`, `cachoeira_1712.png`, `passadico_1712.png` | P2. Repetição dos recortes de rocha e contraste alto na transição da queda para o passadiço. Preservar patamares e eixos de circulação. |
| [Vale](producao/m13/depois/vale610.png) e [fonte](producao/m13/depois/fonte1250.png) | `cerca_vale_1712.png` | P2. Trechos curtos junto aos vãos e ícone de livro muito próximo da cabeça. Rever a posição do aviso antes de pedir arte. A sensação de bloqueio carece de reprodução física. |
| [Manguezal](producao/m13/depois/mangue610.png) | `oficio_mangue_rizofora.png`, `oficio_mangue_passarela.png` | P2. Raízes de mesma silhueta repetem o ritmo das pranchas quentes. Preservar borda transitável e variar a ramificação na próxima revisão. |
| [Litoral](producao/m13/depois/litoral1250.png) | `farol_1712.png`, `frente_pier_1712.png` | P2. Encontro da areia com o píer ainda rígido. A base do farol à noite dispensa troca. |
| [Guichê](producao/m13/depois/sala_entreposto610.png), [moinho](producao/m13/depois/sala_moinho610.png), [secagem](producao/m13/depois/sala_secagem610.png), [trançado](producao/m13/depois/sala_trancado610.png) e [torre](producao/m13/depois/sala_farol1250.png) | `oficio_rota_piso.png`, `oficio_moinho_piso.png`, `oficio_secagem_piso.png`, `oficio_trancado_piso.png`, `torre_piso_1712.png` | P2. Comparar contraste das juntas e gradientes longos com o piso da casa. Preservar plantas, áreas de trabalho e sombra da moega. |

## Auditoria de jogo

Os resultados abaixo separam riscos de perda ou bloqueio (P0), problemas de progressão e orientação (P1) e acabamento (P2). [Resumos extraídos dos testes](producao/m13/testes.txt).

| Prioridade | Reprodução | Resultado e limite da prova |
|---|---|---|
| P0 • dinheiro e obra | O primeiro toque na ampliação podia pagar 600 sem uma etapa de conferência. Cancelar, confirmar duas vezes, usar cotação antiga, falhar ao salvar e reabrir na véspera e no dia da entrega. | Corrigido. Orçamento obrigatório nas reformas com devolução de estado se a gravação falhar. No save da oficina, 12.300 → 11.700 uma vez, seis vagas até dormir, oito no dia 618. Toras e colisão mudaram juntas. |
| P0 • bloqueio de porta | A área útil e a saída das obras não eram apresentadas. Construir estufa e celeiro em cada um dos três lotes. | Projeção da pegada, acesso sul e verificação antes do pagamento. 300 verificações com as duas carreiras, incluindo toras, materiais, último lugar, lote, limite do silo e seis canteiros de estufa. Os casos de limite usam estado preparado. A casa ampliada conservou a despensa, com 15 recargas por carreira e retorno no dia 619. |
| P0 • circulação | Ida e volta nas dez conexões, toque e analógico, duas carreiras. | 80 trechos, 32 reaberturas e 12 colisões dirigidas. Rota adicional do sul em cada carreira com 50 destinos no cadastro, sem afirmar uma visita individual a cada destino. No teste da mercearia pelo mapa, 109 células, 22 curvas e 736 passos acompanhados pelo minimapa em cada percurso. |
| P0 • receitas | Comprar na loja, plantar três milhos, colher, centrifugar, moer, assar, recarregar e repetir ação com a pilha no limite. | Em cena, os dois perfis fecharam a encomenda no dia 7. Os ingredientes foram obtidos no jogo. A saturação artificial da pilha foi revertida antes da retirada real. O teste usa relógio acelerado e comandos dirigidos. |
| P1 • progresso | A oficina pedia investir sem expor o efeito. | Ficha com custo real, prazo e ganho. Ensaio instrumentado com saldo e posição preparados, mesmo segundo dia chuvoso, enxada básica ou retirada em Bento, três células por rodada. Nos dois perfis foram 117 passos de simulação a 60 Hz (1,95 s), contato no 22º quadro de cada golpe. Energia de 12 para 9. O tempo exclui deslocamento. |
| P1 • pesca | Tentar novamente com cota cheia ou sem peixe gerava retorno genérico. | Seis casos de margem, sem consumo por tentativa recusada. Na recuperação de estoque fracionário, a pista de um peixe foi confirmada ao dormir. Ambos encontraram Teo, pescaram e atenderam o pedido até o dia 3, com 337 moedas, sem gastar semente nem adquirir animal. |
| P1 • calendário | Confundir retirada imediata com entrega ao amanhecer podia sugerir uma semeadura perdida. | 2.688 combinações de datas, culturas, carreiras e canais de entrega. A consulta por ícone não debita. Na loja, cancelar a consulta e comprar cinco sementes de milho reduziu o caixa de 250 para 110. |
| P1 • relações e retomada | Conversas, presente, horários, chuva, porta de morador, festas, memórias e bilhetes. | Passaram as suítes de agenda, rotina de Lúcia, cena social, portas, memórias, feira, diário e início de carreira. No ensaio de recados com posições preparadas foram 38 ações, 18 toques e cinco recargas. A travessia da quadra com encomenda registrou 1.008 passos e 13 toques. Falta observar todo o elenco em cada transição de estação e aniversário. |
| P1 • criação | Comprar ração antes de ter a ave, alimentar, recolher e vender sem liberar a vara. | Oito postos e 41 toques por perfil na regressão M11. Nas duas rotas sem pesca, ninho com um ovo no dia 8 e saldo de 298 no dia 9. A carreira de compra de galinha e zebu desde o título chegou ao dia 72 com 252 moedas em cada perfil. |
| P2 • movimento | [Pasto em dois instantes](producao/m13/ensaios/pasto_015.png), [segunda posição](producao/m13/ensaios/pasto_065.png), [campina](producao/m13/ensaios/campina_065.png), [terreiro](producao/m13/ensaios/terreiro_065.png) e [oito poleiros](producao/m13/ensaios/poleiro_8.png). | O ensaio de marcha isolado registrou 3.779 verificações, com pico de 3,16 px e reprojeção de até 13,04 px na troca de vista. A cena a 585 × 270 verificou repouso, oito fases e apoio em ambos os avatares. Os girassóis podem cobrir o gado mais distante. Conservar os 12 ajustes visuais da M11 em aberto. |

### Leitura das rotinas e estações

- Um único save após a moagem permite comparar rotas mutuamente exclusivas. Broa simples por 360, duas broas com mel por 720 na feira ou encomenda de baunilha por 900 na padaria. O teste restaura o ponto de escolha e confere o estoque. Não some os três valores. São 5.694 passos do roteiro em cada carreira incluindo as bifurcações. [Prova reproduzível](../tools/qa_safra_m14.sh).
- [Simulação anual](producao/m13/estacoes.csv). Dificuldade clássica, 250 moedas, dois perfis, duas sementes de decisão (2301 e 2302), três rotinas, 112 dias, 25 dias chuvosos e quatro datas de feira. Venda por remessa. Cada vez que o caixa atinge 600 pela primeira vez, um ramo separado paga e recebe a ampliação. O histórico anual mantém o caixa original e é reaberto a cada estação.
- Pela pesca foi possível investir na manhã do dia 6. Na lavoura de três canteiros, nos dias 25 ou 26. Com aves e coleta para custear o início, no dia 33. Ao fim do ano, respectivamente 7.591–7.950, 1.560 e 1.881 moedas. A rotina agrícola para de semear no inverno. O laboratório estima tempo de viagem, usa probabilidade de acerto de 65% na pesca e não frequenta todas as bancas. Os números justificam investigar alternativas de inverno e o custo de oportunidade de plantar mais canteiros. Não alterei preços com base numa política que limita a área e em duas sementes. O ensaio mais amplo MM23 passou também com oito estratégias, três dificuldades, duas sementes e marcos ao fim de 28, 112 e 336 dias.
- A meta de legibilidade é o jogador poder escolher entre esperar uma entrega, usar uma colheita na cozinha, pescar durante a chuva ou cuidar dos animais. A visita a Teo conecta a exploração à vila. A prévia da oficina e a ficha de sementes mostram a consequência antes do gasto. Ainda falta medir a descoberta dessas pistas por uma pessoa sem roteiro.

### Separação dos ensaios

A prova de desenvolvimento precisa de uma função de gravação isolada, pois o modo QA não grava o slot normal. O teste de pular a chegada de Teo agora verifica no próprio instante da restauração a posição, orientação e destino, antes de medir a devolução dos controles. Durante dois quadros da agenda livre ele já podia ter andado 9,35 px. Não se aumentou a tolerância. A primeira captura de animais foi rejeitada pelo teste por usar 1170 × 540. Repeti a 585 × 270 e validei as nove imagens por avatar. O percurso de aves exige `SEM_PESCA=1`, e a navegação nos botões padrão da loja usa clique em coordenadas na prova de desktop. O toque do HUD e as ações de campo são exercitados à parte. As provas com ambiente de teste mal configurado foram descartadas.

### Desempenho de desktop

[CSV com rodadas e etapas](producao/m13/perfil.csv). Godot 4.6.3, Xvfb, OpenGL de compatibilidade, Mesa llvmpipe com três threads, 585 × 270, sem VSync, passo fixo de simulação a 20 Hz. Mesmos scripts, save de lavoura, câmera e circuito de serra. Ordem A B B A A B, com A em `c0968480` e B em `733777e5`. Mediana e p95 em ms, agrupando os quadros das três repetições por revisão. Desenho é o intervalo medido pelo roteiro, sujeito à sincronização do renderizador de software.

| Cena | Amostras por revisão | Desenho A → B | Quadro completo A → B |
|---|---:|---|---|
| Título | 360 | 5,113 / 9,373 → 5,332 / 9,788 | 5,404 / 9,647 → 5,962 / 11,761 |
| Lavoura | 630 | 20,236 / 29,358 → 20,008 / 29,251 | 23,422 / 32,379 → 22,526 / 32,850 |
| Serra | 1.899 | 20,695 / 32,400 → 19,969 / 31,409 | 23,670 / 36,842 → 23,021 / 35,697 |

O desenho ainda domina o custo. Medianas de chamadas preservadas em 258 na lavoura e 296 na Serra. A cauda do quadro completo na lavoura subiu 0,471 ms e a do título subiu 2,114 ms. Resultado misto, sem evidência de ganho geral, sem cortes de qualidade. Estes tempos incluem a carga da máquina de testes e não estimam o desempenho de um S23.

### Pacote de teste

[APK ARM64 v83](https://github.com/yphelipe/Ilha-Viva/actions/runs/50561798180/artifacts/17339304551) · [Boot API 35](https://github.com/yphelipe/Ilha-Viva/actions/runs/50561798180/job/156013829792) · [Evidências](https://github.com/yphelipe/Ilha-Viva/actions/runs/50561798180/artifacts/17340400400) · [CI do jogo](https://github.com/yphelipe/Ilha-Viva/actions/runs/50561798237) · [CI da simulação anual](https://github.com/yphelipe/Ilha-Viva/actions/runs/50562990988)

Assinado, sem permissão INTERNET. [Despensa v80](https://github.com/yphelipe/Ilha-Viva/actions/runs/50491970296/artifacts/17311337875) 41.948.898 → 41.957.090 bytes (+0,008192 MB, +0,0195%). SHA-256 `30ba03bb391351239ed32c434fe823ddd8b026b7dc08c7f8646dbc41cbef0d63`. Inventário do APK registra 835.041 bytes de arte, 10.285.193 de áudio, 65.330 de dados e 1.330.771 de scripts nas categorias medidas. O delta físico inclui empacotamento. Não há novas mídias no jogo nem ganho de 20 MB de conteúdo. Faltam 18.703.317 bytes para o alvo físico de 60.660.407 e 358.042.910 para 400 MB. Permanecem 50 destinos, 49 pedidos e 30 técnicas. Nenhuma medição em celular físico. Zero chamadas e zero débitos PixelLab, bloqueio preservado, último registro 1,6 sem consulta nova. A revisão visual continua em aberto.

## Continuação • M17, a hora dos moradores

A revisão de Amigos revelou que a descrição de Lúcia terminava em “vida de t...”. A frase de Bento também quase alcançava o botão. Reescrevi as duas sem alterar o tamanho do texto nem dos controles. A nova linha de aniversário chama atenção no próprio dia e informa a localização. Se o morador está andando, prevalece a região da posição física. Dentro, a ficha indica o serviço aberto, o fim do expediente ou a casa de Teo, inclusive quando ele já mora com o jogador. O caderno consulta a mesma função. Consulta não concede amizade ou presente.

Quando o primeiro ovo já está pronto, o objetivo em História agora diz “Recolher ovo” e o diário explica ninho e porta. O contador continua zerado até a retirada. Vida livre mantém o HUD sem a lista de missões.

| Outono 5 • 1× | Antes | Depois |
|---|---|---|
| Amigos 10h10 | [Descrição cortada](producao/m13/amigos/antes_feminino/amigos610.png) | [Lúcia na mercearia](producao/m13/amigos/depois_feminino/amigos610.png) |
| Amigos 20h50 | [Sem localização](producao/m13/amigos/antes_masculino/amigos1250.png) | [Fora do balcão](producao/m13/amigos/depois_masculino/amigos1250.png) |
| Terreiro de dia | [Objetivo genérico](producao/m13/amigos/antes_feminino/ovo610.png) | [Ação explícita](producao/m13/amigos/depois_feminino/ovo610.png) |
| Terreiro à noite | [Antes](producao/m13/amigos/antes_feminino/ovo1250.png) | [Depois](producao/m13/amigos/depois_feminino/ovo1250.png) |
| Vida livre | [Dia igual nas duas versões](producao/m13/amigos/depois_masculino/ovo610.png) | [Noite](producao/m13/amigos/depois_masculino/ovo1250.png) |

O ensaio dirigido prepara calendário, ovo e posição para poder repetir a imagem. Oito quadros por versão. Os testes medem as seis linhas na fonte real e no espaço de 312 px, verificam a agenda, a ausência de débito e os dois modos do HUD. A suíte de interface passou em 467 verificações. Não há retratos ou animações inéditos. O exame do elenco além de Teo, Lúcia e Bento e o parecer sobre as expressões seguem abertos.

A v83 acima é a prova intermediária. A v84 acrescenta esta correção de leitura. Os links da execução, os bytes e os resultados da v84 devem ser conferidos no [PR de produção](https://github.com/yphelipe/Ilha-Viva/pull/42) pelo commit correspondente. Os resultados da v83 não substituem a validação da v84.
