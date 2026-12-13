# Ilha Viva | A curva do rio e a tabuleta da feira

**MM38 · 12/12/2026 · Android em paisagem · YNOVIQ Studios**

[Baixar o APK ARM64 de teste](https://github.com/yphelipe/Ilha-Viva/actions/runs/49051519844/artifacts/16649861413) · [Conferir conteúdo e SHA-256](MM38_PESO.md) · [Abrir as evidências do emulador](https://github.com/yphelipe/Ilha-Viva/actions/runs/49051519844/artifacts/16650030659)

A MM38 incorpora a MM37 até `5ad4450`, inclusive a caminhada por toque e o ajuste para partidas salvas perto dos troncos. A mudança de história e áudio está em `5a2c36d`. As revisões `94d9929` e `bd61006` corrigem o encerramento do teste de áudio e a leitura do perfil padrão no emulador. Branch de integração `novo-rpg/mm38-historias`. A instalação de teste tem identificador próprio `com.ynoviq.fazenda.origens38` e mantém os arquivos da MM36 separados. Não há transferência automática de partidas entre aplicativos.

## O que muda ao escolher o perfil

Inicie no modo **História** com a introdução ligada. Os dois perfis ainda recebem a chave e visitam a cozinha. As histórias do desenho e da promessa já existiam. Agora cada lembrança tem lugar, luz e música próprios e continua com quatro ações após o primeiro epílogo. A vista da lembrança não passa horas, não move o corpo e não gasta energia. No modo **Vida livre** as tarefas de origem ficam desligadas.

| Feminino | Masculino |
| --- | --- |
| ![A Volta da Lua](evidencias/mm38/prologo_feminino.png) | ![A tabuleta da feira](evidencias/mm38/prologo_masculino.png) |
| **A Volta da Lua** começa no barco de Teo ao amanhecer. Uma menina desenhou um rio que a professora riscou. A lembrança dela pode estar certa mesmo que o braço do rio esteja seco. | **A tabuleta da feira** abre na praça ao entardecer. A placa de Almir ainda guarda a promessa de um menino de nove anos de voltar à feira. |
| Examine o barco perto da casa de Teo, leia as cartas e pesque depois de conseguir a vara. Volte ao casco quando chegar a resposta. | Examine o caixote à esquerda da mercearia, leia as cartas e envie pela caixa um produto da categoria premiada no dia de feira. Volte à placa após a resposta. |
| ![As duas margens](evidencias/mm38/escolha_feminino.png) | ![Receita de porta em porta](evidencias/mm38/escolha_masculino.png) |
| **As duas margens** leva ao segundo barco, no Rancho da Foz. Leia o bilhete, use o regador nas duas margens e termine o mapa no banco do rancho. A primeira medição define o que as crianças vão acompanhar. | **Receita de porta em porta** começa na lenha de Bento. Encontre o molde, prepare um prato no fogão de casa, publique a receita e abra o livro no banco ao lado da loja. O primeiro prato fica registrado. |
| ![Prévia do caminho para a foz](evidencias/mm38/rota_feminino.png) | ![Prévia do caminho para o secador](evidencias/mm38/rota_masculino.png) |

Em **Menu → Diário → Minha história**, toque em um dos destinos e depois em **Guiar**. Compare os caminhos à vontade. A decisão só é gravada ao usar o regador no lugar ou publicar o prato com a mão livre. Os quadros do segundo capítulo acima usam estados de teste preparados para exibir as duas opções, como no vídeo.

| Ação no mundo | Efeito após concluir o capítulo |
| --- | --- |
| Medir primeiro a Curva | O mapa da escola informa o tempo para os próximos dois dias. |
| Medir primeiro a Foz | A turma registra a pesca de hoje e a previsão de amanhã. |
| Pendurar a receita no varal da Lúcia | O caderno informa a feira, a categoria premiada e o bônus. |
| Deixar a receita no secador de Teo | Os pescadores indicam o peixe em alta e o preço de venda quando há pesca. |

As quatro consequências alteram a consulta e a resposta de um morador. São desdobramentos do capítulo, sem encerrar a carreira ou excluir atividades do outro personagem. Continuam disponíveis pesca, cozinha, criação e comércio para os dois perfis.

## A propriedade no primeiro dia e na colheita

| Primeira manhã | Outono com a lavoura de teste |
| --- | --- |
| ![Quintal no começo da carreira](evidencias/mm38/inicio.png) | ![Plantação de outono](evidencias/mm38/outono.png) |

A câmera panorâmica serve para comparar o mesmo local com a [MM36](MM36_QUINTAL.md). O canteiro não vem plantado. O exterior continua com 128 × 56 células. O acervo ainda tem três moradores com agenda e animação em cena e seis culturas. Ria participa por correspondência. A rodada não acrescentou uma região, um morador presencial nem uma família de arte. Não houve gasto de créditos de arte.

## Música e conteúdo

Os temas de abertura são **A curva de lápis**, em três tempos, e **Tinta na manga**, em quatro. A ilha ganhou ainda uma faixa diurna por estação. Na primeira manhã com a introdução habilitada, a história orienta a trilha até as 9h. Ouça os [seis temas](../godot/audio/ilha/) e consulte a [partitura reproduzível](../tools/partitura_mm38.py). O [caderno de referências](MM38_REFERENCIAS_VISUAIS.md) traz 12 cenas externas com observações de composição, percurso e enquadramento.

Compare a [medição da MM36](MM38_PESO_MM36.md) com a [medição do pacote Android](MM38_PESO.md). Os arquivos de produção do PixelLab permanecem no projeto e ficam de fora da exportação. A duração das músicas únicas, os destinos com função, as escolhas persistentes e os moradores com agenda permitem avaliar melhor a variedade de uma versão.

## Como conferir os testes

- [Projeção da cena](../tools/prologo_mm38.gd) verifica a abertura, a volta à posição original, pular, continuar e jogar sem roteiro. O ensaio filmado contém 72 quadros de cada perfil.
- [Diário](../godot/scripts/tests/diario_origem_tests.gd) compara as duas opções, o destino e a preservação da escolha. [Capítulos](../godot/scripts/tests/capitulos_origem_tests.gd) simula os quatro caminhos, salva e recarrega. Esse teste posiciona o personagem junto das interações e prepara a data da feira.
- [Caminhada](../tools/caminhada_mm38.gd) usa movimento e colisões reais entre as células exteriores. As quatro rotas somam 806 passos. O percurso até a casa termina na entrada, com o fogão verificado na simulação de capítulos.
- [Validação da trilha](../godot/scripts/tests/trilha_mm38_tests.gd) cobre seleção e troca. [Vídeo](../tools/video_mm38.py) monta a demonstração a partir de capturas do Godot e das faixas originais. O som do vídeo foi montado separadamente. O emulador usa áudio desligado.

[O CI de 94d9929](https://github.com/yphelipe/Ilha-Viva/actions/runs/49050424610) concluiu os testes, a exportação ARM64 e a abertura isolada dos recursos do APK. No Godot 4.6.3, as aberturas passaram 211 verificações, o diário 154 e os capítulos 460. O ensaio de toque foi concluído depois dos ajustes na instalação e na leitura do perfil padrão.

## Resultado do teste de 12/12/2026 no emulador

O [commit 13227a6](https://github.com/yphelipe/Ilha-Viva/commit/13227a62c73c6917a6b1ed05f866c1e2b0afefc0) passou na [CI geral](https://github.com/yphelipe/Ilha-Viva/actions/runs/49051519845) e no [teste Android](https://github.com/yphelipe/Ilha-Viva/actions/runs/49051519844). A rotina de teste termina a instalação antes de abrir o jogo. O emulador Android 15, API 35, executou o APK ARM64 em paisagem, a 1170 × 540.

- **História.** O teste abriu os dois prólogos por toque, comparou os cenários, voltou à cena da chave e conferiu o perfil de cada partida salva. Ambos começaram no dia 1 com 100 de energia e 16 de água. As quatro decisões posteriores foram exercitadas no Godot.
- **Vida livre.** Com o perfil masculino, o teste abriu o mapa e o guia, caminhou até a roça, lavrou, plantou e regou. Ao suspender o aplicativo, a partida registrou um único nabo na célula (7, 14), com solo úmido, 93 de energia e 15 de água. A retomada trouxe a mesma sessão ao primeiro plano.
- **Fluidez.** A caminhada ficou lenta. Em cinco trechos, os tempos medianos por quadro variaram de 137,68 a 146,36 ms e o percentil 95 variou de 146,21 a 179,11 ms. Os [registros](https://github.com/yphelipe/Ilha-Viva/actions/runs/49051519844/artifacts/16650030659) vêm de um emulador x86_64 com suporte a ARM64 e renderização por software. A fluidez, o som e a resposta ao toque no Galaxy S23 ainda precisam de avaliação.

A documentação, dois vídeos de [colheita e galinhas](MM37_QUINTAL.md), ensaios do Codex e coleta de logs da MM37 foram incorporados de `df1f83b`. A [comparação de 13227a6 com 44ad9f8](https://github.com/yphelipe/Ilha-Viva/compare/13227a6...44ad9f8) confirma que a pasta `godot/` permaneceu idêntica. A [próxima missão](MM39_MISSAO_CODEX.md) propõe ampliar o território e a variedade de trabalho na costa.
