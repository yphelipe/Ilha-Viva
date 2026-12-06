# PF38: composição do HUD

O mesmo teste mediu **314 verificações, 0 falhas** com a correção e **314 verificações, 84 falhas esperadas** com o `vale.gd` da base `cd21c4b230e708315c996f307a91732fb880fe71`. A regressão modal terminou em **90/0**. Os 84 resultados negativos são asserções sobre o defeito de layout, não defeitos independentes.

[Manifesto, comandos e SHA-256](resultado_ui.json), [positivo](hud-current.log), [negativo isolado](hud-baseline.log) e [regressão modal](modal-regression.log).

A causa era a posição fixa do estoque abaixo de um saldo com altura variável. O layout mede o conteúdo, limita a largura e posiciona as molduras no mesmo quadro. Foram medidos os retângulos reais em 640x360 e 780x360, alertas múltiplos, números longos, texto normal/grande, modo canhoto/destro e margens de segurança simuladas.

O [patch do snapshot testado](hud-layout-tested.patch) aplicado ao `vale.gd` da base reproduz o hash registrado. Esse snapshot precede a integração de manejo no mesmo arquivo. A suíte correspondente está em [hud_layout_tests.gd](../../../../godot/scripts/tests/hud_layout_tests.gd).

Não houve captura local nesta frente. Medições headless e margens simuladas não comprovam recorte físico do S23, aprovação artística ou playtest humano. A inspeção renderizada pertence ao CI da entrega.
