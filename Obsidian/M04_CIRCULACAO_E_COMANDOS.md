# M04 · Circulação e comandos

Branch `claude/producao-ilha-viva`, [PR 40](https://github.com/yphelipe/Ilha-Viva/pull/40). Base `1795c038`, entrega `7782b194`. Godot 4.6.3, sem janela para a simulação e com xvfb para oclusão e captura. Sem gasto no PixelLab nesta missão. Nenhuma arte foi gerada, redesenhada ou alterada.

**Limite desta prova.** Tudo abaixo é simulação no Godot: eventos reais de toque e arrasto injetados em `m.touch._input`, mas sem aparelho Android, sem dedo, sem tela física e sem Yan jogando. Isso não substitui teste físico (issue 14). O aceite visual e o físico continuam pendentes e separados.

## Estado por critério

| Critério (fila M04) | Resultado | Prova | Limite |
|---|---|---|---|
| A. Percorrer vila, ruína, costa e fazenda nos dois sentidos, toque e analógico | Comprovado em simulação | 4 carreiras isoladas (feminino e masculino × analógico e toque), cada uma com save próprio, `rotas/*.log` e `rota_*.json`, todas `M04_ROTA_OK` | Não é aparelho físico |
| A. Dois protagonistas | Comprovado em simulação | mesma rota nos dois avatares, pé a ≤0,50 px, maior passo 3,50 px/quadro | Sem teste visual em aparelho |
| B. Portas com moradores em posições distintas | Comprovado e corrigido | `portas_moradores_tests`: 543 verificações, 0 falhas (antes 18) | Ver adendo |
| Adendo. Saída ocupada se libera sozinha, direto e após recarga | Comprovado e corrigido | `portas_liberacao_tests`: 447 verificações, 0 falhas (antes 18 presos); maior espera 4,1 s | Simulação, não aparelho |
| B. Cancelar toque e retomar | Comprovado em simulação | toque cancelado: parada em ≤0,5 px, retomada pelo mesmo comando; nenhuma entrada após cancelar | Toques corretivos não foram classificados um a um |
| B. Troca de comando, saída e recarga | Comprovado em simulação | 1 troca (analógico↔toque) sem salto, 3 recargas (praça, ruína, casa), saída pela mesma célula da entrada | |
| B. Eliminar bloqueios invisíveis | Corrigido nos alcançáveis | 3 células alcançáveis com folga de 24 a 32 px aparadas em casa_teo, mercearia e oficina; folga máxima alcançável de 32 para 16 px (uma célula) | 26 células invisíveis não alcançáveis permanecem; tinturaria tem 16 sem acesso |
| B. Pés flutuantes | Não reproduzido | 608 quadros em 6 atores e 70 clipes×direções, desvio máximo 1 px; erro de pé na rota ≤0,50 px | Medido pelo último pixel opaco do sprite |
| Colisões e oclusão sem atravessar sólidos | Sem regressão | `oclusao_tests` (xvfb) `OCLUSAO_OK`, `colisoes_atores_tests` 9/0, nenhum bloqueio na rota (`bloqueios=[]`), `paredes_esperadas=1` (parede interna esperada) | |

## O que foi encontrado e corrigido

1. **Porta de saída muda.** Quando a célula de chegada no exterior estava ocupada por morador, ave ou zebu, o jogador permanecia dentro sem nenhum aviso (18 falhas "porta muda" em mercearia, Teo e oficina). A espera segura vem do contrato de `portal_tests` e foi preservada. Agora `farm_sim._gatilhos_de_passo` emite `aviso:Aguarde a passagem: há alguém na saída.` e o jogador sai exatamente na célula de retorno ao liberar. Uma primeira tentativa de realocar o jogador para uma célula vizinha foi descartada por quebrar `portal_tests`.
2. **Paredes invisíveis nos cantos de telhado.** `tools/auditar_bloqueios_m04.gd` contou os pixels opacos de cada objeto dentro de cada célula bloqueada. Três células alcançáveis a partir da casa estavam sem pixel visível a 24 a 32 px: casa_teo (63,5) e (64,5), mercearia (44,11) e oficina (64,12). `tools/vila21.py` as remove da pegada (`APARAR`), com `desfazer` restaurando a caixa original para a cadeia de hash histórica. Resultado: +4 células livres e −4 sólidas, deslocamento uniforme que exigiu atualizar as contagens fixas em `base_costa_mm39.gd`, `legado_mudas.gd` e `rota_cabo.gd`. Sem isso `legado_mudas` falhava por asserção e passava de 200 s.
3. **Tinturaria.** Tem 16 células bloqueadas sem pixel, nenhuma alcançável. Aparar criou 18 ilhotas de chão isolado em `circulacao_vila_tests`, então ficou como estava, documentado.

## Adendo | A saída ocupada se libera sozinha?

**Já coberto antes?** Não. `portas_moradores_tests` (parte B) só provava que o jogador espera dentro com aviso e que sai quando o teste **remove** o corpo. Isso não provava liberação pela simulação normal.

**Teste novo:** `godot/scripts/tests/portas_liberacao_tests.gd`. O corpo (morador, ave ou zebu) é colocado uma única vez na célula de chegada do exterior. Depois só corre o laço do jogo (`avancar_minutos`, `tick_mundo`, jogador empurrando a porta), sem remover nem reposicionar o bloqueador. 3 salas (mercearia, Teo, oficina) × 3 horários (08:00, 12:00, 17:00) × 7 corpos (os 5 moradores de fora, ave, zebu), direto e depois de salvar e recarregar com o jogador dentro. Limite aceito: 60 s.

**Reproduzido (antes):** ave e zebu parados na chegada deixavam o jogador dentro sem prazo: 18 casos presos (`logs/portas_liberacao_ANTES.log`). A causa: o bando e o rebanho só planejam rota dentro do próprio pasto; um animal fora dele fica parado para sempre e a simulação nunca o devolvia. Nenhuma das 14 portas tem a célula de chegada no pasto de ave ou zebu (verificado), então em jogo normal isso só ocorre por estado anômalo; mesmo assim o jogador não pode depender disso.

**Correção:** `farm_sim._liberar_saida_ocupada`. Enquanto o jogador empurra a porta e a chegada está ocupada, a espera é contada. Após 4 s, ave ou zebu na chegada é recolocado na célula livre mais próxima do **próprio pasto**, dentro do interior, sem que o jogador veja nada e **sem mover o jogador**. O aviso original é mantido, mais "A passagem liberou." quando isso ocorre. Moradores não são tocados: saem pela própria rotina. O jogador continua dentro, em posição livre, e atravessa na célula exata de retorno (`saiu_na_celula`), sem teleporte.

| Corpo | Tempo de liberação (segundos de jogo) | Casos | Presos |
|---|---|---|---|
| morador (5 de fora) | 0,05 a 0,30 s (rotina) | 21 | 0 |
| ave | 4,10 s (4 s de espera + 1 passo) | 9 | 0 |
| zebu | 4,10 s | 9 | 0 |
| qualquer corpo, após salvar e recarregar | 0,05 a 0,10 s | 39 | 0 |

Depois de recarregar o jogador continua dentro, em posição livre, e o bloqueador **não persiste** (a carga recoloca animais e moradores pela rotina), então a nova tentativa de saída passa sem espera. O tempo por caso está em `logs/portas_liberacao_tempos.json`. Resultado: 447 verificações, 0 falhas (antes 18). `portal_tests` 156/0, `portas_moradores_tests` 543/0, `colisoes_atores_tests` 9/0, `circulacao_vila_tests` 210/0, `flow_touch_tests` 146/0. Passo "M04" do espelho local passa com o teste novo.

**Limite.** Simulação headless. Um zebu ou uma ave parada na porta nunca foi observado em jogo físico.

## Adendo 2 | Casa do Teo e oficina do Bento (captura da vila ao meio-dia, Yan)

Referências consultadas (diretriz permanente [Stardew Wiki + 83 referências](DIRETRIZ_PERMANENTE_STARDEW_WIKI_IMAGENS.md)): <https://stardewvalleywiki.com/Category:Building_images> e <https://stardewvalleywiki.com/Category:Pelican_Town_images> (só listagens; imagens não abertas, limitação registrada).

- **Teo.** Palafitas, vão, plataforma e escada estavam **na arte** (`fachada_casa_teo_p21.png`) **e** numa camada separada (estrado e saia de terra). Derivada `fachada_casa_teo_p21_chao.png` (108×76, `tools/assentar_casa_teo.py`, sem pixel novo, custo 0, candidato), estrado removido, terreiro reduzido ao capacho da soleira, sombra de contato curta, cesto e vaso no chão, pegada sem a fileira acima do telhado (célula da chaminé mantida, a 6 px).
- **Bento.** A pilha de toras sobre a frente esquerda era a camada solta `reserva`. Agora é o objeto condicional `v21_reserva_lenha` na lateral oeste (coluna 62, linha 17), com colisão que some junto com o visual quando a ampliação é entregue. Bancada livre; corredores das colunas 61 e 63 preservados.
- **Captura real**, mesmo enquadramento, meio-dia e noite, ambos os protagonistas, interface móvel visível: `producao/lote21/m04/visual_teo_oficina/` (`antes/`, `depois/`, `pranchas/`).
- **Testes** (simulação): layout, composição da vila 4267/0, circulação da vila 210/0 (colunas 61 e 63 incluídas), portais 156/0, portas com moradores 543/0, liberação da saída 447/0, peças do lote 20 393/0, colisões 9/0, fluxo de controles 146/0, soleiras 54/0, MM12-ID 250/0, auditor de bloqueios sem invisível acima de 16 px.
- **Limitação:** aceite visual de Yan pendente; comparação de base e proporção com as imagens da Wiki não feita (acesso só a texto).

## Antes e depois

- Capturas 1170×540 em 1x, avatar feminino e masculino: `producao/lote21/m04/antes_depois/<avatar>/<ponto>_antes.png` (`1795c038`) e `_depois.png`. Na oficina o jogador antes parava em (64,11), com até 32 px de ar entre ele e o telhado visível, e depois avança uma célula, até (64,12). Mercearia (44,10→44,11) e casa de Teo (64,4→64,5 e 64,5→63,5) ganham uma célula cada. Os pares de árvore (`arvore_atras`, `arvore_frente`) servem de controle de profundidade: o ponto de parada é o mesmo antes e depois, sem mudança esperada.
- Rotas antes e depois: `rotas_antes/` (árvore `1795c038`) e `rotas/` (`7782b194`). A rota completa passa nas duas, com 2238 quadros antes e 2224 depois no analógico. **A rota sozinha não reproduzia os dois defeitos**: eles apareceram nas auditorias de porta e de bloqueio, não no percurso.
- Logs de antes e depois: `logs/portas_moradores_ANTES.log` (18 falhas) e `_DEPOIS.log` (0), `logs/bloqueios_ANTES.log` (`BLOQUEIOS_M04_FALHA`) e `_DEPOIS.log` (`BLOQUEIOS_M04_OK`).

## Rotas por avatar e controle (simulação)

| Avatar | Controle | Quadros | Maior passo | Erro de pé | Parada guiada máx. | Cancelar | Trocar | Recargas | Portas |
|---|---|---|---|---|---|---|---|---|---|
| feminino | analógico | 2224 | 3,50 px | 0,50 px | 1 quadro | 1 | 1 | 3 | 3 |
| feminino | toque | 2604 | 3,50 px | 0,50 px | 1 quadro | 1 | 1 | 3 | 3 |
| masculino | analógico | 2224 | 3,50 px | 0,50 px | 1 quadro | 1 | 1 | 3 | 3 |
| masculino | toque | 2604 | 3,50 px | 0,50 px | 1 quadro | 1 | 1 | 3 | 3 |

Trechos: casa → vila (50,18) → ruína (46,9) → costa (59,62) → fazenda (27,65) na ida, e o inverso na volta, voltando à casa (7,9). Entradas pela porta de mercearia às 08:20, Teo às 11:50 e oficina às 12:50, com Lúcia e Teo fora e Bento dentro em (11,4) em cada hora. No toque, 49 toques e 34 arrastos; no analógico, 1912 arrastos. O toque nunca atravessa portal sozinho: a travessia é feita pelo analógico.

## Comparação com as referências do projeto

O teste IV-21 e a regra da M04 em [A mente do jogo](MENTE_DO_JOGO.md) pedem que o jogador escolha toque ou analógico, que cancelar devolva o controle sem entrada involuntária e que ninguém atravesse pessoas. Medido aqui: controle devolvido a ≤0,5 px após cancelar nos dois comandos, nenhuma entrada involuntária e nenhuma passagem por morador. Não verificado: sensação de resposta no polegar, tamanho do alvo do toque no aparelho, toques corretivos reais e leitura do aviso de saída por um jogador. Esses itens não estão aprovados.

## Ferramentas novas e CI

`godot/scripts/tests/portas_moradores_tests.gd`, `tools/auditar_bloqueios_m04.gd`, `tools/auditar_apoio_m04.gd`, `tools/rota_m04.gd` (variáveis `ROTA_AVATAR`, `ROTA_CONTROLE`, `M04_OUT`, `M04_CURTO`) e `tools/captura_m04.gd`. O passo "M04" do job `testes` roda portas, bloqueios, apoio e as quatro rotas. Espelho local: 86 passos do job `testes` e 4 passos renderizados do job de costa, 0 falhas (`logs/espelho_ci_*.log`).

## Pendências desta missão

- Teste físico em Android (dedo real, cancelar, troca de comando) e jogo de Yan.
- Morador parado na chegada: sai pela rotina em até 0,3 s nos casos testados; não foi forçado.
- Toques corretivos: contar e classificar em aparelho.
- Tinturaria com 16 células sem pixel, nenhuma alcançável.
- Aprovação visual do lote 20 e 21 e das fachadas, que seguem com Yan (inclui Teo assentado e reserva do Bento).
