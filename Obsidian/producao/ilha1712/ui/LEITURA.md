# Oito regiões pelo mapa

Em **Mapa → Trilhas** ou **Mapa → Lista → Trilhas da ilha**, tocar num nome ou ponto mostra o caminho a partir dos pés do protagonista. Em interior, o traçado começa na saída. Guiar ativa as indicações. Fechar a prévia conserva a orientação anterior. A rota não abre portas nem move o jogador.

A prévia usa as células caminháveis da partida. O cume da Serra fica em (107,4), separado do Mirante da Mata em (88,15). Os 50 destinos e as duas paradas da M08 continuam disponíveis. Vila orienta ao poço, Nascente ao moinho e Litoral à base do farol e à ponta do píer. A leitura do mapa não registra segredos.

## Capturas reais

Godot 4.6.3, OpenGL em Mesa llvmpipe, escala lógica 1×. Antes e depois no mesmo avatar, 585 × 270 às 10h10.

| Antes | Depois |
| --- | --- |
| ![Mapa anterior](mapa_antes.png) | ![Mapa com Trilhas](mapa_depois.png) |

| Fazenda, dica de acesso norte | Vila, acesso ao poço em 480 × 270 |
| --- | --- |
| ![Fazenda](fazenda.png) | ![Vila](praca_480.png) |
| ![Nascente e moinho](nascente.png) | ![Mata e rota da ponte norte](trilha_norte.png) |
| ![Serra, acima da Mata](serra.png) | ![Vale do Sul](vale.png) |
| ![Manguezal](manguezal.png) | ![Litoral e acessos](litoral.png) |
| ![Mapa da rota ao norte](ponte.png) | ![Mapa da rota ao farol](farol.png) |

As originais 13, 19, 58 e 82 do ZIP orientaram a comparação de acessos, travessias, destaque das linhas selecionadas e leitura da ilha pela água. O esboço da ilha e o da vila orientaram a distribuição dos marcos. A miniatura usa o terreno e os objetos PixelLab do jogo com suas coordenadas reais. A Nascente fica junto do moinho ao norte da vila, a Serra acima da Mata e o litoral segue até o farol a sudeste.

## Conferência

- `tools/trilhas_m10.gd` passou com 128 gestos por avatar, 64 em 585 × 270 e 64 em 480 × 270. O teste toca nos oito pontos e nos botões, confere o traçado célula a célula, verifica limites da tela e sobreposições, abre os desvios e recupera o mapa com o zoom e a orientação. O estado serializado e a posição permanecem iguais ao consultar. São eventos de toque no Godot desktop.
- `godot/scripts/tests/test_trilhas_ilha.gd` confirmou os 20 sentidos originais, a ligação à nova Serra e o desvio norte de 135 passos em cada sentido da casa à clareira. Em ambos os sentidos, conferiu setas, distâncias, ausência de células repetidas, retomada nos dez marcos e troca do dia sobre a ponte. A posição inicial da carreira usada nas imagens fica a uma célula da casa, por isso a prévia até a clareira mostra 134.
- `tools/mapa_m08.gd`, `tools/minimapa_m08.gd` e `tools/menu_m08.gd` passaram em 480 × 270, 585 × 270 e 1170 × 540. O mapa reconhece 17 fachadas contra 16 antes da entrada do farol, com 52 pontos selecionáveis preservados.
