# M09 · Mira, solo de outono e custo do quadro

PR [#42](https://github.com/yphelipe/Ilha-Viva/pull/42) · 17/12/2026 · base a265e748 · desempenho e toque 66ac5007 · cultivos 11d8ab3c. **Parcial.** Faltam o parecer visual de Yan e a partida livre com uma pessoa no S23. Sem merge. As demais missões conservam seu estado.

[Filme novo em História](producao/m09p/plantio.mp4) · [Logs e CSV por quadro](producao/m09p/perfil.zip) · [18 pares da rodada anterior](M09_REVISAO.md) · [CI, emulador, pacote e resultados da revisão no PR](https://github.com/yphelipe/Ilha-Viva/pull/42).

## O que mudou na partida

- Tocar na cerca ou no tronco com a enxada já não oferece lavrar outra célula livre à frente. A prévia identifica o bloqueio e não gasta energia. O próximo gesto substitui a recusa. Uma confirmação legítima de rega não desaparece antes da hora. Com o regador, a indicação acompanha a margem tocada, inclusive quando ela fica de lado. A água congelada não enche o regador. O poço continua utilizável.
- As faces das pedras soltas conservam mais contraste sobre a argila. Água, sulcos, vizinhos e relevo continuam com a mesma escala. A colheita não repõe a pedra removida.
- A semente de abóbora já aparecia como um vegetal de 22 × 26 px. Milho e mandioca também ultrapassavam o espaço entre o pé de plantio e a linha anterior. Agora as três espécies começam com o sinal de semeadura de 8 × 8 já usado no nabo e na batata-doce. Cada uma revela seu próprio primeiro broto após o crescimento. A textura de cada fase permanece em escala nativa. Nenhum ajuste no save, nos dias de cultivo ou na economia. A correção vale para as consultas de estágio na roça e na estufa.
- Sem arte nova ou débito. Recurso PixelLab em uso no projeto desde antes desta comparação, `sprites/cultura_nabo_0`, registro `A_cultura_nabo_0x`, SHA-256 começa em `ca498d7064cc`. O manifesto ainda o classifica como candidato. O auditor de culturas reportou 6 culturas, 23 referências, zero defeitos de cadastro e 23 pendências visuais. Nenhuma promoção de arte. Último saldo registrado de 152,6, sem nova consulta.

## Godot 4.6.3 · tempos de parede em ms

Mediana / p95, percentil pelo posto superior. A é a265e748 e B é 66ac5007. Mesmo Godot Linux com Xvfb, OpenGL Compatibility, Mesa 25.0.7 llvmpipe, áudio Dummy e 1170 × 540. Sem sincronização vertical disponível. O ensaio usa a mesma partida com três nabos, obtida pelos controles em Vida Livre. A correção seguinte em 11d8ab3c muda somente a tabela de outros três cultivos e suas provas. As medidas se referem à versão identificada em cada ensaio.

| Fase e medida | A | B |
|---|---:|---:|
| Título · controlador | 0,023 / 0,083 | 0,019 / 0,048 |
| Título · preparação | 0,278 / 1,422 | 0,257 / 1,566 |
| Título · renderização | 38,237 / 71,521 | 7,435 / 18,142 |
| **Título · quadro completo** | **38,807 / 73,377** | **7,779 / 18,561** |
| Caminhada · controlador | 1,663 / 2,849 | 1,650 / 2,978 |
| Caminhada · preparação | 0,567 / 1,867 | 0,351 / 1,627 |
| Caminhada · renderização | 30,980 / 52,077 | 28,358 / 49,969 |
| **Caminhada · quadro completo** | **33,245 / 55,358** | **30,883 / 54,236** |

Seis pares alternados AB, BA, BA, AB, AB, BA. Por versão, 720 quadros no título e 1.260 em movimento. Cada execução usa passo simulado de 50 ms, 60 quadros de aquecimento após Continuar, uma ida e volta descartada e seis travessias por toque entre (14,11) e (7,11), de 35 quadros cada. A coleta vai da entrada no controlador ao sinal frame_post_draw. Separamos a execução de _process, o restante até frame_pre_draw e o intervalo entre os sinais de desenho. Cada soma foi conferida por linha. Os percentis das colunas não são aditivos. Esse recorte inclui esperas do motor e não isola GPU, apresentação no monitor ou tempo do dedo até a tela.

| Par | Título A | Título B | Marcha A | Marcha B |
|---|---:|---:|---:|---:|
| 1 | 40,70 / 68,39 | 7,60 / 14,72 | 34,92 / 62,31 | 31,48 / 53,56 |
| 2 | 37,76 / 48,80 | 10,36 / 18,56 | 34,12 / 73,58 | 30,93 / 52,05 |
| 3 | 41,73 / 87,13 | 8,06 / 13,42 | 34,49 / 48,76 | 31,55 / 54,54 |
| 4 | 43,87 / 75,49 | 7,35 / 9,88 | 30,52 / 52,79 | 33,28 / 57,72 |
| 5 | 36,83 / 48,76 | 7,46 / 26,89 | 32,47 / 49,77 | 27,94 / 45,93 |
| 6 | 37,54 / 54,70 | 9,84 / 22,16 | 31,53 / 49,68 | 30,88 / 60,49 |

O título melhorou nos seis pares. Na marcha a mediana melhorou em cinco e o p95 em três. A queda agregada de 7,1% na mediana e 2,0% no p95 da marcha não demonstra redução consistente dos picos. O custo de renderização ainda predomina.

### Abertura separada da permanência no título

| Mesmo ensaio, seis aberturas por versão | A | B |
|---|---:|---:|
| Criação e montagem da cena | 363,5 / 398,4 | 371,7 / 960,6 |
| Preparação até o primeiro desenho | 698,7 / 807,8 | 682,6 / 1.179,9 |
| Intervalo do primeiro desenho | 193,0 / 206,3 | 216,9 / 350,9 |
| Montagem até o primeiro frame_post_draw | 1.265,9 / 1.377,4 | 1.281,8 / 2.491,4 |
| Continuar até a primeira cena carregada | 86,2 / 136,0 | 103,7 / 106,0 |

O máximo da série 02 chegou a 2.491,4 ms, com aumento nas três etapas. Mantivemos a amostra. Fizemos também dez pares curtos BA / AB, cinco blocos. Abertura A 1.259,1 / 1.726,1 ms e B 1.224,0 / 1.510,1. No primeiro quadro seguinte, 50,92 / 62,96 e 10,41 / 16,85. Após três quadros, Continuar A 83,71 / 125,85 e B 89,71 / 99,12. Em ambas as séries o p95 de abertura é o máximo. A abertura não inclui inicialização do executável ou leitura prévia do script. A mediana de Continuar aumentou em ambas. Não há evidência de abertura consistentemente mais rápida.

### Intervenções

A fazenda pausada era desenhada a cada quadro por trás do título. Conservamos o quadro iluminado na memória apenas durante essa pausa. O fundo, inclusive a água, fica imóvel. Os botões e o aviso de save inválido continuam interativos. A primeira composição do fundo precede por um quadro a exibição dos botões. Mudança de tamanho refaz a imagem. As camadas reaparecem na saída. As chamadas de desenho do título caíram de 341 para 6.

Na caminhada, cada sombra de cenário ou lavoura desenhava dois contornos. As duas formas agora ocupam uma malha por par de raios e mantêm a ordem de profundidade no pé. A prova de 75 formas passou de 150 para 75 chamadas com erro máximo zero. A barra de ferramentas só solicita redesenho quando os dados mudam. A passagem desenha apenas os trechos ocupados. Na marcha a mediana de chamadas caiu de 323 para 263. Descartamos uma experiência de descarte de fragmentos por shader que não compensou no renderizador deste ensaio. Resolução, texturas, música e compressão permanecem.

### Reprodução

Importar os dois projetos e usar o mesmo script externo `tools/perfil_quadro_m09.gd` em ambos, com pastas de save exclusivas. Gerar `M09_PERF_SLOT` com `tools/perf_android_m09_slot.gd` uma vez. SHA-256 do save desta prova `00fb6b558246c463012621e698887e65a8c9eaf68031b376560fd9e0beb344b1`. Passar `ROTA_AVATAR=masculino`, `M09_OUT` e `XDG_DATA_HOME` diferentes por rodada. Usar `--resolution 1170x540 --rendering-driver opengl3 --audio-driver Dummy --disable-vsync`. No ZIP de dados, rodar `python3 tools/resumo_quadro_m09.py PASTA_EXTRAIDA` a partir da raiz do projeto para validar os CSVs. Para a série curta, colocar o script de curta ao lado de cópias de ciclo_m09.gd e encerrar_m08.gd. Executar `python3 PASTA_EXTRAIDA/breves.py PASTA_EXTRAIDA` a partir da raiz.

### Validação Android e aparelho

O fluxo de boot verifica o ARM64 assinado e compara com o artefato da execução 50059725634 (a265e748, 41.789.627 bytes). Consulte o [PR](https://github.com/yphelipe/Ilha-Viva/pull/42) para os resultados do SHA publicado. Emulador de API 35, imagem x86_64 com tradução ARM64 e renderização por software, avião ativo. Abertura de processo, carga de Continuar e intervalos entre quadros são medidos separadamente. A instrumentação de etapas internas é apenas do novo APK de teste. A base não tinha esses marcadores. Não transpor os números de llvmpipe ou do emulador para o Galaxy. ADB local sem aparelho listado. Faltam partida livre com uma pessoa, avaliação de fluidez após aquecimento e aceite visual de Yan. Pendências históricas preservadas.

## Ensaios no jogo

A suíte `tools/qa_solo_m09.sh` passou nos 17 processos. História com protagonista feminina e Vida Livre com protagonista masculino, 597 passos simulados por partida, 116 e 111 toques respectivamente. Os dois concluíram o dia 5 com três nabos, nove sementes, nove regas manuais, três canteiros regados pela chuva e seis reaberturas por partida. A repetição usou o caminho de controles do jogo, com eventos automatizados e saves isolados. A filmagem de 1.426 quadros a 20 fps mantém os mesmos marcos de ação do filme anterior. A edição para vídeo é ampliação inteira de 585 × 270 para 1170 × 540.

- As duas provas de mira reproduziram nove falhas por avatar na base e zero na correção. Em cada carreira foram exercitadas também 26 recusas. A prova com estados montados para medir cor ou colocar o avatar ao lado da cerca é separada da partida até a colheita.
- Os perfis do canteiro tiveram 48 pontos contínuos nos dois eixos e quatro alturas de contorno. Com os dois instantes da animação de rega, só a célula alvo mudou. Houve conferência dos centros dos lotes de 60, 70 e 80 células.
- Cultivos MM36, MM05 (370 verificações), MM14 (384) e batata-doce (15) passaram. A verificação de cultivos agora limita a caixa útil do grão ao sulco e confere a mudança de imagem após o primeiro crescimento. A estufa foi testada em três tamanhos e a prova de calendário fez 112 recargas.
- A comparação usa os originais pertinentes do ZIP como orientação e a própria casa como régua. A consulta à Wiki de imagens devolveu HTTP 403. Nenhuma imagem externa foi usada no jogo.

### Conferência visual dos 18 pares da M09 em a265e748

Conferi as imagens de `producao/m09r/antes` e `depois` em 585 × 270, HUD ativo. A régua foi a [varanda](producao/m05/depois/varanda610.png). No ZIP das 17h12 abri 16 para a leitura de canteiros e brotos, 24 para as passagens entre fileiras e 76 para a separação entre terra e grama. A análise é técnica. O aceite de Yan e a partida livre no S23 físico seguem pendentes.

| Par | Leitura a 1× |
|---|---|
| fileiras | Sulcos horizontais substituem torrões difusos. Diagonais separadas, sem ponte de terra na relva. |
| noite | Às 21h, a luz quente mantém o trecho regado mais escuro e as folhas legíveis. |
| vizinho | As quinas destacam o broto ao lado do jogador. O texto deixa a planta livre. |
| pedra | A dica identifica a pedra solta e as quatro unidades de energia. O braço horizontal da passagem quase se perde na argila. |
| retirada | No lugar da pedra sob a mira fica um sulco seco. A coluna de pedras ao sul permanece. |
| faixas | Seco, regado, semente seca, semente regada e broto se distinguem. O relevo continua entre pares de colunas. |
| contraste_chuva | Mesmo sob luz fria, a semente se separa do barro. A faixa seca aqui faz parte do ensaio de contraste. |
| chuva | Na partida, a chuva molha os três alvos e a meta remete ao dia seco. As pedras perdem contraste. |
| diario_chuva | A dica de voltar em dia seco cabe no painel, com progresso em 2/3. |
| dia_seco | Os brotos ficam sobre sulcos claros e a meta volta a “Regar 2/3”. |
| 00048 | As quinas deixam livre o centro da célula antes do golpe. Corredor de pedra pouco legível. |
| 00066 | Terra seca circunscrita à célula. A grama e a argila dos vizinhos ficam intactas. |
| 00096 | Os dois grãos se distinguem do sulco e das quinas, com 11 sementes no HUD. |
| 00114 | A mesma terra escurece sem alargar o recorte. A semente continua visível. |
| 00235 | Terceiro trecho seco contíguo a duas sementes regadas. Sem linha de relva na união. |
| 00522 | Três brotos compactos, com o canteiro bem marcado. A travessia de pedra se perde na chuva. |
| 01294 | Os três nabos maduros mantêm contornos próprios. A transparência sobre o pé permite acompanhar a seleção. |
| 01425 | Depois de reabrir, resta a fileira úmida contínua, sem frutos reaparecidos. |

O vídeo `producao/m09r/plantio.mp4` decodificou 1.426 quadros, 20 fps e 71,3 s, sem quadros pretos. Conferi visualmente 11 momentos intermediários. Nos oito índices documentados, ao reduzir a ampliação inteira 2× por vizinho mais próximo, o erro absoluto médio RGB no lote de 160 × 98 px a partir de (95,137) ficou entre 1,04 e 1,30 níveis de 255 em relação aos PNGs posteriores, contra 20,99 a 28,36 para os anteriores. A gravação corresponde ao ajuste de cor da M09.

Na faixa de preparo às 12h, a luma média do sulco seco foi 101,5 e a do molhado 51,1. Com luz de chuva, 76,9 e 38,0. Amostras de 12 × 12 px a partir de (98,156) e (130,156), RGB de 8 bits com pesos 0,2126, 0,7152 e 0,0722. Os 18 pares cobrem a primavera. Pedra solta é removível. As novas vistas de outono e impedimentos sólidos estão abaixo.

### Ajuste de leitura da passagem

`passagem_view.gd` atenuava pela segunda vez as juntas do atlas PixelLab da praça. A argila clara apagava a pedra solta ao sul do jogador. A correção preserva parte da sombra e reforça a opacidade das faces, com espaço para a terra aparecer nos intervalos. No primeiro ensaio, as faces ainda ficavam pouco diferenciadas. No segundo, o corredor permanece legível à chuva. PNGs, largura da passagem, plantações e toque seguem os mesmos.

| Cena | Braço horizontal anterior → revisado | Coluna anterior → revisada |
|---|---|---|
| pedra, meio-dia | 4,3 → 8,3% | 7,1 → 12,5% |
| chuva, dia 2 | 4,4 → 8,4% | 7,2 → 12,5% |
| dia_seco, dia 3 | 4,4 → 8,4% | 7,2 → 12,4% |

Métrica local de leitura da passagem, calculada por (luma média da terra − luma média da pedra) / luma média da terra. Amostras de 12 × 12 px iniciadas em (140,190) e (140,209) para o braço horizontal, (162,156) e média dos dois vizinhos (146,156) e (178,156) para a coluna. Em `faixas`, zero diferenças nos 160 × 48 pixels das três linhas de cultivo desde (96,137). O movimento da lagoa varia entre tomadas.

No Godot 4.6.3 em Linux, OpenGL com llvmpipe, passaram `margens_m09` (centros dos 60, 70 e 80 canteiros, retirada de uma pedra) e `pista_chuva_m09` (dois dias de reabertura, rega manual retomada no terceiro dia, meta cumprida).

### Leitura sazonal a 1× com HUD

A comparação de `campo` e `folhas` usou a mesma câmera às 10h, com sol, em 585 × 270. As pedras se destacam melhor sobre a argila. Os recortes de relva e as sombras da cerca se mantêm. Em `campo_outono`, dentro do lote de 160 × 96 pixels a partir de (96,57), as 2.870 diferenças ficaram nos dois braços do cruzamento. As 47 células sem pedra mantiveram todos os pixels.

| Estação | Braço horizontal | Coluna |
|---|---|---|
| Verão | 4,0 → 8,2% | 5,7 → 10,2% |
| Outono | 4,4 → 8,7% | 6,0 → 10,8% |
| Inverno | 6,4 → 11,6% | 7,8 → 13,7% |
| Primavera | 5,2 → 10,0% | 6,9 → 12,2% |

Contraste local calculado como fração da luma da terra que se perde na pedra. Cada amostra usa 12 × 12 pixels. Para a horizontal, (140,107) e (140,126). Para a coluna, (162,73) e a média de (146,73) e (178,73). No outono a luma da argila ficou em 171,4, a da pedra em 156,4, a da trilha de terra ao sul em 152,7 em (275,185) e a da relva seca em 141,9 em (258,73). A pedra é mais cinza que a trilha. Em `folhas_outono`, a pilha de (16,21) ainda encosta na vegetação à direita. A parte superior e o aviso “Juntar folhas” ficam visíveis. Os 29 × 54 pixels desde (252,110), incluindo pés e pilha, são idênticos aos de a265e748.

O teste de estações em 1170 × 540 passou em lago, lagoa, fonte e campo. No campo, excluídas as placas fixas do HUD, 331.119 pixels quentes no outono e 160.112 na primavera. Desses pixels quentes do outono, 159.542 ocupam posições verdes na primavera.

### Toque e faixas na revisão

As oito vistas de mira cobrem duas carreiras e quatro toques por protagonista. Na cerca e no tronco, a mira de terra some e surge “Espaço ocupado”. No tronco, “Regado” acima dessa indicação é a confirmação da última rega, preservada intencionalmente durante a prévia. A soltura confirma a recusa. A terra válida e a água mostram as quinas na célula tocada. A leitura do dia, da noite e da prévia vizinha preserva o pé do jogador.

Nas três faixas de teste, a luma do sulco seco e molhado mediu 101,5 e 51,1 na primavera, 76,9 e 38,0 sob luz de chuva, 101,4 e 51,1 no outono. O primeiro ensaio com abóbora revelou uma falha anterior na leitura da semente. O quadro inicial de 22 × 26 já tinha folhas e terra. Com a luz do grão, a cobertura nas fileiras vizinhas reduzia a distinção entre semente seca e regada. Nas duas regiões de 12 × 12 a partir de (162,156) e (194,156), as lumas eram 137,3 e 131,9.

Depois da correção as duas médias sob as sementes passaram para 86,1 e 52,2. O sulco seco e o molhado sem sementes mantiveram 101,4 e 51,1. O teste de outono agora exige que a primeira média sob a semente seja pelo menos 35% maior que a segunda. No primeiro par abaixo a comparação é com a mesma montagem em a265e748, incluindo os três estágios da fileira.

## Mudanças em destaque · 1×

| Prova | a265e748 | Revisão |
|---|---|---|
| Outono · semear abóbora | ![Antes](producao/m09p/antes/faixas_outono.png) | ![Depois](producao/m09p/depois/faixas_outono.png) |
| Outono · campo | ![Antes](producao/m09p/antes/campo_outono.png) | ![Depois](producao/m09p/depois/campo_outono.png) |
| Outono · folhas | ![Antes](producao/m09p/antes/folhas_outono.png) | ![Depois](producao/m09p/depois/folhas_outono.png) |
| Mira · feminino · cerca | ![Antes](producao/m09p/antes/mira_cerca_feminino.png) | ![Depois](producao/m09p/depois/mira_cerca_feminino.png) |
| Mira · feminino · tronco | ![Antes](producao/m09p/antes/mira_tronco_feminino.png) | ![Depois](producao/m09p/depois/mira_tronco_feminino.png) |
| Mira · feminino · terra livre | ![Antes](producao/m09p/antes/mira_valida_feminino.png) | ![Depois](producao/m09p/depois/mira_valida_feminino.png) |
| Mira · feminino · água | ![Antes](producao/m09p/antes/mira_agua_feminino.png) | ![Depois](producao/m09p/depois/mira_agua_feminino.png) |
| Mira · masculino · cerca | ![Antes](producao/m09p/antes/mira_cerca_masculino.png) | ![Depois](producao/m09p/depois/mira_cerca_masculino.png) |
| Mira · masculino · tronco | ![Antes](producao/m09p/antes/mira_tronco_masculino.png) | ![Depois](producao/m09p/depois/mira_tronco_masculino.png) |
| Mira · masculino · terra livre | ![Antes](producao/m09p/antes/mira_valida_masculino.png) | ![Depois](producao/m09p/depois/mira_valida_masculino.png) |
| Mira · masculino · água | ![Antes](producao/m09p/antes/mira_agua_masculino.png) | ![Depois](producao/m09p/depois/mira_agua_masculino.png) |

## Repetição dos 18 pares · 1×

| Prova | a265e748 | Revisão |
|---|---|---|
| Fileiras e diagonais ao meio-dia | ![Antes](producao/m09r/depois/fileiras.png) | ![Depois](producao/m09p/depois/fileiras.png) |
| Mesmas fileiras às 21h | ![Antes](producao/m09r/depois/noite.png) | ![Depois](producao/m09p/depois/noite.png) |
| Prévia no vizinho | ![Antes](producao/m09r/depois/vizinho.png) | ![Depois](producao/m09p/depois/vizinho.png) |
| Pedra na mira | ![Antes](producao/m09r/depois/pedra.png) | ![Depois](producao/m09p/depois/pedra.png) |
| Depois do toque | ![Antes](producao/m09r/depois/retirada.png) | ![Depois](producao/m09p/depois/retirada.png) |
| Seco, molhado, semente seca, semente regada e broto | ![Antes](producao/m09r/depois/faixas.png) | ![Depois](producao/m09p/depois/faixas.png) |
| Teste de contraste com luz de chuva | ![Antes](producao/m09r/depois/contraste_chuva.png) | ![Depois](producao/m09p/depois/contraste_chuva.png) |
| Meta sob chuva | ![Antes](producao/m09r/depois/chuva.png) | ![Depois](producao/m09p/depois/chuva.png) |
| Diário | ![Antes](producao/m09r/depois/diario_chuva.png) | ![Depois](producao/m09p/depois/diario_chuva.png) |
| Dia seco | ![Antes](producao/m09r/depois/dia_seco.png) | ![Depois](producao/m09p/depois/dia_seco.png) |
| 48 · antes da enxada | ![Antes](producao/m09r/depois/00048.png) | ![Depois](producao/m09p/depois/00048.png) |
| 66 · sulco | ![Antes](producao/m09r/depois/00066.png) | ![Depois](producao/m09p/depois/00066.png) |
| 96 · semente | ![Antes](producao/m09r/depois/00096.png) | ![Depois](producao/m09p/depois/00096.png) |
| 114 · rega | ![Antes](producao/m09r/depois/00114.png) | ![Depois](producao/m09p/depois/00114.png) |
| 235 · extensão da fileira | ![Antes](producao/m09r/depois/00235.png) | ![Depois](producao/m09p/depois/00235.png) |
| 522 · dia 2 | ![Antes](producao/m09r/depois/00522.png) | ![Depois](producao/m09p/depois/00522.png) |
| 1294 · maduros | ![Antes](producao/m09r/depois/01294.png) | ![Depois](producao/m09p/depois/01294.png) |
| 1425 · colheita recarregada | ![Antes](producao/m09r/depois/01425.png) | ![Depois](producao/m09p/depois/01425.png) |

## Perfil · 1170 × 540

| Prova | a265e748 | Revisão |
|---|---|---|
| Título | ![Antes](producao/m09p/antes/titulo.png) | ![Depois](producao/m09p/depois/titulo.png) |
| Volta pela roça | ![Antes](producao/m09p/antes/volta.png) | ![Depois](producao/m09p/depois/volta.png) |
