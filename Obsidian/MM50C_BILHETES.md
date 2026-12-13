# Bilhetes da vila

A revisão dá uma resposta pessoal às duas rotas de [Sete dias](MM50B_SETE_DIAS.md). A horta rende um recado de Lúcia e a produção rende um de Bento. Cada um comenta a escolha entre adubo e ração. O texto deriva da inscrição e do prêmio persistidos. Uma venda posterior não muda o recado. O mesmo bilhete pode ser lido até aceitar outra semana. Nenhuma amizade, mercadoria ou moeda extra é concedida pela leitura.

## Avaliação visual de 13/12/2026

Por [delegação de direção da MM44](MM44_REVISAO.md), aceite para três usos específicos de originais PixelLab já pagos. A régua vem das [referências de câmera e interface](MM40B_83_REFERENCIAS.md).

* [Bento em conversa](evidencias/mm28/ensaio/bento.png) e [elenco na vila](evidencias/mm32/elenco_south.png). A boina, o bigode claro e o avental ligam a figura ao rosto sem cobrir a fala. Referências 73 e 78. O neutro 52 × 61 cabe inteiro no espaço de 64 × 64. Continua faltando variedade de expressões. O rosto sorrindo da MM29 segue reprovado.
* [Mochila com pilhas de 12](evidencias/mm30/arvore/ensaio/mochila.png). Referência 58. O pacote quadrado com o bulbo e a peça clara de queijo com corte triangular se distinguem pelo contorno. As duas quantidades ficam legíveis. Na grade de 32 entram as artes originais de 24 × 24 e 22 × 20. Na área compacta de 21, preservar as siglas.
* As imagens acima são de ensaios anteriores. Os arquivos em uso conservam os hashes e as chaves de origem das MM28 e MM30. Nenhum pedido novo. Os testes de produção geram capturas do desafio e dos dois autores.

## Verificações

No Godot local 4.7.2, cada protagonista começou em Vida livre e Clássico com 12 sementes, foi até o quadro e voltou à horta. Plantou quatro nabos, atravessou quatro noites, com chuva em uma delas, colheu e voltou à praça. A prova usa entradas de tela e analógico, sete releituras do estado salvo, sem alteração de inventário, posição ou horário. O prêmio foi recebido às 8h do dia 5. A outra prova usa estoque e posições preparados para isolar o desafio de produção. Valida também prazo, mochila cheia, recarga, resgate tardio, releitura e bloqueio de prêmio duplicado. Os testes da cena social e da mochila verificam a identidade dos três rostos e o encaixe dos itens.

O APK, a prova no emulador e o cálculo de bytes elegíveis são verificações próprias. O Galaxy S23 ainda precisa de validação. A expansão de 20 MB continua em aberto. As próximas lacunas são expressões, animações de trabalho, fases visuais da prensa, culturas por estação e novos moradores com rotina.

## Persistência dos caminhos

No [primeiro teste da edição separada](https://github.com/yphelipe/Ilha-Viva/actions/runs/49139768967), a tela mostrava 13 pedras. A leitura após a suspensão ainda não encontrou as seis linhas. O instante exato da falha não ficou demonstrado. A versão corrigida grava ao sair do editor com alterações, inclusive pela troca de aba. Se a gravação falhar, o painel permanece aberto para tentar novamente. O botão de transição só é removido depois do toque. A prova de Android exige agora as seis linhas e o nabo regado tanto antes de suspender quanto depois.

## Instalação de teste separada

As edições da MM43 à MM50 que conferi (MM43, MM48, MM49 e MM50) declaravam o mesmo pacote rotina42, com certificados de teste diferentes. A exportação ainda indicava MM49. A MM50C agora aparece como Ilha Viva MM50C e usa com.ynoviq.fazenda.semana50c. Continua sendo um APK de teste ARM64 em paisagem. Permite manter a instalação antiga e o respectivo progresso no aplicativo de origem. A nova edição começa com armazenamento próprio, sem importar a partida anterior. Para futuras atualizações diretas será preciso manter a identidade e o certificado de assinatura. A checagem de abertura e dos dois prólogos continua restrita ao emulador descartável.
