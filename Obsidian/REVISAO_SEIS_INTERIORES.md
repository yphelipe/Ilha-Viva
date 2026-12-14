# Oficinas e moradias · acabamento e cor

[Base comparável 806c1b61](https://github.com/yphelipe/Ilha-Viva/tree/806c1b61/Obsidian/padaria_moinho) · [Régua do ZIP](GDD_FAZENDA.md) · [Percurso e controles](PADARIA_MOINHO.md).

Preservadas as seis plantas, entradas, colisões, estado da produção e gravações. A régua é o corpo em torno de 30 px na grade de 16 px. O tamanho útil depende do enquadramento e da pose. Não houve débito, geração, troca de zoom nem mudança de paleta por filtro. A revisão usa somente recortes nativos dos materiais PixelLab da ilha. A avaliação visual permanece aberta.

## Segunda passagem · luz e leitura do jogador

[Revisão anterior 2d0876d5](https://github.com/yphelipe/Ilha-Viva/tree/2d0876d5/Obsidian/padaria_moinho) · [Código 893a40c2](https://github.com/yphelipe/Ilha-Viva/commit/893a40c2) · [Posições e percursos](padaria_moinho/luz/conferencia.txt).

[Vídeo de ida e volta com os dois protagonistas](padaria_moinho/luz/passagem.mp4). À esquerda a primeira montagem, à direita o novo tratamento. Cada metade tem 1152 × 540, com 46 quadros registrados por protagonista. As posições, horários e câmeras foram comparados quadro a quadro.

O moinho mantinha o jogador atrás de uma peça opaca de 47 × 56 px. A nova oclusão segue a pessoa apenas dentro da área de sobreposição. Preserva a largura do bocal, os apoios, o pé da máquina e a colisão. A mão continua operando pela frente. As duas primeiras linhas vêm da partida no ponto de retorno do ensaque. A terceira compara a margem com neve.

| Cena | Antes 1× | Depois 1× | Originais 2× |
|---|---|---|---|
| Vida Livre | [![Antes](padaria_moinho/luz/antes/atras_moega_1x.png)](padaria_moinho/luz/antes/atras_moega_1x.png) | [![Depois](padaria_moinho/luz/atras_moega_1x.png)](padaria_moinho/luz/atras_moega_1x.png) | [Antes](padaria_moinho/luz/antes/atras_moega_2x.png) · [Depois](padaria_moinho/luz/atras_moega_2x.png) |
| História | [![Antes](padaria_moinho/luz/antes/masculino/atras_moega_1x.png)](padaria_moinho/luz/antes/masculino/atras_moega_1x.png) | [![Depois](padaria_moinho/luz/masculino/atras_moega_1x.png)](padaria_moinho/luz/masculino/atras_moega_1x.png) | [Antes](padaria_moinho/luz/antes/masculino/atras_moega_2x.png) · [Depois](padaria_moinho/luz/masculino/atras_moega_2x.png) |
| Ribeirão · inverno | [![Antes](padaria_moinho/luz/antes/margem_1x.png)](padaria_moinho/luz/antes/margem_1x.png) | [![Depois](padaria_moinho/luz/margem_1x.png)](padaria_moinho/luz/margem_1x.png) | [Antes](padaria_moinho/luz/antes/margem_2x.png) · [Depois](padaria_moinho/luz/margem_2x.png) |

## Aberturas e postos de trabalho

As seis cenas fixam a primavera, dia 1, céu limpo, 12h e 21h. Câmera, HUD e posição dos pés iguais em cada par. As capturas de controle vêm de `tools/vistas_luz_broa.gd`. A circulação é exercitada em provas separadas. A luz incide sobre a textura PixelLab de cada ambiente. A janela projeta luz oblíqua de dia. À noite as bordas ficam frias e o ponto de trabalho permanece mais quente. O forno aceso contribui com luz local própria.

### Protagonista feminina

| Cena | Antes 1× | Depois 1× | Originais 2× |
|---|---|---|---|
| Padaria · dia | [![Antes](padaria_moinho/luz/antes/padaria_dia_1x.png)](padaria_moinho/luz/antes/padaria_dia_1x.png) | [![Depois](padaria_moinho/luz/padaria_dia_1x.png)](padaria_moinho/luz/padaria_dia_1x.png) | [Antes](padaria_moinho/luz/antes/padaria_dia_2x.png) · [Depois](padaria_moinho/luz/padaria_dia_2x.png) |
| Padaria · noite | [![Antes](padaria_moinho/luz/antes/padaria_noite_1x.png)](padaria_moinho/luz/antes/padaria_noite_1x.png) | [![Depois](padaria_moinho/luz/padaria_noite_1x.png)](padaria_moinho/luz/padaria_noite_1x.png) | [Antes](padaria_moinho/luz/antes/padaria_noite_2x.png) · [Depois](padaria_moinho/luz/padaria_noite_2x.png) |
| Moinho · dia | [![Antes](padaria_moinho/luz/antes/moinho_dia_1x.png)](padaria_moinho/luz/antes/moinho_dia_1x.png) | [![Depois](padaria_moinho/luz/moinho_dia_1x.png)](padaria_moinho/luz/moinho_dia_1x.png) | [Antes](padaria_moinho/luz/antes/moinho_dia_2x.png) · [Depois](padaria_moinho/luz/moinho_dia_2x.png) |
| Moinho · noite | [![Antes](padaria_moinho/luz/antes/moinho_noite_1x.png)](padaria_moinho/luz/antes/moinho_noite_1x.png) | [![Depois](padaria_moinho/luz/moinho_noite_1x.png)](padaria_moinho/luz/moinho_noite_1x.png) | [Antes](padaria_moinho/luz/antes/moinho_noite_2x.png) · [Depois](padaria_moinho/luz/moinho_noite_2x.png) |
| Teo · dia | [![Antes](padaria_moinho/luz/antes/teo_dia_1x.png)](padaria_moinho/luz/antes/teo_dia_1x.png) | [![Depois](padaria_moinho/luz/teo_dia_1x.png)](padaria_moinho/luz/teo_dia_1x.png) | [Antes](padaria_moinho/luz/antes/teo_dia_2x.png) · [Depois](padaria_moinho/luz/teo_dia_2x.png) |
| Teo · noite | [![Antes](padaria_moinho/luz/antes/teo_noite_1x.png)](padaria_moinho/luz/antes/teo_noite_1x.png) | [![Depois](padaria_moinho/luz/teo_noite_1x.png)](padaria_moinho/luz/teo_noite_1x.png) | [Antes](padaria_moinho/luz/antes/teo_noite_2x.png) · [Depois](padaria_moinho/luz/teo_noite_2x.png) |
| Galpão das redes · dia | [![Antes](padaria_moinho/luz/antes/remendos_dia_1x.png)](padaria_moinho/luz/antes/remendos_dia_1x.png) | [![Depois](padaria_moinho/luz/remendos_dia_1x.png)](padaria_moinho/luz/remendos_dia_1x.png) | [Antes](padaria_moinho/luz/antes/remendos_dia_2x.png) · [Depois](padaria_moinho/luz/remendos_dia_2x.png) |
| Galpão das redes · noite | [![Antes](padaria_moinho/luz/antes/remendos_noite_1x.png)](padaria_moinho/luz/antes/remendos_noite_1x.png) | [![Depois](padaria_moinho/luz/remendos_noite_1x.png)](padaria_moinho/luz/remendos_noite_1x.png) | [Antes](padaria_moinho/luz/antes/remendos_noite_2x.png) · [Depois](padaria_moinho/luz/remendos_noite_2x.png) |
| Bako · dia | [![Antes](padaria_moinho/luz/antes/trancado_dia_1x.png)](padaria_moinho/luz/antes/trancado_dia_1x.png) | [![Depois](padaria_moinho/luz/trancado_dia_1x.png)](padaria_moinho/luz/trancado_dia_1x.png) | [Antes](padaria_moinho/luz/antes/trancado_dia_2x.png) · [Depois](padaria_moinho/luz/trancado_dia_2x.png) |
| Bako · noite | [![Antes](padaria_moinho/luz/antes/trancado_noite_1x.png)](padaria_moinho/luz/antes/trancado_noite_1x.png) | [![Depois](padaria_moinho/luz/trancado_noite_1x.png)](padaria_moinho/luz/trancado_noite_1x.png) | [Antes](padaria_moinho/luz/antes/trancado_noite_2x.png) · [Depois](padaria_moinho/luz/trancado_noite_2x.png) |
| Secagem · dia | [![Antes](padaria_moinho/luz/antes/secagem_dia_1x.png)](padaria_moinho/luz/antes/secagem_dia_1x.png) | [![Depois](padaria_moinho/luz/secagem_dia_1x.png)](padaria_moinho/luz/secagem_dia_1x.png) | [Antes](padaria_moinho/luz/antes/secagem_dia_2x.png) · [Depois](padaria_moinho/luz/secagem_dia_2x.png) |
| Secagem · noite | [![Antes](padaria_moinho/luz/antes/secagem_noite_1x.png)](padaria_moinho/luz/antes/secagem_noite_1x.png) | [![Depois](padaria_moinho/luz/secagem_noite_1x.png)](padaria_moinho/luz/secagem_noite_1x.png) | [Antes](padaria_moinho/luz/antes/secagem_noite_2x.png) · [Depois](padaria_moinho/luz/secagem_noite_2x.png) |

### Protagonista masculino

| Cena | Antes 1× | Depois 1× | Originais 2× |
|---|---|---|---|
| Padaria · dia | [![Antes](padaria_moinho/luz/antes/masculino/padaria_dia_1x.png)](padaria_moinho/luz/antes/masculino/padaria_dia_1x.png) | [![Depois](padaria_moinho/luz/masculino/padaria_dia_1x.png)](padaria_moinho/luz/masculino/padaria_dia_1x.png) | [Antes](padaria_moinho/luz/antes/masculino/padaria_dia_2x.png) · [Depois](padaria_moinho/luz/masculino/padaria_dia_2x.png) |
| Padaria · noite | [![Antes](padaria_moinho/luz/antes/masculino/padaria_noite_1x.png)](padaria_moinho/luz/antes/masculino/padaria_noite_1x.png) | [![Depois](padaria_moinho/luz/masculino/padaria_noite_1x.png)](padaria_moinho/luz/masculino/padaria_noite_1x.png) | [Antes](padaria_moinho/luz/antes/masculino/padaria_noite_2x.png) · [Depois](padaria_moinho/luz/masculino/padaria_noite_2x.png) |
| Moinho · dia | [![Antes](padaria_moinho/luz/antes/masculino/moinho_dia_1x.png)](padaria_moinho/luz/antes/masculino/moinho_dia_1x.png) | [![Depois](padaria_moinho/luz/masculino/moinho_dia_1x.png)](padaria_moinho/luz/masculino/moinho_dia_1x.png) | [Antes](padaria_moinho/luz/antes/masculino/moinho_dia_2x.png) · [Depois](padaria_moinho/luz/masculino/moinho_dia_2x.png) |
| Moinho · noite | [![Antes](padaria_moinho/luz/antes/masculino/moinho_noite_1x.png)](padaria_moinho/luz/antes/masculino/moinho_noite_1x.png) | [![Depois](padaria_moinho/luz/masculino/moinho_noite_1x.png)](padaria_moinho/luz/masculino/moinho_noite_1x.png) | [Antes](padaria_moinho/luz/antes/masculino/moinho_noite_2x.png) · [Depois](padaria_moinho/luz/masculino/moinho_noite_2x.png) |
| Teo · dia | [![Antes](padaria_moinho/luz/antes/masculino/teo_dia_1x.png)](padaria_moinho/luz/antes/masculino/teo_dia_1x.png) | [![Depois](padaria_moinho/luz/masculino/teo_dia_1x.png)](padaria_moinho/luz/masculino/teo_dia_1x.png) | [Antes](padaria_moinho/luz/antes/masculino/teo_dia_2x.png) · [Depois](padaria_moinho/luz/masculino/teo_dia_2x.png) |
| Teo · noite | [![Antes](padaria_moinho/luz/antes/masculino/teo_noite_1x.png)](padaria_moinho/luz/antes/masculino/teo_noite_1x.png) | [![Depois](padaria_moinho/luz/masculino/teo_noite_1x.png)](padaria_moinho/luz/masculino/teo_noite_1x.png) | [Antes](padaria_moinho/luz/antes/masculino/teo_noite_2x.png) · [Depois](padaria_moinho/luz/masculino/teo_noite_2x.png) |
| Galpão das redes · dia | [![Antes](padaria_moinho/luz/antes/masculino/remendos_dia_1x.png)](padaria_moinho/luz/antes/masculino/remendos_dia_1x.png) | [![Depois](padaria_moinho/luz/masculino/remendos_dia_1x.png)](padaria_moinho/luz/masculino/remendos_dia_1x.png) | [Antes](padaria_moinho/luz/antes/masculino/remendos_dia_2x.png) · [Depois](padaria_moinho/luz/masculino/remendos_dia_2x.png) |
| Galpão das redes · noite | [![Antes](padaria_moinho/luz/antes/masculino/remendos_noite_1x.png)](padaria_moinho/luz/antes/masculino/remendos_noite_1x.png) | [![Depois](padaria_moinho/luz/masculino/remendos_noite_1x.png)](padaria_moinho/luz/masculino/remendos_noite_1x.png) | [Antes](padaria_moinho/luz/antes/masculino/remendos_noite_2x.png) · [Depois](padaria_moinho/luz/masculino/remendos_noite_2x.png) |
| Bako · dia | [![Antes](padaria_moinho/luz/antes/masculino/trancado_dia_1x.png)](padaria_moinho/luz/antes/masculino/trancado_dia_1x.png) | [![Depois](padaria_moinho/luz/masculino/trancado_dia_1x.png)](padaria_moinho/luz/masculino/trancado_dia_1x.png) | [Antes](padaria_moinho/luz/antes/masculino/trancado_dia_2x.png) · [Depois](padaria_moinho/luz/masculino/trancado_dia_2x.png) |
| Bako · noite | [![Antes](padaria_moinho/luz/antes/masculino/trancado_noite_1x.png)](padaria_moinho/luz/antes/masculino/trancado_noite_1x.png) | [![Depois](padaria_moinho/luz/masculino/trancado_noite_1x.png)](padaria_moinho/luz/masculino/trancado_noite_1x.png) | [Antes](padaria_moinho/luz/antes/masculino/trancado_noite_2x.png) · [Depois](padaria_moinho/luz/masculino/trancado_noite_2x.png) |
| Secagem · dia | [![Antes](padaria_moinho/luz/antes/masculino/secagem_dia_1x.png)](padaria_moinho/luz/antes/masculino/secagem_dia_1x.png) | [![Depois](padaria_moinho/luz/masculino/secagem_dia_1x.png)](padaria_moinho/luz/masculino/secagem_dia_1x.png) | [Antes](padaria_moinho/luz/antes/masculino/secagem_dia_2x.png) · [Depois](padaria_moinho/luz/masculino/secagem_dia_2x.png) |
| Secagem · noite | [![Antes](padaria_moinho/luz/antes/masculino/secagem_noite_1x.png)](padaria_moinho/luz/antes/masculino/secagem_noite_1x.png) | [![Depois](padaria_moinho/luz/masculino/secagem_noite_1x.png)](padaria_moinho/luz/masculino/secagem_noite_1x.png) | [Antes](padaria_moinho/luz/antes/masculino/secagem_noite_2x.png) · [Depois](padaria_moinho/luz/masculino/secagem_noite_2x.png) |

## Aplicação das referências

| Ambiente | Catálogo | Decisão e limite |
|---|---|---|
| Padaria | 02, 26, 41 | Barril de 25 px em vez de 44. Balcão de 27 px em vez de 39, com frente azul. Prateleira, utensílio, cozinha de pedra e boca mais alta para aparecer acima do chapéu. Faltam tijolo refratário e pão de assinatura própria. |
| Moinho | 29, 33, 35, 62 | Separação entre carga, ensaque e eixo com tábuas frias, medidas de grão, prateleira e venezianas. Falta uma moega dedicada, com transmissão visível até a roda. |
| Teo | 11, 23, 44 | Cama na ala de piso escuro com janela e frascos. A luz da janela principal alcança a mesa de cartas. |
| Remendos | 08, 35, 51 | Rede e ferramentas na baia azul. A bancada fica clara diante da parede fria. |
| Bako | 11, 26, 32 | Faixa trançada na parede da aula e bancada junto ao vão do nicho, com tecido em tons de palha sobre coral. |
| Secagem | 08, 33, 38 | Ventilação transversal, vãos azuis e suportes no segundo setor. A reserva não deve ser confundida com o varal interativo. |
| Mata a leste | 09, 30, 46, 50, 62, 77 | Alternância entre vegetação rasteira, arbustos e copas largas. Todas as 15 âncoras têm um sólido e nenhum gatilho. Não houve edição do mapa físico. |

A iluminação e a oclusão são operações do motor sobre as peças de origem comprovada. A regulagem de cor é local. Não houve pintura, geração ou extração do ZIP. O parecer artístico permanece aberto.
