# Checkpoint — Fazenda YNOVIQ (base limpa)

**Última atualização:** 08/12/2026 (rodada 2: régua de escala + correções de escala) · branch `claude/novo-rpg-base-limpa` (órfã) · estado: **fatia vertical em construção, NÃO aprovada** (nenhuma aprovação de Jarbas ou do Yan é alegada).

## Decisões
- Base limpa em branch órfã do mesmo repositório (Ilha Viva intacto). Pode migrar para repositório próprio sem perda (código/ledger/manifesto não dependem do histórico).
- Estilo: top-down frontal 3/4, tile 16 px, viewport 480×270 (pixel exato), personagem 32 px (~28 de altura) ≈ porta da casa (~28).
- Sim pura (`FarmSim`) separada da cena; save JSON versionado, validado, escrita atômica; arte só via `Art.tex()` (faltando = erro, sem placeholder).
- Terreno: dual-grid Wang (tilesets PixelLab). Descoberta: a API **não é estável** quanto a lower/upper → normalização por conteúdo (`tools/norm_tileset.py`); tilesets de outras famílias só combinam com `lower_reference_image` = grama aprovada.
- Pixen 16×16 de objetos ("solo", sprite pequeno) devolve diamante isométrico → solo lavrado vem de **tileset** (grama→solo), não de sprite.

## Ledger (lote A, teto 150 — aceite do Yan pendente; reserva 300 intocável)
Gasto no lote A: **89.6** de 150 (por categoria: terreno 7.0, construcoes 9.0, personagem 32.6, vegetacao_culturas 30.0, interior_ui 11.0). Saldo verificado **1269.400000000001** (reserva 300 intacta). Categorias realocadas dentro do teto (personagem 40, vegetação 40, terreno 15).
Falhas/testes cobrados (todos no ledger): casa a/b/c, personagem a, solo_lavrado sprite, solo_seco 1/2, grass_water 1ª, pedra/arbusto a/b/c (plataforma isométrica / escala), interior a/b/c (isométrico / sem piso / pequeno), cultura v1, flor_a, galinha_a, slots (retrato alucinado), animações v1 de ferramenta (fracas). Aprendizados em `REGUA_ESCALA_E_CHECKLIST_PERMANENTE.md`.

## Evidência (Linux/xvfb/CI, NÃO é aparelho; nada aprovado por humano)
- Testes: `SIM_TESTES_OK`, `LAYOUT_TESTES_OK` (alcance, portas, colisões, circulação da sala), `ESCALA_OK` (régua), `ARTE_PROCEDENCIA_OK`.
- QA em cena real (`qa_play.gd`): lavra/planta/rega/dorme/salva/recarrega + 12 animações de ferramenta nas 4 direções + interior; capturas em `Obsidian/evidencias/rodada2/`.
- CI: testes + APK arm64 debug exportados (ver Actions). Sem S23 ainda.
- Comparação com a referência de estudo (presskit): cena agora com saturação/sombras próximas; **inferior ainda**: sem cercas, grama sem variação/tufos, árvores só 1 modelo, casa sem varanda/alpendre, animações com 9 quadros e leve cintilação, galinhas sem animação própria (só movimento procedural), sem clima/estações.

## Pendências
Arte: cercas/portão, variações de árvore/grama/tufos, flores em canteiro, galinhas animadas (andar/bicar), 2º modelo de pedra, mais móveis no interior (estante, baú), pintura do galinheiro mais "galinheiro" (rampa/ninho), ícones maiores.
Engenharia: métricas de boot/memória/frametime, evidência S23 (separada), teste de toque (joystick/A/B) automatizado, ciclo de clima.
Decisão para o Yan: aceitar teto 150 do lote A; confirmar uso do branch `claude/novo-rpg-base-limpa` (órfão no mesmo repositório) ou migrar para repositório próprio.

## Próxima ação
Cercas + variação de vegetação (1 família por vez, medindo na régua), animação das galinhas, depois métricas e APK no aparelho.
