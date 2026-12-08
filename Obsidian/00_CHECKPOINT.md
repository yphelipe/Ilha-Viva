# Checkpoint — Fazenda YNOVIQ (base limpa)

**Última atualização:** 08/12/2026 · branch `claude/novo-rpg-base-limpa` (órfã) · estado: **fatia vertical em construção, NÃO aprovada** (nenhuma aprovação de Jarbas ou do Yan é alegada).

## Decisões
- Base limpa em branch órfã do mesmo repositório (Ilha Viva intacto). Pode migrar para repositório próprio sem perda (código/ledger/manifesto não dependem do histórico).
- Estilo: top-down frontal 3/4, tile 16 px, viewport 480×270 (pixel exato), personagem 32 px (~28 de altura) ≈ porta da casa (~28).
- Sim pura (`FarmSim`) separada da cena; save JSON versionado, validado, escrita atômica; arte só via `Art.tex()` (faltando = erro, sem placeholder).
- Terreno: dual-grid Wang (tilesets PixelLab). Descoberta: a API **não é estável** quanto a lower/upper → normalização por conteúdo (`tools/norm_tileset.py`); tilesets de outras famílias só combinam com `lower_reference_image` = grama aprovada.
- Pixen 16×16 de objetos ("solo", sprite pequeno) devolve diamante isométrico → solo lavrado vem de **tileset** (grama→solo), não de sprite.

## Ledger (lote A, teto 150 autorizado pendente de aceite do Yan; reserva 300 intocável)
Ver `ledger/pixellab_ledger.json`. Saldo verificado 1337. Falhas/testes cobrados: casa a/b/c (3), personagem a (2), solo_lavrado sprite (1), solo_seco/seco2 (2), grass_water 1ª (1) — todos registrados.

## Evidência (Linux/xvfb, NÃO é aparelho)
`qa_play.gd`: lavra/planta/rega/dorme/salva/recarrega em cena real, capturas `01..03`. Sim: `SIM_TESTES_OK`. Procedência: `ARTE_PROCEDENCIA_OK`.

## Pendências
Arte: culturas (4 estágios), galinheiro, árvore/arbusto/pedra/flor/placa/caixa, galinhas, interior da casa, UI (painel/slots/ícones/barra), animações enxada/regador/colheita.
Engenharia: margem f×caminho no layout, teste de integridade do layout, APK ARM64 no CI, métricas de boot/memória, evidência S23 (separada).

## Próxima ação
Gerar props e vegetação (1 família por vez), integrar, recapturar a cena na mesma câmera.
