# Reconstruir o projeto Godot editável (Ilha Viva)
O pacote não inclui `godot/data` (gerado). Requisitos: Godot 4.6.3 (`GODOT_VERSION`), Python 3 com `pip install -r requirements.txt` (+ `python -m playwright install chromium`, ou `CHROMIUM_PATH=<chromium>`), `xvfb`/`ffmpeg` só para capturas.
```
python tools/import_campo20_godot.py
python tools/export_m04_fixtures.py
python tools/animal_rig.py
python tools/animal_sets.py        # encadeia hero_sets, bases, animações, interiores e aparencia_camadas
python tools/world_art.py
python tools/paisagem_props.py     # vegetação PixelLab por estação (árvores, arbustos, pedras, flores)
python tools/paisagem_ground.py    # terreno composto de tiles PixelLab (grama, caminho, rio) por estação
godot --headless --editor --path godot --import --quit
godot --headless --path godot -s res://scripts/tests/run_tests.gd   # e demais testes em godot/scripts/tests
```
Ordem verificada em ambiente limpo em 2026-12-01 (CP-56); a mesma sequência roda no CI (`.github/workflows/godot-native.yml`).
