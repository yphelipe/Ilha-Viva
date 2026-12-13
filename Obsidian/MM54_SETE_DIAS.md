# MM54 | Da praça ao canteiro

13/12/2026. Linha de desenvolvimento `novo-rpg/mm17-android-boot-oficios-na-roca`. Integração da MM52 com os recursos da [[MM53_JANELA]]. Identidade única de aplicativo preservada. Versão de teste 0.1.54, ARM64 em paisagem. Nenhuma ação no telefone de Yan.

## O que fazer na partida

Abra Diário e toque em Sete dias na vila. Mesmo sem inscrição, dá para comparar as metas de Lúcia e Bento, conferir se a mochila já cobre uma das trocas e marcar a praça. A inscrição, a troca da cesta e o resgate exigem a visita ao quadro das 8h às 18h, fora do horário da feira. O Diário não movimenta o inventário nem dá crédito de entrega.

* Na horta, a estimativa separa o que amadureceria até o prazo com rega diária do que amadureceria sem rega manual. Ambos os cenários usam as plantas existentes e a simulação da safra. A chuva, a irrigação e a virada da estação importam. A meta registra as ações efetivas. Os vasos da janela têm lembretes próprios e não entram na conta do campo.
* Em Guiar, o jogo indica a posição de trabalho, a ferramenta e a direção. O jogador ainda caminha, equipa e usa a ferramenta. Colheita e rega têm precedência sobre plantio e preparo. A sugestão de enxada procura terreno sem pedras no lote inicial. A orientação avança após o trabalho, termina se não houver outro alvo ou volta ao quadro ao cumprir a meta. Marcar outro destino substitui o guia. O caminho indicado é da sessão.
* Do vale ao cais usa o estado real da prensa e das bandejas. As duas fichas de insumos continuam acessíveis. Se as noites mínimas excederem o prazo, o aviso antecipa a dificuldade. Tempo de caminhada e compra não entra nesse cálculo.
* Lúcia comenta a horta e Bento os ofícios. Cada qual reage de duas formas, conforme o adubo ou a ração. A reação pessoal aguarda uma conversa elegível. O bilhete do quadro continua disponível até a nova inscrição. Nem a releitura nem o comentário repetem o prêmio. Uma data opcional em progresso.stats evita repetir a fala, admite partidas antigas sem esse campo e é descartada na nova inscrição.

## Cenários e resultados locais

Godot 4.7.2 sem janela. Dados de teste isolados. Sem geração paga, sem mudança de escala, música ou compressão.

| Cenário | Resultado | Limite |
|---|---|---|
| tools/diario_semana.gd | 22 telas, 228 passos, 56 ações. Dois formatos, duas carreiras, metas concluídas e retorno ao quadro | Posições de início de cada trecho e contagem de dias preparadas. Deslocamento da simulação entre canteiros |
| tools/inicio_oficios.gd e inicio_pesca.gd | 12 partidas, 120 recargas e 18.774 passos até o dia 8. Prêmio nos dias 7 e 5. Cesta única e inscrição nova confirmadas | Partidas configuradas, sem prólogo. Quadro acionado por sinais |
| tools/partida_sete_dias.gd | 325 passos e 30 ações por protagonista, sete releituras por partida, colheita e prêmio no dia 5 | Toques e analógico simulados. Introdução pulada |
| semana_prosa_tests.gd | Quatro combinações de rota e prêmio com oito recargas. Rejeição de dias inválidos, respeito a histórias, feira e aniversário | Posições e contadores de produção preparados |
| tools/janela_mm53.gd | Por protagonista, 42 passos e seis recargas até o terceiro dia | Um nabo e um milho fornecidos no teste |
| Regressão | 53/53 em tools/qa_mm45j.py. Editor com 2.318 verificações e 13 casos Python para a automação Android | A prova local do Android usa memória e comandos simulados. Verificar emulador para a revisão publicada |

A validação Android cruza o canteiro registrado na parada pelo jogo com as três leituras do nabo regado e das seis fileiras. Um nabo em outra posição agora falha mesmo que o resto do desenho esteja correto. Retomar após pausa não equivale a abrir o jogo após encerramento forçado.

A [validação da MM54](MM54_VALIDACAO.md) reúne a prova gráfica e a medição do APK. Continuam em aberto a experiência humana, a fluidez no Galaxy S23 e a expansão de conteúdo sobre os 40.660.407 bytes da MM48. O catálogo local indica 29 destinos e 6 interiores. O novo guia não cria localidades. A expansão de 20 MB úteis ainda não foi atingida nesta etapa.

## Revisão da manhã

A captura 04_dois_ritmos da execução 49143892760 expôs mensagens de dois dias e duas notificações de correio na mesma posição depois de dormir em sequência no teste acelerado. O jogo agora usa uma única área de leitura, sem capturar o toque. Os recados da manhã são agrupados em páginas de até três linhas por 3,8 segundos de jogo ativo. A nova data substitui a antiga. A mesma frase só aparece uma vez por lote. As mensagens saem de perto do corpo, do relógio e das instruções. O teste da janela exige a identificação dos dois vasos quando uma planta já pode fornecer sementes e a outra pede água.

Em Godot 4.7.2 sem janela, hud_mm36_tests passou nas 546 verificações com três larguras. Os percursos de 42 passos até o terceiro dia passaram de novo com seis recargas para cada protagonista. A prova com imagens segue em qa_mm45.sh. O ajuste f60781d no teste dos gestos interrompe os canais antes de liberar a cena. A checagem de erros do motor permanece ativa.

## Referências de projeto

Consulta em 13/12/2026. [Notas oficiais de Stardew Valley 1.6](https://www.stardewvalley.net/stardew-valley-1-6-update-full-changelog/) motivaram o estudo de diálogos que reagem a acontecimentos. As situações, os textos e as regras são de Ilha Viva. [Gravação no Godot 4.6](https://docs.godotengine.org/en/4.6/tutorials/io/saving_games.html) e [suspensão em dispositivos móveis](https://docs.godotengine.org/en/4.6/tutorials/inputs/handling_quit_requests.html) orientam a distinção entre verificar o arquivo persistido e testar o ciclo do aplicativo. Ver [[MM52_INTEGRACAO]], [[MM51B_TROCA_DA_VILA]] e [[MM50C_BILHETES]].
