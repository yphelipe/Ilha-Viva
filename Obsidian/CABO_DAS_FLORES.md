# Cabo das Flores

Experimento territorial sobre 3cac294 da #26. O #15 admite investigação em paralelo, sem aprovar a etapa 3. O protótipo não muda o ramo da missão ativa. Nenhum novo crédito, instalação paralela, áudio, imagem de preenchimento ou cópia de arte no pacote.

## O que mudou

| Medida na partida inicial | #26 | Piloto |
|---|---:|---:|
| Grade | 128 × 72 | 128 × 72 |
| Mar e outras águas | 3.338 | 3.149 |
| Casas secas | 5.878 | 6.067 |
| Casas caminháveis conectadas à saída | 4.999 | 5.174 |
| Destinos cadastrados | 32 | 33 |
| Objetos do layout | 961 | 995 |

O cabo ocupa 189 casas antes de mar, com 175 incorporadas à circulação e 14 com obstáculo. Não há deslocamento da origem nem de um só objeto da #26. O contorno ocupa as linhas 38 a 57. A trilha parte a leste do mirante e sobe para nordeste. Um istmo de quatro casas de largura separa a praia do capão. A região técnica continua Costa, com a mesma população de pesca. Sem novo morador ou construção.

O gerador tools/cabo_flores.py define 34 exemplares de dez tipos existentes. Gramínea de duna e moita salina na orla, pandanos abrigando a passagem, frangipanis, acácias, ravenalas e flamboyants na parte alta, pervincas e samambaias sob a copa. Dois hibiscos utilizáveis, uma atividade exclusiva. A passagem continua livre com os obstáculos ativos. tools/check_mundo_mm24.py recompila o mapa original e confere seu hash integral, recompõe o novo e exige alcance nos 444 cenários. tools/base_costa_mm39.gd mede a malha pelo guia e preserva as provas históricas.

## Como verificar

[Mapa de ida](evidencias/cabo/feminino_mapa_cabo.png) · [mapa de volta](evidencias/cabo/feminino_mapa_mirante.png)

| Momento na carreira | HUD 1× | HUD 2× |
|---|---|---|
| Mirante → istmo | [Entrada](evidencias/cabo/entrada_1x.png) | [Entrada](evidencias/cabo/entrada_2x.png) |
| Dia 1, hibisco sul | [Pólen](evidencias/cabo/polen_1x.png) | [Pólen](evidencias/cabo/polen_2x.png) |
| Dia 1, hibisco norte | [Polinizar](evidencias/cabo/cruzar_1x.png) | [Polinizar](evidencias/cabo/cruzar_2x.png) |
| Dia 2, chuva | [Colheita](evidencias/cabo/colher_1x.png) | [Colheita](evidencias/cabo/colher_2x.png) |

A primeira flor fornece pólen. A segunda fica com botões fechados até a manhã seguinte. Não há prazo de perda. Uma flor silvestre entra pela transação de estoque, sem pagamento em moedas. Três dias de intervalo, sem produção acumulada. Flor para truta com ervas, ração, adubo ou salada. Não há nova receita. O guia é temporário. Se esquecer o lado após carregar, o hibisco doador indica o receptor.

### Godot 4.6.3

Após importação, executar tools/qa_quadra_g2b.sh com Xvfb. tools/rota_cabo.gd usa carreira livre clássica sem introdução, dois avatares, 250 moedas e 12 sementes de nabo. Planejador por trechos, mão, orientação e A sintéticos. Seleção por toque no mapa e sinal do botão Guiar. Sem teleporte, itens injetados, ajuste de dia ou relógio. Conferidos o bloqueio lateral da água, visibilidade do pé na tela e continuidade da câmera no trecho, ida e volta pelo istmo e nova instância depois de polinizar. Caminhada até a cama e nova viagem na chuva. Feminino começou ao sul e voltou à casa às 16h40 do dia 2. Masculino começou ao norte e voltou às 15h50. Ambos com 1 flor, 12 sementes de nabo e 270 moedas pela missão anterior de conhecer a casa.

Na primeira execução o ensaio usou uma operação ausente em PackedVector2Array. Passou a indexar os extremos da rota. O carregamento rejeitou um código de planta válido por diferença de tipo numérico após JSON. Agora a comparação usa inteiro depois da validação de progresso. Três saves locais da #26 recarregados e regravados em cópias, um por final de Tramas e outro da restinga, com posição, inventário, resíduos e progresso preservados. Regressões separadas de origem inválida, ordem e intervalo. Intervalo de três dias coberto por regra, sem jogar até a segunda florada.

### Android e pendências

A prova Android usa a cópia byte a byte da partida caminhada até o istmo, com a mão selecionada, e dois toques para atravessar e voltar. A medição curta de marcha com ADB no emulador não representa desempenho do S23 nem o percurso inteiro no Android. Conferir os resultados no relatório da PR, inclusive tempo de quadro, memória, assinatura e auditoria dos bytes. Estimativa deduplicada não certifica uso integral do acervo. A meta acumulada da MM48 continua parcial.

O chapéu toca parte do hibisco durante a interação. O rótulo permanece fora da planta nas capturas. Para leitura sem HUD faltam estágios próprios de hibisco em botão, com pólen e com cápsula aberta. A candidata usa a variação existente de flores e cor, sem multiplicar a família. Pendentes descoberta humana, preferência de retorno, parecer visual e ensaio prolongado em aparelho.
