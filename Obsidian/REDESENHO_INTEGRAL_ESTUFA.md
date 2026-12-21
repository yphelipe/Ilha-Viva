# Redesenho integral de Ilha Viva

Escopo aprovado por Yan em 21/12. Substituir todo o acervo visual antigo por desenhos originais seguindo DIRECAO_VISUAL_ILHA.md. Preservar as diferenças entre regiões. Sem PixelLab. As referências externas ficam fora da distribuição.

## Estufa de mudas
![Antes à esquerda, proposta à direita](estufa_1x.png)

Referências 08 e 81 abertas. A primeira distingue mudas e área útil, a segunda separa o cultivo da circulação pelo vidro. Na versão anterior o barril parecia menor que as quatro células sólidas. A nova base ocupa os quatro quadrantes e o vidro ganhou vegetação em planos de luz. Sem mudança na planta ou em saves.

Rodar após importar o projeto na raiz com `godot --headless --path godot --script ../tools/qa_estufa_visual.gd`. Teste isolado da planta e da textura. A aproximação pelo piso não comprova o alcance da ferramenta. Verificar interação nos seis cultivos, passagem com ambos os controles, recarga e capturas equivalentes com HUD de dia e à noite antes do aceite.

## Continuidade
1. Fazenda. Fechar o conjunto de casa, galinheiro, celeiro, estufa e moinho. Conferir silhuetas por melhoria, portas, calçadas, cercas, sombra e interiores.
2. Vila. Rever cada fachada junto de seu interior, escala dos móveis, rotinas e acesso.
3. Nascente, mata, serra, vale, mangue e litoral. Revisar solos, margens, água, relevo, vegetação, passagens e variações sazonais em cada região.
4. Revisar também culturas por estágio, fauna, personagens, expressões, retratos, animações, objetos, ferramentas, menus e ícones.
5. Inventariar por cena e caminho de arquivo. Cada substituição exige registro de origem e hash, comparação 1× no jogo, colisão, interação, retorno e recarga. Não marcar famílias completas a partir de uma amostra. Manter pendências explícitas e testar o APK no aparelho.
