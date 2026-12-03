# Inventário de arte M18 (origem, ledger, status)

Gerado por `tools/inventario_m18.py` a partir de `godot/design/pixellab_ledger.json`. **Toda peça listada é PixelLab.** "Integrada" = no jogo e validada em cena real por captura/teste; **nenhuma tem aprovação artística humana registrada**.

| Peça | Uso | IDs do ledger | Créditos | Arquivo | Estado | Evidência |
|---|---|---|---|---|---|---|
| paredes de corte casa/celeiro/galinheiro/depósito | interiores da propriedade | m18_parede_casa_a, m18_parede_celeiro_a, m18_parede_galinheiro_a, m18_parede_deposito_a | 4 | `godot/art_pixellab/m18/paredes/` | integrada | qa/m18/interior_casa_visao_geral.png |
| parede galinheiro b | — | m18_parede_galinheiro_b | 1 | `godot/art_pixellab/m18/paredes/` | REJEITADA/arquivada (a anterior foi mantida) |  |
| margem: junco baixo, taboa dupla, capim arqueado, íris, pedras de musgo, galho caído | vegetação de margem do rio | m18_margem_junco_baixo_b, m18_margem_taboa_dupla_a, m18_margem_capim_arqueado_a, m18_margem_iris_amarelo_b, m18_margem_pedras_musgo_b, m18_margem_galho_caido_b | 6 | `godot/art_pixellab/m18/margem/` | integrada | qa/m18/margem_antes_depois.png |
| margem: tentativas recusadas (junco a, pedras a, galho a) | — | m18_margem_junco_baixo_a, m18_margem_pedras_musgo_a, m18_margem_galho_caido_a | 0 | `-` | recusadas sem custo (falha de serviço) |  |
| solo várzea b, húmus c | regiões 2–4 | m17_solo_solo_varzea_b, m17_solo_solo_humus_c | 2 | `godot/art_pixellab/paisagem/` | integrada (húmus com alfa 0,60) | qa/m18/emenda_antes_depois.png |
| balcão de venda, forja, maca, caixas de mercado | interiores do povoado | m18_interior_balcao_venda_a, m18_interior_forja_bigorna_a, m18_interior_maca_consulta_a, m18_interior_caixas_mercado_a | 4 | `godot/art_pixellab/m18/povoado/` | integrada | qa/m18/povoado_interiores_antes_depois.png |
| mercado comunitário (fachada) | lote do mercado | m15_build_mercado_comunitario_a | 1 | `godot/art_pixellab/m15/build/mercado_comunitario_v1.png` | integrada | qa/m18/interior_mercado_comunitario_visao.png |
| arbusto floral, arbusto largo, arbusto espinhoso (b) | família de arbustos da propriedade | m15_flora_arbusto_floral_a, m15_flora_arbusto_largo_a, m15_flora_arbusto_espinhoso_b | 3 | `godot/art_pixellab/m15/flora/` | integrada | qa/m18/lote3_arbustos_banco_cena.png |
| arbusto espinhoso a | — | m15_flora_arbusto_espinhoso_a | 1 | `godot/art_pixellab/m15/flora/_rejeitadas/` | REJEITADA: ruído de pixels |  |
| banco rural | quintal da casa | m15_equip_banco_rural_a | 1 | `godot/art_pixellab/m15/equip/banco_rural_v1.png` | integrada | qa/m18/lote3_arbustos_banco_cena.png |
| tora b (bétula), tora c (carvalho) | — | m15_equip_tronco_caido_b_a, m15_equip_tronco_caido_c_a | 2 | `godot/art_pixellab/m15/equip/_rejeitadas/` | REJEITADAS: base de grama / plataforma (violam 'sem base'); teto de equipamentos do lot4 (40) atingido, sem nova tentativa |  |

## Código de acabamento (não é arte nova)
- `appearance.recolor_image` (IV-20): tecido em passo inteiro, 6 degraus de sombreamento, xadrez menos duro; contorno seletivo intocado. Antes/depois: `qa/m18/personagem_fazendeiro_antes_depois_*.png`.

## Pendências de arte declaradas
- Personagens: refino de rosto/cabelo/contorno por nova geração PixelLab (andar/corrida de 8 quadros, direções) NÃO feito; só o recolor foi corrigido. Exige gate 3 e custo alto de quadros.
- Animais, árvores novas, chuva/iluminação/estações, porta com folha animada: não produzidos neste lote.
- Variação de toras: apenas 1 arte (teto de equipamentos atingido).
