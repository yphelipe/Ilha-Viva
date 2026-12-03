# Auditoria técnica M17 (retomada, CP-67)

## 1. P0 APK parado na tela inicial do Godot
- **Causa medida (PC, headless/xvfb, `M17_BOOT` + `user://boot_log.txt`):** `AguaViva._build()` varria todas as caixas dos polígonos de água a cada 3 px com `is_point_in_polygon` e distância a todos os segmentos: **15–17 s** no `_ready` (pronto em ≈18,9 s). No S23 (CPU móvel) isso explica a splash congelada; **não foi medido no aparelho** (hipótese compatível com a medição, não prova de causa no S23).
- **Correção:** `agua_viva.gd` constrói blocos de 128 px sob demanda perto da câmera (1 por quadro), só segmentos a ≤40 px por bloco, desenho cortado à vista. Resultado: **pronto em 1,8 s** (smoke) e 2,0–3,0 s com tela de progresso; 7–12 blocos no arranque.
- **Boot em etapas:** `_boot_step` entrega um quadro entre etapas com tela de progresso real ("Abrindo o vale…", "Plantando árvores…"); `_process`/entradas bloqueados durante o boot; `--boot-shot=<pasta>` grava o quadro de cada etapa (`qa/m17/boot_tela_progresso.png`).
- **Regressão:** `--smoke` falha se `pronto > 12000 ms` ou se a água construir >40 blocos (`M17_BOOT_BUDGET`).
- **Não feito / a verificar:** conteúdo do PCK exportado, `adb logcat` e cold start em APK real, retomada do app, ANR. Reprodução física no S23: **indisponível aqui**. Não use este documento para declarar o APK jogável.

## 2. CI
| Falha | Causa | Correção |
|---|---|---|
| `layout_tests` (c74a8f5) sobreposição casa/galinheiro | workflow não chamava `tools/reimplantacao_m17.py` | passo adicionado após o importador; suítes `atlas_tests`/`reimplantacao_tests` no CI |
| smoke | erro de parse em `smoke_m06.gd` (`get_tree()` em função estática, `_count_nodes` não estática), introduzido junto com as métricas M17_PERF | `w.get_tree()` e `static` |
| `ia_tests` "rota pelo grafo" | rota leste→galinheiro agora tem 3 nós | verificação por início/fim/comprimento geométrico, sem relaxar a semântica |
Tolerâncias e testes **não** foram desativados. Verificação por checkout limpo local inconclusiva (Playwright sem Chromium no sandbox); a confirmação é o CI do commit mais recente.

## 3. Portas, caminhos e colisões
- Defeito confirmado: `world_decor.gd` recuava o prédio 34 px (`LOT_SETBACK`) e recalculava a porta; o atlas/grafo usavam `pe`/`porta`. Agora **uma fonte** (`Layout.lot_*`); o grafo usa `porta` do atlas; o colisor é 80 % da largura × 14 px de fundo no pé.
- Teste físico (`door_checks`, smoke): porta livre, colisor presente (negativo), herói chega em linha reta às 4 portas por `test_move`. **Não reproduzido:** a reclamação de atravessar paredes de casas (precisa de interiores e do portal de cutaway, não reescrito); declarado como pendência.

## 4. Desempenho (smoke campanha, PC)
nós 7912, sprites 3605, colisores 505, memória estática 118 MB, pronto 1,8 s. **Android não medido.**

## 5. Riscos abertos
`vale.gd` 2,7 mil linhas misturando jogo e harness QA; APK sem teste físico; solos interinos; efeitos de água sem direção; nenhuma aprovação artística humana.
