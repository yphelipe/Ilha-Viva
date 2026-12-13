# MM35 | A pé pela ilha, da primeira enxadada às histórias de origem

12/12/2026 · Base MM34-H `98cc6a9` · recuperação do trabalho `be9ee22` · jogabilidade `fe03d1d`

## Como jogar

- **Mapa** fica abaixo do menu, junto ao relógio. Também abre pela aba Mapa ou por M no teclado. O ponto azul é sua posição. Toque numa fachada ou escolha um dos 23 destinos em Lista. Confira a prévia e toque em Guiar para receber instruções enquanto anda. O guia também aceita marcas em chão acessível. Parar encerra a indicação.
- **Na roça**, escolha a enxada e toque em uma das quatro casas vizinhas ao personagem. Também dá para olhar na direção desejada e usar A. Selecione as sementes e depois o regador, repetindo no mesmo lugar. Arrastar move o personagem. O custo só entra quando a ferramenta toca o solo. O toque com a mão livre colhe a planta madura. Para adubar uma muda, use A.
- **Em História**, a entrada na casa revela o primeiro indício. Use Mapa → Pista → Guiar e examine o objeto com a mão livre. O Diário registra o que fazer depois e a hora de voltar. Uma descoberta anterior à primeira visita à cozinha também vale.
- **Em Vida livre**, pesca, cultivo e comércio continuam acessíveis sem obrigar o jogador a cumprir uma história de origem.

[![Mapa completo no Godot](evidencias/mm35/ilha.png)](evidencias/mm35/ilha.png)

| Personagem | História | Descoberta e objetivo |
| --- | --- | --- |
| Feminina | A Volta da Lua | Um desenho feito na infância leva ao barco de Teo. A investigação segue pela pesca. |
| Masculino | A tabuleta da feira | Uma promessa feita a Almir leva ao caixote da mercearia de Lúcia. Despache um produto da categoria premiada no dia de feira e durma. |

Cada percurso tem carta inicial, encontro de chegada, textos de progresso, correspondência e epílogo próprios. A economia, o restante da ilha e as profissões são compartilhados. O save preserva a origem e o ponto da história.

## O que mudou no terreno

| Antes, aviso na mira | Agora, alvo livre |
| --- | --- |
| [![Antes](evidencias/mm35/antes.png)](evidencias/mm35/antes.png) | [![Mira](evidencias/mm35/alvo.png)](evidencias/mm35/alvo.png) |

[![Dois canteiros molhados à esquerda e um seco à direita](evidencias/mm35/fileira.png)](evidencias/mm35/fileira.png)

O solo original continua sob a camada dos canteiros. Cada casa lavrada recebe quatro recortes do atlas PixelLab. Vizinhos que se tocam apenas na diagonal mantêm contornos separados. A umidade escurece o mesmo relevo e acrescenta uma fração da textura molhada. A transição dura 0,13 s. A confirmação substitui a anterior acima da barra.

Preservar o teste de pixels externos ao canteiro e as 81 configurações de cantos em `enxada_solo_tests.gd`. Arrastar, cancelar, perder foco e tocar fora do alcance não devem consumir recursos. Repetir a rega no mesmo alvo molhado também não consome água.

## Circulação

- Flores e capim baixo deixam passar. A base dos troncos e os objetos sólidos continuam com colisão. As pontas da cerca terminam onde acaba a parte sólida. Obras mostram o limite da área ocupada até a conclusão.
- Reposicionamos o pandano perto do barco de (52, 43) para (53, 43). A migração testa a posição de quem salvou no novo tronco. A pedra do Pedral pode ser recolhida e o capim que estava sob o galinheiro mudou de lugar.
- Mantivemos as mudanças no gerador da vila e do vale. Ao regerar, conferir o caminho sul, o barco, o Pedral, as soleiras e o cercado da fazenda.
- O guia do jogo alcançou 4.110 casas após retirar os recursos coletáveis. (100, 33) e (101, 32) são ilhotas isoladas no mar. Esse resultado mede conectividade pelo centro das casas. Para testar o volume dos pés perto das bordas usamos percursos adicionais a 20 e 60 quadros por segundo.

## Evidência da versão jogável

Godot 4.6.3 em [execução com renderização](https://github.com/yphelipe/Ilha-Viva/actions/runs/49042608656/artifacts/16645697646). Capturas a 960 × 540. O teste anterior de desempenho parava por exigir quatro páginas em Recuperação. O teste segue até o final com cinco páginas em Recuperação, quatro em Clássico e 25 ciclos de menus incluindo o mapa.

| Teste | Resultado observado |
| --- | --- |
| circulacao_vila | 203 verificações, 46 travessias, 7 passagens de porta, zero falhas |
| mapa_ilha | 2.182 verificações, zero falhas |
| historia_origens | 149 verificações, zero falhas |
| enxada_solo | Ciclo do canteiro até a colheita, continuidade visual, reabastecimento e persistência passaram |
| flow_touch local | 128 verificações, zero falhas no Godot 4.7.2 |

Para repetir os quatro primeiros, seguir a etapa MM35 em [ci.yml](../.github/workflows/ci.yml). Para a partida automatizada no emulador, ver [percurso_android_mm35.py](../tools/percurso_android_mm35.py) e [smoke_android_boot.sh](../tools/smoke_android_boot.sh). A primeira execução no emulador mostrou o tutorial de tela cheia do Android sobre uma janela sem resposta do launcher. As imagens idênticas e a ausência de save invalidaram a partida naquela execução.

## Referência e limites

[stardewids](https://github.com/MateusAquino/stardewids) cataloga IDs por tipo de item. Pode servir para pensar em uma busca no catálogo da fazenda. O código da enxada, as colisões, o mapa e as histórias desta versão pertencem ao projeto. Nenhum ativo foi importado desse repositório. Sem geração paga ou promoção de pilotos rejeitados. Manter as travas da MM34. A avaliação artística e a fluidez no Galaxy S23 seguem em aberto.

## Ensaio de toque em formatos diferentes

O [registro local](evidencias/mm35/percurso_local.txt) cobre 960 × 540, 1080 × 540 e 1170 × 540, com passos de movimento a 6, 10, 20, 30 e 60 Hz simulados. O cenário usa a mesma sequência de controles de `percurso_android_mm35.py` via eventos de toque da janela do Godot. Cada arrasto dura cerca de 1,05 s. As ferramentas avançam em passos de 0,05 s. As 15 combinações abriram o mapa, ativaram o guia da mercearia, chegaram ao campo e registraram uma única plantação de nabo regada. Isso testa coordenadas e lógica de entrada. A taxa de quadros do aparelho exige medição própria.

A [CI da jogabilidade](https://github.com/yphelipe/Ilha-Viva/actions/runs/49042608656) passou em testes e APK, com `QA_FIM falhas=0` e `PERF_TESTES_OK`. Após 25 ciclos o total de nós ficou em 2.707, com a contagem de objetos variando de 4.586 para 4.609.

## Diagnóstico no Android

Na segunda execução, o emulador reportou 120 quadros, zero chamadas de desenho e falhas ao compilar programas GLES3 do Canvas e de cena. A captura mostrava apenas a cor de fundo. O erro `GL_MAX_FRAGMENT_UNIFORM_VECTORS (261)` também está descrito no [relato do Godot](https://github.com/godotengine/godot/issues/109550). O fluxo de teste passou a usar o [modo swangle do emulador Android](https://developer.android.com/studio/run/emulator-acceleration), com 1.170 × 540. A configuração do renderer no jogo continua a mesma. O teste agora rejeita as duas capturas defeituosas, confere erros de shader e exige o cultivo salvo. Esse diagnóstico se limita ao emulador usado.

## Partida confirmada no APK MM35-D

Versão `6f64531` · [Android API 35](https://github.com/yphelipe/Ilha-Viva/actions/runs/49043675089) · [APK testado](https://github.com/yphelipe/Ilha-Viva/actions/runs/49043675089/artifacts/16645794868) · [capturas e logs](https://github.com/yphelipe/Ilha-Viva/actions/runs/49043675089/artifacts/16646228699) · [CI completa desta revisão](https://github.com/yphelipe/Ilha-Viva/actions/runs/49043675153).

O jogo é o da MM35-B. Na MM35-C isolamos a instalação e melhoramos a preparação do teste. A MM35-D altera apenas o fluxo e as verificações do emulador. Para repetir, usar o APK de Android boot acima. O fluxo geral de CI gera outra assinatura de depuração.

- **Ilha Viva MM35** usa `com.ynoviq.fazenda.mapa35`. Esta instalação guarda um save próprio. Preservar o aplicativo anterior e sua partida.
- A compilação de depuração tem 32.686.819 bytes, somente ARM64, 2.874 ativos verificados e nenhum script de testes no pacote. Conferimos a integridade dos arquivos, a assinatura APK v2 e o mesmo SHA-256 registrado antes de instalar no emulador.
- SHA-256 `56f50fe93e46908687cf1e699acc20ecbae3f83acea2ff59fd31a29a41e1a7e5`.
- Toques no perfil masculino, Vida livre, Clássico, introdução pulada. O mapa abriu, a mercearia foi selecionada e Guiar voltou à fazenda com a direção no HUD. O analógico levou o personagem à beira da roça. Enxada, semente e regador atuaram pelo botão A. Após suspender o jogo, o [save lido no emulador](evidencias/mm35/android/percurso.json) confirmou uma única casa em (7, 12) lavrada e molhada com nabo, energia 93 e água 15. A partida gerou `ANDROID_CULTIVO_OK`.
- O emulador de CPU x86_64 com tradução ARM64 e GPU por software mediu mediana de 249,75 ms e p95 de 368,73 ms nos 120 quadros iniciais, com 344 chamadas de desenho na amostra final. A abertura foi lenta. O resultado valida o funcionamento desse percurso, sem demonstrar fluidez no S23. Houve recompilação do cache de shader. Não voltou a ocorrer a falha de ligação do programa gráfico.
- As duas histórias e o ciclo até a colheita foram testados no Godot no computador. A partida automatizada no Android cobriu o modo Vida livre até salvar o canteiro regado.

| Rota selecionada na mercearia | Última rega no Android |
| --- | --- |
| [![Trajeto no mapa](evidencias/mm35/android/destino.png)](evidencias/mm35/android/destino.png) | [![Roça no Android](evidencias/mm35/android/regar.png)](evidencias/mm35/android/regar.png) |

[Mapa aberto no emulador](evidencias/mm35/android/mapa.png)
