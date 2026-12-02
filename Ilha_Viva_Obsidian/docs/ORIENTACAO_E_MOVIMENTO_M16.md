# Orientação horizontal e movimento natural (M16)
## Orientação
`project.godot`: `window/handheld/orientation=4` (sensor landscape), `stretch mode=canvas_items`, `aspect=expand`, viewport 640×360 (altura fixa). Galaxy S23 2340×1080: viewport 780×360, escala inteira 3,0. `ui_layout.gd`: largura extra, margens de segurança, painéis de design centralizados. CI: passo "manifesto" confere `screenOrientation` no APK (aapt2). Capturas: `qa/m16/horizontal/`, `qa/m16/territorio/`, `qa/m16/ui/`. Limite: sem teste físico.
## Movimento
- Protagonista: passeio 1,0 / caminhada 1,5 / corrida 3,4 m/s (20,6 px/m), aceleração e desaceleração, passada pela distância (ciclo D por corpo), tolerância de deslizamento proporcional ao passo, caminhada ≥ 8 quadros. `hero_tests`.
- Moradores: 26 px por minuto de jogo; sem corrida por padrão; serviços com janelas pela distância real (`servicos_tests`: obra 6,5 h).
- Animais: velocidade/passada por espécie em `movimento_m16.json`, consumidas por `animal.gd` e `visitante.gd`.
