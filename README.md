# Fazenda YNOVIQ (título provisório) — base limpa

RPG de fazenda da YNOVIQ Studios. Godot 4.6.3, Android paisagem offline, arte 100% PixelLab (nenhum asset de terceiros).
Projeto **independente** do Ilha Viva (preservado integralmente em `claude/chatgpt-m18-continuidade`, base histórica `44b21ba`).
Contrato de produção: `Ilha_Viva_Obsidian/docs/NOVO_JOGO_CONTRATO_PRODUCAO.md` (branch `planejamento/m18-retomada-claude-20261208`).

- `godot/` projeto (sim pura `scripts/sim/`, visão `scripts/world/`, UI `scripts/ui/`, testes `scripts/tests/`)
- `tools/` pipeline PixelLab com trava de ledger (`pl.py`), geradores, `check_art.py` (procedência), `make_layout.py`
- `ledger/pixellab_ledger.json` único registro de custo; `godot/art/MANIFEST.json` procedência por ativo
- `Obsidian/` checkpoint, GDD vivo, checklist do pente-fino

Comandos: `python tools/check_art.py` · `godot --headless --path godot -s res://scripts/tests/sim_tests.gd` ·
QA em cena: `godot --path godot -- --qa --qa-out=<pasta>`.
