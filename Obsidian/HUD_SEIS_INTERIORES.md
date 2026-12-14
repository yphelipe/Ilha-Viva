# Salas com controles de toque · 16∶9 e 19,5∶9

[Ensaio](../tools/hud_oficios.gd) sobre 893a40c2 e [depois · 7e4514f3](https://github.com/yphelipe/Ilha-Viva/commit/7e4514f329bf5747126434f642edba445d03ac35). Capturas diretas do Godot 4.6.3 de desktop. Primavera 1, sol, meio-dia, HUD ativo, zoom 2×, mesmos pés e ação em cada par. A própria correção desloca a câmera da padaria em 27 pixels lógicos. A e B conservam 44 × 44 e 30 × 30. Clique em uma imagem para abrir na resolução original.

Na padaria, a barra fica abaixo do salão. O recuo oeste recebe a dica, a ferramenta e a leitura da receita por prioridade. Nos outros cinco ambientes os avisos sobem para liberar as saídas. Os juncos externos que atravessavam a transição agora ficam do lado de fora. Ao sair, a câmera e a visibilidade da margem voltam ao estado exterior.

No moinho, tábuas contínuas substituem os recortes cinza nas duas alas. A luz perde intensidade em patamares de pixel. A sombra dos sacos e a oclusão localizada da moega continuam separadas. [Travessia com os dois corpos](REVISAO_SEIS_INTERIORES.md).

[Controle anterior](padaria_moinho/hud/antes.txt) · [Ensaio atual](padaria_moinho/hud/depois.txt). O controle registrou 60 interseções e 36 ocorrências de juncos visíveis na árvore da cena, contando repetições entre poses. No ensaio atual as 1.294 verificações de geometria e visibilidade passaram. São nove poses em dois formatos. A caminhada com analógico é uma prova separada. A CI exige a ausência de interseções. Aceite artístico em aberto.

## 16∶9 · 960 × 540

| Posição | Antes | Depois |
|---|---|---|
| Forno frio | [![antes](padaria_moinho/hud/antes/padaria_960.png)](padaria_moinho/hud/antes/padaria_960.png) | [![depois](padaria_moinho/hud/depois/padaria_960.png)](padaria_moinho/hud/depois/padaria_960.png) |
| Entrada | [![antes](padaria_moinho/hud/antes/entrada_960.png)](padaria_moinho/hud/antes/entrada_960.png) | [![depois](padaria_moinho/hud/depois/entrada_960.png)](padaria_moinho/hud/depois/entrada_960.png) |
| Balcão | [![antes](padaria_moinho/hud/antes/balcao_960.png)](padaria_moinho/hud/antes/balcao_960.png) | [![depois](padaria_moinho/hud/depois/balcao_960.png)](padaria_moinho/hud/depois/balcao_960.png) |
| Receita | [![antes](padaria_moinho/hud/antes/receita_960.png)](padaria_moinho/hud/antes/receita_960.png) | [![depois](padaria_moinho/hud/depois/receita_960.png)](padaria_moinho/hud/depois/receita_960.png) |
| Moega | [![antes](padaria_moinho/hud/antes/moinho_960.png)](padaria_moinho/hud/antes/moinho_960.png) | [![depois](padaria_moinho/hud/depois/moinho_960.png)](padaria_moinho/hud/depois/moinho_960.png) |
| Casa de Teo | [![antes](padaria_moinho/hud/antes/teo_960.png)](padaria_moinho/hud/antes/teo_960.png) | [![depois](padaria_moinho/hud/depois/teo_960.png)](padaria_moinho/hud/depois/teo_960.png) |
| Galpão de redes | [![antes](padaria_moinho/hud/antes/remendos_960.png)](padaria_moinho/hud/antes/remendos_960.png) | [![depois](padaria_moinho/hud/depois/remendos_960.png)](padaria_moinho/hud/depois/remendos_960.png) |
| Trançado | [![antes](padaria_moinho/hud/antes/trancado_960.png)](padaria_moinho/hud/antes/trancado_960.png) | [![depois](padaria_moinho/hud/depois/trancado_960.png)](padaria_moinho/hud/depois/trancado_960.png) |
| Secagem | [![antes](padaria_moinho/hud/antes/secagem_960.png)](padaria_moinho/hud/antes/secagem_960.png) | [![depois](padaria_moinho/hud/depois/secagem_960.png)](padaria_moinho/hud/depois/secagem_960.png) |

## 19,5∶9 · 1170 × 540

| Posição | Antes | Depois |
|---|---|---|
| Forno frio | [![antes](padaria_moinho/hud/antes/padaria_1170.png)](padaria_moinho/hud/antes/padaria_1170.png) | [![depois](padaria_moinho/hud/depois/padaria_1170.png)](padaria_moinho/hud/depois/padaria_1170.png) |
| Entrada | [![antes](padaria_moinho/hud/antes/entrada_1170.png)](padaria_moinho/hud/antes/entrada_1170.png) | [![depois](padaria_moinho/hud/depois/entrada_1170.png)](padaria_moinho/hud/depois/entrada_1170.png) |
| Balcão | [![antes](padaria_moinho/hud/antes/balcao_1170.png)](padaria_moinho/hud/antes/balcao_1170.png) | [![depois](padaria_moinho/hud/depois/balcao_1170.png)](padaria_moinho/hud/depois/balcao_1170.png) |
| Receita | [![antes](padaria_moinho/hud/antes/receita_1170.png)](padaria_moinho/hud/antes/receita_1170.png) | [![depois](padaria_moinho/hud/depois/receita_1170.png)](padaria_moinho/hud/depois/receita_1170.png) |
| Moega | [![antes](padaria_moinho/hud/antes/moinho_1170.png)](padaria_moinho/hud/antes/moinho_1170.png) | [![depois](padaria_moinho/hud/depois/moinho_1170.png)](padaria_moinho/hud/depois/moinho_1170.png) |
| Casa de Teo | [![antes](padaria_moinho/hud/antes/teo_1170.png)](padaria_moinho/hud/antes/teo_1170.png) | [![depois](padaria_moinho/hud/depois/teo_1170.png)](padaria_moinho/hud/depois/teo_1170.png) |
| Galpão de redes | [![antes](padaria_moinho/hud/antes/remendos_1170.png)](padaria_moinho/hud/antes/remendos_1170.png) | [![depois](padaria_moinho/hud/depois/remendos_1170.png)](padaria_moinho/hud/depois/remendos_1170.png) |
| Trançado | [![antes](padaria_moinho/hud/antes/trancado_1170.png)](padaria_moinho/hud/antes/trancado_1170.png) | [![depois](padaria_moinho/hud/depois/trancado_1170.png)](padaria_moinho/hud/depois/trancado_1170.png) |
| Secagem | [![antes](padaria_moinho/hud/antes/secagem_1170.png)](padaria_moinho/hud/antes/secagem_1170.png) | [![depois](padaria_moinho/hud/depois/secagem_1170.png)](padaria_moinho/hud/depois/secagem_1170.png) |
