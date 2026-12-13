# MM50 | A queijaria e o secador do cais

Candidata de 13 de dezembro de 2026 sobre b9ccc4c. Mantém a MM49 e separa os Serões. As duas atividades dão motivos para voltar à vila e ao cais depois de dormir. O sinal no amanhecer aparece na data de conclusão. Em Rotas, o botão conserva a etapa até a retirada, mesmo se a partida for fechada.

## Da oficina ao rancho

Em Mapa › Lista › Queijaria, marque a prensa. Leve um queijo fresco do beneficiamento, duas madeiras e uma pedra. No lado direito da pilha de lenha junto à oficina de Bento, use a mão para cima. A montagem consome os materiais. O próximo toque põe um queijo na prensa. Depois de duas noites, retire a peça e escolha um destino. Cada entrega libera a prensa para outro lote.

* Na mercearia, Lúcia paga a cotação do queijo fresco mais 44 moedas.
* No Rancho da Foz, a mesma peça rende a cotação mais 12 moedas e oito rações. A diferença é de quatro moedas por ração. A escolha depende do estoque de alimento e da necessidade de dinheiro. A cotação pode mudar durante a viagem.

A metade esquerda conserva a história do lugar. Na direita, a área do toque inclui a parte superior do móvel para permitir o uso quando o personagem cobre a base. A posição de interação continua adjacente. O dia, o lote e o preço entram na validação para impedir a repetição de uma ordem antiga.

## No cais

A rota do secador termina na margem, em (70,64). Use a mão para baixo. Duas madeiras e uma pedra para a base à esquerda e a mesma quantidade para a cobertura à direita. As duas bandejas compartilham a capacidade de um lote. Secar um milho rende 18 rações. Uma laranja rende dois adubos. Volte à mesma bandeja depois de dormir. O lote aguarda se não houver espaço no estoque.

## Provas e limites

* Godot 4.7.2 em modo sem janela. Testes da cena principal com eventos de tela, analógico, colisões, cama, releitura da partida, pagamento e recusas. O primeiro dia começa com insumos preparados. Cada percurso passou com a protagonista em 960 × 540 e com o protagonista em 1170 × 540. As rotas usam o guia do jogador. Os testes não cobrem a obtenção anterior dos ingredientes.
* Por personagem, 574 passos entre casa, prensa e compradores, sete ações e seis contatos com os balcões. Lúcia pagou 229 e o rancho 197 e oito rações nesta partida. O percurso do secador soma 643 passos, seis ações e quatro contatos. A ligação do rancho ao cais usa 58 passos.
* O mapa tem 29 destinos. A geração reproduziu o JSON, com 444 configurações de acesso. O teste da prensa inclui 35 recusas e sete recargas. O teste do secador cobre 231 verificações. A interface usa as peças já ativas do acervo. Faltam uma arte exclusiva da prensa, revisão visual em movimento e validação em aparelho. Nenhum crédito consumido pela integração.
* [Estudo do projeto sobre máquinas e transações](../referencias/stardew_valley/biblioteca_mm17/15_LABORATORIO_ENGENHARIA_REVERSA.md). Estados e receitas próprios. Testes orientados pela documentação do [Viewport](https://docs.godotengine.org/en/4.6/classes/class_viewport.html#class-viewport-method-push-input) e de [InputEventScreenTouch](https://docs.godotengine.org/en/4.6/classes/class_inputeventscreentouch.html), consultadas em 13/12/2026.
* A medição usa o APK assinado de 40.660.407 bytes da MM48. O alvo inicial continua em 60.660.407 bytes e requer ganho líquido de 20.000.000 bytes úteis, com testes das novas interações. Preservar a compressão e descontar arquivos removidos. O medidor ignora áudio, bibliotecas, cópias e metadados de empacotamento. A estimativa por classe de arquivo exige conferência de acesso e uso no jogo. O resultado fica em expansao.json nas evidências do Android quando há referência. O mínimo de tamanho por si só nunca autoriza a entrega.
