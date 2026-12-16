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


## MM07 — o que a execução paga comprovou (lote C, 12,0/12,0; 09/12/2026)
| # | Fato comprovado | Evidência | Consequência no método |
|---|---|---|---|
| 1 | **`create-character-v3` do zero NÃO obedece `outline`** ("soft guidance — the model may not follow exactly") e **não aceita `target_palette`** (schema oficial: `Additional properties are not allowed`). Teo C (32×32, 2,0): contorno **100 % preto** e altura **31 px** (banda 26–30). | `C_char_teo_c` (art_rejeitados), `tools/pixellab_schema.json` | Do zero deixa de ser via para personagem da família. Não repetir (3 de 3 tentativas do Teo vieram pretas). Tingir o contorno por script deixa de ser contorno-preto mas **não corrige a escala**: não é aprovação. |
| 2 | **`create-character-state` custou 10,0, não 2,0** (estimativa "não verificado"). O estado regenera a linhagem da base. A trava confiou na estimativa e a API cobrou depois: **teto de categoria (Teo 7) estourado em 5**; teto do lote (12) respeitado e galinheiro ficou sem saldo. | `C_char_teo_d`, ledger lote C | `CUSTOS["estado_personagem"] = 10.0 (ledger)`. Regra nova: **custo `nao_verificado` nunca entra numa trava como se fosse real**; para chamada nova de custo desconhecido, a calibração é uma única chamada barata e o teto de categoria precisa comportar o pior caso (aqui 5× a estimativa). |
| 3 | A API recusa (422) `target_palette.colors` **junto com** `use_color_palette_from_reference` no `state`. Sem cobrança (`failed`, 0,0). | ledger `C_char_teo_d` (1ª tentativa) | `validar()` barra a combinação; teste em `tools/test_metodo.py`. |
| 4 | O zip do `state` traz a **linhagem inteira da base** (giros + 28 animações da protagonista) além do estado novo (`<state_name>_rotations_<dir>.png`). Publicar tudo reprovava um personagem bom e, se passasse, publicaria a protagonista como Teo. | zip de `C_char_teo_d`: 8 giros do estado + 233 arquivos da base | `pl_fluxo.so_estado()` filtra o estado novo (exige os 8 giros); `republicar_estado()` republica sem pagar. Teste com API simulada. |
| 5 | Estado com paleta forçada da protagonista herda **escala (28 px), contorno tingido e paleta** por construção: Teo D passou no verificador sem falhas nos 8 giros. Custo: a cor do gorro virou azul (a paleta da protagonista não tem o verde-azulado pedido). | `art_candidatos/teo_d/`, `Obsidian/evidencias/mm07/teo_d_vs_protagonista.png` | Via oficial para novos personagens da família: `state` a partir da protagonista (10,0). Cor fora da paleta = decisão de paleta, não de prompt. |
| 6 | **Animação do Teo não foi gerada**: o lote C acabou em 12,0/12,0 e a regra do Yan é "validar o parado antes". Teo D é **candidato**, não aprovado. | ledger | Caminhada (3 direções × 1,0 observado) exige **nova autorização**. |

**Teto de categoria é "melhor esforço" para custo não observado.** O que protege de verdade o orçamento é (a) usar só custos observados nas travas, (b) a reserva de 300 e o teto do lote, (c) pedir ao Yan a confirmação do pior caso quando o custo é desconhecido. Isso não foi feito aqui: o pior caso era 10,0 e eu levei 2,0 ao aceite. **Erro meu, registrado.**

### Paleta autoral de arquitetura (proposta, aguardando o Yan)
`tools/paleta_arquitetura.py` gera `tools/paletas/arquitetura_autoral_v1.png` (31 cores) e `Obsidian/paleta_arquitetura_proposta.json`. Rampas: madeira, telhado terracota, pedra, palha, reboco (sombra fria/ameixa → luz quente), contorno `#322f34`/`#2c2327` (nunca preto) e 7 acentos herdados da protagonista (vidro, porta azul, musgo). Verificação automática: luminância monótona por rampa, saturação ≤ 0,70, harmonia com a protagonista (distância média madeira 21,6 / telhado 20,7), nenhuma cor idêntica às cores **dominantes** das construções Stardew locais (menor distância 3,3; proximidade de família é esperada). Status `proposta`: `paletas.construcao` segue vazia e `gen_sprite` **não paga** até `python tools/paleta_arquitetura.py --validar-yan "<nome>"` (confere o sha256 do PNG).

### Candidato fora do jogo (MM07)
Personagem novo mora em `art_candidatos/<id>/` (fora de `godot/art`, logo fora do APK) até ter 8 giros **e** caminhada; `pl_fluxo.promover(<id>)` move para `godot/art/characters/<id>`, reescreve o manifesto e roda `check_art`/`check_escala`/`check_personagens`, desfazendo tudo se algum falhar. Causa: `check_personagens` exige idle+caminhada para todo personagem em `godot/art` e a CI barrou o Teo D parado. Também no MM07: a CI pegou o registro sem job/ledger dos quadros de Teo C/D (`publicar()` leu uma entrada única do ledger como mapa por arquivo); corrigido e coberto por teste com mutação comprovada.

## MM07-B (Jarbas) | Proteção de orçamento, candidato de engenharia
Lote C encerrou com 12/12 e categoria Teo excedida por cobrança desconhecida. Não tratar estimativa como limite da API. `pl.paid` passa a serializar chamadas com lock, gravar ledger atomicamente, recusar lote encerrado/categoria sem teto e job pendente, reservar o maior entre estimativa nominal e custo observado, e exigir calibração única explicitamente autorizada para custo desconhecido. Exemplo de registro **somente após aceite real do Yan**, dentro do lote: `"calibracoes": {"bitforge": {"autorizada": true, "categoria": "galinheiro", "reserva_maxima": 10.0}}`. A reserva máxima é exposição autorizada, NÃO garantia do preço remoto. Se a API cobrar mais, registrar débito real e bloquear todos os lotes até revisão; não descartar resposta útil nem mascarar a cobrança. Timeout conserva a reserva até reconciliação. Lock remanescente após crash requer investigação do job; nunca removê-lo para contornar a trava. Nenhuma autorização financeira foi criada pelo Jarbas. Testes simulados adicionados ao test_fluxo_api; CI pendente. Sem uso real da API.


## MM08 / MM08-B | o que a execução paga comprovou (lote D, 09/12/2026)
| # | Fato comprovado | Evidência | Consequência no método |
|---|---|---|---|
| 1 | `pixflux` e `bitforge` custam **1,0** por chamada (observado); caminhada v3 `template_action:"walking"` = 1,0/direção, 8 quadros | ledger lote D | `CUSTOS`: pixflux/pixen/bitforge `fonte: ledger` |
| 2 | `template_action` + `keep_first_frame` dá **422** (sem cobrança) | MM08 | `corpo_animacao` não envia o campo; `validar` barra |
| 3 | `pixflux` exige área de canvas ≥ 32×32 (422 sem cobrança); ícone 16×16 impossível; pooling 2:1 de ícone 32→16 é ilegível | MM08 | ícone nasce em 32 e é exibido onde couber (ver pendência de interface) |
| 4 | `view:"low top-down"` faz o pixflux desenhar **vista de canto/isométrica** em construções (6 tentativas F1–F5/G2/G3); `view:"side"` + `direction:"south"` dá elevação frontal; pedir "proporção quadrada", "telhado alto/íngreme" ou "empena frontal" **reativa o viés de canto** | `art_rejeitados/galinheiro_tentativas_mm08*` | `sprite()` usa `view=side` para construção; evitar essas palavras; canvas **largo** (≥ 96×78) com o mesmo vocabulário da casa ("long wall facing the viewer straight on in orthographic front elevation") |
| 5 | **A força do `init_image` é muito sensível**: 400/300 e **120 devolvem o gabarito quase intacto (plano)**; 60 perde o layout (porta no centro, sem portinhola); **~90 é o ponto útil** (mantém porta/janela/telhado e acrescenta textura). Gabarito sem detalhe + força alta = arte plana | G4 (120), G5 (40), G6 (60), G7 (90) | gabarito v2 já traz telhas, toras e pontas de tora; força 90 |
| 6 | O pixflux devolve a arte **recortada no bbox** e ignora parte do canvas: canvas 128×104 virou 117×97 (mais largo que a casa). **A escala se controla pela escala do gabarito/canvas** (0,75 → 90×69), nunca por reamostragem (reamostrar = eliminatório) | G7 (117×97, reprovado) → G8 (90×69) | `guia_galinheiro_v2.py <escala>`; régua relativa à casa |
| 7 | Elementos pequenos do gabarito (portinhola 13×14) são **ampliados para o tamanho de uma porta** (G8: duas portas iguais). Pedir "tiny … much smaller than the door" (G9) deu portinhola pequena, mas a porta humana virou arco de caverna e o telhado uma grade | G8, G9 | portinhola do galinheiro segue **limitação conhecida**; não repetir o prompt "tiny"; testar sinalização por contexto (ninho, cocho, galinhas) ou nova amostra só com decisão do Yan |
| 8 | Acabamento da casa_d (contorno preto único, sombreado detalhado, detalhe alto) é reproduzido pelo pixflux com `outline="single color black outline"`, `shading="detailed shading"`, `detail="highly detailed"`; a paleta autoral forçada remapeia o preto para `#2c2327` | G1, G8 | `validar` aceita o contorno preto único **só na família construção**; personagem continua `selective` |
| 9 | O `pixen` (que gerou a casa_d) **não aceita `color_image`/`init_image`**: serve para amostra livre, não para a rota com paleta forçada | schema | construção por `pixflux` + paleta autoral experimental + gabarito |
| 10 | **`pixen` gera FACHADAS em projeção isométrica (losango)** mesmo com prompt 'top-down frontal 3/4' (H1_fachada_casa_p1, 10/12/2026, 1,0 crédito, reprovada); acabamento (textura, contorno, vigas) é rico, mas a vista é eliminatória. `pixen` descarta `isometric:false`; sem imagem de entrada o modelo escolhe a vista de canto | ledger H1_fachada_casa_p1 + `Obsidian/evidencias/mm17/padrao_casa_d/` | não usar `pixen` para construção; fachada = `pixflux` com `view=side`/`direction=south`/`isometric=false` (paleta autoral) ou correção da arte atual |
| 10 | O conteúdo do pixflux **não preenche o canvas**: 112×96 → 82×77, 144×120 → 128×108, 124×104 → 118×89 (razão 0,73–0,95, varia com a cena). Os pilotos 64×64 da MM17 viraram cabanas | H1 Q1–Q4 | medir o PNG recortado e iterar o canvas até cair na classe da régua; planejar 2–3 tentativas por construção |
| 11 | Pixflux: mínimo 32×32 e o sujeito ocupa o canvas ("tiny" não reduz): lêmure 24×27, pato 24×29 = altura do protagonista | H1 Q2–Q3 | `MOTOR=pixen` (quadrado 16–512, múltiplo de 4) em `pl_fluxo.sprite`; sem paleta/init/shading/isometric |
| 12 | Pixen sem `color_image` sai fora da paleta da família (36–62% dos pixels) e o verificador reprova; pato 9×13 legível, lêmure 13×14 confuso, camaleão ilegível | H1 Q4 | sem rota aprovada para fauna < 20 px com paleta; próxima tentativa: pixen em 24–28 + `INIT` aprovado não é aceito → avaliar recolor posterior autorizado por Yan |
| 13 | **Fachada frontal + traço da casa_d não saiu por nenhuma rota testada (15/12/2026, 8 gerações pagas H3)**: `pixflux` puro (`view=side`, `direction=south`, contorno preto único, sombreado/detalhe altos) dá o traço rico, mas em vista de canto/oblíqua (`H3_galinheiro_puro_p1`); `pixen` ×3, `bitforge` ×2 e `pixflux` com `init_image`=casa_d ×1 também falharam (isométrico, ruído ou cópia da casa). Com gabarito de massa desenhado por código a vista é frontal, mas o traço sai liso (`selective outline`) e a origem do gabarito fere a regra 100% PixelLab. | `H3_galinheiro_casad_*`, `H3_galinheiro_bitforge_*`, `H3_galinheiro_deriva_a`, `H3_galinheiro_puro_p1` | não repetir variações de prompt; próximo passo exige decisão: aprovar a Casa das Poedeiras atual como `init_image` (re-render com traço da casa_d) ou aceitar traço próprio por família |

**Erros desta rodada (não repetir):** (a) F5 por `bitforge` (isométrico) e F6 por `pixflux` com "front gable end" repetiram o viés de canto que já estava documentado; (b) gerar G7 sem medir antes a largura relativa à casa; (c) confiar em 1 amostra para a portinhola. **Custo:** arquitetura 15,0 de 20 (F1–F6 = 6,0; G1–G9 = 9,0).

### Método unificado para TODAS as construções (adendo do Jarbas)
1. Ficha da família (`FICHAS_FAMILIAS_VISUAIS.md`) → 2. tamanho relativo à casa → 3. gabarito geométrico por escala com porta/abertura/pegada **antes** → 4. geração com acabamento da casa e init 90 → 5. comparação 1:1 + cena + referência local → 6. `arquitetura_tests.gd` (porta desenhada × gatilho, pegada por pixels, sombra, terreiro) → 7. candidato; Yan aprova. Porta/colisão/sombra/circulação deixam de ser conferidos "de cabeça": o teste mede.


## MM10 | Tileset de terreno e ícones de item (comprovado, 09/12/2026)
- **Tileset (`/create-tileset`, custo observado 1,0)**: agora no schema sincronizado (`pl_schema_sync.py` inclui o endpoint). `outline="lineless"` é permitido **só** nele (terreno contínuo); o contorno preto segue proibido. `lower_base_tile_id` aceita o id do terreno-base de outro tileset, **mas não preserva a paleta**: o inferior saiu 7ed36c (vivo) contra 96b45b da grama do jogo. Correção sem crédito: remapeamento determinístico por luminância (4 degraus por camada) para a paleta da família; manter o original em `art_candidatos/` e reconciliar o hash no manifesto com nota. O pós-processo não vale como aprovação.
- **Mancha em cena**: máscara estática por ruído de valor (2 oitavas, escala ~4,5 células), limiar 0,52 (0,34 junto da lagoa), margem de 1 célula livre; a primeira versão (margem 2, limiar 0,60) deixou 0 células: o mapa é denso. **Medir a máscara antes de gerar/capturar.**
- **Ícones 32×32 (pixflux, família `icone`, paleta da protagonista)**: 1 amostra (nabo) validada no slot real da mochila, depois 17 itens. 14/18 passaram no teste do jogador; reprovados por ambiguidade de leitura (caldo → almofariz, adubo → vaso, semente → pergaminho, molho → torrada) e por proporção (truta 22×10 < altura mín. 14 da classe). **Prompts de comida em prato/tigela com vários elementos ("bone", "sauce", "bag + leaf") perdem o objeto; usar um único objeto de silhueta distinta.** Peixes finos precisam de corpo alto (≥14 px) ou saem da régua.
- **Gate**: `gen_sprite` continua bloqueando a família `objeto` sem paleta aprovada pelo Yan; não contornar.

## MM11 | o que a execução comprovou (10/12/2026; lotes D 46/60 e E 12/22)
- **Objetos/vegetação com a paleta experimental:** `gen_sprite ... objeto vegetacao` com `VIEW=side` para plantas em pé (taboa, junco) e `VIEW="high top-down"` para folhas na água. Uma amostra por família, comparada em cena antes de multiplicar. Custo OBSERVADO 1,0 por pixflux (4 vegetações + 4 composteira/reservatório + 5 ícones).
- **Área mínima:** pixflux recusa canvas com área < 32x32 (HTTP 422 sem cobrança): gere em 32x32 e deixe a arte cortar pelo bbox (taboa 26x28, junco 26x26, ninfeia 28x20/27x17).
- **Ícones:** objeto de silhueta única e distinta funciona (adubo = monte de terra com broto; frasco de molho; peixe inteiro); pacote de semente com folhas saindo estoura a área útil 28x28 (22x31). A categoria `correcao` tem teto 1: gaste só se sobrar.
- **Fluxo animal (investigado, NÃO executado):** não existe `template_id` de ave (`custom` não usa esqueleto); `/animate-character mode=v3` é o único caminho com custo observado (1,0/direção, tela 40x40 de humano) e `/animate-with-text-v3` anima qualquer imagem mas tem custo NUNCA observado. Para a galinha (11x12 px) é preciso verificador animal próprio (altura 9-14, âncora de pé) antes de gastar; não renomear a categoria humana. Detalhes em `MM11_RESULTADO_CLAUDE.md`.
- **Armadilha de CI:** `: ` dentro de `name:` sem aspas invalida o YAML inteiro e o Actions falha SEM jobs (parece "CI vermelha" sem log). Validar `ci.yml` com `yaml.safe_load` antes de empurrar.
- **Desempenho:** tiles soltos custam draw calls; camadas estáticas (grama, mato, terra, água) vão para UMA textura recomposta só quando o layout muda (hash das linhas). Medir só sob xvfb (headless reporta 0).

## MM12-ID | o que a execução comprovou (09/12/2026; lote F, arquitetura 15/22, personagens 21/28, objetos_ui 10/10)
- **Casas diferentes por silhueta, não por cor:** medir antes de gerar. Gabarito geométrico autoral (`tools/guia_povoado.py`) com a silhueta desejada (empena, cunha, frontão escalonado, cume afundado) como `init_image` strength 90 + família `construcao`; a primeira geração da mercearia saiu com a mesma silhueta do galinheiro (distância 0,000) e só o frontão+chaminé no gabarito resolveu. Validar a distância de silhueta e o matiz do telhado por teste (`mm12_id_tests`).
- **Interiores:** canvas largo devolveu piso/parede transparentes (3 gerações perdidas na oficina). Gerar em escala menor, ou compor localmente (`tools/compor_interior.py`) recortando piso/parede de um interior válido; strength 120 quebra interiores, usar 90; "high top-down".
- **Texto indesejado:** "text" no negativo não impede letras ("SHOP" na placa). Pedir explicitamente "blank sign, no writing" e conferir em cena.
- **Palavra literal de objeto:** "sawhorse/cavalete" gerou um cavalo; descrever forma e material ("wooden trestle bench, two A-frame legs") e rejeitar logo; categoria objetos_ui em teto = sem segunda chance.
- **Pipeline:** uma amostra por família comparada em cena; chamadas pagas em série; teto por categoria aplicado em `pl.paid`; `--import` do Godot depois de adicionar PNGs; capturas por teletransporte ignoram colisão (conferir coordenadas).

## Aprendizados MM14 (comprovados, 09/12/2026)
- **Animal quadrúpede:** `create-character-v3` com `template_id` `horse`/`cat`/`dog`/`bear`/`lion` (2 créditos, canvas mínimo 32, a figura preenche o canvas) + `animate v3 template_action:"walking"` (1 crédito/direção) funciona e entrega 8 quadros; canvas de resposta 40/48 px. Verificador próprio: família `animal` em `pl_metodo` (paleta-alvo vem das rotações próprias, sem origem humana). Régua: classe `bovino_zebu` em `regua_escala.json`.
- **Animal pequeno (<32 px):** bloqueado — o endpoint recusa canvas < 32; galinha (11×12) não pode ser animada fielmente. Não fingir animação por deslocamento/espelho.
- **`normaliza_canvas` (pl_fluxo):** recoloca quadros numa tela uniforme por TRANSLAÇÃO (pés na mediana); nunca escala. Não corrige altura do corpo.
- **Estado de personagem (create-character-state):** conferir o LADO de cada rotação antes de animar — o Bento saiu com leste e oeste virados para a esquerda (1 crédito perdido na animação "east"). Regra: ver as 4 rotações lado a lado antes de pagar as animações; usar um lado real e espelhar o oposto em runtime (`LADO_BASE` no `world_view`).
- **Régua de largura:** quadros com braços abertos (23 px > 22) saem do ciclo em vez de afrouxar o limite.

## Aprendizados MM15 (comprovados, 09/12/2026) — interiores contínuos
- Casca de interior (retângulo opaco): `MANTER_FUNDO=1`; sem isso `no_background` apaga piso e laterais chapados (1 crédito perdido).
- Móveis: nunca um prompt por peça (construção→edifício; objeto→prop isométrico com laje). Usar **folha única** com as peças lado a lado, gabarito de guia e `INIT_STRENGTH` ≈100; strength ≥300 copia o gabarito chapado (4 créditos perdidos no fogão).
- Integração por recorte puro (`tools/integrar_teo_continuo.py`), base = fórmula da pegada, gate `check_interiores_continuos.py`.
- Luz/clima de interior com exterior visível: shader de reforço no material das peças/ator (CanvasModulate é por canvas) + máscara de chuva em tela.


## H1 (09/12/2026) — aprendizados comprovados: objetos pequenos e ícones
- Descrição de **forma** vence descrição de **conjunto**: "a small pile of fallen dry branches ... lying low" gerou um disco chato (galhada_f1, rejeitada); "two fallen branches with forked twigs and a few dry leaves, one lying diagonally over the other" gerou galhos legíveis (galhada_f2). Evite "pile/bundle/heap" quando o objeto precisa ter silhueta.
- "a bundle of four pale boards tied with a rope" gerou fardo de feno (rejeitado); "a small stack of three sawn planks" gerou pilha listrada legível porém fraca (candidata com limitação). Madeira serrada pede um sujeito mais distintivo (ex.: tábua com serra ou viga com entalhe) em próxima tentativa.
- Ícones de itens: sacos de pano (farinha/fubá), vidro com rolha (achard) e blocos de pedra funcionaram de primeira em pixflux 32×32 com "inventory item icon, centered" (1 crédito cada, custo observado).
- Resposta bruta de rejeitados deve ser preservada em `art_rejeitados/` com manifesto `rejeitado` (sha do arquivo arquivado).

## P1e (15/12/2026) — pro-flash com estilo da `casa_d` (único método que entregou frontal + traço da casa_d)
- Endpoints `/create-image-pro-flash` (style_image) e `/edit-image-pro-flash`; custo pela API gratuita `GET /pro-flash/cost` e observado: **5 a 6 gerações por chamada** (registrado em `pl_metodo.CUSTOS`; `tools/arte_proflash.py` faz dry-run validado antes de pagar e `--executar` só com saldo conferido).
- Referência de estilo: **recorte de `casa_d`** (origem PixelLab comprovada), nunca gabarito de código. O frontão da referência cheia contaminava a forma; o recorte (telhas/tábuas) transferiu traço sem copiar a casa.
- Altura de entrada **múltipla de 4**; prompt com "Empty building only: no animals, no people, no props, no plants in front" e "filling the whole canvas"; mesma seed por família para os estados de ampliação.
- Variantes c1–c4 e `e1` (edição) servem de histórico; `c5` venceu e foi recortada para a fachada. As quatro peças de ampliação (`abrigo`, `completo`, `obra1`, `obra2`) saem de chamadas separadas do mesmo método (`H3_galinheiro_pf_amp_*`; `obra2b`, `*_g_*` ficaram como candidatas descartadas).
- Resultado é sempre CANDIDATO: cada chamada tem ID, resposta em `godot/art/_respostas/`, hash e conciliação do saldo. Aceite é de Yan; testes e CI não aprovam arte.
- Métodos que continuam reprovados para este fim: pixen ×3 (isométrico), bitforge ×2 (ruído), pixflux init=casa_d (repete a casa), pixflux puro com contorno preto (vista de canto).


## Lições do lote 20 (15–16/12/2026, comprovadas)
- `/edit-image-pro-flash method=reference`: `image` e `reference_image` com dimensões nativas ≤ canvas; canvas múltiplo de 4 (32–256); peça antiga centralizada na base do canvas e recorte de volta ao tamanho original. Custo: 5,0 (≤96 px), 6,0 (≈104–176 px), 9,0 (240×160 e 256×192).
- Para **mudar a silhueta** (telhado), o prompt nomeia a forma e exige "mesmo bounding box, mesma porta"; pedir anexos novos amplia a escala e devolve um fragmento (2 rejeições). Medir contorno com `tools/check_contorno.py` antes de integrar.
- Referência quente (casa_d) desloca verdes para amarelo-oliva em vegetação: acrescentar "manter exatamente o mesmo verde" ao prompt; conferir com `tools/check_capturas_mm26.py` (contraste sazonal) e contagem de pixels verdes/quentes.
- Métrica de matiz do telhado em `mm12_id_tests` (média do terço superior, saturação > 0,12): telhado azul dessaturado dá ~355° e quebra "≥3 famílias de cor"; pedir "saturated cobalt blue".
- Máscara de silhueta pelo alfa antigo só para fachadas/interiores com pegada fixa; formas orgânicas (copas) sem máscara. Guardar a fonte original em `art_candidatos/lote20/antes/` (o validador confere o sha da fonte restrita; sobrescrever o arquivo impede re-gerar).
- Montagens por código que recortam regiões de uma arte (`mobiliario_vila.gd`) quebram quando a arte é redesenhada: remapear os recortes e rodar `composicao_vila_tests`.
