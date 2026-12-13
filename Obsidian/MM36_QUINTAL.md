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
