# Relatório de consumo PixelLab — M06 (piloto)

> Atualizado automaticamente por `tools/pixellab_report.py` (saldo real + ledger).

Saldo real consultado em `GET /v2/balance`: **1878** gerações restantes de 2000 (ciclo Tier 1).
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

Pedidos que falharam por validação (custo 0, sem cobrança): fox_char_v1, fox_char_v2, fox_char_v3, fox_walk8_v1, fox_walk8_v2, cow_idle_v1, anim_masc_sleep, anim_fem_sleep.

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
