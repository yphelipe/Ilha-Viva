# Auditoria peça a peça do lote 20 (16/12/2026)

Escopo: 20 peças PixelLab (pro-flash, referência casa_d) integradas em `3573645d`. Critério: caminho do arquivo, **uso na cena real**, teste que falha se a peça sair da cena, captura. Nada foi gerado nesta auditoria (custo 0,0; saldo PixelLab real 194,6 antes e depois).

| Peça | Arquivo / hash | Ledger / custo | Uso na cena | Teste | Captura |
|---|---|---|---|---|---|
| `mercearia_f5` | `godot/art/sprites/mercearia_f5.png` 126×113 `fda7aebdf2` | H3_p20_fac_mercearia4 6.0 | world_view `mercearia` (venda()) + Mobiliario LOJA (beirais do poço/feira) | lote20_pecas_tests (10952/10952 px na cena); composicao_vila_tests | fachadas_antes_depois.png; par_praca_mercearia.png |
| `fachada_casa_teo_p20` | `godot/art/sprites/fachada_casa_teo_p20.png` 103×98 `baf8cc427a` | H3_p20_fac_casa_teo3 6.0 | world_view `casa_teo` (ox 5) | lote20_pecas_tests (recurso idêntico + corpo sob a arte); composicao_vila_tests | fachadas_antes_depois.png; par_casa_teo.png |
| `fachada_oficina_p20` | `godot/art/sprites/fachada_oficina_p20.png` 122×85 `2e4344a1b0` | H3_p20_fac_oficina2 6.0 | world_view `oficina` (telheiro, ox 8) | lote20_pecas_tests (7157/7983 px após telheiro); composicao_vila_tests | fachadas_antes_depois.png; par_oficina.png |
| `interior_mercearia_f1` | `godot/art/sprites/interior_mercearia_f1.png` 256×192 `5956a0a69e` | H3_p20_int_mercearia 9.0 | alas_vila.compor (sala mercearia) | lote20_pecas_tests (manifesto/hash) + check_interiores_continuos + alas_vila | interiores_vazio_mobiliado.png |
| `interior_teo_f1` | `godot/art/sprites/interior_teo_f1.png` 176×144 `39e0e0623f` | H3_p20_int_teo 6.0 | alas_vila.compor (sala Teo) | lote20_pecas_tests (manifesto/hash) + check_interiores_continuos + alas_vila | interiores_vazio_mobiliado.png |
| `interior_oficina_f1` | `godot/art/sprites/interior_oficina_f1.png` 240×159 `4c050f26f3` | H3_p20_int_oficina 9.0 | alas_vila.compor (sala oficina) | lote20_pecas_tests (manifesto/hash) + check_interiores_continuos + alas_vila | interiores_vazio_mobiliado.png |
| `teo_int_cama` | `godot/art/sprites/teo_int_cama.png` 21×52 `971cb77c44` | H3_p20_mov_cama 5.0 | `salas.*.moveis` (Teo, planta própria) | lote20_pecas_tests (manifesto/hash) + check_interiores_continuos + alas_vila | antes_depois_14_pecas.png; interiores_vazio_mobiliado.png |
| `teo_int_mesa` | `godot/art/sprites/teo_int_mesa.png` 33×27 `e2f19ee7cf` | H3_p20_mov_mesa 5.0 | `salas.*.moveis` + casa_redes_view + feira_vila_view | lote20_pecas_tests (manifesto/hash) + check_interiores_continuos + alas_vila | antes_depois_14_pecas.png; interiores_vazio_mobiliado.png |
| `teo_int_fogao` | `godot/art/sprites/teo_int_fogao.png` 32×47 `47d6438ff1` | H3_p20_mov_fogao 5.0 | `salas.teo.moveis` (cozinha, 3×2) | lote20_pecas_tests (manifesto/hash) + check_interiores_continuos + alas_vila | antes_depois_14_pecas.png; interiores_vazio_mobiliado.png |
| `mov_rural_cocho` | `godot/art/sprites/mov_rural_cocho.png` 45×23 `73c46f366c` | H3_p20_mov_cocho 5.0 | world_view `viveiro_canteiro` + servico_quintal | lote20_pecas_tests (recurso na cena) | antes_depois_14_pecas.png |
| `poco_f1` | `godot/art/sprites/poco_f1.png` 33×43 `7620532a06` | H3_p20_obj_poco 5.0 | world_view `poco` (montagem, Mobiliario POCO) | lote20_pecas_tests (recurso na cena) | antes_depois_14_pecas.png; par_poco_banco.png |
| `lenha_f1` | `godot/art/sprites/lenha_f1.png` 28×23 `6ae4ca4464` | H3_p20_obj_lenha 5.0 | world_view `lenha` (13 no mapa) | lote20_pecas_tests (recurso na cena) | antes_depois_14_pecas.png |
| `banco_f1` | `godot/art/sprites/banco_f1.png` 37×27 `2e3310ab84` | H3_p20_obj_banco 5.0 | world_view `banco` (5) | lote20_pecas_tests (recurso na cena) | antes_depois_14_pecas.png; par_poco_banco.png |
| `composteira_vazia` | `godot/art/sprites/composteira_vazia.png` 26×27 `04b945a4c0` | H3_p20_obj_composteira 5.0 | world_view `composteira` (1) | lote20_pecas_tests (recurso na cena) | antes_depois_14_pecas.png; par_composteira.png |
| `arvore_a` | `godot/art/sprites/arvore_a.png` 48×64 `e9298bdd40` | H3_p20_veg_arvore 5.0 | world_view `arvore` — 0 instâncias no mapa (LACUNA) | lote20_pecas_tests (recurso na cena) | antes_depois_14_pecas.png |
| `pinheiro_a` | `godot/art/sprites/pinheiro_a.png` 35×65 `5fd87a4e1b` | H3_p20_veg_pinheiro 5.0 | world_view `pinheiro` (23) | lote20_pecas_tests (recurso na cena) | antes_depois_14_pecas.png; par_pinheiros.png |
| `arbusto_c` | `godot/art/sprites/arbusto_c.png` 22×20 `8a96f14088` | H3_p20_veg_arbusto2 5.0 | world_view `arbusto` (70) + habitats | lote20_pecas_tests (recurso na cena) | antes_depois_14_pecas.png |
| `junco_b` | `godot/art/sprites/junco_b.png` 26×26 `269d0145ba` | H3_p20_veg_junco2 5.0 | world_view `junco` (28) + margem_lagoa | lote20_pecas_tests (recurso na cena) | antes_depois_14_pecas.png |
| `coqueiro_f1` | `godot/art/sprites/coqueiro_f1.png` 36×56 `42a1c41f01` | H3_p20_veg_coqueiro2 5.0 | world_view `coqueiro` (26) | lote20_pecas_tests (recurso na cena) | antes_depois_14_pecas.png |
| `baoba_f1` | `godot/art/sprites/baoba_f1.png` 44×56 `c687bbfcf6` | H3_p20_veg_baoba 5.0 | world_view `baoba` (8) | lote20_pecas_tests (recurso na cena) | antes_depois_14_pecas.png |

## Teste novo: `godot/scripts/tests/lote20_pecas_tests.gd` (`LOTE20_PECAS_OK`, 395 casos; no CI após `apoio_cenario_tests`)
- As 20 peças: existem, têm pixels, origem PixelLab, tamanho e sha256 iguais ao manifesto.
- 13 tipos de objeto do mundo (mercearia, casa_teo, oficina, poço, lenha, banco, composteira, pinheiro, arbusto, junco, coqueiro, baobá, viveiro_canteiro): o nó **desenhado pelo WorldView** usa exatamente a peça do lote (mesmo recurso) ou, onde o renderer integra a peça (telheiro da oficina, `venda()` da mercearia, montagem do poço), a imagem final preserva a peça pixel a pixel (mercearia 10952/10952; oficina 7157/7983 após troca do telhado; poço: 815/815 cores exatas das fontes PixelLab, 339 do próprio `poco_f1`).
- Cada célula bloqueada do objeto fica sob a arte (sem colisão flutuando).
- Controle negativo: trocar a expectativa do banco por `lenha_f1` reprova (`banco: nenhum objeto do mundo desenha lenha_f1`).

## Lacunas encontradas (pendências cumulativas)
1. **`arvore_a` (folhosa) não tem instância visível no mapa publicado**: o mapa trocou `arvore` por espécies de habitat (mangueira, acácia, tamarindo, …); a peça está ligada em `world_view` mas só aparece no teste. Redesenhá-la não mudou nada que o jogador veja. Decisão pendente (colocar folhosas por habitat de campo/pomar ou retirar a peça do escopo); não alterei o mapa porque a cadeia de hashes históricos (`check_mundo_mm24`, `layout_tests`, `planta_88`) o fixa.
2. Interiores (3) e móveis (3) só têm cobertura de cena indireta (continuidade dos interiores, `alas_vila`) e a captura vazio/mobiliado; não há asserção por peça além do hash/manifesto.
3. A fachada da oficina recebe `telheiro()` por código (pós-processamento existente): o telhado final não é pixel da PixelLab; fica registrado, 89,7 % dos pixels da peça são preservados.
4. Aprovação artística do Yan continua pendente para todas as 20 peças.
