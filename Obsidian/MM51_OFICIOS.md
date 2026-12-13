# MM51 | Ofícios da ilha

Base MM50B 1647272. Implementação bdd1e30. Android em pacote próprio com partida separada. Manter a instalação antiga. O formato de dados da carreira foi preservado e a nova instalação não lê a pasta da anterior.

## O que muda na partida

* Quando o gotejo está instalado, usar a mão de frente para a metade direita do reservatório abastece o tanque em até seis unidades por dois de energia. A esquerda consulta a água. A lagoa continua enchendo o tanque por quatro de energia. Cancelar, tocar duas vezes ou tentar de novo com uma ação antiga preserva o saldo.
* A prensa aparece ao construir. O queijo na bancada e a altura do prato mostram o progresso de duas noites. A retirada libera a bancada. A lembrança de Bento permanece à esquerda.
* As 15 técnicas adicionais combinam ingredientes e produtos existentes. São 11 de cozinha e quatro de fabricação, num total de 30 técnicas e 39 combinações. A primeira colheita de nabo já ensina um preparo.
* Nove cartas ligam a produção a nove pedidos semanais e 18 respostas. Ler a carta abre uma janela de quatro dias para conversar. O item na mochila permite priorizar o pedido quando for a vez do morador e houver amizade suficiente. O correio, o quadro e o histórico da carreira continuam compartilhados.

## Comparação e critérios visuais

A leitura do equipamento deve mudar quando o serviço avança. A prensa usava a mesma pilha de madeira em todas as etapas. Agora usa recortes de banco, cerca, lenha e queijo do próprio acervo PixelLab. O visor de irrigação ganha uma bica com gotas em movimento. As bases físicas de ambos foram mantidas. Ver as sete capturas de oficios51 em viver-na-costa-mm45.

Quatro PNGs PixelLab entraram no jogo pela primeira vez, sem gerar peças pagas nesta rodada. O retrato neutro de Bento mede 52 × 61 pixels. Na mochila, a semente de nabo de 24 × 24 e o queijo fresco de 22 × 20 substituem as iniciais. A bomba de 17 × 38 fica junto ao barril depois da compra. As amostras de aprovação são [[evidencias/mm28/ensaio/bento.png]], [[evidencias/mm30/arvore/ensaio/mochila.png]] e [[evidencias/mm49/pilotos/bomba_gotejo_mm49_1x.png]]. Não contabilizar descartes, ensaios nem documentos no APK.

Referências de leitura do acervo em [[MM40B_83_REFERENCIAS]], entradas 24 e 52 para irrigação, 26 e 65 para bancadas, 29 para mochila e 73, 78 e 79 para expressões. Contexto visual em [galeria oficial](https://www.stardewvalley.net/media/) e [material de imprensa](https://www.stardewvalley.net/press/). As peças usadas pertencem ao projeto.

## Verificação reproduzível

Com o projeto Godot importado, executar `python3 -B tools/qa_mm45j.py --jobs 4` e `xvfb-run -a bash tools/qa_mm45.sh`. O teste oficios_mm51 prepara as posições e os insumos, usa os toques da cena principal e valida saldo, recarga, duas noites e entrega. O percurso contínuo da queijaria percorreu 574 passos com os ingredientes já fornecidos. O circuito de receitas realizou 98 ações em História e Vida livre sob condições dirigidas. Os testes de convites simulam as nove entregas. As verificações de saldo após salvar e reabrir seguem os guias de [persistência](https://docs.godotengine.org/en/4.6/tutorials/io/saving_games.html) e [JSON](https://docs.godotengine.org/en/4.6/classes/class_json.html).

O piso de comparação é a MM48, 40.660.407 bytes. A meta de 20 MB úteis requer ao menos 60.660.407 bytes e a conferência das diferenças elegíveis. O APK e as evidências de inicialização precisam vir da mesma execução. A comparação continua pendente até a medição do pacote compilado.

## Medição e sequência visual

Abertura Android do código bdd1e30 concluída no [run 49139456622](https://github.com/yphelipe/Ilha-Viva/actions/runs/49139456622). Certificado de debug, ARM64, instalação com ID próprio com.ynoviq.fazenda.ilha51. No emulador API 35 em modo avião passaram os dois prólogos, o mapa, lavrar, plantar, regar e reabrir a partida. Não houve prova em Galaxy S23 físico.

MM50B 40,745120 MB → MM51 40,766671 MB, aumento de 0,021551 MB. Sobre a MM48 fixa, mais 106.264 bytes físicos e 84.195 elegíveis estimados. Faltam 19.915.805 bytes úteis. Mantidos 29 destinos e seis interiores. SHA-256 do pacote medido `4ba136320bc46eae1347db04d79135bad63b523599a2093063de1a765b0bb31d`.

A primeira tomada acelerada de QA avançou duas noites em menos de um segundo e manteve a mensagem do primeiro dia na imagem de retirada. O ensaio agora aguarda o fim do aviso e verifica sua ausência antes da captura. Depois da venda, o mesmo teste abre a carta de Lúcia, conversa com Bento e usa a entrega para liberar as omeletes do rancho. O estoque de ovos, tomate e queijo é fornecido ao abrir a cozinha. Todas as imagens saem da cena pela câmera do jogo. É um complemento de testes, sem alteração no conteúdo exportado.
