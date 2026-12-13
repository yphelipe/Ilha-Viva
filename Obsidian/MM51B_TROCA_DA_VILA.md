# MM51B | Troca da vila

13/12/2026. Candidata em `novo-rpg/mm17-android-boot-oficios-na-roca`, sobre bdd1e30. O pacote de teste `com.ynoviq.fazenda.ilha51b` usa outra instalação para preservar a anterior e não importa seus dados automaticamente. Mesma exportação ARM64, compressão e áudio.

## O que muda na primeira semana

O quadro oferecia Do vale ao cais desde o início. A prova antiga começava com os ingredientes. Um jogador que plantasse milho no dia 1 precisava de seis noites só para colher. E a cadeia de leite dependia de ampliação, celeiro, animal e cabana. A troca cria um atalho limitado para experimentar as duas máquinas. A produção contínua ainda depende da fazenda.

No quadro da praça, com a mão para cima das 8h até antes das 18h fora da feira, acesse Sete dias e Troca da vila. Lúcia troca 8 nabos ou 8 peixes e 4 flores por um queijo fresco e dois milhos. Use uma vez por partida, inclusive antes de se inscrever. Aceitar a cesta não liga o relógio do desafio. A tela mostra os produtos exatos antes da confirmação, inclusive nabos selecionados. A prévia é descartada se mudar o dia ou a composição da entrega. O débito e o crédito usam EstoqueTx.lotes juntos. Duas chaves opcionais em progresso.stats guardam via e dia. A leitura aceita partidas anteriores sem essas chaves e rejeita pares incompletos, dias futuros e opções desconhecidas.

A contrapartida de 8 nabos vale 320 em preços básicos e a cesta, 325. A outra via usa primeiro bagres, depois carpas e trutas, mais quatro flores. Pode valer de 216 a 432. A escolha é explícita e não há ciclo de revenda, bônus de venda ou crédito de entrega pela permuta. O teste de pesca usa o controlador do próprio minijogo. É uma hipótese de equilíbrio, sem medição de diversão humana.

No menu Mapa, abra Lista e entre em Queijaria ou Secador. Em Insumos a orientação se adapta ao estoque e à etapa. As duas bandejas têm destinos separados. A marca geral do cais ainda leva à base esquerda. O quadro informa o que falta em cada estação e avisa se o tempo mínimo de trabalho das máquinas passa do prazo. Ele não prevê quanto o jogador vai levar para colher ou se deslocar.

## Duas provas novas no Godot 4.7.2

| Rota | Ações observadas | Resultado local |
|---|---|---|
| Horta | Colher materiais, plantar 8 nabos e montar secador. Após quatro noites, trocar, montar prensa e produzir em paralelo. | 6 partidas, dia 7, 8.280 passos e 48 recargas. |
| Pesca | Colher flores e materiais, receber a vara de Teo, pescar nos dias 2 e 3. Trocar e fazer os dois trabalhos. | 6 partidas, dia 5, 8.454 passos, 48 capturas e 36 recargas. |
| Tela | Estoque preparado para testar confirmação, cancelamento, lotação, mudança de oferta, novas semanas, save inválido e toques repetidos. | 12 telas, 20 sequências de toque e 4 recargas em duas proporções. |
| Insumos | Conferência de guias, bandejas, entrega e estoque em posições dirigidas. | 140 verificações de telas e 50 rotas. |

Os percursos começam com o inventário normal e pulam a introdução. Usam a simulação, o relógio e o movimento de grade, sem simular a mão humana. Cada percurso inclui os dois avatares nas três dificuldades. O destino da entrega nos testes não é restrição do jogo. Repetição automática em tools/qa_mm45.sh com inicio_oficios.gd, inicio_pesca.gd e troca_vila.gd. Capturas na saída troca. A validação do toque na extremidade do fuso, com cancelamento e repetição, fica em tools/oficios_mm51.gd. Android, medição em relação à MM48 e revisão em aparelho ficam separados.

## Direção e referências

As fichas 26, 29 e 33 do [catálogo](MM40B_83_REFERENCIAS.md) foram revistas no ZIP de SHA-256 9e7d6d985c6c85cd2803a1b30b57f2ed0a178d9c1cfc24584b173b6adfb45ab3. No corredor de máquinas, o acesso precisa terminar no lado de trabalho. Na organização do estoque, o item visível antecipa a escolha. Aplicação própria com destinos por bandeja e os ícones PixelLab da mochila, sem copiar imagens. A roda de queijo fica atrás dos montantes. A sombra é redesenhada na montagem e o fuso sobe em três alturas. A mão alcança a projeção da haste sem afastar o jogador do posto ou alterar a colisão. Não houve nova geração, gasto de créditos ou alteração de áudio.

Fontes consultadas em 13/12/2026. [Stardew Valley 1.6](https://www.stardewvalley.net/stardew-valley-1-6-update-full-changelog/) descreve tarefas associadas a condições de progressão. [CanvasItem](https://docs.godotengine.org/en/4.6/classes/class_canvasitem.html), [Sprite2D](https://docs.godotengine.org/en/4.6/classes/class_sprite2d.html) e [Viewport](https://docs.godotengine.org/en/4.6/classes/class_viewport.html) do Godot 4.6 orientam respectivamente o redesenho, o teste de limites e os eventos simulados. Não há aprovação visual por contagem.

Meta física preservada em 60.660.407 bytes e ganho elegível mínimo de 20.000.000 sobre a MM48, sem música. Candidata parcial.
