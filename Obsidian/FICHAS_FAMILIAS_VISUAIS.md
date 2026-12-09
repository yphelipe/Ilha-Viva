# Fichas de família visual | referência INTERNA + rigor por categoria (MM08-B, adendo do Jarbas)
Decisão do Yan (09/12/2026): a `casa_d` é a **melhor referência arquitetônica interna**; cada construção nova segue a linguagem dela, e o mesmo rigor vale para personagens, animais, vegetação, terreno, interiores e interface. "Não quero cada construção parecendo pertencer a um jogo diferente." A ficha **não aprova** nenhum ativo (aprovar é do Yan) e **não promove** a casa_d a referência de API (`ativos_referencia.json` segue por política vigente); ela é régua de comparação e insumo de método.

## 1. Arquitetura | ficha da `casa_d` (medida em 09/12/2026 sobre `godot/art/sprites/casa_d.png`)
| Atributo | Medida / regra | Como verificar |
|---|---|---|
| Tamanho útil | 106×87 px (canvas 128×104), 90 cores | `Image.get_used_rect`; `arquitetura_tests.gd` (escala relativa) |
| Perspectiva | **fachada longitudinal frontal**: parede comprida voltada ao jogador, cumeeira e beiral **horizontais**, telhado = faixa de telhas vista de cima (≈ 45 % da altura). Nada de empena/canto/isométrico | olho + prancha lado a lado; prompt da casa_d: "long wall facing the viewer straight on in orthographic front elevation" |
| Contorno | escuro quase preto, **único e contínuo** em toda a silhueta e nos detalhes | gerar com `outline="single color black outline"` (só família construção); a paleta forçada remapeia o preto para `#2c2327` |
| Textura | telhas escamadas pequenas (~6 px), toras horizontais com pontas nos cantos, base de pedra; sombreado **detalhado**, luz no canto superior esquerdo | `shading="detailed shading"`, `detail="highly detailed"` |
| Porta | ~26–32 px de altura (régua `casa.porta_h`), degraus/varanda, sobre a célula-gatilho | `arquitetura_tests.gd` (centro do gatilho dentro da porta DESENHADA) |
| Pegada | todo o corpo (telhado + parede) bloqueado, exceto a soleira | `arquitetura_tests.gd` (pixels opacos × `bloqueada`) |
| Sombra | elipse ≈ 0,4× a largura da arte, no pé | `arquitetura_tests.gd` (55–100 % da largura) |

**Receita comprovada para uma construção nova (MM08-B):** (1) escolher o tamanho relativo à casa (`regua_escala.json`: largura 0,68–0,95×, altura 0,75–1,15× para anexos); (2) desenhar o **gabarito geométrico autoral** na escala (`tools/guia_galinheiro_v2.py <escala>`: telhado-faixa, parede de toras, porta e abertura **decididas antes**, só cores da paleta autoral); (3) `gen_sprite` com `INIT_REF=<gabarito>` `INIT_STRENGTH=90`, `VIEW=side`, `OUTLINE/SHADING/DETAIL` da casa, canvas = tamanho do gabarito, `NEGATIVO` contra telhado vermelho/quadriculado/porta dupla, **uma única seed por comparação**; (4) comparar 1:1 com a casa e na cena; (5) `arquitetura_tests.gd` com a porta medida em `godot/data/portas_construcoes.json`; (6) candidato, nunca aprovado sem o Yan.

## 2. Mesmo rigor nas demais famílias (referência interna → o que medir → situação)
| Família | Referência interna | Medir / exigir | Situação MM08-B |
|---|---|---|---|
| Personagens | protagonista `fazendeira_b` (28 px, contorno tingido, 37 cores) | altura útil 27–29 px parado/caminhada, contorno tingido, paleta; lado a lado no jogo (`check_escala`, `check_personagens`, `captura_teo_candidato`) | Teo D candidato (andando em 3 direções + retrato validados em cena; Yan decide) |
| Animais | galinha (lote A) | mesma escala da protagonista (galinha ≈ 0,4×), 4 direções, sem deslizar (`chicken_flock`) | **inferior** (galinhas sem animação própria); fora do lote D |
| Vegetação | árvore/pinheiro/arbusto do lote A | altura relativa à casa e à protagonista, contorno único, 3+ variações por espécie | **inferior** (1 modelo por espécie): pendente, 8 créditos autorizados (0 usados) |
| Terreno | tileset do lote 2 | transição de borda, variação de textura, caminho com margem | **inferior em riqueza**: pendente (mesmo saldo de 8) |
| Interior | `interior_casa_d` 256×192 | mesma paleta/contorno da fachada; objetos na régua | comparável (único); outros interiores ainda não existem |
| Interface | HUD/menu de madeira (estrutura de Stardew) | ícones reconhecíveis ≤ 20 px nos slots de 24 px, moldura única | **inferior**: família de ícones ainda não validada (ver METODO §MM08) |

## 3. Regra para as próximas construções (celeiro, depósito, casa melhorada)
Mesma ficha, mesmo gabarito por escala, mesma bateria de testes; **uma amostra por construção** (nenhum lote antes de a primeira vencer a comparação com a casa e com a referência local) e **nunca repetir** os métodos já reprovados abaixo.


## Adendo MM08-C | Régua técnica da interface (candidato)
Slots de inventário e HUD 32×32, passo 34, área útil até 28×28 com margem de 2 px; catálogo compacto 21×21 com fallback textual. Nenhum PNG alterado. A carpa é amostra de encaixe 1:1; a família completa permanece inferior até comparação visual e aceite do Yan. Validação por CI/cena e celular pendentes.


## Ícones de item 32 px (MM10, candidato)
Família `icone`: pixflux 32×32, paleta da protagonista, contorno seletivo escuro-tingido, ~1 objeto de silhueta distinta, visto levemente de cima; classe `icone_item32` (14–32 px, usável 28 no slot de 32). Referência interna: carpa e tomate. Aprovados em cena: 14 itens; reprovados: caldo_peixe, adubo, semente_nabo, molho_peixe, truta. Evidência: `evidencias/mm10/prancha_icones_32.png`.

## MM11 | Fichas de arte (candidatas; paleta experimental de objetos/vegetação; NÃO aprovadas)
| Família | Ativos | Tamanho útil | Prompt-base / vista | Cena | Situação |
|---|---|---|---|---|---|
| Composteira | composteira_{vazia,ativa,pronta} | 26x27 / 24x30 / 24x29 | tábuas horizontais, terra/folhas/composto, vista frontal | junto ao galinheiro | candidata; 3,0 E + correção 1,0 |
| Reservatório | reservatorio_{cheio,vazio} | 25x28 / 25x27 | barril com aros e torneira, água/seco | ao lado do canteiro, condicional | candidata; emissor rejeitado |
| Junco/taboa | taboa_a 26x28, junco_b 26x26 | altura 1,3-1,7 m | `VIEW=side`, touceira com ou sem espigas | margem da lagoa (6 objetos) | candidata; D vegetação |
| Ninfeia | ninfeia_a 28x20 (flor), ninfeia_b 27x17 (só folhas) | achatado | `high top-down` | água interior | candidata; ninfeia_b lê mais como mancha verde, a refinar |
| Ícones 32 px | adubo 26x22, caldo_peixe 24x22, molho_peixe 20x28, truta 28x14 | <=28x28 | silhueta única centrada | mochila | candidatos; semente_nabo rejeitada (22x31) |
Comparação local com Stardew foi feita só visualmente em `qa_local_stardew/` (nunca enviada ao gerador); nenhuma família é declarada comparável sem o aceite do Yan.
