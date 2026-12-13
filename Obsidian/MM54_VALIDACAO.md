# Ilha Viva | Validação da MM54

13/12/2026. [Primeira semana](MM54_SETE_DIAS.md) · [Janela de Almir](MM53_JANELA.md) · [Recarga em outro processo](MM54_RETOMADA_ENTRE_PROCESSOS.md) · [Última versão anterior medida](MM52_ENTREGA.md).

## Versão e continuidade

A MM54 reúne o editor da roça, a troca da vila, os ofícios e os bilhetes da MM52 com os vasos, os movimentos e a memória de presentes da MM53. O Diário agora acompanha os sete dias e pode guiar o trabalho nos canteiros. A escolha do prêmio muda uma fala futura de Lúcia ou Bento. No dia seguinte, as mensagens saem de cima da cama e dos vasos. Um recado distingue qual vaso regar e de qual colher.

O [código 0a4dfe1](https://github.com/yphelipe/Ilha-Viva/commit/0a4dfe191610f2445c7fc99e6acbc53490aa3dd9) gerou a versão interna 0.1.54-debug, código 54, pacote `com.ynoviq.fazenda.ilha51`. O comparativo entre 0a4dfe1 e c36481b no diretório godot não tem diferenças. As revisões seguintes atualizaram provas e documentação.

## Android

[Execução 49144657410](https://github.com/yphelipe/Ilha-Viva/actions/runs/49144657410) aprovada. [Capturas e registros](https://github.com/yphelipe/Ilha-Viva/actions/runs/49144657410/artifacts/16689347937). O SHA-256 do APK ARM64 assinado foi conferido contra o arquivo usado no emulador e o relatório de medição. Os três deram `9e86ddab89a305ffb327cec392b572d2c6d2a211d76437e95dc955bab9dd1bbf`.

* Em modo avião, API 35, paisagem 1170 × 540. A atividade informou 3.277 ms na abertura a frio e 928 ms ao voltar com a tarefa ainda viva. São tempos da atividade no emulador, sem equivalência estabelecida com o Galaxy S23.
* Em Vida livre, o roteiro marcou um ponto no terreno perto da loja. A legenda da imagem indica Marcação, sem comprovar seleção da porta da mercearia. Na roça, o teste preparou a terra, plantou um nabo e regou no alvo (7, 12). A leitura confirmou o nabo e os valores [73, 72, 72, 72, 72, 72] das 13 pedras antes da pausa, na pausa e depois dela.
* O modo História abriu A Volta da Lua junto ao barco de Teo de manhã e A tabuleta da feira na praça ao entardecer. Os dois perfis passaram pela abertura e voltaram à fazenda.
* As assinaturas de depuração das edições medidas são diferentes. O certificado da MM52 começa por 273c71eb e o da MM54 por 137fa542. Preservar os dados. Definir uma chave estável para distribuição, fora do repositório, antes de oferecer atualização direta. O teste com saves locais não certifica a atualização do pacote.

## Provas de jogabilidade

* No Godot 4.7.2 sem janela, 53/53 testes da regressão integrada, 137 verificações de controles e 546 de geometria da interface, nas larguras lógicas 480, 540 e 585. O teste do Diário registrou 22 telas, 228 passos e 56 ações. Doze carreiras simuladas chegaram ao dia 8 com 120 recargas. Cada uma iniciou com estoque normal e pulou a introdução.
* Uma verificação complementar comparou a previsão da horta com o crescimento calculado em 78 cenários preparados. Foram 13 datas em torno de viradas de estação, três condições de tempo e dois regimes de rega. Os sete prazos por cenário coincidiram, sem contar duas vezes um canteiro já maduro. As indicações para a enxada evitaram as pedras em 180 posições de partida nos três modelos da roça.
* Repetição de `bash tools/test_uniao_vila.sh` com o projeto atual e com a pasta godot do commit 317f72c importada separadamente. Duas partidas por versão. O segundo processo leu os quatro arquivos, preservou a produção das máquinas e impediu a repetição do prêmio. Os ensaios usaram estoques e posições preparados.
* A [primeira validação das cenas com o boletim](https://github.com/yphelipe/Ilha-Viva/actions/runs/49144657493) registrou as imagens da janela e do Diário. Falhou ao procurar uma etiqueta recém-criada na queijaria. O painel agora é reaproveitado. A prova de c36481b exige a data correta, uma única linha de conclusão no momento certo, ausência de duplicatas externas e separação do relógio. Passaram localmente e na [reexecução da prova gráfica](https://github.com/yphelipe/Ilha-Viva/actions/runs/49145337670/job/151179571870) os 574 passos da queijaria e os 643 do secador por protagonista. O mesmo teste em Godot 4.6.3 aprovou os dois percursos da janela, as 22 telas do Diário e as 12 partidas com 120 recargas. [Evidências das cenas](https://github.com/yphelipe/Ilha-Viva/actions/runs/49145337670/artifacts/16689408537).

## Tamanho e alcance

| Comparação de APKs de teste ARM64 | Bytes anteriores | Bytes da MM54 | Diferença |
| --- | ---: | ---: | ---: |
| MM52, última anterior com pacote medido | 40.778.959 | 40.829.421 | +50.462 |
| MM48, base fixa do marco | 40.660.407 | 40.829.421 | +169.014 |

A auditoria consecutiva de conteúdo encontrou 45.909 bytes adicionais de scripts no APK. Arte e som coincidem por nome e hash. O terreno permaneceu com 29 destinos e 6 interiores definidos. O guia contém 31 entradas. Nenhum gasto novo de arte nesta etapa. O comparador contra a MM48 estimou 143.500 bytes adicionais elegíveis. Para o marco parcial ainda faltam pelo menos 19.856.500 bytes úteis e 19.830.986 bytes físicos. A documentação, as imagens de teste e a música ficam fora da meta de conteúdo.

A versão é interna. A revisão artística da escala e das interações, a legibilidade dos menus no aparelho e a fluidez em hardware físico continuam em aberto.
