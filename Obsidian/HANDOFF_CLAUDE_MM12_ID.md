# Handoff MM12-ID | identidade do povoado (para Jarbas, Codex e próximos agentes)

Branch de trabalho: `claude/novo-rpg-base-limpa` (candidato; nada aprovado artisticamente). Documento principal: `MM12_AUDITORIA_CASAS_QUINTAIS.md`.

## Leia primeiro
1. `00_CHECKPOINT.md` (seção MM12-ID) e `MM12_AUDITORIA_CASAS_QUINTAIS.md` (diagnóstico medido, proposta, aceitação, limitações).
2. `GDD_FAZENDA.md` (seção MM12-ID), `METODO_GERACAO_PIXELLAB.md` (aprendizados MM12-ID), `REGISTRO_APRENDIZADO_GAME_DESIGN.md`.

## Como reproduzir e verificar
- Layout determinístico: `python3 tools/make_layout.py` (CI compara `godot/data/farm_layout.json`).
- Gate de identidade: `godot --headless --path godot -s res://scripts/tests/mm12_id_tests.gd` → `MM12_ID_OK` (160 checagens).
- Regressões tocadas: `mm03_tests` (rotina do Teo agora vai à lagoa do povoado), `mm11_tests` (taboas só em x<40), `mm12_tests`.
- Procedência: `python3 tools/check_art.py`, `check_escala.py`, `check_implantacao.py`, `check_personagens.py`.
- Capturas: `captura_povoado.gd` (ver cabeçalho; direções `cima|baixo|esquerda|dir`; teleporte ignora colisão).

## Onde está cada coisa
- Gabaritos autorais: `tools/guia_povoado.py`, `tools/guia_interiores2.py`; composição local do interior da oficina: `tools/compor_interior.py`.
- Povoado v2 e salas: `tools/make_layout.py` (lotes, praça, trilhas, `salas["teo"|"oficina"]`).
- Interação "Observar" (`ler`): `sim/layout.gd` (`gatilho`, `sala_leitura`), `sim/farm_sim.gd` (`contexto`, `usar`), `main.gd`.
- Rotinas/moradores: `sim/moradores.gd` (Teo, Bento fixo). Arte nos lugares: `world/world_view.gd` (SPRITES/SOMBRAS).

## Pendências abertas (prioridade)
1. Interior da mercearia com planta e saída próprias (arquitetura: 7 créditos restantes).
2. Lúcia e Bento sem caminhada; Teo não aparece dentro da própria casa.
3. Oficina encostada na borda leste (x=72): abrir espaço na próxima expansão.
4. Quintais da casa da protagonista e do galinheiro; placas rosa repetidas.
5. Vegetação/terreno (25), culturas (20), fauna (15) após pesquisa de habitat; reorganização estrutural da fazenda (x<40).
6. Interior da oficina é composição local: Yan decide aceitar ou regerar.
7. S23/APK e CI dos commits novos; aceite do Yan e auditoria do Jarbas; integração MM10-A.

## Lote F (ledger)
Gasto: arquitetura 15/22, personagens 21/28, objetos_ui 10/10 (teto), total 46/120. Saldo 1127,4; reserva 300 intacta. Perdas: cavalete (saiu cavalo, 1) e 3 interiores de oficina com piso transparente (3).


## MM12-V2 | Auditoria visual e oclusão (Jarbas, candidato)
Base 34e1b20. Inspeção real de nove capturas mm12: identidade arquitetônica melhorou; oficina frontal muito plana, praça com superfície larga de terra e placas repetidas, fazenda com solo/vegetação uniformes e canteiro retangular, interiores sobre fundo preto sem continuidade espacial, pedra/flores visíveis sobre a região do telhado da mercearia. Prancha DEPOIS_familia_arquitetura_amostras contém mercearia marrom, não corresponde à verde em cena; refazer com os assets finais. Captura anterior era por teleporte sem colisão: não prova circulação real. Corrigir ferramenta para recusar célula bloqueada; debug explícito tem prefixo DEBUG_INVALIDA. A hipótese técnica de oclusão foi confirmada na documentação CanvasItem do Godot 4.6: Y-sort aninhado faz filhos serem ordenados separadamente; grupos de corpo+sombra agora têm y_sort_enabled=false, somente mundo ordena por Y. Novo teste de renderer com controle positivo/negativo e inspeção dos grupos reais, na CI. Ainda não executado no novo commit; exige captura antes/depois e regressão de desempenho. Nenhuma mudança de arte ou save. Oficina: script compor_interior usa oficina f1 e recortes do Teo, manifesto do integrado menciona f3: origem inconsistente, requer reproduzir e reconciliar hash antes de aceite. Composição de pixels PixelLab não equivale a nova geração, não aprovar automaticamente. Lote F 46/120; 74 restantes; saldo registrado 1127,4. Zero crédito gasto. Fonte técnica: https://docs.godotengine.org/en/4.6/classes/class_canvasitem.html#class-canvasitem-property-y-sort-enabled.
