# Sete dias na vila

Versão de teste MM50B de 13/12/2026, sobre a correção dos toques em 17412a4. O objetivo é dar uma escolha a quem já joga e orientar quem ainda procura o primeiro ingrediente.

## Como jogar

No mapa, abra Lista e escolha Quadro. Na praça, na casa (60,19), olhe para cima e use a mão. Abra Sete dias. A inscrição e a retirada funcionam das 8h até antes das 18h, fora da feira. O dia da inscrição conta. Os dois caminhos ficam disponíveis em uma partida em andamento.

| Caminho | Metas depois da inscrição | Preparação |
| --- | --- | --- |
| Horta da vila | Plante quatro vezes e colha quatro vezes | Verifique a previsão da safra. Em condições favoráveis, quatro nabos regados levam quatro noites. |
| Do vale ao cais | Entregue um queijo curado e retire dois lotes do secador | Confira a cabana e separe queijo fresco, milho ou laranja. A prensa demora duas noites. O secador leva uma noite por lote. |

No quadro, escolha três adubos ou oito rações. A produção permanece com o jogador, descontados os ingredientes usados e as entregas normais. Se o estoque estiver cheio, o prêmio continua disponível. O prêmio conquistado dentro dos sete dias não vence. Depois de receber, aguarde o fim dessa semana para tentar outra vez. Quem não completa a tempo pode iniciar outra tentativa sem multa.

A ficha Insumos da queijaria e a do secador consultam a mochila, o estágio das obras e a disponibilidade da colheita. A indicação muda com a coleta e a estação. Conferir estoque não cria itens. As rotas não movem o personagem.

## Arte em uso

Revisão de direção de duas peças do [lote MM49](MM49_PILOTOS.md), sem geração ou débito adicional. A mesa do pomar agora tem o calibrador de 33 × 19 atrás das frutas, com a base apoiada no tampo. A folha de serviço da feira de 46 × 15 usa duas regiões separadas. A entrega a Lúcia mostra o pão. Duas vendas avulsas mostram o bilhete de Bento. A leitura preserva o pedido até a entrega. A retirada e o fim da manhã recolhem o serviço. A geometria dos balcões permanece igual.

[Calibrador](evidencias/mm49/pilotos/calibrador_mm49_cheio_1x.png) · [Pão](evidencias/mm49/pilotos/servico_cafe_mm49_1x.png) · [Bilhete](evidencias/mm49/pilotos/servico_cafe_mm49_bilhete_1x.png). As imagens são dos ensaios anteriores. Os arquivos originais passaram para a pasta de jogo. O registro atual fica em ledger/fazenda_mm49_resultados.json. Das 28 peças originais, cinco ficam em uso, seis continuam candidatas e 17 seguem reprovadas. A placa de incubação ainda compete com o telhado. Aprovação do jogador pendente.

Na [prancha de referências](MM40B_83_REFERENCIAS.md), comparei a distribuição das estações entre as frutíferas (24) e a leitura de alimentos sobre balcões com espaço para circular (26 e 59). Na câmera de jogo, a fileira de aberturas do calibrador permanece acima dos cestos. Na banca, o prato e o bilhete ocupam o mesmo lado do tampo, com silhuetas distintas. O veredito de comparável vale para esses usos específicos.

## Testes e limites

Godot local 4.7.2, com entradas de toque simuladas. Semana com 38 ações, dez sequências de toque e cinco recargas. Testes em posições dirigidas, com insumos na rota de produção. Insumos com 48 verificações de tela e 22 rotas em duas proporções. Os dois percursos completos da MM50 repetem o toque ao trocar de página e voltam à lista. Com cada protagonista, 574 passos na queijaria e 643 no secador. O teste da banca confere as duas opções, horários, venda e recarga. O teste do pomar confere o apoio da peça. Os testes de Android e a auditoria de conteúdo são separados. A aprovação no Galaxy S23 continua pendente.

A [primeira MM50](https://github.com/yphelipe/Ilha-Viva/actions/runs/49136731450) mediu 40.727.968 bytes. A MM49 media 40.694.548. O incremento era de 33.420 bytes. O saldo elegível estimado contra a MM48 era de 55.695 bytes. A MM50B precisa de medição própria. A meta continua em 60.660.407 bytes de APK e 20.000.000 de conteúdo novo elegível sobre a MM48. Os testes, capturas, código do motor e áudio não contam para essa segunda medida.

## Lacunas de produção

| Frente | Evidência na primeira MM50 | Próxima verificação concreta |
| --- | --- | --- |
| Elenco | Três moradores com animações e duas pessoas com retrato configurado | Completar o retrato ausente e conferir expressões com falas, horário e chuva |
| Construções | Seis interiores definidos e prensa representada por acervo existente | Desenhar a prensa e suas etapas com escala própria, validar o acesso aos dois lados |
| Agricultura | Seis culturas ativas | Ampliar as famílias por estação, com sementes, crescimento, venda e receitas |
| Exploração | 29 destinos no terreno e 31 opções de orientação | Conferir trilha, ponte e passagens com os dois avatares, inclusive depois de recarregar |
| História | Dois roteiros em arquivos de cena, outros eventos no código | Conferir consequências distintas de ambos os inícios e reações dos moradores |

A referência para montagem é a [régua de ângulos do projeto](MM49_REGUA_E_ANGULOS.md). A estimativa de bytes únicos e a comprovação de que a atividade funciona permanecem independentes.
