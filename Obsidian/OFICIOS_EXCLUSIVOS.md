# Um interior por ofício · piloto da padaria

**Produção centralizada nesta branch.** As peças abaixo são novas, geradas na PixelLab após a liberação de Yan dentro de H2 arquitetura. O limite da categoria continua em 45. Continuam bloqueados os kits antigos e o uso de artes comerciais. A direção exige revisão desta sala no jogo antes da expansão. O ZIP reenviado às 17h12 coincide byte a byte com o [catálogo](MM40B_83_REFERENCIAS.md). Nas referências 02, 11, 26 e 33 observei a mudança de profundidade das alas, a janela como foco, a escala da área de preparo e a circulação entre estoques. No piloto o ladrilho acompanha o pé de 16 px, as louças azuis e o lambril verde se destacam da terracota e o forno fica acima do chapéu.

## Câmera de jogo

Godot 4.6.3 de desktop. Controle à esquerda e candidata à direita, mesma posição, HUD, primavera, céu limpo e horário em cada par. A composição nova usa só os oito originais desta sala. O [ensaio](../tools/sala_exclusiva.gd) substitui a textura na sala real em memória e oculta o sprite anterior de fogo. Nenhuma peça nova no APK de 7e4514f3. As poses verificam leitura e espaço acessível. A rota real, a fornada acesa e a venda continuam medidas no jogo anterior.

### Feminino

| Hora | Controle 1× | Piloto 1× | Originais 2× |
|---|---|---|---|
| 12h | ![antes](padaria_moinho/exclusivos/feminino/controle_padaria_dia_1x.png) | ![piloto](padaria_moinho/exclusivos/feminino/padaria_dia_1x.png) | [controle](padaria_moinho/exclusivos/feminino/controle_padaria_dia_2x.png) · [piloto](padaria_moinho/exclusivos/feminino/padaria_dia_2x.png) |
| 21h | ![antes](padaria_moinho/exclusivos/feminino/controle_padaria_noite_1x.png) | ![piloto](padaria_moinho/exclusivos/feminino/padaria_noite_1x.png) | [controle](padaria_moinho/exclusivos/feminino/controle_padaria_noite_2x.png) · [piloto](padaria_moinho/exclusivos/feminino/padaria_noite_2x.png) |
| entrada | — | ![entrada](padaria_moinho/exclusivos/feminino/padaria_entrada_1x.png) | [piloto](padaria_moinho/exclusivos/feminino/padaria_entrada_2x.png) |
| balcao | — | ![balcao](padaria_moinho/exclusivos/feminino/padaria_balcao_1x.png) | [piloto](padaria_moinho/exclusivos/feminino/padaria_balcao_2x.png) |

[Fontes, hashes e posições](padaria_moinho/exclusivos/feminino/ensaio.txt)

### Masculino

| Hora | Controle 1× | Piloto 1× | Originais 2× |
|---|---|---|---|
| 12h | ![antes](padaria_moinho/exclusivos/masculino/controle_padaria_dia_1x.png) | ![piloto](padaria_moinho/exclusivos/masculino/padaria_dia_1x.png) | [controle](padaria_moinho/exclusivos/masculino/controle_padaria_dia_2x.png) · [piloto](padaria_moinho/exclusivos/masculino/padaria_dia_2x.png) |
| 21h | ![antes](padaria_moinho/exclusivos/masculino/controle_padaria_noite_1x.png) | ![piloto](padaria_moinho/exclusivos/masculino/padaria_noite_1x.png) | [controle](padaria_moinho/exclusivos/masculino/controle_padaria_noite_2x.png) · [piloto](padaria_moinho/exclusivos/masculino/padaria_noite_2x.png) |
| entrada | — | ![entrada](padaria_moinho/exclusivos/masculino/padaria_entrada_1x.png) | [piloto](padaria_moinho/exclusivos/masculino/padaria_entrada_2x.png) |
| balcao | — | ![balcao](padaria_moinho/exclusivos/masculino/padaria_balcao_1x.png) | [piloto](padaria_moinho/exclusivos/masculino/padaria_balcao_2x.png) |

[Fontes, hashes e posições](padaria_moinho/exclusivos/masculino/ensaio.txt)

## Recibos e avaliação

**720,6 → 710,6 créditos.** Dez chamadas PixFlux síncronas de 1 crédito. O sufixo `:sync` é atribuído pelo cliente do projeto quando a resposta traz o PNG diretamente, sem UUID de job remoto. Os links levam aos PNGs do manifesto, com alfa externo recortado pelo fluxo. [Ledger](../ledger/pixellab_ledger.json) · [Manifesto](../godot/art/MANIFEST.json) · [Prompts e destinos](../tools/oficios_exclusivos.json).

| ID no ledger | PNG útil | Saldo | Situação |
|---|---|---|---|
| `H2_oficio_padaria_forno:sync` | [60 × 71](../art_candidatos/oficios_exclusivos/oficio_padaria_forno.png) | 719.6 | Em avaliação na sala |
| `H2_oficio_padaria_piso:sync` | [96 × 64](../art_rejeitados/oficios_exclusivos/oficio_padaria_piso.png) | 718.6 | Rejeitado. Diorama diagonal no lugar do piso. |
| `H2_oficio_padaria_vitrine:sync` | [78 × 36](../art_candidatos/oficios_exclusivos/oficio_padaria_vitrine.png) | 717.6 | Em avaliação na sala |
| `H2_oficio_padaria_janela:sync` | [40 × 38](../art_candidatos/oficios_exclusivos/oficio_padaria_janela.png) | 716.6 | Em avaliação na sala |
| `H2_oficio_padaria_ladrilho:sync` | [96 × 64](../art_candidatos/oficios_exclusivos/oficio_padaria_ladrilho.png) | 715.6 | Em avaliação na sala |
| `H2_oficio_padaria_parede:sync` | [96 × 48](../art_candidatos/oficios_exclusivos/oficio_padaria_parede.png) | 714.6 | Em avaliação na sala |
| `H2_oficio_padaria_preparo:sync` | [46 × 37](../art_candidatos/oficios_exclusivos/oficio_padaria_preparo.png) | 713.6 | Em avaliação na sala |
| `H2_oficio_padaria_reserva:sync` | [34 × 35](../art_candidatos/oficios_exclusivos/oficio_padaria_reserva.png) | 712.6 | Em avaliação na sala |
| `H2_oficio_padaria_retorno:sync` | [28 × 33](../art_rejeitados/oficios_exclusivos/oficio_padaria_retorno.png) | 711.6 | Rejeitado. Face diagonal encoberta pelos pães. |
| `H2_oficio_padaria_papeleira:sync` | [30 × 39](../art_candidatos/oficios_exclusivos/oficio_padaria_papeleira.png) | 710.6 | Em avaliação na sala |

A superfície deixou de herdar o comando de objeto em 3/4. O novo pedido de ladrilho usou malha plana e a papeleira recebeu gabarito frontal. Guias são restrições geométricas de entrada e nunca entram no jogo. As guarnições ainda pedem maior volume. Faltam os estados inéditos de brasa e broa pronta. Aparência e inclusão definitiva dependem do parecer visual.

Oito ambientes únicos incluem padaria, moinho, sala de Teo com alcova, galpão de remendos, trançado, secagem, mercearia de Lúcia com estoque e oficina de Bento com moradia. A [PR 33](https://github.com/yphelipe/Ilha-Viva/pull/33) foi consultada em fcb8451a. Nenhuma arte ou cobrança adicional nela. Não contar alcova, ala de secagem doméstica ou anexo como uma nova planta. Não incorporar a PR por esta frente.
