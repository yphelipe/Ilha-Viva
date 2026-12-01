# Substituição de arte por PixelLab — estado (M06)

Diretriz do usuário (2026-12-01): o jogo final terá **100% de arte PixelLab**, com identidade unificada. A arte antiga fica **apenas como fallback temporário**. Uma arte só é promovida quando passa no portão: bem desenhada, anatomia convincente, silhueta/paleta coerentes, boa animação, escala/pivô/colisão/oclusão/sombra de contato integrados e **não pior que a antiga**. Promoção por espécie em `godot/art_pixellab/promoted.json`; `--art=approved` força a arte antiga (comparativos e regressão).

Créditos: ver `RELATORIO_PIXELLAB_M06.md` (saldo real, teto por frente, reserva mínima de 250 — configurada 300). Lote 1 só abre com aprovação visual explícita do usuário.

## P0 — personagens e animais
| Item | Estado | Observação |
|---|---|---|
| Protagonista | **PixelLab (promovido)** | caminhada e corrida 4 direções × 8 quadros; parada = 1º quadro. Ações de ferramenta (regar, machado, foice, enxada, nado) ainda **temporárias** (arte antiga) |
| Raposa | **PixelLab (promovida)** | ruiva; caminhada/corrida/parada leste (oeste espelhado), frente por texto; norte usa o perfil; deitar/alerta/bote/comer ainda **temporários** (reaproveitam a parada) |
| Vaca | **PixelLab (promovida)** | caminhada leste/oeste; parada = quadro inicial; pastar/ruminar/dormir **temporários** |
| Galinha | candidata, **não promovida** | marcha com deslizamento 2,18 px > 2,00 px; refazer com o pipeline da raposa quando houver lote |
| Galo, coelho, esquilo, cardeal | **arte antiga (temporária)** | aguardam lote 1 |

## P1 — construções e interiores
Todas **temporárias** (arte antiga). Piloto de galinheiro com `/map-objects`: rejeitado (cópia da arte antiga ou área ocupada não preservada). Caminho a testar no lote: `create-1-direction-object` + `/objects/{id}/states` (degradado/reformado com mesmo contorno), custo de 10–25 gerações por objeto — **requer aprovação**.

## P2 — móveis e objetos
Cama, ninho e cocho gerados (1 geração cada) e bons como arte-base, **ainda não integrados** (tamanho de cena, pivô, área de interação pendentes). Em uso: arte antiga.

## P3/P4 — terreno, vegetação, água, árvores, flores, caminhos, restante
Todos **temporários** (arte antiga). Nada gerado ainda.

## Como reproduzir
`python tools/animal_sets.py` (conjuntos de animais + `hero_pixellab.json`), `python tools/pixellab_report.py` (manifesto e relatório), testes: `gait_tests.gd` (marcha), `campaign_tests.gd`, `--smoke`, `--smoke --campaign`.
