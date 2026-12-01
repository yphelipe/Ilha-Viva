# Referência única de escala — M06

Fonte de dados: `godot/design/escala_referencia_m06.json`. Prancha: `qa/m06/evidencias/prancha_escala_atual.png` (arte existente, antes de gastar créditos) e `prancha_escala_apos_correcao.png` (com as candidatas corrigidas). Gerador: `python tools/escala_prancha.py`.

## Régua
- Câmera 1,35x; 1 px de mundo = 1 unidade; **1 m = 20,6 px** (protagonista de 36 px = 1,75 m).
- Perspectiva top-down oblíqua (câmera ~35°, construções em projeção 2:1, luz alto-esquerda). Toda arte nova deve nascer nessa vista (`low top-down`) e ser conferida na cena.

## Medidas da arte existente (prancha)
| Item | Tamanho (px) | Equivalente |
|---|---|---|
| Protagonista antigo | 18 × 36 | 1,75 m |
| Vaca antiga | 44 × 29 | 2,1 m de comprimento |
| Raposa antiga | 30 × 15 | exagero de legibilidade ~1,3x |
| Galinha / galo / coelho / esquilo / cardeal | 12×13 / 14×15 / 12×10 / 17×12 / 10×7 | exagero 1,3–1,6x |
| Móveis internos (cama, mesa, baú) | 32×18 / 23×15 / 15×12 | **abaixo da régua** (cama real ≈ 41×20) |
| Galinheiro / depósito | 84×76 / 95×83 | |
| Casa | 210 × 204 | ~9,9 m |
| Árvores | copa 105×132 | |
| Cerca | 54×25 | |

## Diagnóstico e correção (sem regerar o que o tamanho resolve)
- **Raposa e vaca PixelLab:** estavam maiores que a arte antiga (raposa 32×23 contra 30×15; vaca 43×31). Corrigido só por tamanho de renderização: alvo `[comprimento, altura]` em `alvos_px` e fator derivado em `tools/pixellab_post.py` (`target_len`/`target_h`). Resultado: raposa 25×18, vaca 44×30. Pivôs por direção recalculados (as vistas têm tamanhos de quadro diferentes).
- **Protagonista v1:** 11–14 px de largura contra 18 do antigo — o problema era proporção, não tamanho. **Regerado** (2 variantes) com proporções largas pela API (`head_size 1.25`, `shoulder_width 1.45`, `hip_width 1.3`); a escolhida mede 16×37 de frente (razão largura/altura 0,43, a do antigo é 0,5).
- **Galinha PixelLab:** 21×27 contra 12×13 do antigo: **não promovida**; corrigir por tamanho de renderização quando o lote 1 for liberado.
- **Cama PixelLab:** 52×42 nativa contra 40×22 alvo: reduzir por renderização, já que o desenho é bom.
- **Mobiliário interno antigo** está abaixo da régua: decidir com o usuário se os cômodos crescem ou a mobília nova segue a régua e o cômodo é redesenhado.

## Regra
Corrigir escala por tamanho de renderização, pivô e posição. Regenerar apenas quando proporção, anatomia ou perspectiva estiverem erradas. Aprovação visual definitiva é do usuário.
