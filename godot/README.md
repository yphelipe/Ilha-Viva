# Ilha Viva | Godot M01
Migração nativa iniciada a pedido do jogador. Base imutável: Campo 20, b2be95e3aa0ad53ec27026dc79400541ab9c981a. O HTML continua íntegro como oráculo de regressão, não como runtime de Godot.
## Preparar
1. Python 3.12, pip install pillow playwright; python -m playwright install chromium.
2. Na raiz: python tools/import_campo20_godot.py. O exportador verifica SHA256 do HTML e 135 PNGs; gera dados, geometria, imagens e estado inicial de referência em godot/data.
3. Abrir godot/project.godot no Godot 4.6.3. Ou godot --headless --editor --path godot --import --quit; godot --headless --path godot -- --smoke.
4. Workflow godot-native.yml gera projeto editável e tenta APK Android debug arm64. APK não é versão de lançamento; chave descartável no runner não permite atualização transparente entre builds.
## Escopo M01
Cena nativa, movimento CharacterBody2D, câmera, joystick móvel, atlas preservado, ordenação Y e fachadas segmentadas, geometria de 4 interiores no mesmo mapa. Piso inicial exportado como imagem, não TileMap dinâmico. Fauna estática (sem simulação, sem perseguição, sem novas animações). Sem agricultura, inventário, dia, saves ou economia nativos. Os sistemas continuam no Campo 20. Não fingir paridade. Smoke testa recursos e estados de visibilidade dos quatro interiores via posicionamento de teste, não valida ainda percurso físico de porta ou qualidade visual no Android.
## Próximas etapas
M02: passagem real pelas portas, colisão e oclusão, reprodução da piscada da raposa com atlas e frames, animação nativa de fauna, comparar screenshots e FPS real. M03: portar relógio, agricultura e ecologia em GDScript puro com fixtures determinísticas e migração de saves Campo 20; manter balanços e investigar extinção. M04: TileMapLayer, biomas, inventário, ferramentas, NPCs, novos sprites e conteúdo em lotes. Não descartar a arte aprovada; separar pipeline de arte da runtime.
