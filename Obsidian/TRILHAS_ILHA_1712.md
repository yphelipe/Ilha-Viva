# Trilhas da ilha • 17/12/2026

[PR 42](https://github.com/yphelipe/Ilha-Viva/pull/42) · jogo e26d84af, 32afb779, 2764dbe3, 52691a53 e 0e1078f8 sobre 7faef1dc · [Vídeo de nove percursos](producao/ilha1712/passeio.mp4) · [Mapa e guia](producao/ilha1712/ui/LEITURA.md) · [Recibos](../ledger/verificacao/ilha1712.json)

## Da varanda à Praça do Poço

Saia de casa, siga para leste pela estrada e atravesse o arco de pedra. O caminho se abre entre a venda de telhado verde e a padaria. Atravessando a praça se chega à oficina. Para ir pelo norte, suba junto à lagoa, atravesse a porteira e procure a ponte de madeira acima do moinho. A vila continua em uma só cena externa.

Abra **Mapa → Trilhas** ou **Mapa → Lista → Trilhas da ilha**. Toque num polo e escolha um vizinho para guiar a caminhada a partir da posição atual. Os dez pares valem nos dois sentidos.

| Origem | Ligações novas no guia, sem repetir o sentido inverso |
|---|---|
| Fazenda | Vila, Mata dos Baobás, Vale do Sul |
| Vila | Nascente, Mata dos Baobás, Litoral |
| Nascente | Mata dos Baobás |
| Mata dos Baobás | Serra |
| Vale do Sul | Manguezal |
| Manguezal | Litoral |

O cume da Serra em (107,4) tem rota própria. O Mirante da Mata continua em (88,15). Os 50 destinos e as duas paradas da M08 foram preservados. Três pistas dependem de observação no local e das condições da partida. Cada pista fica registrada uma vez, sem gasto de materiais ou revelação de áreas futuras.

## Primeiro ensaio 1× antes de ampliar a produção

A casa do jogador em `casa_d` tem tela de 128 × 96 e área visível de 106 × 87. Comparei os contornos escuros, luz superior, beirais, peso das telhas, dimensão do pixel e apoio junto à personagem. A primeira geração teve eixo da porta deslocado e silhueta parecida com a do galinheiro. Descartei a imagem. Na segunda, a empena à direita identifica a entrada sob as telhas verdes. O balcão coberto fica à esquerda. Os dois acessos em (49,17) e (50,17) levam ao salão exclusivo já existente. O teste de identidade passou em 250 verificações. O aceite artístico permanece com a direção.

| Referência própria | Prova da fachada em cena |
|---|---|
| ![Casa](producao/ilha1712/pilotos/varanda.png) | ![Primeiro original descartado](producao/ilha1712/pilotos/descartada.png) |
| ![Venda anterior](producao/ilha1712/antes/mercearia.png) | ![Segundo original integrado](producao/ilha1712/pilotos/mercearia.png) |

## Implantação e originais em jogo

A implantação de Jarbas em 2a12e20 e 8a4778f foi reconciliada com o mapa ativo. Os oito JPGs foram abertos na revisão 2da1896c. Serviram para distribuir massas, água e percursos. Só a arte própria do jogo foi usada como guia no PixelLab. As referências do ZIP consultadas nas frentes incluem 03, 12, 24 e 52 para circulação e escala, 10, 62, 64 e 70 para margens, 18, 45, 53, 55 e 63 para a mata e a encosta, 13, 19, 58 e 82 para navegação.

| JPG de implantação | SHA256 do original | Alteração observável | Novos PNGs de jogo com sufixo `_1712` |
|---|---|---|---|
| [ilha.jpg](https://github.com/yphelipe/Ilha-Viva/blob/2da1896c86e5d112b844cffa1a21df821d013500/Obsidian/referencias_ilha_1712/ilha.jpg) | `54d31f3e3a49eb4f06b2c161c1cbb34d7f3c6747cfe797d0e4f8f6903d8a9141` | Porteira da lagoa e saída para o desvio norte. Mantidos casa, horta, celeiro, galinheiro e pasto. | portal_lagoa |
| [vila.jpg](https://github.com/yphelipe/Ilha-Viva/blob/2da1896c86e5d112b844cffa1a21df821d013500/Obsidian/referencias_ilha_1712/vila.jpg) | `e03027fae2448f562815bbe605f4a059ac7b6145f6fd5393f697b4b055b5b59a` | Córrego, travessia dupla sobre arco, placa e chão de praça. Lúcia ganhou fachada completa. Teo e Bento mantêm soleira e toras. | arco_praca, venda_verde, poco_praca |
| [nascente.jpg](https://github.com/yphelipe/Ilha-Viva/blob/2da1896c86e5d112b844cffa1a21df821d013500/Obsidian/referencias_ilha_1712/nascente.jpg) | `005588fa934e589c15125f85608d2c3478d679041d698df980b3b697552b0a82` | Ponte acima da roda e calha na chegada da água. Preservados moinho, interior e produção. | ponte_alta, calha_nascente |
| [mata.jpg](https://github.com/yphelipe/Ilha-Viva/blob/2da1896c86e5d112b844cffa1a21df821d013500/Obsidian/referencias_ilha_1712/mata.jpg) | `bd1e354d1e033281ea895e357aed951b1173f5f6b56201dd3cf5ddc2ee05868f` | Tronco bifurcado como referência na bifurcação. Desloquei o apoio para liberar o caminho ao apiário. | baoba_duplo |
| [serra.jpg](https://github.com/yphelipe/Ilha-Viva/blob/2da1896c86e5d112b844cffa1a21df821d013500/Obsidian/referencias_ilha_1712/serra.jpg) | `8aeb844c2b79efa1bb13e5acf73f6d36de11e2a50d8c9d019e5bcda5200515a2` | Crista acima da mata com queda animada, recesso de rocha e pinguela a nordeste. | escarpa, gruta, cachoeira |
| [vale.jpg](https://github.com/yphelipe/Ilha-Viva/blob/2da1896c86e5d112b844cffa1a21df821d013500/Obsidian/referencias_ilha_1712/vale.jpg) | `8592f20e39bb146b10aafd55e71c9a7679758d5cc0b81a7f02fb0f9835c5d151` | Cerca baixa recortada acompanha o campo. Acesso à fonte e ao rancho livre. | cerca_vale |
| [manguezal.jpg](https://github.com/yphelipe/Ilha-Viva/blob/2da1896c86e5d112b844cffa1a21df821d013500/Obsidian/referencias_ilha_1712/manguezal.jpg) | `48800d5e041e0b2b1a7df3444ab2334aca96578c082ebec879b3f03481f42096` | Raízes expostas e apoios sobre o canal com duas alturas de água. | raiz_mangue, passadico |
| [litoral.jpg](https://github.com/yphelipe/Ilha-Viva/blob/2da1896c86e5d112b844cffa1a21df821d013500/Obsidian/referencias_ilha_1712/litoral.jpg) | `68b0d9e7a9d273f8c0bb526566ec00bcfcd11367a7c0c4cef19b271074cf59a1` | Ponta caminhável, tabuleiro, torre visitável de planta chanfrada, lente e cartas interativas. | frente_pier, farol, torre_piso, torre_parede, torre_lente, torre_cartas |

A topologia foi aplicada ao terreno da produção. A Mata ocupa a ligação entre Vila e Serra, ainda a leste do centro geométrico do mapa. O mangue e o litoral seguem conectados à costa antiga. Mantive as áreas agrícolas salvas e os serviços existentes. O redesenho integral das construções antigas, sobretudo o perfil semelhante da padaria e da casa apontado por `check_contorno.py`, fica em revisão. O farol ganhou fachada e interior novos. O piso, a parede com vigias, a lente e a mesa de cartas são exclusivos.

## Antes e depois em jogo

Godot 4.6.3, escala nativa 585 × 270 com HUD. As 22 posições e as condições de luz, horário e clima coincidem nos CSV [da base](producao/ilha1712/antes/cameras.csv) e [da revisão](producao/ilha1712/depois/cameras.csv). As fotos começam em posições controladas. O [filme](producao/ilha1712/passeio.mp4) reúne [nove tomadas](producao/ilha1712/depois/trechos.csv) com controle, relógio e colisões do jogo, 1.075 quadros em 53,75 s, ampliados a 2× por vizinho mais próximo.

| Local | 7faef1dc | 52691a53 |
|---|---|---|
| varanda · 10:10 | ![Anterior varanda](producao/ilha1712/antes/varanda.png) | ![Atual varanda](producao/ilha1712/depois/varanda.png) |
| mercearia · 10:10 | ![Anterior mercearia](producao/ilha1712/antes/mercearia.png) | ![Atual mercearia](producao/ilha1712/depois/mercearia.png) |
| praca · 10:10 | ![Anterior praca](producao/ilha1712/antes/praca.png) | ![Atual praca](producao/ilha1712/depois/praca.png) |
| praca poente · 18:20 | ![Anterior praca_poente](producao/ilha1712/antes/praca_poente.png) | ![Atual praca_poente](producao/ilha1712/depois/praca_poente.png) |
| porteira · 10:10 | ![Anterior porteira](producao/ilha1712/antes/porteira.png) | ![Atual porteira](producao/ilha1712/depois/porteira.png) |
| portal · 10:10 | ![Anterior portal](producao/ilha1712/antes/portal.png) | ![Atual portal](producao/ilha1712/depois/portal.png) |
| ponte · 10:10 | ![Anterior ponte](producao/ilha1712/antes/ponte.png) | ![Atual ponte](producao/ilha1712/depois/ponte.png) |
| ponte sul · 10:10 | ![Anterior ponte_sul](producao/ilha1712/antes/ponte_sul.png) | ![Atual ponte_sul](producao/ilha1712/depois/ponte_sul.png) |
| ponte poente · 18:20 | ![Anterior ponte_poente](producao/ilha1712/antes/ponte_poente.png) | ![Atual ponte_poente](producao/ilha1712/depois/ponte_poente.png) |
| nascente · 10:10 | ![Anterior nascente](producao/ilha1712/antes/nascente.png) | ![Atual nascente](producao/ilha1712/depois/nascente.png) |
| ponte alta · 10:10 | ![Anterior ponte_alta](producao/ilha1712/antes/ponte_alta.png) | ![Atual ponte_alta](producao/ilha1712/depois/ponte_alta.png) |
| moinho · 10:10 | ![Anterior moinho](producao/ilha1712/antes/moinho.png) | ![Atual moinho](producao/ilha1712/depois/moinho.png) |
| mata · 10:10 | ![Anterior mata](producao/ilha1712/antes/mata.png) | ![Atual mata](producao/ilha1712/depois/mata.png) |
| serra · 10:10 | ![Anterior serra](producao/ilha1712/antes/serra.png) | ![Atual serra](producao/ilha1712/depois/serra.png) |
| vale · 10:10 | ![Anterior vale](producao/ilha1712/antes/vale.png) | ![Atual vale](producao/ilha1712/depois/vale.png) |
| mangue baixa · 10:10 | ![Anterior mangue_baixa](producao/ilha1712/antes/mangue_baixa.png) | ![Atual mangue_baixa](producao/ilha1712/depois/mangue_baixa.png) |
| mangue alta · 14:10 | ![Anterior mangue_alta](producao/ilha1712/antes/mangue_alta.png) | ![Atual mangue_alta](producao/ilha1712/depois/mangue_alta.png) |
| mangue chuva · 14:10 | ![Anterior mangue_chuva](producao/ilha1712/antes/mangue_chuva.png) | ![Atual mangue_chuva](producao/ilha1712/depois/mangue_chuva.png) |
| litoral baixa · 10:10 | ![Anterior litoral_baixa](producao/ilha1712/antes/litoral_baixa.png) | ![Atual litoral_baixa](producao/ilha1712/depois/litoral_baixa.png) |
| litoral alta · 14:10 | ![Anterior litoral_alta](producao/ilha1712/antes/litoral_alta.png) | ![Atual litoral_alta](producao/ilha1712/depois/litoral_alta.png) |
| litoral poente · 18:20 | ![Anterior litoral_poente](producao/ilha1712/antes/litoral_poente.png) | ![Atual litoral_poente](producao/ilha1712/depois/litoral_poente.png) |
| litoral noite · 20:50 | ![Anterior litoral_noite](producao/ilha1712/antes/litoral_noite.png) | ![Atual litoral_noite](producao/ilha1712/depois/litoral_noite.png) |

### Novos apoios e visita à torre

| Chegada | Outra vista |
|---|---|
| ![travessia](producao/ilha1712/depois/travessia.png) | ![gruta](producao/ilha1712/depois/gruta.png) |
| ![farol](producao/ilha1712/depois/farol.png) | ![farol_noite](producao/ilha1712/depois/farol_noite.png) |
| ![pier_baixa](producao/ilha1712/depois/pier_baixa.png) | ![pier_alta](producao/ilha1712/depois/pier_alta.png) |
| ![sala_farol](producao/ilha1712/depois/sala_farol.png) | ![lente](producao/ilha1712/depois/lente.png) |

A primeira filmagem mostrou o rótulo de ação [sobre a lente](producao/ilha1712/pilotos/lente_anterior.png). O aviso saiu de cima do objeto e cede a vez à leitura. A tomada final foi repetida.

## Correções depois da primeira CI

[Execução e28a0eab](https://github.com/yphelipe/Ilha-Viva/actions/runs/50156982091). O teste de migração de mudas parava ao exigir a contagem do mapa anterior. A prova da MM45J parava a uma célula da pesca. A ravenala ocupava (36,15). Transferi a árvore para (33,11), protegi a aproximação nas duas margens no gerador e tratei a recarga sobre o novo tronco. [A rota voltou a pescar duas vezes nos três lotes](producao/ilha1712/qa/pesca.txt). A resolução do duelo é simulada nessa regressão.

| Antes da correção | Junto à lagoa | Ação disponível |
|---|---|---|
| ![Tronco](producao/ilha1712/pilotos/margem.png) | ![Chegada](producao/ilha1712/depois/margem.png) | ![Pescar](producao/ilha1712/depois/pesca.png) |

A prova [reconstitui a malha anterior](producao/ilha1712/qa/malha.txt), coteja os hashes das duas máscaras e verifica cada mudança. O guia tinha 5.434 células alcançáveis. Com os sólidos, a água e a soleira do farol, 101 saíram e 57 passaram a ser atendidas. Saldo líquido de −44, com 5.390 células e os mesmos 50 destinos. Uma cerca em (19,37) isolava duas posições livres. O eixo foi para (18,37), liberando a passagem por (20,37). O teste continua exigindo as seis posições sólidas das duas cercas e agora exige as três posições livres no recuo.

[As duas marés e carreiras](producao/ilha1712/qa/legado.txt) passaram. O teste do Cabo voltou para casa no dia 2 com uma flor nos dois perfis. A medição registrou 37 percursos na abertura normal e outros 37 com porteira aberta, 4.375 passos por condição. As fotos e o vídeo foram refeitos depois da correção. As folhas baixas se sobrepõem brevemente ao avatar a oeste da cerca no Vale.

### Praça e margens após a segunda CI

Na [revisão d18787c6](https://github.com/yphelipe/Ilha-Viva/actions/runs/50159499740), a placa tinha dois acessos bloqueados, entre o córrego e o hibisco. O suporte do estandarte mudou de (41,19) para (46,23), na chegada da ponte do lado da vila. Voltam a ficar livres os quatro lados. A tabuleta aparece quando a banca está vazia e o pano identifica a fruta exposta. Na vista da ponte uma ponta da placa ainda coincide com a borda da copa coral. Na loja, uma única porta humana admite aproximação por duas células. Foram observados expediente, fechamento às 21h e reposição da veneziana.

| Sem laranjas | Frutas em exposição |
|---|---|
| ![Placa](producao/ilha1712/depois/sem_exposicao.png) | ![Pano da banca](producao/ilha1712/depois/exposicao.png) |
| ![Dia com chuva](producao/ilha1712/depois/chuva_feminino.png) | ![Noite com chuva](producao/ilha1712/depois/fechada_feminino.png) |
| ![Dia com chuva](producao/ilha1712/depois/chuva_masculino.png) | ![Noite com chuva](producao/ilha1712/depois/fechada_masculino.png) |

A grade rígida da prova de sombras não comportava mais todas as formas. A montagem agora encaixa os diâmetros sem cortes. As 78 comparações deram erro máximo de 0 níveis de cor, com 156 chamadas na versão de referência e 78 na otimizada. Os [15 casos seguintes da M09](producao/ilha1712/qa/solo.txt) passaram, incluindo seis recargas por protagonista.

Na prova das margens, dois juncos tapavam cinco posições de pesca. O recuo preservou ambos e devolveu os 48 lançamentos possíveis no riacho nas duas marés. [Prova de bordas e apoios](producao/ilha1712/qa/mares.txt) com 972 pares de posição e alvo na baixa e 973 na alta, em estados isolados. Mantido o ensaio das nove estacas históricas. O atual confere seis estacas mais os dois apoios, a faixa de tábuas e a sombra do passadiço inteiriço. Quatro voltas, dois protagonistas, 5.092 quadros. A posição dos juncos mudou depois dos testes de conexão das trilhas. São vegetação sem colisão. As imagens do trecho e o ensaio das margens já usam as posições novas.

### Inverno na ligação da vila e da Serra

A prova do ciclo anual ainda esperava o desenho antigo da água. Reconstruí a malha anterior num estado separado e conferi as duas bacias célula por célula. A lagoa mantém as 43 posições e recebe 17 no canal e na calha. O riacho passa de 68 para 65 com o vão da pinguela. O teste exige as coordenadas exatas das 20 mudanças e o total de 125 células congeláveis. Pesca, rega, áudio, bloqueio no gelo e degelo passaram em Godot 4.6.3.

Use `OITO_INVERNO=1` com `tools/vistas_oito_ilha.gd`. As [22 posições de câmera](producao/ilha1712/qa/cameras_inverno.csv) coincidiram nas duas revisões. Abaixo estão as duas regiões com mudança de gelo. Ambas mostram o dia 91 às 10h10, com sol, a 1×.

| Antes · 7faef1dc | Depois · jogo 0e1078f8 |
|---|---|
| ![Ponte antes](producao/ilha1712/antes/ponte_inverno.png) | ![Ponte depois](producao/ilha1712/depois/ponte_inverno.png) |
| ![Serra antes](producao/ilha1712/antes/serra_inverno.png) | ![Serra depois](producao/ilha1712/depois/serra_inverno.png) |

### Acesso à pedra do terreiro

Na partida automatizada, uma ave chegou à posição (392,200) depois do cálculo do trajeto. A personagem parou em (383,206). A folhagem baixa é transitável. A pegada de 8 × 6 da galinha impedia avançar a (24,12).

- A prova de colisão reproduz o contato. A jogadora para, a ave sai, a jogadora avança e recolhe uma unidade de `pedra0`. O objeto some. As 15 verificações de atores passaram no Godot 4.6.3.
- Na sequência longa de obras, o teste escolhe um ponto de aproximação fora do terreiro, como na prova das ferramentas. Continua exigindo caminhar, virar, juntar a pedra com a mão, conferir o estoque e verificar o desaparecimento no mapa. Sem mudar o movimento dos animais, colisão, recursos ou saves.

### Regressão da composição da praça

A prova histórica esperava a mesma montagem modular para o poço e a última linha do PNG como soleira. A loja nova tem cinco linhas de transparência abaixo da linha de contato 91. O poço tem uma travessa com roldana onde antes havia o vão. O ensaio confere a montagem anterior em separado e verifica os hashes das duas peças ativas, escala, perfil do beiral, vão, corda, apoio da alvenaria e posição física da loja. São 3.871 verificações sem falha na prova da composição. As visitas, as 390 verificações da montagem e as 3.585 verificações dos apoios também passaram.

Na repetição da partida com o acesso à pedra corrigido, 288 verificações passaram, com 74 fotos e zero recursos de arte ausentes. O jogo exportado em 57b79627 ficou inalterado durante a revisão dos testes. A CI passa a conferir as 19 texturas também no APK do próprio fluxo de integração.

### Capim na subida da Serra · 0e1078f8

O alargamento automático do caminho cobria a grama que muda de estação perto do baobá. Retirei esse excesso e deixei a grama aparecer junto à raiz e ao banco. As duas subidas continuam visíveis. Só a composição da superfície mudou, sem nova arte, alterações de colisão ou mudança do custo de caminhar. Refiz as capturas na Mata, as vistas da Serra e o vídeo.

A regressão de cores foi repetida na câmera original do lago, com o HUD em 1.170 × 540. O quociente de pixels quentes entre outono e primavera passou de 1,82 para 2,04. A passagem de verde para quente nos mesmos pixels foi de 14,5% para 16,36%. [Lago, lagoa, fonte e campo](producao/ilha1712/qa/estacoes.txt) passaram sem mudar os limites da prova.

| be0aa333 | 0e1078f8 |
|---|---|
| ![Degelo anterior](producao/ilha1712/qa/atual_degelo.png) | ![Degelo com grama](producao/ilha1712/qa/final_degelo.png) |
| ![Outono anterior](producao/ilha1712/qa/atual_outono.png) | ![Outono com grama](producao/ilha1712/qa/final_outono.png) |

## Verificações e limites

- [História e prova sul](producao/ilha1712/qa/rotas_feminino.txt) e [Vida Livre e prova sul](producao/ilha1712/qa/rotas_masculino.txt). Seis execuções em Godot headless com saves isolados. Dez ligações × ida e volta × dois controles × dois protagonistas. Foram 6.160 transições de célula e 32 reaberturas nas quatro provas principais. As provas sul invertem as carreiras e verificam 5.390 células alcançáveis a partir do píer. Esse total mede alcance, não distância percorrida.
- [Pontes, pistas e migração](producao/ilha1712/qa/trilhas.txt). 120 travessias, 24 tentativas laterais, oito recargas, estoque compartilhado de pesca de 54 para 51 e 214 verificações de pistas. Mais quatro recargas na pinguela com [ambos os avatares](producao/ilha1712/qa/). No farol, 48 de 51 células de piso livres, todas alcançáveis.
- Guia e telas em OpenGL com 256 gestos de toque e regressão da M08. Testes da Mata 768/768 e circulação da vila 210/210. Em 444 estados de mundo, passaram 10.572 verificações de acesso. O gerador reproduz o layout byte a byte. Reproduzir com `GODOT=/caminho/godot bash tools/qa_rotas_oito.sh` após a importação.
- [APK local assinado](producao/ilha1712/qa/medidas.json), versão 78 ARM64. 41.787.672 → 41.882.676 bytes (+0,095004 MB, +0,2274%). [19 texturas distintas](producao/ilha1712/qa/texturas.json) somam 39.982 bytes comprimidos. O teste compara recibo, PNG, manifesto, remapeamento, textura importada e pixels visíveis. Sem música nova. O APK também manteve as cinco texturas da revisão do celeiro e da zebu. A prova de execução no Android desta versão fica separada do empacotamento e dos resultados da M10. Sem S23 físico.

## Conciliação PixelLab

Consulta autenticada e [21 registros individualizados](../ledger/verificacao/ilha1712.json), com custo real, SHA256, destino e avaliação. Sem compras ou recargas. A consulta final confirmou 17,6 créditos e zero pendências locais. Nenhum JPG de composição foi enviado ao gerador.

| Etapa | Originais | Integrados | Débito | Saldo |
|---|---:|---:|---:|---:|
| Pilotos da mercearia | 2 | 1 | 12 | 120,6 → 108,6 |
| Ponte de pedra, poço, portal, calha | 4 | 4 | 20 | 88,6 |
| Mata e Serra | 4 | 4 | 20 | 68,6 |
| Vale, Manguezal e Litoral | 5 | 5 | 25 | 43,6 |
| Ponte alta e interior da torre | 5 | 5 | 26 | 17,6 |
| Total | 20 | 19 | 103 | 17,6 |

Primeiro recibo `029e0d8a-0d3d-4798-92d4-f52739a36c85`, 6 créditos, fora do jogo. Fachada integrada `07d4cad8-6985-4a31-862c-8ee7ef90c6e5`, 6 créditos. O serviço recusou uma solicitação de ponte com HTTP 422 pelo tamanho do guia, sem gerar original e sem débito. A nova solicitação usou um recorte nativo da casa verificada.

## Direção de arte confirmada por Yan

A maior parte da arte das construções deve ser nova. Priorizar silhuetas, telhados, fachadas, entradas, quintais e plantas internas próprias. Reservar o reaproveitamento necessário para detalhes secundários, como ferragens e trechos de cerca. Mudar a cor de uma fachada repetida não conta como edifício novo.

Nos ambientes, variar espécies dominantes, espaçamento, agrupamentos e marcos visuais. Comparar regiões vizinhas lado a lado e percorrer as transições na escala do jogo. Registrar por construção quais partes foram criadas e quais foram reutilizadas. Usar exclusivamente PixelLab para a arte. A imagem da fazenda fornecida orienta densidade, clareza e espaços para melhorias. Produzir composição original.
