# Tramas da maré

Checkpoint experimental a partir de e9e4680. #15 e #25 continuam sem promoção. Mesmo mapa, mesmos 32 destinos cadastrados. A banca de laranjas, o viveiro e os pedidos semanais continuam independentes. Os dois trabalhos de Tramas usam datas no progresso, sem mercadoria fictícia ou alteração do catálogo. Slots anteriores começam sem essas chaves.

| Local | Acréscimo por carreira | Evidência com HUD |
|---|---|---|
| Pomar | Hibisco com flor removível. Pétalas e opção de entregar para mudas por 1 adubo | [Escolha](evidencias/tramas/rota/masculino_horta.png) |
| Vila | Quadro com guia, vaso com mudança de cor. Faixa por 1 semente de milho. Secagem condicional e trançado | [Quadro](evidencias/tramas/rota/feminino_quadro.png) · [varal](evidencias/tramas/rota/feminino_varal.png) · [trançado](evidencias/tramas/rota/masculino_tecer.png) |
| Costa | Pandano com gramínea de duna. Coleta conforme a maré e opção de entregar para pesca por 1 semente de mandioca | [Alta](evidencias/tramas/rota/feminino_folhas.png) · [entrega](evidencias/tramas/rota/feminino_entregue.png) |

Duas coletas, um tingimento, zero ou uma secagem, um trançado, uma entrega final. Sem repetição ou pagamento em moedas. A marcação é de sessão. Para mudar de destino depois de tecer, use o quadro ou vá direto à outra planta. Artes existentes em tamanho nativo, sem compra. O varal reaproveita uma malha de pesca e o vaso é ornamental. Faltam um suporte de tiras de pandano e um pote de tingimento aberto com faixa cor de hibisco para leitura sem legenda.

## Evidência e limites

Godot 4.6.3, partida livre clássica do zero, 250 moedas e 12 sementes de nabo. Em tools/rota_tramas.gd os caminhos usam o planejador por trechos, direção e ferramenta programadas, A sintético e botões da agenda por sinal. Sem reposicionar nem abastecer a carreira. Save conferido após cada operação e nova instância em Continuar diante da mercearia. Retorno à casa nas duas partidas. O teste inicial esqueceu de escolher a mão. A primeira previsão de saldo também ignorou a missão existente Conhecer a casa (+20 ao entrar para dormir). Agora verifica saldo inalterado em cada ação, estoque completo e saldo final.

* Masculino, espera até 18h, fibra seca, pomar 21h50, casa 23h do dia 1 com 250.
* Feminino, alta 13h30, varal 15h50, cama, chuva no dia 2, cesto na costa 10h, casa 13h10 com 270.

[Antes](evidencias/tramas/antes) e [depois](evidencias/tramas/depois) das 22h, poses de controle de tools/noite_tramas.gd, separadas das carreiras. A roupa azul perdia contraste junto ao hibisco. Reforço gradual de luz só no corpo exterior, mantendo piso, sombra e luzes locais. O chapéu ainda encobre parte da planta quando de frente. Ação acima da barra e pés visíveis nos recortes. Não equivale a teste humano ou de aparelho físico.
