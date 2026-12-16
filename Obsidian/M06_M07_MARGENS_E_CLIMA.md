# M06 e M07 · Da Lagoa à Foz e de volta no inverno

[Arquitetura e produção](M05_ARQUITETURA.md) · [Medições das viagens](producao/m06/margens.txt) · [Estações e clima](producao/m07/clima.txt) · [PR 42](https://github.com/yphelipe/Ilha-Viva/pull/42)

## M06 · Seguir a água

A trilha ao norte da Lagoa passa entre as estacas do trapiche. Na entrada pelo oeste, um bambuzal mais baixo e a taboa deslocada deixam o pé e a linha visíveis. No sul, as pedras ainda pertencem à margem. Na Foz, o desembarque tem areia em vez de uma linha de grama na água. As moitas salinas ficam do lado oposto à coleta. As mudanças usam texturas existentes em escala nativa. Não mudam os sólidos, o formato dos saves ou o estoque.

| Vista com HUD 1× | Antes · 350d81b9 | Depois · 8d98a2a5 |
|---|---|---|
| Entrada oeste, 10h10 | ![Antes](producao/m06/antes/trilha_610_1x.png) | ![Depois](producao/m06/depois/trilha_610_1x.png) |
| Entrada oeste, 21h | ![Antes](producao/m06/antes/trilha_1260_1x.png) | ![Depois](producao/m06/depois/trilha_1260_1x.png) |
| Trapiche, 10h10 | ![Antes](producao/m06/antes/lagoa_610_1x.png) | ![Depois](producao/m06/depois/lagoa_610_1x.png) |
| Trapiche, 21h | ![Antes](producao/m06/antes/lagoa_1260_1x.png) | ![Depois](producao/m06/depois/lagoa_1260_1x.png) |
| Foz, 10h10 | ![Antes](producao/m06/antes/foz_610_1x.png) | ![Depois](producao/m06/depois/foz_610_1x.png) |
| Foz, 14h | ![Antes](producao/m06/antes/foz_840_1x.png) | ![Depois](producao/m06/depois/foz_840_1x.png) |
| Foz, 21h | ![Antes](producao/m06/antes/foz_1260_1x.png) | ![Depois](producao/m06/depois/foz_1260_1x.png) |
| Coleta, 10h10 | ![Antes](producao/m06/antes/banco_610_1x.png) | ![Depois](producao/m06/depois/banco_610_1x.png) |
| Coleta, 14h | ![Antes](producao/m06/antes/banco_840_1x.png) | ![Depois](producao/m06/depois/banco_840_1x.png) |
| Coleta, 21h | ![Antes](producao/m06/antes/banco_1260_1x.png) | ![Depois](producao/m06/depois/banco_1260_1x.png) |

`tools/margens_m06.gd` fez quatro viagens contínuas com o planejador, 5.052 quadros e oito lances, considerando dois avatares e duas marés. Partidas legadas com vara, relógio em marcha, colisão e moradores ativos. A simulação resolveu cada duelo como peixe que escapou. Na checagem separada, cada posição recebeu energia e cota independentes. Foram 927 pares de pé e água livres na baixa e 928 na alta, em quatro corpos de água. Esse total é cobertura de teste. O mapa preserva seus 50 destinos.

Os apoios alcançam as duas pontas dos quatro tabuleiros, com nove estacas e variação de sombra. Em `tools/lagoa_mm45.gd` a asserção confere agora a posição e a orientação de ambos os grupos de seixos, os dois juncos e todas as demais peças. Passaram a retirada de água, o toque repetido e a volta ao lote inicial após testar ambas as ampliações. Foi preservado o estoque na regressão de 336 dias. O restante do relevo, da cachoeira e da praia ainda pede inspeção.

## M07 · Onde pescar no frio

O mapa chama a água aberta ao norte da vila de **Nascente**. A Fonte do vale é outro destino. Com a mão voltada à Lagoa congelada, a indicação considera vara, estoque e cota. Com o regador, orienta para a fonte da vila. O aviso depois do toque em A conserva a mesma orientação. No frio, a flor de nenúfar e o cardume deixam de aparecer na superfície. O gelo continua bloqueado.

| Antes | Depois com a mão | Depois com o regador |
|---|---|---|
| ![Gelo anterior](producao/m07/antes/lagoa_inverno.png) | ![Destino](producao/m07/depois/lagoa_inverno.png) | ![Água](producao/m07/depois/lagoa_regador.png) |

`tools/vistas_m07.gd` fixa o dia 11, com sol às 11h10 no HUD e câmera 1×. As duas vistas adicionais mostram chuva e luz noturna. São inspeções controladas.

| Tempo | Varanda | Acesso à água |
|---|---|---|
| Primavera | ![Varanda](producao/m07/depois/varanda_primavera.png) | ![Lagoa](producao/m07/depois/lagoa_primavera.png) |
| Verão | ![Varanda](producao/m07/depois/varanda_verao.png) | ![Lagoa](producao/m07/depois/lagoa_verao.png) |
| Outono | ![Varanda](producao/m07/depois/varanda_outono.png) | ![Lagoa](producao/m07/depois/lagoa_outono.png) |
| Inverno | ![Varanda](producao/m07/depois/varanda_inverno.png) | ![Lagoa](producao/m07/depois/lagoa_inverno.png) |
| Chuva | ![Varanda](producao/m07/depois/varanda_chuva.png) | ![Lagoa](producao/m07/depois/lagoa_chuva.png) |
| 21h | ![Varanda](producao/m07/depois/varanda_noite.png) | ![Lagoa](producao/m07/depois/lagoa_noite.png) |

[Margem chuvosa à noite](producao/m07/depois/lagoa_chuva_noite.png) · [Boia na chuva](producao/m07/depois/boia_chuva_noite.png) · [Boia com o protagonista](producao/m07/masculino/boia_chuva_noite.png) · [Gelo](producao/m07/masculino/lagoa_inverno.png) · [Regador](producao/m07/masculino/lagoa_regador.png)

`tools/clima_m07.gd` conferiu a previsão noturna contra 112 amanheceres naturais. Foram 53 dias de sol, 21 nublados, 25 chuvosos e 13 de neve. Houve recarga na virada de cada estação, sem alterar a previsão. Em toda chuva, o canteiro amanheceu molhado e a tentativa de regar preservou a água. O teste conferiu também as quatro velocidades do vento no pano, com haste imóvel, a indicação sem vara e com cota esgotada, e o lançamento e abastecimento nos destinos Nascente e Enseada em cenários locais. Dois toques no gelo não abriram duelo nem consumiram energia ou água.

## Fontes

Jornada 09:15, 45:15, 45:45 e 48:45. Nas imagens 10, 34, 62, 64 e 70 do ZIP, o espaço entre vegetação e apoio conduz à água. Nas imagens 27, 38, 56 e 83, a diferença entre luzes preserva a leitura do piso. A 83 é uma peça isolada. A comparação de movimento veio do Godot. Nenhuma imagem externa entrou no pacote. [Locais](https://stardewvalleywiki.com/Category:Location_images), [pesca](https://stardewvalleywiki.com/Category:Fishing_images) e [estações](https://stardewvalleywiki.com/Category:Season_images) retornaram 403 no proxy. A seleção de temas usou o [índice do repositório](DIRETRIZ_PERMANENTE_STARDEW_WIKI_IMAGENS.md).

## Volta de Teo

A inspeção `tools/ano_morador_m07.gd` fixa a câmera com o jogador na calçada. A rotina do próprio morador conduz Teo da margem até a entrada às 19h20 no HUD. Às 21h30 ele está em casa com a candeia acesa. Foram quatro segundas-feiras de sol, dias 8, 36, 64 e 92. Nos dias 67 e 95 ele se abriga da chuva e da neve. [Registro da agenda](producao/m07/morador/rotina.txt).

| Estação | Chegada | Alcova |
|---|---|---|
| Primavera | ![Chegada](producao/m07/morador/porta_primavera.png) | ![Alcova](producao/m07/morador/alcova_primavera.png) |
| Verão | ![Chegada](producao/m07/morador/porta_verao.png) | ![Alcova](producao/m07/morador/alcova_verao.png) |
| Outono | ![Chegada](producao/m07/morador/porta_outono.png) | ![Alcova](producao/m07/morador/alcova_outono.png) |
| Inverno | ![Chegada](producao/m07/morador/porta_inverno.png) | ![Alcova](producao/m07/morador/alcova_inverno.png) |

### Reteste da margem oeste

A CI de [3e4de7a7](https://github.com/yphelipe/Ilha-Viva/actions/runs/49924375106) detectou a raiz de `taboa3` três pixels abaixo da linha de ordenação. O corpo e a sombra agora se afastam seis pixels para o lado, mantendo a base em y = 272. A abertura na margem segue os exemplos 10 e 62. A prova `lagoa_mm45.gd` mede também a posição após ampliar e voltar ao lote inicial. O teste de apoio original permaneceu intacto.

No Godot 4.6.3, passaram os 3.677 casos de apoio, 393 de peças, 54 de soleiras e 4.273 de composição. Foram repetidas as quatro voltas do circuito, a inspeção dos três lotes e a comparação nas quatro estações. As vistas de Lagoa, trilha e varanda nesta página já mostram a correção. As vistas da Foz e do banco de coleta permaneceram iguais no código. Na prova de clima, o gelo manteve o aviso e a água aberta permitiu lançar a boia.

### A estrada do campo no degelo

Na [CI de bae94242](https://github.com/yphelipe/Ilha-Viva/actions/runs/49926633027/job/153879115432), a captura das estações terminou, mas a verificação seguinte falhou. A reprodução local mostrou o problema no campo. A terra exposta na entrada do lago ocupava uma área grande o bastante para reduzir a diferença entre a primavera e o outono. A verificação exige que os pixels quentes do cenário mais que dobrem no outono.

Abertura da margem e espaços de plantio revistos com os originais 10, 16, 24 e 62. A trilha conserva as duas estacas no norte. Na curva sul, a grama volta a entrar em trechos da estrada junto à cerca, sem alterar células de plantio, sólidos ou o eixo de circulação. As quatro comparações de cor em `tools/check_capturas_mm26.py` passaram sem mudar os critérios. A prova usa a câmera do teste, 1170 × 540 às 10h, céu limpo, HUD ativo. A tabela no início desta página mostra o jogo a 1×.

| Estação | Antes · bae94242 | Depois |
|---|---|---|
| Degelo | ![Degelo antes](producao/m07/estrada/antes_degelo.png) | ![Degelo depois](producao/m07/estrada/depois_degelo.png) |
| Outono | ![Outono antes](producao/m07/estrada/antes_outono.png) | ![Outono depois](producao/m07/estrada/depois_outono.png) |

No campo, o quociente entre pixels quentes de outono e degelo passou de 331.426 / 168.115 (1,97) para 330.713 / 156.836 (2,11). No mesmo ponto da imagem, 163.523 pixels mudaram de verde para tons quentes. As duas placas de madeira do HUD permanecem excluídas da medição, como na base.
