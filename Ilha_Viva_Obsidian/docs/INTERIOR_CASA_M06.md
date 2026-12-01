# Interior da casa — M06 rodada 3

Fonte de dados: `godot/design/interiores_m06.json` (metros) → `tools/interiores_sets.py` → `godot/data/interior_layout.json`. Capturas: `qa/m06/evidencias/interior/` e `interior_antes_depois.png`.

## Geometria real (a medida é do chão projetado, não do bbox do sprite)
Piso da casa = paralelogramo oblíquo: frente (porta) 95 px ≈ 4,6 m; parede oeste 128 px ≈ 6,2 m (régua 20,6 px/m derivada do avatar, usada só como referência visual). Posição de cada peça = footprint em metros convertido pelos eixos reais do piso. A porta ocupa 31,5 px na parede da frente (1,5 m).

## Mobília (PixelLab, escala uniforme 0,8; footprint em metros)
| Peça | Footprint | Observação |
|---|---|---|
| Cama | 2,0 × 0,95 | espelhada: o eixo longo fica paralelo à parede oeste; cabeceira ao norte |
| Baú | 0,8 × 0,55 | ao pé da cama |
| Mesa com cadeiras | 1,5 × 1,1 | centro-frente; corredores de ≥ 0,9 m ao redor |
| Fogão a lenha | 0,7 × 0,7 | parede oeste, à esquerda da porta |

Colisão por polígono do footprint (não por caixa), profundidade pela ponta mais próxima da câmera, sprites visíveis só com o jogador dentro (oclusão da fachada preservada).

## Validação automática (`--smoke --campaign`, colisores reais)
Peças dentro do piso; porta ≥ 20 px; busca em grade 4 px a partir da porta: **410 células alcançáveis**; cada peça com acesso a ≤ 10 px do footprint; ponto de acordar livre e alcançável; a ação **Dormir** leva o herói à cama (oculto: ainda não há sprite deitado) e o devolve ao ponto livre ao lado dela — sem clipping. Saída: `M06_INTERIOR {...}`.

## Limites honestos
- Piso e meias-paredes dos interiores continuam arte antiga (temporários); galinheiro, depósito e celeiro mantêm a mobília antiga.
- Não há sprite de personagem deitado; a cama não é "ocupada" visualmente.
- A régua 20,6 px/m não é conversão física uniforme em projeção oblíqua; footprints foram escolhidos por legibilidade e circulação.
