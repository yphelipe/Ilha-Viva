# Da clareira à queda e do Vale ao farol

Revisão do PR 42 em `b3bc8fa2`, sobre `f97adef9`. [Vídeo de 58 segundos](producao/ilha1812/percursos.mp4) · [nove trechos e posições](producao/ilha1812/trechos.csv) · [testes e medições](producao/ilha1812/qa). Aceite visual aberto.

## O que procurar na partida

Pelo mapa, marque Mata e procure o baobá de tronco duplo junto ao banco. Suba à esquerda das raízes pelo braço do apiário ou à direita pela margem. No alto, siga o curso de água até a pinguela. Os degraus reencontram a clareira. No Vale, a seta aponta para o rancho. Os livros nas margens mostram o que recuperar. Depois de plantar e dormir, cada trecho ganha sua vegetação. No litoral, a areia pisada separa a subida ao farol da descida ao píer.

A câmera antes parava no limite norte. Da gruta ainda dominavam a tela as mesmas copas e telhados da clareira. Agora a vista acompanha o desnível e a curva do rio. O fundo a montante da queda é paisagem fora da malha. Mantive o cume (107,4), a casca (103–105,10), a passagem sobre a água (111–113,5) e as duas trilhas. A cobertura de água termina em espuma sob as tábuas. A grama avança pelos ombros do caminho. O baobá permanece visível na borda inferior da subida. A casa verde sai do quadro do cume.

## Confronto com os oito estudos e a casa

[Originais de implantação, 2da1896c](https://github.com/yphelipe/Ilha-Viva/tree/2da1896c86e5d112b844cffa1a21df821d013500/Obsidian/referencias_ilha_1712) e [catálogo do ZIP](MM40B_83_REFERENCIAS.md). A Wiki por tema devolveu HTTP 403 no túnel de acesso. Não entrou arte das referências no jogo. Nenhum sprite esticado, PNG novo, débito ou solicitação de geração. Foram conferidos [35 hashes de peças do acervo](producao/ilha1812/qa/acervo.csv). Os pisos de grama, água e areia usam os materiais já ativos do mapa. O [último recibo da frente](../ledger/verificacao/ilha1712.json) registra 17,6 créditos.

| Estudo e originais de apoio | Leitura na escala da casa do jogador e diferença remanescente |
|---|---|
| Ilha e Fazenda · 03, 24, 52 | A varanda é a régua imóvel. Mesmos pixels nas duas capturas. As pontes e o acesso ao vale permanecem nas mesmas células. |
| Vila · 03, 06, 07, 12, 51, 52, 83 | A fachada amarela é a padaria. Madeira sob as telhas, apoios laterais, vitrine separada e juntas alternadas fecham 60 vazamentos de transparência. A porta preserva seus 26 × 43 pixels. Falta dar ao oitão e ao contorno a definição da casa. |
| Nascente · 10, 62, 70 | O moinho e a ligação superior continuam visíveis na curva da margem. A intervenção é no encontro com a Mata. A fachada ainda perde volume de pedra em relação à casa. |
| Mata · 18, 45, 55 | O baobá continua sendo o ponto de leitura. Vegetação ao pé do tronco, marca do apiário e bordas de caminho interrompem a faixa de chão junto ao mirante. O apiário ainda precisa de desenho próprio mais detalhado. |
| Serra · 18, 45, 53, 63 | A crista, o leito superior, os dois lances de subida e a espuma são visíveis a 1×. A passagem é baixa sobre a água. O estudo tem uma ponte suspensa e um panorama mais amplo. |
| Vale · 10, 24, 52, 70 | Quatro placas viraram dois livros de recuperação, catálogo central e seta do rancho. O feno assenta na cerca. A curva recebe juncos e as pontas papiro e bambu conforme o plantio. Os três lotes conservam os alvos do mapa. O pasto ainda ocupa menos espaço que no estudo. |
| Manguezal · 10, 64, 70 | A ligação às passarelas conserva o traçado e as duas marés. O que muda aqui é a borda de recuperação no limite com o Vale. O observatório maior do rascunho continua ausente. |
| Litoral · 10, 62, 64, 70 | Grupos de restinga, areia compactada, costão, apetrechos ao pé da torre e mourões que submergem 6 px. As nove células do deque ficam livres. Falta canoa flutuante validada. O casco sobre cavaletes não serve para navegar. |

### Próximos redesenhos de fachada

A [régua de traço](producao/ilha1812/qa/traco.txt) mede PNGs, sem inferir aceite. A casa tem 90 cores e 43% de semelhança horizontal. O original da padaria tem 21 e 78%. Na textura montada no Godot, os recortes de marcenaria e cerâmica mudaram esses indicadores de 22 para 25 cores e de 70,53% para 62,51%. A diferença de contorno persiste.

Priorizar padaria, moinho, cabana, entreposto, tinturaria, secagem e trançado. Também ficaram abaixo da referência apiário, cura, estufa, estufim e ruína. A mercearia verde tem 77 cores e 32% de semelhança. A triagem de números não resolve a avaliação de forma, luz, uso ou pertencimento ao lugar.

## Provas e limites

- [Dez ligações](producao/ilha1812/qa/qa.txt) percorridas nos dois sentidos por ambos os protagonistas, por toque e analógico. 80 sentidos, 6.160 mudanças de célula, 32 reaberturas. Cada execução começa pela criação de carreira. Os dois circuitos complementares do sul verificam 50 destinos, 5.390 células no guia, duas marés e farol.
- [120 travessias](producao/ilha1812/qa/centro_ilha_colisoes.txt), 24 investidas laterais e oito retomadas. [Pistas](producao/ilha1812/qa/pistas_ilha_tests.txt) com 214 verificações. [Apoios](producao/ilha1812/qa/apoio_cenario_tests.txt) com 3.585 e [composição da vila](producao/ilha1812/qa/composicao_vila_tests.txt) com 3.865. As quatro âncoras físicas dos juncos foram restauradas após o ensaio detectar uma divergência.
- [Subida feminina](producao/ilha1812/qa/feminino.txt) e [masculina](producao/ilha1812/qa/masculino.txt) em janela, desde saves de teste junto à gruta. 184 paradas com inversão de sentido, oito recargas. O vão leste foi recortado até x115 para liberar o pé. [Ensaio anterior ao recorte](producao/ilha1812/acessos/curva_antes.png) · [final no mesmo passo](producao/ilha1812/acessos/crista_feminino_toque_115.png) · [atrás da copa](producao/ilha1812/acessos/crista_masculino_analogico_122.png) · [escada oeste](producao/ilha1812/acessos/escada_masculino_analogico_102.png) · [escada leste](producao/ilha1812/acessos/escada_feminino_toque_107.png).
- [Vale](producao/ilha1812/qa/vale_ilha_marcos.txt) com 292 verificações dirigidas e recursos de ensaio para reproduzir restaurações e obras. [Trecho recuperado](producao/ilha1812/acessos/restaurado.png). [Produção e retorno](producao/ilha1812/qa/retorno.txt) por controles desde o plantio em quatro percursos. Venda de broa por 360, 148 transições de sala e abertura dos dois lados da mercearia. Os roteiros e preços dos moradores, os identificadores, a malha lógica e o formato dos saves permanecem inalterados.

- [Sazonalidade](producao/ilha1812/qa/estacoes.txt) na revisão final. O lago conserva 202.532 pixels quentes no outono e 93.775 na primavera, razão 2,16. A transição de verde para quente cobre 106.106 pixels. A cena do gelo também passou.

## Caminhada

Flores e 12 árvores do pomar repetiam consultas mesmo sem colheita ou passagem do dia. A versão medida em janela, b3bc8fa2, comparava data, prazo, mapa e conteúdo da coleta. A correção 3f0542ab está descrita no fim desta página. Ao voltar de um interior a visibilidade é reconstruída. Na carreira guiada, o HUD pede só a primeira linha do diário. Na livre, pula a consulta. [2.318 verificações de safra e prioridades](producao/ilha1812/qa/safra_caminhada.txt).

[Valores em microssegundos por quadro](producao/ilha1812/qa/quadros.csv) · [mediana e p95 por rodada](producao/ilha1812/qa/mediana_p95.txt). `tools/perfil_quadro_m09.gd` no Godot 4.6.3 em janela, OpenGL com llvmpipe, 585 × 270, três threads de renderização por software, passo lógico de 50 ms, apresentação sem VSync. A é f97adef9 e B é b3bc8fa2. Sequência AB, BA, AB em processos e saves isolados, depois de encerrar a gravação. Mesmo save de três nabos, mesmo SHA256 na imagem de retorno. Após 60 quadros parados e dois percursos de aquecimento há seis trechos de 35 quadros. Total de 630 quadros em marcha e 360 no título por versão.

| Janela no computador, ms | Mediana base → atual | p95 base → atual |
|---|---:|---:|
| Processamento durante a marcha | 1,526 → 1,305 | 2,472 → 1,986 |
| Preparação | 0,277 → 0,280 | 0,981 → 0,808 |
| Retorno da renderização | 12,455 → 12,288 | 17,665 → 17,842 |
| Quadro da caminhada | 14,432 → 14,031 | 20,983 → 20,383 |
| Quadro do título | 3,877 → 3,288 | 9,974 → 8,095 |

O processamento caiu nas três rodadas. O quadro completo melhorou no agregado, mas foi mais lento em duas das três comparações pareadas. O p95 do retorno da renderização subiu 0,177 ms. A renderização por software continua dominante. Uma sondagem durante a filmagem deu 16,741 → 16,899 ms de mediana e 29,523 → 33,395 ms no p95, sob carga concorrente. Estes tempos medem o retorno do motor no trecho da lavoura. Android tem medição independente no PR. Sem ensaio físico no S23.

## Comparações 1× com HUD

Godot em janela 585 × 270, primavera 11, mesmas poses, clima e luz por par. A câmera segue o jogo. Nos cinco pares publicados com deslocamento na subida, o terceiro quadro mantém a câmera antiga para isolar o terreno. [Base](producao/ilha1812/antes/cameras.csv), [controle com câmera da base](producao/ilha1812/fixa/cameras.csv) e [jogo](producao/ilha1812/jogo/cameras.csv) cobrem 40 vistas. A varanda tem o mesmo hash nas duas versões. As posições iniciais das fotos e dos nove trechos de vídeo são dirigidas. O movimento dentro de cada trecho usa os controles do jogo. A prova contínua das dez rotas usa partidas independentes.

Para repetir em diretórios vazios e saves separados, execute `tools/vistas_oito_ilha.gd` com `ROTA_AVATAR=feminino OITO_REVISAO=1 OITO_NOVO=1 OITO_OUT=/tmp/vistas`, resolução 585×270 e `--fixed-fps 20`. Adicione `OITO_CONTROLE=1` para as vistas fixas ou `OITO_FILME=1` para os quadros de movimento. A gravação preserva os 20 quadros por segundo com ampliação inteira de apresentação. Use `GODOT=/caminho/godot bash tools/qa_rotas_oito.sh` para as dez rotas.

### Casa e escala de partida

| f97adef9 | Revisão em jogo |
|---|---|
| ![Antes](producao/ilha1712/depois/varanda.png) | ![Depois](producao/ilha1712/depois/varanda.png) |

### Vila e Praça do Poço

| f97adef9 | Revisão em jogo |
|---|---|
| ![Antes](producao/ilha1712/depois/praca.png) | ![Depois](producao/ilha1812/jogo/praca.png) |

### Vista na travessia

| f97adef9 | Revisão em jogo |
|---|---|
| ![Antes](producao/ilha1712/depois/ponte.png) | ![Depois](producao/ilha1812/jogo/ponte.png) |

### Padaria ao sol

| f97adef9 | Revisão em jogo |
|---|---|
| ![Antes](producao/ilha1812/antes/padaria.png) | ![Depois](producao/ilha1812/jogo/padaria.png) |

### Padaria na chuva

| f97adef9 | Revisão em jogo |
|---|---|
| ![Antes](producao/ilha1812/antes/padaria_chuva.png) | ![Depois](producao/ilha1812/jogo/padaria_chuva.png) |

### Padaria à noite

| f97adef9 | Revisão em jogo |
|---|---|
| ![Antes](producao/ilha1812/antes/padaria_noite.png) | ![Depois](producao/ilha1812/jogo/padaria_noite.png) |

### Nascente

| f97adef9 | Revisão em jogo |
|---|---|
| ![Antes](producao/ilha1712/depois/nascente.png) | ![Depois](producao/ilha1812/jogo/nascente.png) |

### Roda e curva da Mata

| f97adef9 | Revisão em jogo |
|---|---|
| ![Antes](producao/ilha1712/depois/moinho.png) | ![Depois](producao/ilha1812/jogo/moinho.png) |

### Chegada ao mirante

| f97adef9 | Revisão em jogo |
|---|---|
| ![Antes](producao/ilha1812/antes/mirante_mata.png) | ![Depois](producao/ilha1812/jogo/mirante_mata.png) |

### Clareira do baobá

| f97adef9 | Revisão em jogo |
|---|---|
| ![Antes](producao/ilha1712/depois/mata.png) | ![Depois](producao/ilha1812/jogo/mata.png) |

### Degraus e bifurcação · [Revisão com câmera antiga](producao/ilha1812/fixa/escadaria.png)

| f97adef9 | Revisão em jogo |
|---|---|
| ![Antes](producao/ilha1812/antes/escadaria.png) | ![Depois](producao/ilha1812/jogo/escadaria.png) |

### Leito superior e cascata · [Revisão com câmera antiga](producao/ilha1812/fixa/serra.png)

| f97adef9 | Revisão em jogo |
|---|---|
| ![Antes](producao/ilha1712/depois/serra.png) | ![Depois](producao/ilha1812/jogo/serra.png) |

### Pista noturna · [Revisão com câmera antiga](producao/ilha1812/fixa/gruta_noite.png)

| f97adef9 | Revisão em jogo |
|---|---|
| ![Antes](producao/ilha1812/antes/gruta_noite.png) | ![Depois](producao/ilha1812/jogo/gruta_noite.png) |

### Travessia sobre a espuma · [Revisão com câmera antiga](producao/ilha1812/fixa/pinguela.png)

| f97adef9 | Revisão em jogo |
|---|---|
| ![Antes](producao/ilha1812/antes/pinguela.png) | ![Depois](producao/ilha1812/jogo/pinguela.png) |

### Ombro leste · [Revisão com câmera antiga](producao/ilha1812/fixa/orla.png)

| f97adef9 | Revisão em jogo |
|---|---|
| ![Antes](producao/ilha1812/antes/orla.png) | ![Depois](producao/ilha1812/jogo/orla.png) |

### Leitura dos lotes

| f97adef9 | Revisão em jogo |
|---|---|
| ![Antes](producao/ilha1812/antes/placas.png) | ![Depois](producao/ilha1812/jogo/placas.png) |

### Rancho e pasto

| f97adef9 | Revisão em jogo |
|---|---|
| ![Antes](producao/ilha1712/depois/vale.png) | ![Depois](producao/ilha1812/jogo/vale.png) |

### Margem do rio

| f97adef9 | Revisão em jogo |
|---|---|
| ![Antes](producao/ilha1812/antes/vau.png) | ![Depois](producao/ilha1812/jogo/vau.png) |

### Restauração

| f97adef9 | Revisão em jogo |
|---|---|
| ![Antes](producao/ilha1812/antes/margem.png) | ![Depois](producao/ilha1812/jogo/margem.png) |

### Manguezal na baixa

| f97adef9 | Revisão em jogo |
|---|---|
| ![Antes](producao/ilha1712/depois/mangue_baixa.png) | ![Depois](producao/ilha1812/jogo/mangue_baixa.png) |

### Manguezal na cheia

| f97adef9 | Revisão em jogo |
|---|---|
| ![Antes](producao/ilha1712/depois/mangue_alta.png) | ![Depois](producao/ilha1812/jogo/mangue_alta.png) |

### Ponta e farol na baixa

| f97adef9 | Revisão em jogo |
|---|---|
| ![Antes](producao/ilha1712/depois/litoral_baixa.png) | ![Depois](producao/ilha1812/jogo/litoral_baixa.png) |

### Na cheia

| f97adef9 | Revisão em jogo |
|---|---|
| ![Antes](producao/ilha1712/depois/litoral_alta.png) | ![Depois](producao/ilha1812/jogo/litoral_alta.png) |

### Pés na frente do píer

| f97adef9 | Revisão em jogo |
|---|---|
| ![Antes](producao/ilha1812/antes/pier_baixa.png) | ![Depois](producao/ilha1812/jogo/pier_baixa.png) |

### Retorno à noite

| f97adef9 | Revisão em jogo |
|---|---|
| ![Antes](producao/ilha1712/depois/litoral_noite.png) | ![Depois](producao/ilha1812/jogo/litoral_noite.png) |

## Correção da safra após a CI de efda7445

A MM43 reproduziu uma troca de copa sem mudança de dia. A textura anterior persistia até a colheita, que então alterava pixels fora da fruta. Em `3f0542ab`, só as flores guardam o resultado entre quadros. As 12 laranjeiras voltaram a consultar o estágio e a textura atuais a cada atualização externa.

No Godot 4.6.3 local, passaram os ensaios originais MM43 (28 imagens, 120 pixels de fruta nos dois modos), MM44 (36 imagens, incluindo a muda e a adulta) e revisão MM44 (61 imagens). Também passaram `toques_mm42.gd` e as 2.318 verificações de `safra_caminhada.gd`. Nenhum teste foi alterado.

Medição isolada de CPU, com sondas e sem janela, no percurso da lavoura descrito acima. Repetimos AB, BA, AB, 630 quadros por versão, comparando f97adef9 com a mesma base acrescida apenas dos ajustes da safra corrigida e do HUD. A mediana e o p95 da safra passaram de 106 e 216,5 µs para 22 e 51,8 µs. No topo do HUD, passaram de 86 e 195 µs para 27 e 106 µs. Com outras tarefas em execução, a mediana de `_process` caiu de 1.245,5 para 1.164,5 µs e o p95 subiu de 1.963,7 para 2.413,6 µs. Esta prova exclui a renderização e o Android.
