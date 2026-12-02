# Relatório de consumo PixelLab — M06 (piloto)

> Atualizado automaticamente por `tools/pixellab_report.py` (saldo real + ledger).

Saldo real consultado em `GET /v2/balance`: **1748** gerações restantes de 2000 (ciclo Tier 1).
Gasto do piloto: **122** de 122 gerações. Tetos do piloto (total 122): fauna 62 (congelada) / protagonistas 51 / construções 3 / móveis e objetos 6 (protagonistas: +14 e depois +16 gerações autorizadas pelo usuário, exclusivamente para os dois corpos e sua personalização visual; lote de 400 fechado; reserva de 300 intocada). Lote 1 **não iniciado**: aguarda aprovação visual explícita do usuário (`pilot_approved: false`).

| Categoria | Gasto | Teto piloto |
|---|---|---|
| fauna | 62 | 62 |
| buildings | 3 | 3 |
| furniture_objects | 6 | 6 |
| characters | 51 | 51 |

## Distribuição das 2.000 gerações mensais (guarda `tools/pixellab_budget_m06.mjs`)

| Frente | Teto no mês |
|---|---|
| Fauna (7 espécies atuais + novas) | 650 |
| Vegetação e terreno | 350 |
| Construções e interiores | 250 |
| Protagonista, moradores e futuros personagens | 250 |
| Móveis, objetos e ferramentas | 150 |
| Interface | 50 |
| **Reserva para correções e imprevistos** | **300** (mínimo exigido: 250; intocável sem autorização) |

Regra de reaproveitamento: um personagem ou animal custa de 6 a 10 gerações (base + esqueleto com referências + marcha + corrida/parada + vista frontal); o oeste é espelhado do leste (grátis), vistas ruins viram perfil, e a escala de cena é resolvida no pós-processo, não regenerando.

Pedidos que falharam por validação (custo 0, sem cobrança): fox_char_v1, fox_char_v2, fox_char_v3, fox_walk8_v1, fox_walk8_v2, cow_idle_v1, anim_masc_sleep, anim_fem_sleep, paisagem_flores_amarelas_422_tamanho, paisagem_pedra_a_422_tamanho, fauna_rabbit_char16_s911, interior_baia, interior_bancada, interior_poleiro, interior_prateleira, interior_barris_sacas, interior_carroca_feno, interior_banco_balde, interior_baia_b, interior_bancada_b, interior_poleiro_b, interior_prateleira_b, interior_barris_sacas_b, interior_carroca_feno_b, interior_banco_balde_b.

## Ativos, decisão e custo

| Ativo | Decisão | Custo (gerações) | Observação |
|---|---|---|---|
| fox/char_v5 | rejeitada | 1 | primeira raposa: cinza escura com proporções de cão |
| fox/walk8 | rejeitada | 4 | marcha da raposa cinza (substituída) |
| fox/run8 | rejeitada | 4 | corrida da raposa cinza (substituída) |
| fox/idle | rejeitada | 4 | idle da raposa cinza (substituída) |
| fox/walk_south_pm | rejeitada | 1 | vista frontal da raposa cinza (substituída) |
| fox/fox_v3a | candidata ativa | 2 | raposa ruiva 48 px (create-character-v3, 8 direções): base aprovada na direção de arte |
| fox/fox_v3b | alternativa | 2 | variante cinza e ferrugem; guardada para eventual segunda espécie |
| fox/fox_cat4 | rejeitada | 1 | esqueleto de gato sem referência: perdeu a identidade |
| fox/v3a_walk | rejeitada | 2 | marcha por texto: cauda instável e corpo 3/4 |
| fox/v3a_cat | candidata ativa | 1 | esqueleto de gato com as vistas leste/sul da v3a como referência |
| fox/v3a_cat_walk8 | candidata ativa | 2 | marcha: leste usada; oeste espelhado (oeste gerado foi rejeitado) |
| fox/v3a_cat_run8 | candidata ativa | 1 | corrida/galope leste (oeste espelhado) |
| fox/v3a_cat_idle | candidata ativa | 1 | parada leste (oeste espelhado) |
| fox/v3a_cat_walk_south | candidata ativa | 1 | marcha frontal por texto |
| fox/v3a_cat_walk8n | rejeitada | 1 | vista de costas fica ereta (suricato); norte usa o perfil |
| fox/s32_v3 | rejeitada | 3 | tentativa em 32 px: pose ereta; escala é resolvida no pós-processo |
| fox/s32_walk8 | rejeitada | 1 | derivada da tentativa 32 px |
| fox/s32_run8 | rejeitada | 1 | derivada da tentativa 32 px |
| fox/s32_idle | rejeitada | 1 | derivada da tentativa 32 px |
| fox/s32_walk_south | rejeitada | 1 | derivada da tentativa 32 px |
| cow/char_v2 | rejeitada | 2 | vaca da primeira rodada: cartunesca, pior que a arte antiga |
| cow/walk8 | rejeitada | 4 | marcha da vaca da primeira rodada |
| cow/rest_idle | rejeitada | 3 | idle da primeira vaca |
| cow/eating | rejeitada | 2 | pose incorreta |
| cow/sleep_cycle | rejeitada | 2 | não lê como vaca deitada |
| cow/v3_64 | candidata ativa | 2 | vaca Jersey 64 px (create-character-v3, 8 direções) |
| cow/v3_horse | candidata ativa | 1 | esqueleto de cavalo com referências da v3 |
| cow/v3_walk8 | candidata ativa | 1 | marcha leste (oeste espelhado); passa no teste de deslizamento |
| hero/char_v1 | rejeitada | 1 | protagonista v1: estreito (11-14 px de largura), proporção incompatível com o cenário |
| hero/walk8 | rejeitada | 4 | caminhada do protagonista v1 |
| hero/run8 | rejeitada | 4 | corrida do protagonista v1 |
| hero/herov2_a | REPROVADO (auditoria 6485d09) | 1 | protagonista v2: proporções largas pela API (cabeça 1,25 / ombros 1,45 / quadril 1,3); base do corpo masculino médio |
| hero/herov2_b | alternativa | 1 | variante 'heroic' com barba; guardada para futuro modelo |
| hero/v2_walk8 | REPROVADO (v2) | 3 | caminhada leste/sul/norte (oeste espelhado) |
| hero/v2_run8 | REPROVADO (v2) | 3 | corrida leste/sul/norte (oeste espelhado) |
| fox/v3a_walk_north | candidata ativa | 1 | marcha de costas (texto), substitui o perfil usado no norte |
| cow/v3_walk_south | candidata ativa | 1 | marcha de frente (texto) |
| cow/v3_walk_north | candidata ativa | 1 | marcha de costas (texto) |
| hero/base_masc_a | APROVADA pelo usuário (animação e integração) | 2 | base masculina (v3 do zero + mannequin, 48 px, vista alta) |
| hero/base_fem_a | APROVADA pelo usuário (animação e integração) | 2 | base feminina (v3 do zero + mannequin, 48 px, vista alta) |
| hero/masc_walk8 | em uso (candidata ativa) | 1 | caminhada masculina leste (template walking-8-frames) |
| hero/masc_walk8b | em uso (candidata ativa) | 2 | caminhada masculina sul e norte |
| hero/masc_run8 | em uso (candidata ativa) | 3 | corrida masculina leste/sul/norte |
| hero/masc_pickup | em uso (candidata ativa) | 1 | pegar/agachar (plantar, colher, recolher): leste |
| hero/fem_walk8 | em uso (candidata ativa) | 3 | caminhada feminina leste/sul/norte |
| hero/fem_run8 | em uso (candidata ativa) | 3 | corrida feminina leste/sul/norte (algumas poses de perna escura no sul) |
| hero/fem_pickup | em uso (candidata ativa) | 1 | pegar/agachar feminino: leste |
| hen/char_v1 | candidata | 2 | galinha 8 direções sem esqueleto (a refazer com o pipeline da raposa quando o lote 1 for liberado) |
| hen/walk_pm | candidata | 2 | marcha E/O; deslizamento 2,18 px > 2,00 (dispensa declarada no teste); não promovida |
| hen/walk_pm2 | rejeitada | 2 | 2ª tentativa paga: deslizamento 3,2 px |
| coop/repaired_v1 | rejeitada | 1 | cópia da arte antiga |
| coop/repaired_v2 | rejeitada | 1 | ruído, sem ganho |
| coop/degraded_v1 | rejeitada | 1 | não preserva a área ocupada |
| furniture/bed | candidata ativa (interior da casa) | 1 | cama rústica; footprint 2,0 x 0,95 m, espelhada contra a parede oeste |
| furniture/nest | candidata | 1 | ninho com ovos (galinheiro ainda com arte antiga) |
| furniture/table | candidata ativa (interior da casa) | 1 | mesa com duas cadeiras; footprint 1,5 x 1,1 m |
| furniture/chest | candidata ativa (interior da casa) | 1 | baú reforçado; footprint 0,8 x 0,55 m |
| furniture/stove | candidata ativa (interior da casa) | 1 | fogão a lenha; footprint 0,7 x 0,7 m |
| furniture/trough | candidata | 1 | cocho (P2) |
| hats/straw | em uso (candidata ativa) | 3 | chapéu de palha: edição da base masculina; camada extraída por diferença e ancorada à cabeça por quadro; feltro é variante recolorida (sem geração) |
| hats/cap | em uso (candidata ativa) | 3 | boné: 3 vistas (a vista leste foi cobrada 0 e a norte 2; saldo conciliado) |
| tecidos/xadrez | em uso (candidata ativa) | 2 | textura xadrez aplicada por máscara de material; a 1ª resposta foi perdida por falha do leitor (1 geração gasta sem arte, registrada no ledger) |
| tecidos/jeans | em uso (candidata ativa) | 1 | textura jeans aplicada por máscara (contraste reduzido no jogo) |
| hair/fade | em uso (candidata ativa) | 4 | degradê curto masculino: a 1ª vista norte saiu de frente (rejeitada, 1 geração), a 2ª tentativa ('visto por trás') foi aceita; teto de 122 atingido |
| hair/raspado | em uso (candidata ativa) | 3 | penteado raspado masculino: edição da base; camada de cabeça que substitui a cabeça do corpo; ids do ledger usam o prefixo 'hat_buzz' (nome de trabalho) |

Hashes SHA-256 dos arquivos, IDs de job e custo por pedido: `godot/art_pixellab/MANIFESTO.json` e `godot/design/pixellab_ledger.json`. Nenhuma URL efêmera, token ou credencial é gravada.

## Lições comprovadas

- O custo observado por chamada é pago por direção: animação por template = 1 geração/direção/quadros 8; `pixminimax` = 1 por direção; personagem 4 direções = 1; `create-character-v3` sem esqueleto 32 px = 2.
- Esqueletos de quadrúpede existem só para urso, gato, cão, cavalo e leão; aves usam `create-character-v3` + animação por texto.
- `GET /characters/{id}/zip` entrega as rotações; o host de armazenamento (backblaze) é bloqueado pelo proxy do ambiente.
- `/map-objects` com `init_image` forte apenas copia a arte aprovada; com força baixa produz ruído; degradação de construção por texto não preserva o footprint — melhor usar `/objects/{id}/states` ou manter a arte aprovada com tintura/estado em motor.
- **Receita que funcionou (raposa, vaca):** `create-character-v3` sem esqueleto produz a arte-base profissional (8 direções); depois `create-character-with-4-directions` com o esqueleto mais próximo (gato/cavalo) e as vistas leste/sul da base como `directions` dá marcha/corrida/parada coerentes. Gerar direto pelo esqueleto com paleta forçada produziu 'cão acinzentado'.
- Tamanhos pequenos (32 px) pioram a pose: gerar em 48–64 px e reduzir no pós-processo (`tools/pixellab_post.py`: redução por caixa + ajuste à paleta própria + troca de azuis fora do modelo).
- Vista frontal/dorsal de quadrúpedes por template é frágil (raposa sentada, vaca com cabeça duplicada): usar `pixminimax` por texto e validar visualmente antes de gastar.

## Lote 2 (M08, autorizado até 80 gerações; tetos, não obrigação)

Gasto do lote 2: **69 de 80**. Lote de 400 fechado; reserva de 300 intocada; saldo real **1748**.

| Categoria | Gasto | Teto |
|---|---|---|
| buildings | 16 | 16 |
| tool_animations | 24 | 24 |
| terrain_flora | 29 | 40 |

| Pedido | Custo | Status | Observação |
|---|---|---|---|
| tool_masc_enxada_v1_east | 1 | settled | masc enxada ['east'] (v3 texto, 8 quadros) | cobrança conciliada depois (saldo atualiza com atraso) |
| tool_masc_enxada_v1_south-north | 2 | settled | masc enxada ['south', 'north'] (v3 texto, 8 quadros) |
| tool_masc_machado_v1_east | 1 | settled | masc machado ['east'] (v3 texto, 8 quadros) |
| tool_masc_foice_v1_east | 1 | settled | masc foice ['east'] (v3 texto, 8 quadros) |
| tool_masc_regador_v1_east | 1 | settled | masc regador ['east'] (v3 texto, 8 quadros) |
| tool_masc_machado_v1_south-north | 2 | settled | masc machado ['south', 'north'] (v3 texto, 8 quadros) |
| tool_masc_foice_v1_south-north | 2 | settled | masc foice ['south', 'north'] (v3 texto, 8 quadros) |
| tool_masc_regador_v1_south-north | 2 | settled | masc regador ['south', 'north'] (v3 texto, 8 quadros) |
| tool_fem_enxada_v1_east-south-north | 3 | settled | fem enxada ['east', 'south', 'north'] (v3 texto, 8 quadros) |
| tool_fem_machado_v1_east-south-north | 3 | settled | fem machado ['east', 'south', 'north'] (v3 texto, 8 quadros) |
| tool_fem_foice_v1_east-south-north | 3 | settled | fem foice ['east', 'south', 'north'] (v3 texto, 8 quadros) |
| tool_fem_regador_v1_east-south-north | 3 | settled | fem regador ['east', 'south', 'north'] (v3 texto, 8 quadros) |
| paisagem_grama_caminho | 1 | settled | tileset lush green meadow grass with tiny clover and a few small wildflowers, muted natural greens, top-down / |
| paisagem_grama_caminho16 | 1 | settled | tileset lush green meadow grass with tiny clover and a few small wildflowers, muted natural olive greens, top- |
| paisagem_grama_rio16 | 1 | settled | tileset lush green meadow grass with tiny clover and a few small wildflowers, muted natural olive greens, top- |
| paisagem_neve_caminho16 | 1 | settled | tileset fresh white snow covered meadow with tiny blue shadows and a few dry grass tips, top-down / packed pal |
| paisagem_arbusto | 1 | settled | sprite round leafy green shrub bush, natural olive greens, small le |
| paisagem_flores_amarelas_422_tamanho | 0 | failed | sprite small patch of yellow wildflowers and green stems in grass |
| paisagem_pedra_a_422_tamanho | 0 | failed | sprite gray mossy field rock with moss on top |
| paisagem_carvalho | 1 | settled | sprite broadleaf oak tree with a full rounded canopy of layered gre |
| paisagem_flores_amarelas | 1 | settled | sprite small patch of yellow wildflowers with green stems in grass, |
| paisagem_pedra_a | 1 | settled | sprite gray mossy field rock with moss on top, seen from above |
| paisagem_arbusto2 | 1 | settled | sprite dense green garden bush made of many small leaf clumps in la |
| paisagem_pedra2 | 1 | settled | sprite gray granite boulder, weathered natural stone with a little  |
| paisagem_flores2 | 1 | settled | sprite wildflowers growing from grass tufts: thin green stems with  |
| paisagem_betula | 1 | settled | sprite slender birch tree with white bark with dark marks and a lig |
| paisagem_pinheiro | 1 | settled | sprite tall spruce pine tree with dark green layered drooping branc |
| paisagem_tufo | 1 | settled | sprite tuft of tall wild grass blades, several slender green blades |
| paisagem_junco | 1 | settled | sprite cattail reeds with brown cattail heads and slender green sta |
| paisagem_toco | 1 | settled | sprite old cut tree stump with visible rings and moss on the bark |
| paisagem_samambaia | 1 | settled | sprite fern plant with arching green fronds, no soil |
| constr_galinheiro_ruina_a | 1 | settled | galinheiro ruina (pixen) |
| constr_galinheiro_reparado_a | 1 | settled | galinheiro reparado (pixen) |
| constr_deposito_parcial_a | 1 | settled | deposito parcial (pixen) |
| constr_deposito_reparado_a | 1 | settled | deposito reparado (pixen) |
| constr_casa_habitavel_a | 1 | settled | casa habitavel (pixen) |
| constr_casa_melhorada_a | 1 | settled | casa melhorada (pixen) |
| constr_celeiro_interditado_a | 1 | settled | celeiro interditado (pixen) |
| constr_celeiro_reformado_a | 1 | settled | celeiro reformado (pixen) |
| paisagem_grama_pasto16 | 1 | settled | tileset lush green meadow grass with tiny clover and a few small wildflowers, muted natural olive greens, top- |
| paisagem_pasto16b | 1 | settled | tileset lush green meadow grass with tiny clover, muted natural olive greens, soft top-down / slightly taller  |
| construcoes_porteira_a | 1 | settled | porteira da horta (cerca/portão) |
| interior_baia | 0 | failed | interior baia |
| interior_bancada | 0 | failed | interior bancada |
| interior_poleiro | 0 | failed | interior poleiro |
| interior_prateleira | 0 | failed | interior prateleira |
| interior_barris_sacas | 0 | failed | interior barris_sacas |
| interior_carroca_feno | 0 | failed | interior carroca_feno |
| interior_banco_balde | 0 | failed | interior banco_balde |
| interior_baia_b | 0 | failed | interior baia |
| interior_bancada_b | 0 | failed | interior bancada |
| interior_poleiro_b | 0 | failed | interior poleiro |
| interior_prateleira_b | 0 | failed | interior prateleira |
| interior_barris_sacas_b | 0 | failed | interior barris_sacas |
| interior_carroca_feno_b | 0 | failed | interior carroca_feno |
| interior_banco_balde_b | 0 | failed | interior banco_balde |
| interior_baia_c | 1 | settled | interior baia |
| interior_bancada_c | 1 | settled | interior bancada |
| interior_poleiro_c | 1 | settled | interior poleiro |
| interior_prateleira_c | 1 | settled | interior prateleira |
| interior_barris_sacas_c | 1 | settled | interior barris_sacas |
| interior_carroca_feno_c | 1 | settled | interior carroca_feno |
| interior_banco_balde_c | 1 | settled | interior banco_balde |
| paisagem_flora_girassol_v1 | 1 | settled | flora M14 girassol |
| paisagem_flora_tulipa_v1 | 1 | settled | flora M14 tulipa |
| paisagem_flora_margarida_v1 | 1 | settled | flora M14 margarida |
| paisagem_flora_papoula_v1 | 1 | settled | flora M14 papoula |
| paisagem_flora_lavanda_v1 | 1 | settled | flora M14 lavanda |
| paisagem_flora_aster_v1 | 1 | settled | flora M14 aster |
| paisagem_flora_abobora_v1 | 1 | settled | flora M14 abobora |
| paisagem_flora_cogumelos_v1 | 1 | settled | flora M14 cogumelos |
| paisagem_flora_campanula_v1 | 1 | settled | flora M14 campanula |
| paisagem_flora_folhas_v1 | 1 | settled | flora M14 folhas |

Técnicas validadas no lote 2: animação v3 por texto (ferramentas, 1 geração/direção a 48 px, 9 quadros); `create-tileset` standard 16 px (1 geração; terreno Wang composto offline); `create-image-pixen` sem fundo para vegetação (1 geração; árvores muito boas, arbustos/pedras exigem prompt e vista 'low top-down' com contorno preto, flores vêm com base de terra e são recortadas); `edit-image-pixen` do exterior original preserva forma e pegada com prompt detalhado (1 geração por estado, 8 estados).
Falhas: 2 pedidos recusados por validação (lado menor que 32 exige quadrado; custo 0); tileset de neve gerado ficou liso e foi substituído por gradação de inverno sobre a composição (1 geração sem uso final); 1ª tentativa de flores/arbusto/pedra rejeitada por estilo (3 gerações).

## Fase M09 (lot3, autorizada em 2026-12-02: até 78 novas; teto combinado com as sobras do lote 2 = 107)

Gasto da fase M09: **61 de 78**. Resumo por fase: piloto 122/122, lote 2 69/80, M09 61/78; total geral 252; saldo real 1748; reserva de 300 intocada; lote de 400 fechado.

| Categoria | Gasto | Teto |
|---|---|---|
| fauna | 29 | 40 |
| characters | 19 | 24 |
| actions | 13 | 14 |

| Pedido | Custo | Status | Observação |
|---|---|---|---|
| acao_masc_dormir_v1_east | 1 | settled | masc dormir ['east'] (v3 texto, 8 quadros) |
| acao_masc_pescar_v1_east | 1 | settled | masc pescar ['east'] (v3 texto, 8 quadros) |
| acao_masc_pescar_v1_south-north | 2 | settled | masc pescar ['south', 'north'] (v3 texto, 8 quadros) |
| acao_fem_pescar_v1_east-south-north | 3 | settled | fem pescar ['east', 'south', 'north'] (v3 texto, 8 quadros) |
| fauna_rabbit_char_s901 | 2 | settled | rabbit personagem v3 32px |
| fauna_rabbit_hop_east | 1 | settled | rabbit hop ['east'] v3 texto |
| fauna_rabbit_char_s902 | 2 | settled | rabbit personagem v3 32px |
| fauna_rabbit_hop_east_4352f2 | 1 | settled | rabbit hop ['east'] v3 texto |
| fauna_squirrel_char_s902 | 2 | settled | squirrel personagem v3 32px |
| fauna_cardinal_char_s902 | 2 | settled | cardinal personagem v3 32px |
| fauna_rooster_char_s902 | 2 | settled | rooster personagem v3 32px |
| fauna_rooster_char_s903 | 2 | settled | rooster personagem v3 32px |
| fauna_squirrel_bound_east_c61739 | 1 | settled | squirrel bound ['east'] v3 texto |
| fauna_cardinal_hop_west_e7121b | 1 | settled | cardinal hop ['west'] v3 texto |
| fauna_rooster_walk_west_69bd8a | 1 | settled | rooster walk ['west'] v3 texto |
| morador_helena_char_s3101 | 2 | settled | helena corpo proprio v3 mannequin 48px |
| morador_tobias_char_s3102 | 2 | settled | tobias corpo proprio v3 mannequin 48px |
| morador_clara_char_s3103 | 2 | settled | clara corpo proprio v3 mannequin 48px |
| morador_helena_walk_east_south_north_3e15b7 | 3 | settled | helena andar ['east', 'south', 'north'] |
| morador_tobias_walk_east_south_north_00d633 | 3 | settled | tobias andar ['east', 'south', 'north'] |
| morador_clara_walk_east_south_north_dccb62 | 3 | settled | clara andar ['east', 'south', 'north'] |
| fauna_rabbit_char16_s911 | 0 | failed | rabbit personagem v3 32px |
| fauna_rabbit_char32_s912 | 2 | settled | rabbit personagem v3 32px |
| fauna_hen_peck_east_aa0510 | 1 | settled | hen peck ['east'] v3 texto |
| fauna_rabbit_eat_east_4352f2 | 1 | settled | rabbit eat ['east'] v3 texto |
| fauna_squirrel_eat_east_c61739 | 1 | settled | squirrel eat ['east'] v3 texto |
| fauna_cardinal_peck_west_e7121b | 1 | settled | cardinal peck ['west'] v3 texto |
| fauna_rooster_peck_west_69bd8a | 1 | settled | rooster peck ['west'] v3 texto |
| fauna_hen_rest_east_aa0510 | 1 | settled | hen rest ['east'] v3 texto |
| fauna_rabbit_rest_east_4352f2 | 1 | settled | rabbit rest ['east'] v3 texto |
| fauna_chick_char32_s904 | 2 | settled | chick personagem v3 32px |
| fauna_chick_walk_east_c518f2 | 1 | settled | chick walk ['east'] v3 texto |
| acao_masc_nadar_v2_east | 1 | settled | masc nadar ['east'] (v3 texto, 8 quadros) |
| acao_fem_nadar_v2_east | 1 | settled | fem nadar ['east'] (v3 texto, 8 quadros) |
| acao_masc_nadar_v2_south-north | 2 | settled | masc nadar ['south', 'north'] (v3 texto, 8 quadros) |
| acao_fem_nadar_v2_south-north | 2 | settled | fem nadar ['south', 'north'] (v3 texto, 8 quadros) |
| morador_tobias_trabalhar_east_00d633 | 1 | settled | tobias trabalhar ['east'] v3 texto |
| morador_helena_atender_south_3e15b7 | 1 | settled | helena atender ['south'] v3 texto |
| morador_clara_examinar_east_dccb62 | 1 | settled | clara examinar ['east'] v3 texto |
| morador_clara_examinar_east_dccb62_b | 1 | settled | clara examinar ['east'] v3 texto |
