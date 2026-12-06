# PF40 | Relógio do HUD e rótulos de velocidade

## Formatação do relógio

`clock_hud_tests.gd` instancia o HUD real usando a fixture de UI já existente.
Não substitui `_update_hud`, `_toggle_speed` ou SaveStore. O teste não renderiza
imagens e não comprova toque físico. Usa os tamanhos lógicos 640×360 e 780×360.

O [baseline](baseline.log) executou **86 verificações e encontrou seis falhas**,
com saída 1. São três fronteiras de minuto em cada largura: resíduos logo abaixo
de 60, 376 e 420 minutos mostravam respectivamente 00:59, 06:15 e 06:59.
Os [metadados](baseline-execution.json) registram comando e hashes da fonte.

Após a correção, a [mesma matriz](fixed.log) passou **86/0**, saída 0,
`PF40_CLOCK_HUD_OK`; o [registro da execução](fixed-execution.json) preserva
comando, ambiente isolado e hashes. O arquivo de teste tem o mesmo SHA-256 antes
e depois: `30ff5663365f730761cb9d90fb327cc1bdee41e0ddba4a6cadb4fa905758d9f9`.

`ui_clock.gd` aplica `floori(minute + 1e-7)` somente na string do HUD. A tolerância
é absoluta, equivalente a seis microssegundos de jogo. Não usa arredondamento
para o minuto mais próximo: 375,5 continua 06:15 e 375,9999 também. O limite
23:59 impede que a apresentação mude o dia antes de `sim.advance()`.

Cada amostra compara profundamente o estado e o calendário antes/depois da
formatação. Também são exercitados o sinal real de velocidade, a virada de data
na simulação e encode/decode do save. `world_sim.calendar()` não foi modificado.

## Cena de tempo em 1×, 10× e 60×

`qa_world_time.gd` continua usando a mesma ave comprada, cocho, saldo e inventário
da cena PF39. A correção seleciona cada taxa por `speed_button.pressed`, com no
máximo três tentativas. O relatório registra o método, número de sinais, taxa,
rótulo, relógio e texto completo do HUD.

O positivo verifica **39 condições sem imagens**; o controle
`--qa-world-time-stale-speed-label` conserva a taxa real mas reproduz a antiga
atribuição direta ao índice, sendo rejeitado pelos dois rótulos obsoletos de
10×/60×. A saída 23 é o protocolo de falha da captura em `vale.gd`.

O [resumo comparativo](scene-summary.json) aponta para comandos, hashes e logs.
O [positivo final](scene-positive-final/pf39_world_time_scene.json) e o
[negativo](scene-negative/pf39_world_time_scene.json) usam os mesmos hashes de
fonte, estáveis durante ambas as execuções. O primeiro positivo foi preservado;
somente ele foi repetido após a inclusão concorrente do despacho de moradores
em `vale.gd`. Distância, consumo, reservas, dinheiro e inventário foram idênticos
entre os dois controles finais.

As capturas e a inspeção gráfica serão registradas separadamente após o CI.
Não retocar ou substituir os PNGs PF39 originais, que conservam as duas
limitações para comparação histórica.
