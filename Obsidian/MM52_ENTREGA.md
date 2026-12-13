# MM52 | Uma partida da roça ao cais

13/12/2026 • YNOVIQ Studios • Integração de desenvolvimento

A revisão de referência da MM52 é [317f72c](https://github.com/yphelipe/Ilha-Viva/commit/317f72c9a441b2512acf818e00e60c819c45bd72) em `novo-rpg/mm17-android-boot-oficios-na-roca`. Preservar esta linha e o nome Ilha Viva. A versão 0.1.52-debug usa `com.ynoviq.fazenda.ilha51`, código 52. Nenhum dado pessoal é necessário para os testes. A referência é [[MM52_INTEGRACAO]]. O ramo Serões continua separado.

## O que a partida permite

No quadro da praça, das 8h às 18h fora da feira, a troca permite obter um queijo fresco e dois milhos por oito nabos ou oito peixes e quatro flores. A troca vale uma vez. O prazo de sete dias começa quando se aceita o desafio. A prensa na oficina e o secador no cais trabalham em paralelo. Entregar o queijo e recolher dois lotes libera o prêmio. O bilhete reflete a rota e a escolha. Reler ou voltar à troca mantém o saldo.

O guia tem 31 entradas e o terreno tem 29 destinos. A diferença vem das formas de contar. Esta integração não acrescentou um destino em relação à MM51. Há seis interiores definidos, 30 técnicas, 50 cartas e 49 pedidos no catálogo. Preservadas as imagens e músicas da MM51, sem geração paga.

## Evidências e limites

* [Android 35](https://github.com/yphelipe/Ilha-Viva/actions/runs/49142685182) passou em modo avião no emulador. [APK ARM64 testado](https://github.com/yphelipe/Ilha-Viva/actions/runs/49142685182/artifacts/16687954363) e [evidências](https://github.com/yphelipe/Ilha-Viva/actions/runs/49142685182/artifacts/16688093722). Abertura a frio registrada em 2.415 ms, retorno com a atividade viva em 365 ms. Não converter esses tempos em FPS ou em previsão de desempenho no Galaxy S23.
* O roteiro Android plantou e regou um nabo e conferiu os seis valores do piso [73, 72, 72, 72, 72, 72], que codificam 13 pedras, antes de suspender, durante a pausa e ao voltar. Os dois prólogos passaram. O certificado SHA-256 da MM52 começa em 273c71eb e o da MM51 começa em af3c3eda. As assinaturas de depuração diferentes impedem a atualização direta. Não apagar dados. Antes da distribuição, definir assinatura persistente fora do repositório. [Regras de atualização do Android](https://developer.android.com/google/play/app-updates), consulta em 13/12/2026.
* [Provas de fazenda e vila](https://github.com/yphelipe/Ilha-Viva/actions/runs/49142685188/artifacts/16687314648) passaram no Godot 4.6.3. Doze simulações com estoque inicial, sem prólogo, terminaram no dia 7 pela horta e no dia 5 pela pesca, com 84 recargas. Em duas outras partidas pelo controle, quatro plantios e quatro colheitas deram o prêmio no quinto dia, cada uma com 325 passos, 30 ações e sete releituras. O circuito das técnicas registrou 98 ações sem erro. As fotos de equipamentos e diálogo usam situações preparadas. As datas são resultados desses percursos.
* Teste combinado novo e independente em Godot 4.7.2. Rodar `bash tools/test_uniao_vila.sh` com o projeto importado e GODOT definido quando necessário. A primeira execução gravou duas partidas ao fechar o editor com a prensa em cura, água em 6 e 13 pedras. A segunda execução leu os arquivos, concluiu as entregas, voltou ao quadro na outra semana e validou os toques separados em cesta e bilhete. Passaram os dois protagonistas, 24 sequências de toque no quadro e quatro recargas adicionais. Esse teste fornece estoque, irrigação e posição. Não simula encerramento forçado no Android. Ver [persistência em Godot](https://docs.godotengine.org/en/4.6/tutorials/io/saving_games.html), consulta em 13/12/2026.
* As capturas mostram a altura da prensa e a mudança da bancada, o reservatório e os retratos. O quadro ainda apresenta texto pequeno e pouco contraste nas opções bloqueadas. A animação, a fluidez no aparelho e a aprovação visual continuam em aberto. Referências de leitura em [[MM40B_83_REFERENCIAS]], itens 24, 26, 29, 52, 65, 73, 78 e 79.

## Medição reproduzida

SHA-256 do APK conferido com o usado no emulador, `7e6972a478b20e29efb4c94863a4a54a8138d3b3f4c275ae523bbf62b4ff4557`.

| Base assinada | Bytes da base | MM52 | Variação física |
| --- | ---: | ---: | ---: |
| MM51, versão anterior | 40.766.671 | 40.778.959 | +12.288 |
| MM48, referência fixa | 40.660.407 | 40.778.959 | +118.552 |

A auditoria da expansão estimou 97.620 bytes líquidos elegíveis desde a MM48. Restam 19.902.380 bytes úteis para o alvo de 20 MB e 19.881.448 bytes físicos para chegar a 60.660.407 bytes. Não contar áudio, vídeos de prova, duplicatas, documentação ou itens inacessíveis. O alvo continua aberto.

## Continuidade

A tela de troca já confere o custo e oferece as duas vias. O objetivo anotado para a revisão seguinte foi reduzir o esforço para enxergar quanto falta e chegar às máquinas em tela pequena. Confirmar o contraste dos botões desabilitados e medir a leitura com a cena em andamento. Manter os ensaios do mesmo arquivo salvo. Não reiniciar a integração pela MM50C nem criar outro aplicativo.
