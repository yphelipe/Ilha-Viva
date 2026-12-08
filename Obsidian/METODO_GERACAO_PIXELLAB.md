# Método de geração PixelLab corrigido (MM06, 09/12/2026)
Status: **preparado, verificável, NENHUM crédito gasto nesta rodada.** Chamadas pagas continuam travadas (dry-run por padrão; `PL_GO=1` só após autorização do Yan).
Código: `tools/pl_metodo.py` (estilo único, validação, verificador), `tools/pl.py` (trava), `gen_char.py` / `gen_anim.py` / `gen_sprite.py`, `tools/test_metodo.py` (CI), `tools/pixellab_schema.json` (OpenAPI oficial, GET gratuito via `tools/pl_schema_sync.py`).

## Diagnóstico (causa raiz, comprovada)
| # | Falha do método anterior | Evidência | Correção |
|---|---|---|---|
| 1 | `gen_char.py` pedia "clean selective outline" no TEXTO e enviava `outline="single color black outline"` no PARÂMETRO (também o default da API). O parâmetro vence o texto. | Teo: 69–98 % dos pixels de borda pretos; protagonista 0 % (borda mínima (50,47,52)). | Constante única `OUTLINE="selective outline"` (enum exato); `validar()` barra qualquer divergência texto×parâmetro e o default da API. |
| 2 | Personagem do zero em canvas 48: a figura preenche o canvas. | Teo 46 px de altura útil vs protagonista 28. | Personagem só em 32×32 (modo do zero) ou por **referência/estado**, que herdam a escala do quadro. Verificador mede altura útil (alpha) e compara à protagonista (±3). |
| 3 | `outline`/`detail` são **ignorados** no modo referência (API). | OpenAPI `CreateCharacterV3Request.outline`. | Em modo referência o estilo vem do próprio quadro de referência (nossa arte aprovada), não de texto. |
| 4 | Sem paleta forçada: cada geração inventa cores. | Teo: 37 cores novas, tons fora da família. | `target_palette.colors` (estado/animação por texto) ou `color_image`+`force_colors` (template/bitforge), extraídos só de ativos **aprovados nossos**. |
| 5 | Galinheiro sem perspectiva travada (saiu isométrico). | `galinheiro_d` rejeitado, 1.0 crédito. | `isometric=false`, `oblique_projection=true`, `style_image` = galinheiro/casa aprovados, texto proibido de citar "isometric" (negar induz). |
| 6 | Sem verificação de saída antes de integrar; erro só visto a olho. | Teo aprovado por aparência. | `verificar_saida()`: contorno preto ≤35 %, altura útil, cores ≤64, paleta; reprovado vai para `art_rejeitados/` e não vira candidato. |

## Fatos da API (OpenAPI oficial, 09/12/2026)
- `/create-character-v3` referência: custo `ceil(w·h·8/65536)` = **1** a 32×32; do zero: 1 (pixen) + 1 = **2**. Referência deve ser SUL, ≤256 px; `direction_images` permite fornecer direções já aprovadas.
- `/create-character-state`: edita um personagem existente aplicando a mesma edição às 4/8 direções, agrupado por `group_id`; `use_color_palette_from_reference`, `target_palette`; `override_frame_size` **proibido** (muda escala).
- `/animate-character` (`/characters/animations`): `template` (esqueleto, 1 geração/direção; só `color_image`+`force_colors`), `skeleton-v3` (cores mais fiéis, 2–4 gerações/direção, beta), `v3` (texto, 4–16 quadros pares, aceita `target_palette`). Lista de templates truncada no OpenAPI: `walking` **não verificado** até a primeira chamada autorizada.
- `/create-image-bitforge`: `style_image`, `init_image`, `color_image` (paleta forçada), `oblique_projection`, `isometric`; máx. 200×200. Pixen só aceita texto.
- Custos reais continuam medidos por delta de saldo (ledger); nunca chamadas pagas em paralelo.

## Procedimento obrigatório (nesta ordem)
1. **Referência própria**: escolher ativos aprovados nossos (protagonista, galinheiro_c3, casa). Pixels de Stardew **nunca** vão ao gerador (`PASTAS_PROIBIDAS`); só comparação local em `qa_local_stardew/`.
2. **Dry-run** (padrão): `python tools/gen_*.py …` imprime o corpo validado e o custo estimado. Qualquer erro de `validar()` = nada é pago.
3. **Autorização**: Yan aceita lote e teto no ledger (`aceite_yan`). Só então `PL_GO=1`, **uma chamada por vez**.
4. **Verificação automática** pós-geração (altura/contorno/cores/paleta) + `tools/check_escala.py` e `check_personagens.py` nos quadros.
5. **Prancha lado a lado dentro do jogo** (`captura_escala.gd`) com a protagonista e comparação com Stardew local; só então `aprovado_em_cena` + `comparacao_stardew`.
6. Falhou? Diagnosticar antes de repetir; **não repetir o mesmo método esperando resultado diferente**. Parar a família.

## Plano verificável para a próxima autorização (todos os corpos já validados em dry-run por `tools/test_metodo.py`)
| Passo | Comando (dry-run) | Estimativa | Critério de parada/aceite |
|---|---|---|---|
| 1 Teo por estado da protagonista | `gen_char.py state teo_c fazendeira_b "<edição: idoso, cabelo grisalho, chapéu de palha…>" teo_c` | ~2 (medir) | verificador OK; altura 25–31; contorno <35 %; lado a lado; identidade ≠ protagonista. Falhou → passo 2 |
| 2 Teo do zero 32×32 (reserva) | `gen_char.py scratch teo_d "<descrição>" 11` | 2 | idem; não repetir seed/prompt do passo 1 |
| 3 Caminhada Teo | `ANIM_MODE=template gen_anim.py teo_c walk south east west north` (ou `skeleton-v3`) | 4–16 | régua `check_escala` (variação de altura ≤3, pés ≤2) |
| 4 Galinheiro | `STYLE_REF=godot/art/sprites/galinheiro_c3.png gen_sprite.py galinheiro_e 96 109 construcao galinheiro "…"` | 1 por tentativa | fachada frontal 3/4, não isométrico, lado a lado com a casa |
Total proposto: **≈10–12 créditos** (lote C a autorizar; lote B tem 1.0; reserva 300 intacta; saldo 1243.4).
