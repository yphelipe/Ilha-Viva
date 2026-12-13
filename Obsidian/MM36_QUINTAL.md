# MM36 | A casa, a horta e o pomar

12/12/2026 · Base MM35 `21471f5` · primeira passagem `657da5c` · revisão de cor e texturas `57d4dce`

## Comparação na mesma câmera

Cada linha usa a mesma posição do personagem, o mesmo tempo ensolarado às 11h15 e a mesma distribuição de plantas. A vista ampla do [ensaio no Godot](../tools/fazenda_mm36.gd) dispensa a interface para comparar os pisos. A câmera normal e os botões aparecem na evidência Android. Clique em cada imagem para ampliar.

| MM35 | MM36 |
| --- | --- |
| [![Lote vazio MM35](evidencias/mm36/mm35/inicio.png)](evidencias/mm36/mm35/inicio.png) | [![Lote vazio MM36](evidencias/mm36/mm36/inicio.png)](evidencias/mm36/mm36/inicio.png) |
| [![Primavera MM35](evidencias/mm36/mm35/primavera.png)](evidencias/mm36/mm35/primavera.png) | [![Primavera MM36](evidencias/mm36/mm36/primavera.png)](evidencias/mm36/mm36/primavera.png) |
| [![Outono MM35](evidencias/mm36/mm35/outono.png)](evidencias/mm36/mm35/outono.png) | [![Outono MM36](evidencias/mm36/mm36/outono.png)](evidencias/mm36/mm36/outono.png) |

O lote da primeira linha tem os mesmos 60 espaços disponíveis para cultivo. As duas safras de 40 plantas são simulações para comparar estágios e espécies. O ensaio roda fora do pacote e mantém os saves intactos.

## Decisões e limites

- A trilha de areia é mais clara que a terra de plantio. As pedras ligam a porta de casa à remessa e ao trabalho junto do galinheiro. O desenho do piso conserva as 64 texturas originais.
- Cinco trocas de vegetação ornamental liberam a vista da fachada e de parte do pomar. Os pontos sólidos e as laranjeiras produtivas continuam no lugar. A mudança está no gerador e no mapa gerado.
- As plantas têm sombra junto à raiz. A cor varia pouco entre pés da mesma espécie. A luz de outono mantém as folhas da lagoa e as copas carregadas verdes.
- O relógio ocupa menos espaço. Menu e Mapa têm alvos de 32 × 20 na resolução lógica. Manter os [controles, 23 destinos e histórias da MM35](MM35_MAPA_E_CULTIVO.md).
- Ainda há repetição nos girassóis, uma faixa clara sob a mandioca adulta e pouca indicação visual do uso do galinheiro. A [missão de produção MM37](MM37_MISSAO_CODEX.md) pede que essas correções apareçam na partida, com movimento e com a câmera habitual.

## Verificação

[Validação de jogo, renderizações e testes](https://github.com/yphelipe/Ilha-Viva/actions/runs/49045953118) · [Percurso no Android e pacote ARM64](https://github.com/yphelipe/Ilha-Viva/actions/runs/49045953162). Usar os logs de cada execução para conferir o resultado. O pacote de teste `com.ynoviq.fazenda.quintal36` tem dados próprios e pode coexistir com a MM35. A execução em emulador não comprova desempenho no S23 físico.

Arte do acervo PixelLab da ilha. Nenhum crédito usado nesta passagem. Referências de composição e critérios de aceite constam na missão. A direção visual segue em avaliação.

## O mesmo lugar visto no emulador

| MM35 às 6h | MM36 às 6h |
| --- | --- |
| [![MM35 Android](evidencias/mm36/android/inicio_mm35.png)](evidencias/mm36/android/inicio_mm35.png) | [![MM36 Android](evidencias/mm36/android/fazenda.png)](evidencias/mm36/android/fazenda.png) |

O [APK de teste](https://github.com/yphelipe/Ilha-Viva/actions/runs/49045953162/artifacts/16647371512) de 32.695.349 bytes, ARM64, foi conferido com o hash da execução, CRC e assinatura v2 de depuração. SHA-256 `a49ea6d7268deaae0a21e7be2fcd509be57bfb7ba2a3c585d009555c3534c8c0`. A CI geral assina seu próprio pacote separadamente.

Android API 35, emulador a 1170 × 540. O roteiro escolheu o avatar masculino, Vida livre e dificuldade clássica. Abriu o mapa, marcou a [mercearia](evidencias/mm36/android/destino.png), ativou o guia, andou até o lote, lavrou, semeou e [regou](evidencias/mm36/android/regar.png). Depois de suspender o aplicativo, a leitura do [save](evidencias/mm36/android/percurso.json) confirmou o nabo na célula (7, 12), água 15 e energia 93.

A partida no emulador com tradução ARM64 e renderização por software foi lenta. Na MM36, o lançamento a frio da atividade levou 6,10 s contra 5,04 s na MM35. Nos primeiros 120 quadros, a mediana foi de 342,65 ms contra 249,75 ms. Houve recompilação de shader. É uma amostra por versão em máquinas virtuais diferentes. Repetir medição em condições controladas, separando abertura e caminhada, antes de concluir a causa. O S23 físico segue sem medição.

O trabalho de testes da [CI do jogo](https://github.com/yphelipe/Ilha-Viva/actions/runs/49045953118/job/150863308283) terminou com `QA_FIM falhas=0`. A circulação percorreu 46 travessias e 7 portas. Os testes de mapa, origem e HUD passaram em 2.182, 149 e 276 verificações. A revisão inicial havia falhado na comparação sazonal do campo. O ajuste nos tons da trilha e da terra restaurou a diferença sem alterar o teste. A captura final mediu 386.231 pixels quentes no outono e 153.558 na primavera.

A [missão MM37](https://github.com/yphelipe/Ilha-Viva/pull/7#issuecomment-7662927163) foi enviada ao Codex. A [primeira resposta](https://github.com/yphelipe/Ilha-Viva/pull/7#issuecomment-7662929040) solicitou um ambiente vinculado ao repositório. Conferir a existência de uma execução antes de criar outra.
