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

## Fatos da API (OpenAPI oficial vivo, GET gratuito, 09/12/2026; custos do ledger)
- `/create-character-v3` referência: custo `ceil(w·h·8/65536)` = **1** a 32×32; do zero: 1 (pixen) + 1 = **2** (observado 2,0 em 4 chamadas). Referência deve ser SUL, ≤256 px.
- `/create-character-state`: edita um personagem existente; `override_frame_size` **proibido**. **Custo não documentado e nunca observado** → `nao_verificado` (exige `PL_CUSTO_NAO_VERIFICADO=1` numa chamada de calibração).
- `/characters/animations` (= `/animate-character`, mesmo schema): modos `template` (1 geração/direção; `template_animation_id` **não confirmável**: o OpenAPI só mostra `angry, attack, …, crouched-walking, ...` truncado e `walking-4-frames` como exemplo), `skeleton-v3` (2–4/direção, beta), `v3` (texto, 4–16 quadros, aceita `target_palette`), `pixminimax` (64×64, 8 quadros = 1/direção).
  **Caminhada verificada:** `template_action: "walking"` (enum oficial; 8 quadros; `mode` v3 ou pixminimax; `action_description` AUSENTE). É o corpo que `gen_anim.py` usa. `template_animation_id: "walking"` fica **barrado** até confirmação em chamada autorizada (`templates_confirmados`).
  `outline`/`shading` só valem no modo template (no v3 o contorno é o do personagem; por isso a paleta e a verificação de saída são a barreira).
- Custo real da caminhada: **1,0 por direção** (v3 texto, 8 quadros, canvas 40×40; 1,05 com `enhance_prompt`), observado em 34 chamadas — a estimativa antiga (2,0) estava errada para cima. Tabela com fonte (`ledger`/`doc`/`nao_verificado`) em `pl_metodo.CUSTOS`; `python tools/pl_metodo.py custos|plano`.
- `/create-image-bitforge`: `style_image`, `init_image`, `color_image`, `oblique_projection`; máx. 200×200. **Custo nunca observado** (`nao_verificado`).
- Custos reais continuam medidos por delta de saldo (ledger); nunca chamadas pagas em paralelo.

## Procedimento obrigatório (nesta ordem)
1. **Referência própria APROVADA**: `tools/ativos_referencia.json` nega por padrão; hoje só a **protagonista** (`fazendeira_b`) é referência. **Reprovados** (galinheiro_c1/c2/c3/d, Teo, retrato do Teo, `art_rejeitados/`, culturas, casa_d, ícone) **nunca** servem de `style_image`/`init_image`/`color_image`/paleta; Stardew também não (`PASTAS_PROIBIDAS`). Toda imagem do corpo precisa de origem declarada e conferida por **sha256**.
2. **Dry-run** (padrão): `python tools/gen_*.py …` imprime o corpo validado e o custo com fonte. Qualquer erro de `validar()` = nada é pago.
3. **Autorização**: Yan aceita lote e teto no ledger (`aceite_yan`). Só então `PL_GO=1`, **uma chamada por vez**.
4. **Publicação tudo-ou-nada** (`tools/pl_fluxo.py`): quadros em `.pl_tmp/staging` → verificador por quadro (contorno, **altura útil** — inclusive caminhada —, pé, canvas, cores, paleta) com faixas **calibradas nos quadros aprovados da protagonista** → só então a pasta é criada. Reprovou: conjunto inteiro em `art_rejeitados/<destino>__<id>/`, pasta ativa intacta, **direções seguintes não são pagas**. Nunca sobrescreve (destino existente → `<destino>__<id>`). **Todo quadro** vai ao manifesto (`candidato`/`rejeitado`).
5. `tools/check_escala.py` e `check_personagens.py` nos quadros; **prancha lado a lado dentro do jogo** com a protagonista e com Stardew local; só então `aprovado_em_cena` + `comparacao_stardew`.
6. Falhou? Diagnosticar antes de repetir; **não repetir o mesmo método esperando resultado diferente**. Parar a família.

## Calibração medida (arte aprovada da protagonista, canvas 40×40 nas ações)
| Ação | Altura útil | Linha do pé | Paleta da ação (≤64 cores) | Fora da paleta (aprovados) → limite |
|---|---|---|---|---|
| walk | 27–29 → banda 25–31 | 32–33 → 30–35 | 62 cores | 0 % → 2 % |
| hoe | 24–29 → 22–31 | 33 → 31–35 | 64 (top de 112) | 1,9 % → 3,9 % |
| water | 27–30 → 25–32 | 33–35 → 31–37 | 64 (top de 117) | 4,3 % → 6,3 % |
| harvest | 25–29 → 23–31 | 33 → 31–35 | 64 (top de 144) | 3,9 % → 5,9 % |
A paleta da **parada** (37 cores) não serve para ações com ferramenta (11–35 % dos pixels fora): por isso `target_palette_acao()`. O teste `test_fluxo_api.py` prova que os quadros aprovados passam no próprio verificador (sem falso positivo). Tolerância de paleta de saída real (bitforge/`PALETA_GUIA`: 32 de distância, 15 %) **não calibrada** até a 1ª chamada autorizada.

## Estado do plano para a próxima autorização
| Passo | Comando (dry-run) | Estimativa | Situação |
|---|---|---|---|
| 1 Teo por estado da protagonista | `gen_char.py state teo_c fazendeira_b "<edição>" teo_c` | 2,0 (**custo não verificado**) | liberado após autorização + `PL_CUSTO_NAO_VERIFICADO=1` na 1ª chamada |
| 2 Teo do zero 32×32 (reserva) | `gen_char.py scratch teo_d "<descrição>" 11` | 2,0 (ledger) | liberado após autorização |
| 3 Caminhada Teo | `gen_anim.py teo_c walk south north east west` | 4 × 1,1 = 4,4 (ledger) | liberado; para na 1ª direção reprovada |
| 4 Galinheiro | `gen_sprite.py galinheiro_e …` | ≤3 × 1,0 (**não verificado**) | **BLOQUEADO**: não há construção/paleta aprovada (`paletas.construcao` vazia; medido: 33–62 % dos pixels de casa/árvore/caixa ficam fora da paleta de 37 cores da protagonista). Desbloqueio = decisão do Yan (aprovar um ativo de referência da família ou uma paleta autoral) |
Total do que está liberável: **≈6,4 créditos** (Teo + caminhada); galinheiro depende da decisão acima (+≈3). Lote B tem 1,0; exige lote C autorizado; reserva 300 intacta; saldo 1243,4. Nenhum crédito foi gasto nesta correção.

## Auditoria do Jarbas (MM06) — falhas eliminatórias corrigidas (commit desta rodada)
| Falha apontada | Causa | Correção | Prova |
|---|---|---|---|
| `gen_anim.py` gravava quadros reprovados na pasta ativa; registro com indentação errada (só o último quadro, e só se reprovado) | escrita direta antes de verificar; `register` dentro do `if falhas` | staging + publicação tudo-ou-nada + `register_many` de TODOS os quadros | `test_fluxo_api.py` §1–5 |
| altura ignorada nas animações | `if "altura" not in x` | faixa calibrada por ação, sem exceção para `walk`; teste de falso positivo na arte aprovada | §2, §6, auto-consistência |
| `gen_sprite.py` linha 34: `if False` desligava a paleta | verificação nunca rodava | paleta real (`PALETA_GUIA`) com fonte aprovada da família; sem fonte = bloqueado | §7 |
| ativos reprovados como referência (`galinheiro_c3` na paleta e no plano) | sem registro de aprovação | `ativos_referencia.json` (nega por padrão) + hash + `paleta_png/paleta_familia` recusam reprovados | §7 |
| `walking` não verificado; custos 2,0 vs real 1,0 | lista truncada; estimativa chutada | `template_action` (enum oficial), `template_animation_id` barrado, `CUSTOS` com fonte | §9 |
| gen_char também gravava no destino antes de verificar e movia a pasta ativa inteira para rejeitados | mesmo padrão | mesma publicação tudo-ou-nada | §8 |
