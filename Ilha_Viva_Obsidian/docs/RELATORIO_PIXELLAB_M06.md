# Relatório de consumo PixelLab — M06 (piloto)

Saldo real consultado em `GET /v2/balance`: **1960** gerações restantes de 2000 (ciclo Tier 1).
Gasto do piloto: **40** de 100 gerações (teto por categoria: fauna 75 / construções 15 / móveis 10). Lote 1 **não iniciado**: exige aprovação visual explícita do usuário (`pilot_approved: false`).

| Categoria | Gasto | Teto piloto |
|---|---|---|
| fauna | 34 | 75 |
| buildings | 3 | 15 |
| furniture_objects | 3 | 10 |

Pedidos que falharam por validação (custo 0, sem cobrança): fox_char_v1, fox_char_v2, fox_char_v3, fox_walk8_v1, fox_walk8_v2, cow_idle_v1.

## Ativos, decisão e custo

| Ativo | Decisão | Custo (gerações) | Observação |
|---|---|---|---|
| fox/char_v5 | candidata | 1 | personagem base 4 direções (quadrúpede/gato) |
| fox/walk8 | candidata | 4 | marcha 8 quadros E/W/N; sul rejeitado (animal sentado) |
| fox/run8 | candidata | 4 | corrida 8 quadros E/W/N |
| fox/idle | candidata | 4 | idle 4 direções |
| fox/walk_south_pm | candidata | 1 | marcha frontal por texto (pixminimax); passos sutis |
| cow/char_v2 | candidata | 1 | personagem base |
| cow/walk8 | candidata | 3 | marcha E/W/N; sul rejeitado (cabeça duplicada) |
| cow/rest_idle | candidata | 3 | idle em pé E/W/N |
| cow/eating | rejeitada | 2 | pose incorreta |
| cow/sleep_cycle | rejeitada | 2 | não lê como vaca deitada |
| hen/char_v1 | candidata | 2 | galinha 8 direções sem esqueleto (create-character-v3 custom) |
| hen/walk_pm | candidata | 2 | marcha E/W; deslizamento 2.18 px > 2.00 (waiver declarado no teste) |
| hen/walk_pm2 | rejeitada | 2 | 2ª tentativa: ciclo mais regular visualmente, mas deslizamento 3.2 px |
| coop/repaired_v1 | rejeitada | 1 | init_image forte: cópia da arte aprovada (sem ganho) |
| coop/repaired_v2 | rejeitada | 1 | ruído de pixels; sem ganho sobre a arte aprovada |
| coop/degraded_v1 | rejeitada | 1 | não preserva footprint; telhado desaparece |
| furniture/bed | candidata | 1 | cama rústica; pivô/área de interação a definir na integração |
| furniture/nest | candidata | 1 | ninho com ovos |
| furniture/trough | candidata | 1 | cocho |

Hashes SHA-256 dos arquivos, IDs de job e custo por pedido: `godot/art_pixellab/MANIFESTO.json` e `godot/design/pixellab_ledger.json`. Nenhuma URL efêmera, token ou credencial é gravada.

## Lições comprovadas

- O custo observado por chamada é pago por direção: animação por template = 1 geração/direção/quadros 8; `pixminimax` = 1 por direção; personagem 4 direções = 1; `create-character-v3` sem esqueleto 32 px = 2.
- Esqueletos de quadrúpede existem só para urso, gato, cão, cavalo e leão; aves usam `create-character-v3` + animação por texto.
- `GET /characters/{id}/zip` entrega as rotações; o host de armazenamento (backblaze) é bloqueado pelo proxy do ambiente.
- `/map-objects` com `init_image` forte apenas copia a arte aprovada; com força baixa produz ruído; degradação de construção por texto não preserva o footprint — melhor usar `/objects/{id}/states` ou manter a arte aprovada com tintura/estado em motor.
- Vista frontal/dorsal de quadrúpedes por template é frágil (raposa sentada, vaca com cabeça duplicada): usar `pixminimax` por texto e validar visualmente antes de gastar.
