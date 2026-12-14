# Oito ofícios · apoios e passagens

Base da comparação [3a600b04](https://github.com/yphelipe/Ilha-Viva/blob/3a600b04/Obsidian/OITO_OFICIOS.md). Mesma régua do ZIP das 17h12, em especial 02 e 11 para soleiras e 26 para alturas, serviço e legibilidade. Os ambientes mantêm a planta, os gatilhos e as regras de simulação.

- Padaria. O linho tem resposta de luz local mais baixa. A base do cesto se sobrepõe ao tampo de um aparador de 40 × 27 e recebe sombra sob o contorno inferior. A papeleira anterior saiu do pacote.
- Moinho. Um eixo metálico nativo liga o centro da engrenagem ao alto da moega. A transmissão está no plano posterior à passagem. O jogador continua cruzando atrás da máquina.
- Oficina. Uma ardósia de junta fina dá suporte a 21% do relevo original. A plaina fica entre o torno e a outra ferramenta, com o balcão acessível.
- Oito interiores. Degrau feito do perfil próprio de cada sala, ombreiras fora do vão, sombra de contato de quatro pixels sob a base dos objetos. Sete entradas externas seguem as células de ação. A oitava liga a sala de cartas de Teo ao galpão de remendo.

## Origem

Quatro chamadas síncronas PixelLab a um crédito, 614,6 → 610,6. O lote de interiores agora soma 110 originais e 75 ativos. Contagem separada de fotografias e derivações. Os códigos abaixo são recibos locais das respostas síncronas. Cada registro conserva o corpo de resposta, e o manifesto inclui o SHA-256.

- [H2_oficio_moinho_arvore:sync](../ledger/oficios_exclusivos/H2_oficio_moinho_arvore.json) · [88 × 13](../godot/art/sprites/oficio_moinho_arvore.png) · 614.6 → 613.6 · `34fca4669e05592466a96a659aedab395a42ff1f8e6750f39244652361302dc6`
- [H4_oficio_oficina_plaina:sync](../ledger/oficios_exclusivos/H4_oficio_oficina_plaina.json) · [35 × 20](../godot/art/sprites/oficio_oficina_plaina.png) · 613.6 → 612.6 · `4e1508711164b4687fd50938cd2a20e6a932c88b72380b32fefc9fd861bd8ca9`
- [H4_oficio_oficina_ardosia:sync](../ledger/oficios_exclusivos/H4_oficio_oficina_ardosia.json) · [112 × 64](../godot/art/sprites/oficio_oficina_ardosia.png) · 612.6 → 611.6 · `0e7cc47c11f392c315c14f8a972c261838ca30577ee5e108fb237fa088f80c31`
- [H2_oficio_padaria_aparador:sync](../ledger/oficios_exclusivos/H2_oficio_padaria_aparador.json) · [40 × 27](../godot/art/sprites/oficio_padaria_aparador.png) · 611.6 → 610.6 · `6e56c68719bbc2960d8cb5fdce0b7b747fe35a91dd9243196670f9c6da2a95d0`

## Comparações de 3a600b04 para 1b41ae87

Godot 4.6.3, OpenGL em desktop. A mesma posição, sol, hora, centro da câmera e HUD nos dois lados. Há 192 pares verificados por `tools/comparar_soleiras.py`, dois avatares, 8 salas, 3 posições, 2 horários e 2 escalas. A tabela principal mostra o posto de trabalho a 1×. Os índices incluem a soleira por dentro e por fora. O galpão de remendos desemboca na casa de Teo.

A luminosidade média do tecido na janela direita passou de 219,91 a 188,10 de dia e de 169,38 a 137,16 à noite. A variação média entre fileiras de pixels da pedra da oficina caiu de 8,54 a 3,81 de dia e de 7,25 a 3,53 à noite. São áreas fixas da tela em escala 0–255, sem filtro na captura ou na sala.

### Avatar feminino

[Índice das entradas, saídas e postos em 1× e 2×](padaria_moinho/acabamento/feminino.md)

| Sala | Antes | Depois |
|---|---|---|
| padaria · dia | ![Antes](padaria_moinho/acabamento/feminino/antes_padaria_posto_dia_1x.png) | ![Depois](padaria_moinho/acabamento/feminino/depois_padaria_posto_dia_1x.png) |
| padaria · noite | ![Antes](padaria_moinho/acabamento/feminino/antes_padaria_posto_noite_1x.png) | ![Depois](padaria_moinho/acabamento/feminino/depois_padaria_posto_noite_1x.png) |
| moinho · dia | ![Antes](padaria_moinho/acabamento/feminino/antes_moinho_posto_dia_1x.png) | ![Depois](padaria_moinho/acabamento/feminino/depois_moinho_posto_dia_1x.png) |
| moinho · noite | ![Antes](padaria_moinho/acabamento/feminino/antes_moinho_posto_noite_1x.png) | ![Depois](padaria_moinho/acabamento/feminino/depois_moinho_posto_noite_1x.png) |
| oficina · dia | ![Antes](padaria_moinho/acabamento/feminino/antes_oficina_posto_dia_1x.png) | ![Depois](padaria_moinho/acabamento/feminino/depois_oficina_posto_dia_1x.png) |
| oficina · noite | ![Antes](padaria_moinho/acabamento/feminino/antes_oficina_posto_noite_1x.png) | ![Depois](padaria_moinho/acabamento/feminino/depois_oficina_posto_noite_1x.png) |
| mercearia · dia | ![Antes](padaria_moinho/acabamento/feminino/antes_mercearia_posto_dia_1x.png) | ![Depois](padaria_moinho/acabamento/feminino/depois_mercearia_posto_dia_1x.png) |
| mercearia · noite | ![Antes](padaria_moinho/acabamento/feminino/antes_mercearia_posto_noite_1x.png) | ![Depois](padaria_moinho/acabamento/feminino/depois_mercearia_posto_noite_1x.png) |
| teo · dia | ![Antes](padaria_moinho/acabamento/feminino/antes_teo_posto_dia_1x.png) | ![Depois](padaria_moinho/acabamento/feminino/depois_teo_posto_dia_1x.png) |
| teo · noite | ![Antes](padaria_moinho/acabamento/feminino/antes_teo_posto_noite_1x.png) | ![Depois](padaria_moinho/acabamento/feminino/depois_teo_posto_noite_1x.png) |
| remendos · dia | ![Antes](padaria_moinho/acabamento/feminino/antes_remendos_posto_dia_1x.png) | ![Depois](padaria_moinho/acabamento/feminino/depois_remendos_posto_dia_1x.png) |
| remendos · noite | ![Antes](padaria_moinho/acabamento/feminino/antes_remendos_posto_noite_1x.png) | ![Depois](padaria_moinho/acabamento/feminino/depois_remendos_posto_noite_1x.png) |
| secagem · dia | ![Antes](padaria_moinho/acabamento/feminino/antes_secagem_posto_dia_1x.png) | ![Depois](padaria_moinho/acabamento/feminino/depois_secagem_posto_dia_1x.png) |
| secagem · noite | ![Antes](padaria_moinho/acabamento/feminino/antes_secagem_posto_noite_1x.png) | ![Depois](padaria_moinho/acabamento/feminino/depois_secagem_posto_noite_1x.png) |
| trancado · dia | ![Antes](padaria_moinho/acabamento/feminino/antes_trancado_posto_dia_1x.png) | ![Depois](padaria_moinho/acabamento/feminino/depois_trancado_posto_dia_1x.png) |
| trancado · noite | ![Antes](padaria_moinho/acabamento/feminino/antes_trancado_posto_noite_1x.png) | ![Depois](padaria_moinho/acabamento/feminino/depois_trancado_posto_noite_1x.png) |

[Percursos e coordenadas](padaria_moinho/acabamento/feminino/ensaios.txt) · [Atrás da moega](padaria_moinho/acabamento/feminino/atras_moega_1x.png) · [Brasa](padaria_moinho/acabamento/feminino/aceso_1x.png) · [Broa](padaria_moinho/acabamento/feminino/pronto_1x.png)

### Avatar masculino

[Índice das entradas, saídas e postos em 1× e 2×](padaria_moinho/acabamento/masculino.md)

| Sala | Antes | Depois |
|---|---|---|
| padaria · dia | ![Antes](padaria_moinho/acabamento/masculino/antes_padaria_posto_dia_1x.png) | ![Depois](padaria_moinho/acabamento/masculino/depois_padaria_posto_dia_1x.png) |
| padaria · noite | ![Antes](padaria_moinho/acabamento/masculino/antes_padaria_posto_noite_1x.png) | ![Depois](padaria_moinho/acabamento/masculino/depois_padaria_posto_noite_1x.png) |
| moinho · dia | ![Antes](padaria_moinho/acabamento/masculino/antes_moinho_posto_dia_1x.png) | ![Depois](padaria_moinho/acabamento/masculino/depois_moinho_posto_dia_1x.png) |
| moinho · noite | ![Antes](padaria_moinho/acabamento/masculino/antes_moinho_posto_noite_1x.png) | ![Depois](padaria_moinho/acabamento/masculino/depois_moinho_posto_noite_1x.png) |
| oficina · dia | ![Antes](padaria_moinho/acabamento/masculino/antes_oficina_posto_dia_1x.png) | ![Depois](padaria_moinho/acabamento/masculino/depois_oficina_posto_dia_1x.png) |
| oficina · noite | ![Antes](padaria_moinho/acabamento/masculino/antes_oficina_posto_noite_1x.png) | ![Depois](padaria_moinho/acabamento/masculino/depois_oficina_posto_noite_1x.png) |

[Percursos e coordenadas](padaria_moinho/acabamento/masculino/ensaios.txt) · [Atrás da moega](padaria_moinho/acabamento/masculino/atras_moega_1x.png) · [Brasa](padaria_moinho/acabamento/masculino/aceso_1x.png) · [Broa](padaria_moinho/acabamento/masculino/pronto_1x.png)

## Controle, circulação e retorno

Para cada avatar, a rota da broa completou 679 passos, os dois sentidos atrás da moega, colheita, moagem, espera, forno, venda e retomada com 610 moedas. A rota da quadra completou 1.008 passos e 13 toques com compra, conversa e retorno. A rede de Teo passou com pagamento único de 45 moedas. A passagem da ponte, Bako e o ciclo das fibras com secagem e três adubos passaram nos dois percursos. As verificações das plantas somaram 1.696 movimentos, 172 migrações e zero falhas. O HUD passou nas 1.294 verificações. A suíte simulada da API foi corrigida para iniciar o lote histórico com o saldo do serviço simulado e a reserva de sua época. As cotas de produção continuam revogadas.

[Passagem com HUD no Godot desktop, acelerada](padaria_moinho/acabamento/passagem.mp4) · 1170 × 540, 47,2 s.
