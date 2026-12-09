# MM16 | Pesquisa de referências: princípios visuais, fauna de Madagascar e limites do PixelLab

Data da pesquisa: 09/12/2026. Escopo: leitura da web apenas; nenhum POST pago ao PixelLab, nenhuma geração, nenhum código alterado. O OpenAPI público do PixelLab foi baixado com GET gratuito sem token.

Convenção de confiança usada em todo o documento:

- **[FATO]** = lido em fonte citada nesta pesquisa.
- **[INFERÊNCIA]** = dedução minha a partir de fatos; precisa de validação no projeto.
- **[NÃO VERIFICADO]** = conhecimento geral ou afirmação não confirmada nas fontes lidas; não usar como regra sem checar.

Limitações desta rodada: `en.wikipedia.org` não resolve neste ambiente (rede restrita), então nada foi lido de lá diretamente. Dimensões em pixels de árvores e construções do Stardew Valley não foram confirmadas em fonte aberta; ficaram como [NÃO VERIFICADO] e devem ser medidas nas referências locais exigidas pelo IV-21.

---

## PARTE 1 | Princípios visuais do Stardew Valley (aplicáveis sem copiar ativos)

Fontes principais:
- https://stardewvalleywiki.com/Modding:Maps (tiles, camadas, ordenação de profundidade)
- https://stardewvalleywiki.com/Modding:NPC_data (quadros de personagem, retratos)
- https://stardewvalleywiki.com/Modding:Animal_data (sprites e comportamento de animais)
- https://stardewvalleywiki.com/Trees (crescimento e espaçamento de árvores)
- https://stardewvalleywiki.com/Coop (pegada e capacidade do galinheiro)
- https://stardewvalleywiki.com/Modding:Wild_trees (estágios de árvore silvestre)
- https://forums.stardewvalley.net/threads/sprite-sizes-character-sheets-pixel-art.5597/latest (tamanhos de sprite, fórum da comunidade)
- https://image-to-pixel-art.pages.dev/blog/stardew-valley-cozy-pixel-art (análise de paleta; blog de fornecedor de ferramenta, opinião)
- https://www.curseforge.com/stardewvalley/mods/simplified-palette (observação de comunidade sobre uso de preto)

### 1.1 Fatos verificados sobre a estrutura técnica (base para as checagens)

| Item | Valor | Confiança | Fonte |
|---|---|---|---|
| Tile base | 16x16 px | [FATO] | Modding:Maps |
| Camadas de mapa | Back, Buildings, Paths, Front, AlwaysFront; camadas extras por sufixo de offset | [FATO] | Modding:Maps |
| Ordenação Front | objeto da camada Front é desenhado sobre o jogador se o jogador está ao norte e atrás se está ao sul | [FATO] | Modding:Maps |
| AlwaysFront | sempre sobre jogador e outras camadas, tipicamente cobertura de folhagem | [FATO] | Modding:Maps |
| Largura máxima de mapa | acima de 200 tiles quebra a ordenação de camadas; altura livre | [FATO] | Modding:Maps |
| Quadro de personagem NPC | exatamente 16x32 px (1 tile de largura, 2 de altura) | [FATO] | Modding:NPC_data |
| Retrato | 64x64 px por quadro; 6 emoções internas | [FATO] | Modding:NPC_data |
| Frames de movimento NPC | 4 quadros por direção | [FATO] | Modding:NPC_data |
| Sprite padrão de animal de fazenda | 16x16 px (SpriteWidth/Height padrão 16), folha de 4 colunas | [FATO] | Modding:Animal_data |
| Pegada do galinheiro | 6x3 tiles nos três níveis; capacidade 4 / 8 / 12 animais | [FATO] | Coop |
| Pegada do celeiro | 7x4 tiles | [FATO, 2 guias] | busca (beebom.com/stardew-valley-barn-guide) |
| Escala em tela | tiles de 16 px ampliados 4x em execução (64 px/tile) | [FATO, 1 guia] | freegamesprites.com/news/tile-size-2d-game-pixel-art-guide |
| Árvores maduras | não podem ficar lado a lado; semente não passa do estágio 4 se houver árvore madura nos 8 tiles vizinhos | [FATO] | Trees |
| Dispersão de sementes na fazenda | 15% por noite por árvore madura, até 3 tiles de distância, só em tile vazio | [FATO] | Trees |
| Crescimento de árvore | 4 estágios de crescimento até a maturidade (estágio 5); 20% por noite sem fertilizante | [FATO] | Trees |
| Estágios nomeados de árvore silvestre | Seed, Sprout, Sapling, Bush, Tree | [FATO] | Modding:Wild_trees |
| Texturas sazonais | árvores frutíferas têm linhas por estação na folha; mapas usam tilesheets sazonais | [FATO parcial] | Modding:Fruit_trees (linhas por estação) |

Observação de proporção que decorre dos fatos: personagem de 2 tiles de altura, animal de fazenda de 1 tile e galinheiro de 6x3 tiles implicam uma hierarquia clara **humano (2) > animal doméstico (1) < construção (3+ de altura visual)** [INFERÊNCIA].

Viewport: no projeto, 480x270 com tile de 16 px mostra 30 x 16,9 tiles [FATO aritmético]. Se o Stardew mostra 64 px/tile em 1280x720, são 20 x 11,25 tiles, mas o zoom é configurável e não foi confirmado em fonte [NÃO VERIFICADO]. Consequência provável: em 480x270 cabem 1,5 vez mais tiles na horizontal, então objetos e personagens devem ser dimensionados em tiles (não encolhidos) para preservar a leitura [INFERÊNCIA].

### 1.2 Princípios visuais e como aplicá-los

Os itens abaixo são princípios de design; nada aqui exige reproduzir ativos. A coluna de confiança diz de onde vem a afirmação.

| # | Princípio | Aplicação no Ilha Viva | Confiança |
|---|---|---|---|
| P1 | **Perspectiva 3/4 (oblíqua) consistente**: topos de objetos visíveis, frente visível, sem mistura de vistas | Todo ativo na mesma vista "low top-down" do PixelLab (~20 graus, "3/4 RPG clássico" segundo a doc oficial). Nunca misturar vista lateral e topo na mesma cena | Estilo geral [NÃO VERIFICADO]; definição de low top-down [FATO] (doc PixelLab) |
| P2 | **Ordenação por Y e camadas**: objeto atrás/à frente do jogador conforme o Y; copas por cima do jogador | Ordenar por Y do pé do sprite; copa e telhado em camada "sempre à frente" separada do tronco/parede | [FATO] Modding:Maps |
| P3 | **Escala relativa legível**: personagem 1x2 tiles, animal doméstico ~1 tile, construção >= 3 tiles de altura visual | Definir "régua de escala" e cobrar em auditoria (ver 1.3) | [FATO] tamanhos; [INFERÊNCIA] relações |
| P4 | **Contraste e silhueta**: personagem e itens interativos se destacam do terreno por valor (luz/escuro) mais que por matiz | Fundo de terreno com menor contraste interno que primeiro plano; contorno em tom escuro do próprio preenchimento | [INFERÊNCIA]; conceito geral |
| P5 | **Sem preto puro e sem dithering**: sombras em roxo/azul escuro, cores chapadas em blocos | Usar "preto" como roxo-azulado escuro; evitar hachuras/ruído de IA em terreno | Preto: observação de comunidade, [NÃO VERIFICADO]; sem dithering: opinião de blog, [NÃO VERIFICADO] |
| P6 | **Paleta quente e terrosa; paleta por estação** | Definir paleta-mãe por estação (tropical: estação úmida/seca em vez de 4 estações clássicas, ver 1.4) | Paleta quente: opinião de blog [NÃO VERIFICADO]; estação por tilesheet [FATO] |
| P7 | **Caminhos, praça e quintais** como estruturas de leitura: caminho conecta pontos de interesse; praça é espaço aberto com elemento central; quintais delimitados por cercas/vegetação baixa | Caminho de terra com largura >= 2 tiles em vias principais; praça = área livre com ponto focal; quintal com cerca, horta, galinheiro | [INFERÊNCIA] |
| P8 | **Transição de terreno por autotile de cantos (Wang)** com bordas orgânicas, não retas | Usar tilesets Wang de 16 combinações (PixelLab `create-tileset`) para grama-terra, terra-água, areia-água; sem costuras | Mecânica Wang [FATO] (doc PixelLab); estética [INFERÊNCIA] |
| P9 | **Sub-bosque e vegetação em camadas**: chão (grama, flores) > arbustos > troncos > copas, com cobertura de folhagem por cima | Em floresta: 3 camadas visíveis; copa em camada alta; clareiras para o jogador transitar | Camadas [FATO]; densidade [INFERÊNCIA] |
| P10 | **Espaçamento de árvores com regra de jogo e de arte** | Se a mecânica copiar "árvore madura não adjacente" (ver Trees), a arte deve refletir clareiras entre copas | [FATO] regra de jogo; transposição [INFERÊNCIA] |
| P11 | **Interiores distintos, por função e morador**: casa inicial pode ser integrada, edifícios complexos têm cômodos, paredes, aberturas e circulação própria | Projetar planta antes da arte; usar piso/parede modular e móveis separados, reformas com ambientes novos; ver MM17_REFERENCIAS_INTERIORES_CORRECAO.md e plantas/MM17_PLANTAS_AUTORAIS_V1.md. A antiga recomendação universal de cômodo único fica revogada. | [FATO: Farmhouse, Pierre's General Store, Carpenter's Shop; projeto próprio é INFERÊNCIA] |
| P12 | **HUD e menus enxutos**: poucos elementos fixos nas bordas, resto contextual; retrato de personagem grande no diálogo (64x64) | HUD mínimo (relógio, energia, barra de itens); retratos 64x64 | Retrato [FATO]; resto [NÃO VERIFICADO] (confirmar nas referências locais) |

### 1.3 Checagens mensuráveis propostas

Todas são [INFERÊNCIA] até que sejam calibradas com as referências locais do IV-21. Valores de partida:

**Escala e proporção**
1. Altura do jogador = 32 px (2 tiles); largura do corpo <= 16 px. Tolerância: +/- 2 px no pé/cabeça.
2. Animal doméstico (galinha, pato, guiné) altura entre 8 e 16 px; largura <= 16 px; nunca maior que a metade da altura do jogador, exceto zebu (se existir).
3. Porta de casa: altura >= altura do jogador + 4 px (>= 36 px) e largura >= 16 px.
4. Pegada de construções em tiles: galinheiro 6x3 como referência de "pequena construção de criação" (Coop); casa do jogador >= 5x4 tiles de base visual [INFERÊNCIA].
5. Altura de árvore adulta em tiles: copa+tronco entre 4 e 6 tiles (64 a 96 px) e largura de copa entre 2,5 e 3 tiles; árvore frutífera jovem 2 a 3 tiles. [NÃO VERIFICADO contra o Stardew; medir nas referências locais]
6. Arbusto: 1 a 1,5 tile de altura; capim/flor: <= 0,5 tile.
7. Relação árvore adulta / jogador entre 2 e 3 (altura em px); se < 1,5 a floresta parece "rasteira".

**Densidade e composição**
8. Em cena de floresta, cobertura por vegetação (copa + arbusto) entre 40% e 70% da área visível; clareira de passagem >= 2 tiles de largura a cada 8 tiles.
9. Em cena de fazenda/praça, objetos "de carga visual" (construção, árvore, cerca) cobrindo 25% a 45% da área; o resto é chão legível.
10. Máximo de 1 ponto focal dominante por tela de 30x17 tiles.
11. Caminho principal >= 2 tiles de largura; caminho secundário >= 1 tile; sem becos cegos sem objeto de interesse.

**Cor e contraste**
12. Paleta por sprite <= 16 a 24 cores; paleta-mãe da cena <= 64 cores (valores de partida; conferir com a skill de pipeline de sprites).
13. Nenhum pixel #000000 e nenhum #FFFFFF em ativos finais (permitido branco no brilho especular opcional).
14. Contraste de luminância entre silhueta do jogador e o terreno imediato: razão de luminância relativa >= 1,5 (WCAG-like, só como heurística) no pior caso (grama, areia, terra).
15. Luz de uma direção só (ex.: topo-esquerda) em todos os ativos; sombra elíptica no chão sob personagens/animais.
16. Sem dithering aleatório em terrenos: contar pixels isolados de cor distinta (ruído) <= 3% dos pixels do tile.

**Terreno**
17. Cada par de terrenos tem um tileset Wang completo (16 tiles) e bordas se conectam sem costura em teste automático de adjacência.
18. Tile repetido no mesmo bloco de 4x4 tiles não pode formar padrão óbvio: usar >= 3 variações de grama.

### 1.4 Adaptações para Madagascar e para o recorte do jogo

- Estações: o sul de Madagascar tem estação úmida (verão austral, aproximadamente nov a abr) e seca (aproximadamente mai a set) [NÃO VERIFICADO como fonte única; coerente com tenrec "hiberna de maio a setembro quando o alimento é escasso", fonte: https://animaldiversity.org/accounts/Tenrec_ecaudatus/]. Paletas por estação podem ser **seca** (ocres, verdes dessaturados, céu claro) e **úmida** (verdes saturados, céu carregado) em vez de 4 estações clássicas [INFERÊNCIA].
- Sem combate do jogador: a hierarquia visual não pode depender de armas; o contraste do "item de ação" deve vir de ferramentas de manejo (rede de pesca, balde, cesto, colher de sementes).
- Preservar IV-21: tudo acima é princípio, nunca ativo copiado; qualquer comparação com Stardew deve ter evidência local.

---

## PARTE 2 | Fauna compatível com Madagascar para fazenda não violenta

Fontes principais (todas lidas por busca/leitura em 09/12/2026):
- Lêmure-de-cauda-anelada: https://animaldiversity.org/accounts/lemur_catta/ ; https://lemur.duke.edu/discover/meet-the-lemurs/ring-tailed-lemur ; https://primate.wisc.edu/primate-info-net/pin-factsheets/pin-factsheet-ring-tailed-lemur/
- Sifaka: https://animaldiversity.org/accounts/Propithecus_verreauxi/ ; https://pmc.ncbi.nlm.nih.gov/articles/PMC6174962
- Mouse lemur: https://primate.wisc.edu/primate-info-net/pin-factsheets/pin-factsheet-mouse-lemur/ ; https://lemur.duke.edu/discover/meet-the-lemurs/grey-mouse-lemur ; https://animaldiversity.org/accounts/Microcebus_berthae/
- Eulemur e dispersão: https://pmc.ncbi.nlm.nih.gov/articles/pmid/36411297 ; https://doi.org/10.1017/S0266467413000011 ; https://www.kyoto-u.ac.jp/en/research-news/2023-02-13 ; https://brill.figshare.com/articles/journal_contribution/The_role_of_lemur_seed_dispersal_in_restoring_degraded_forest_ecosystems_in_Madagascar/19042457/1
- Polinização: https://www.fs.usda.gov/wildflowers/pollinators/animals/unusual.shtml ; https://lemur.duke.edu/eat-me-a-coevolution-story ; https://agritrop.cirad.fr/587912 ; https://madagascar.co.uk/blog/2026/05/madagascars-tiny-helpers-how-beekeeping-helping-farmers-and-nature-thrive
- Tenrec: https://animaldiversity.org/accounts/Tenrec_ecaudatus/ ; https://www.nationalzoo.si.edu/animals/lesser-hedgehog-tenrec
- Aves de terreiro: https://animaldiversity.org/accounts/Numida_meleagris ; https://mpala.org/field_guide/view/helmeted_guineafowl/ ; https://pmc.ncbi.nlm.nih.gov/articles/PMC6775217 ; https://www.fao.org/4/an470e/an470e10.pdf
- Água doce: https://www.kmae-journal.org/10.1051/kmae/2022025 ; https://link.springer.com/content/pdf/10.1007/s10530-018-1859-0.pdf ; https://europeanjournaloftaxonomy.eu/index.php/ejt/article/view/2995 ; https://sciencepress.mnhn.fr/en/periodiques/zoosystema/24/1/les-crabes-d-eau-douce-de-madagascar-crustacea-decapoda-potamoidea ; https://publication.plazi.org/GgServer/html/B36D87948A536555FE13FC0E1731ECA4
- Camaleões e gecos: https://animaldiversity.org/accounts/Furcifer_pardalis/ ; https://en.wikipedia.org/wiki/Brookesia_micra (acessado só via resultado de busca) ; https://pmc.ncbi.nlm.nih.gov/articles/PMC3279364 ; https://www.dublinzoo.ie/animals/madagascar-giant-day-gecko/

### 2.1 Fatos por grupo

**Lêmures (prioridade)**
- *Lemur catta* (cauda-anelada): endêmico do sul/sudoeste, em floresta de galeria, matagal seco e floresta decídua; omnívoro, sobretudo fruta e folha, também flor, casca, seiva e insetos ocasionais; o tamarindeiro (kily, *Tamarindus indica*) é alimento básico; comprimento do corpo 39-46 cm, cauda 56-63 cm, ~2,2 kg; gestação 130-144 dias, cria geralmente única (1-3); acasalamento a partir de meados de abril; fêmeas têm prioridade em comida, sombra e catação e vencem brigas com machos; tomam sol em grupo; antes considerado diurno, mas algumas populações são catemerais; IUCN Em Perigo (2012). [FATO] (ADW, Duke, PBS)
- *Propithecus verreauxi* (sifaka-de-Verreaux): locomoção por agarrar-se e saltar na vertical (VCL); dieta com cerca de 53% folha e 38% fruta e semente em um estudo; boa parte das sementes ingeridas é destruída (parcialmente predador de sementes, papel de dispersão incerto); acasalamento de fim de janeiro a março, gestação 130-141 dias, cria única, reprodução sazonal e sincronizada; vida de 18-23 anos na natureza. [FATO] (ADW, PMC6174962)
- *Microcebus* (lêmures-rato): são os menores primatas; o gênero é onívoro (frutas, insetos, néctar, gomas, ocasionalmente folhas e pequenos vertebrados); *M. murinus* come insetos (sobretudo besouros), frutas, flores e folhas, entra em torpor na estação seca, gestação 59-62 dias, tipicamente 2 filhotes; *M. berthae* tem comprimento de corpo de 9-11 cm segundo ADW e é considerado o menor primata do mundo (a Wikipedia diz apenas "entre os menores"); noturnos. [FATO] (Duke, WISC, ADW)
- *Eulemur* (lêmures-marrons e afins): em floresta seca do noroeste, *E. fulvus* foi o único dispersor de sementes maiores que 10 mm em um estudo de um ano; removeu cerca de 59% e 26% dos frutos de duas árvores de semente grande; apenas ~1,5% das sementes de uma espécie viraram plântula na primeira estação chuvosa; Madagascar carece de grandes frugívoros que existem em outras massas de terra; em *E. coronatus*, a passagem pelo intestino prejudica a germinação de algumas sementes, mas a remoção da polpa compensa e o efeito líquido na regeneração é positivo; 20 espécies de plantas (3 ameaçadas) ligadas a ele como provável único dispersor; cautela: pode espalhar invasoras. [FATO] (Sato 2022 Sci Rep; Cambridge 2013; Brill)
- *Varecia* (lêmure-de-gola): *V. rubra* 3-4,1 kg, a mais frugívora entre os lêmures (fruta, néctar, pólen); *V. variegata* é o principal polinizador da palmeira-do-viajante (*Ravenala madagascariensis*) segundo Kress et al. 1994; "maior polinizador do mundo" é um rótulo contestado. [FATO] (USDA, Duke, NYBG, botany.one)

**Aves de terreiro**
- Galinhas em Madagascar são domésticas, de ancestralidade da África Oriental; aves de aldeia representam 83% do setor avícola (galinha 83%, pato 13%, ganso 2%, peru 2% dessas aves); a doença de Newcastle é restrição importante; não encontrei datas de chegada. [FATO] (PMC6775217; FAO)
- Galinha-d'angola (*Numida meleagris*): nativa da África continental, introduzida em Madagascar e outros lugares; social, bandos de dezenas a centenas; dieta mista: na reprodução >80% invertebrados (besouros etc.), fora dela sementes; consome carrapatos segundo fontes secundárias (cautela quanto a eficácia). [FATO] (ADW, Mpala, encyclopedia.com)
- Zebu: o gado foi introduzido "em tempos recentes", sem registro fóssil. [FATO] (FAO) Detalhe de data [NÃO VERIFICADO].

**Fauna de água doce e costeira**
- Tilápias (*Oreochromis niloticus* e *O. mossambicus*) são introduzidas; uma quarta parte da fauna de peixes de água doce malgaxe é introduzida; a tilápia-do-nilo chegou nos anos 1950; dominam capturas em muitos lagos e competem com nativos; parasitas africanos foram co-introduzidos. **Não é fauna nativa**; usar como "peixe de tanque/aquicultura" com aviso ecológico (não soltar em rio nativo). [FATO] (KMAE 2022/2023; Biol Invasions 2018)
- Ciclídeos endêmicos de Madagascar (gêneros como *Paretroplus*): existência apoiada por fonte francesa citada nos resultados; detalhes de dieta e impacto não obtidos. [NÃO VERIFICADO em detalhe]
- Camarões: 29 espécies de atiídeos (cinco gêneros, incluindo *Caridina*) são conhecidas da ilha. [FATO] (Eur J Taxonomy). *Macrobrachium* na ilha: não confirmado nesta pesquisa; o resultado encontrado era de Mascarenhas. [NÃO VERIFICADO]
- Caranguejos de água doce: todos endêmicos; 12 a 14 espécies em 6 gêneros; *Hydrothelphusa madagascariensis* é a espécie mais comum e distribuída. [FATO] (Zoosystema; Plazi)
- Tenrecs: *Tenrec ecaudatus* é onívoro (invertebrados mais vegetação, fruta e pequenos vertebrados), ninhadas de 1 a 32 (média 10 a 20 conforme habitat), reprodução em outubro-novembro, hiberna sozinho (fontes divergem: até 9 meses vs. maio a setembro); *Echinops telfairi* (tenrec-ouriço-pequeno) 113-255 g, 14-18 cm, 1 a 10 filhotes (5 a 7 mais comuns), gestação 61-68 dias, nascimentos na estação chuvosa, tem torpor de meses. [FATO] (ADW, Smithsonian)
- Caranguejo-violinista/ peixe-saltador: não confirmados para Madagascar nesta pesquisa. [NÃO VERIFICADO]

**Polinizadores e invertebrados**
- *Apis mellifera unicolor* (abelha-malgaxe): nativa; num estudo em Ranomafana, 85 de 135 plantas visitadas eram endêmicas; polinização é importante para cultivos como lichia. [FATO] (CIRAD; SEED Madagascar)
- Abelhas antoforídeas (*Amegilla*, *Pachymelus*) visitam *Coleotrype madagascarica*. [FATO] (FAO AGRIS)
- Mariposa-cometa (*Argema mittrei*) e beija-flor-malgaxe/ *Cinnyris notatus*: **não encontrados nos resultados**; manter como candidatos [NÃO VERIFICADO].

**Répteis**
- Camaleão-pantera (*Furcifer pardalis*): insetívoro, quase sem plantas; fêmeas ~25 cm, machos ~35 cm; clutches de 5 a 46 ovos enterrados no solo; vida em cativeiro 5-8 anos e na natureza 1-3 anos; cor varia por origem (Nosy Be azul-esverdeado). Mecanismo da troca de cor: não coberto. [FATO] (ADW, Drayton, Reptiles Mag)
- *Brookesia micra*: até 29 mm, endêmico da ilha Nosy Hara, nanismo insular; difícil de registrar. [FATO] (PLoS ONE 2012)
- Lagartixa-diurna-gigante (*Phelsuma grandis*): onívora (insetos, néctar, pólen, fruta mole), 2 ovos por postura, incubação 47-82 dias (Dublin) ou ~45 dias a 28 graus (outra fonte). [FATO] (Dublin Zoo, BGSU)

### 2.2 Relações ecológicas utilizáveis em mecânica não violenta

| Relação | Evidência | Uso no jogo (proposta) |
|---|---|---|
| Frugívoros grandes dispersam sementes grandes (*Eulemur*) | [FATO] estudos citados; ~1,5% de plântulas na 1a estação chuvosa | "Regeneração de floresta": árvores nativas de semente grande só brotam em áreas visitadas por lêmures; baixa taxa de sucesso explica crescimento lento |
| Polinização da palmeira-do-viajante por lêmure-de-gola | [FATO] Kress et al. 1994; contestação do rótulo "maior polinizador" | Evento visual: lêmure com focinho dourado de pólen na palmeira |
| Abelha nativa polinizando lichia e outras culturas | [FATO] SEED Madagascar | Colmeia como objeto de fazenda; rendimento de pomar depende de abelhas |
| Galinha-d'angola come invertebrados em bando | [FATO] ADW; carrapatos [cautela] | Controle suave de insetos no quintal; bando se desloca como unidade |
| Tenrec como insetívoro solitário com torpor | [FATO] ADW | Aparece na estação úmida, some na seca (torpor) |
| Chameleon insetívoro | [FATO] | Controle de pragas leve em cercas vivas; ovos enterrados |
| Tilápia e nativos | [FATO] competição | Mecânica de manejo: tanque fechado; soltar em rio degrada nativos (consequência visível) |
| Sazonalidade reprodutiva | [FATO] cauda-anelada acasala em abril; gestação 130-144 d; sifaka jan-mar, 130-141 d | Nascimentos sincronizados por estação (filhote carregado nas costas) [INFERÊNCIA para calendário do jogo] |

Regras de ecologia não violenta [decisão de projeto, INFERÊNCIA]: predadores (fossa, aves de rapina) existem só como ameaças fora da tela ou como sinal de alerta (animais se escondem), sem cena de morte; manejo = alimentar, abrigar, plantar, observar, fotografar, anotar; sem armadilha letal.

### 2.3 Tabela de espécies proposta (18) com viabilidade como sprite pequeno

Escala de referência: jogador 16x32 px. Tamanho em jogo = bounding box do sprite em pixels do jogo (L x A), **já exagerado** para legibilidade (estilo Stardew: animais de fazenda de 16x16). Todos os tamanhos são [INFERÊNCIA]. "Quadro PL" = quadro de geração sugerido no PixelLab (ver Parte 3): gerar maior e recortar sem reescalar.

| # | Espécie | Papel | Dieta / ciclo | Habitat / relação | Tam. em jogo (L x A) | Viabilidade (1-5) | Observações de arte |
|---|---|---|---|---|---|---|---|
| 1 | *Lemur catta* (cauda-anelada) | Fauna silvestre ícone; visitante de quintal próximo ao tamarindeiro | Frutas, folhas, flor; ativo de dia (algumas populações catemerais); troop com fêmea dominante | Sul/sudoeste; floresta de galeria; kily como alimento | 20 x 16 (cauda em S) | 4 | Cauda anelada é o traço lido a 16 px; pose de banho de sol (sentado, braços abertos) |
| 2 | *Eulemur fulvus* (marrom) | Dispersor de sementes | Frugívoro, catemeral; sementes >10 mm | Floresta seca do noroeste | 18 x 14 | 4 | Corpo marrom, rosto escuro; "mancha de barriga" clara |
| 3 | *Eulemur coronatus* (coroado) | Dispersor; variação de cor | Frutas; passagem por intestino com efeito líquido positivo | Norte; floresta degradada | 18 x 14 | 3 | Diferença de dicromatismo exige 8-10 cores para ler |
| 4 | *Propithecus verreauxi* (sifaka) | Saltador ícone | Folhas, flor, fruta; diurno; VCL | Floresta seca do sul e oeste | 16 x 24 (vertical, agarrado ao tronco) | 4 | Salto lateral (de lado no chão) é a animação-assinatura; fácil de ler em silhueta branca |
| 5 | *Varecia variegata* (gola preta e branca) | Polinizador de Ravenala | Fruta, néctar, pólen; reprodução sazonal | Leste, chuva tropical | 20 x 14 | 3 | Padrão preto-branco precisa de contraste alto |
| 6 | *Microcebus murinus* (lêmure-rato) | Noturno; insetívoro/gomívoro | Insetos, fruta, néctar; torpor na seca; 2 filhotes | Floresta seca | 8 x 8 | 2 | Muito pequeno; sem animação complexa; olhos grandes ajudam. Usar 2-4 quadros (piscar, correr curto) |
| 7 | Galinha doméstica (*Gallus gallus domesticus*) | Terreiro | Grãos, insetos; ovos diários | Quintal | 12 x 12 | 5 | Sprite estilo "animal de fazenda 16x16"; aldeias malgaxes usam galinha livre (83% das aves) |
| 8 | Galinha-d'angola (*Numida meleagris*) | Terreiro de bando | Insetos (>80% na reprodução), sementes | Introduzida; bando | 14 x 14 | 5 | Pintas brancas sobre cinza-azul; capacete cinza; sem cauda longa |
| 9 | Zebu (*Bos indicus*) | Tração/leite (opcional) | Pasto | Gado introduzido recentemente | 28 x 20 | 3 | Corcova na leitura; maior que o jogador em largura, ok |
| 10 | *Tenrec ecaudatus* (tenrec-comum) | Visitante noturno/sazonal | Invertebrados; hiberna; ninhadas grandes | Floresta e capoeira | 12 x 8 | 4 | Espinhos curtos, focinho comprido |
| 11 | *Echinops telfairi* (tenrec-ouriço) | Pet / curiosidade | Insetos; torpor; 1-10 filhotes | Sul árido | 10 x 8 | 3 | Rolar em bola como animação de repouso |
| 12 | *Furcifer pardalis* (camaleão-pantera) | Silvestre de cerca viva | Insetívoro; ovos enterrados | Floresta decídua baixa | 16 x 10 (cauda enrolada) | 3 | Mudança de cor por mapeamento de paleta (3 variantes de cor) |
| 13 | *Brookesia micra* (camaleão-folha) | Colecionável raro | Insetos pequenos | Nosy Hara (ilha) | 6 x 5 | 1 | Menor que 8 px perde leitura; usar só como ícone de coleção/diário |
| 14 | *Phelsuma grandis* (geco-diurno) | Fauna de tronco/parede | Insetos, néctar, fruta mole | Tronco e telhado | 12 x 6 | 3 | Verde vivo com pintas vermelhas; vista lateral em parede/tronco |
| 15 | *Apis mellifera unicolor* | Polinizador, colmeia | Néctar, pólen; polinização de culturas | Pomar, floresta | 3 x 3 (partícula); colmeia 16 x 16 | 4 como efeito, 1 como sprite animado | Usar como partícula (2 quadros) e objeto colmeia |
| 16 | Tilápia (*Oreochromis niloticus*) | Peixe de tanque (aviso ecológico) | Onívoro, tanque | Introduzida; dominante em lagos | 12 x 6 | 4 | Vista lateral; poucos quadros de nado |
| 17 | Camarão atiídeo (*Caridina* spp.) | Água doce corrente | Filtrador/raspador | Rios do leste; 29 espécies | 6 x 3 | 2 | Quase silhueta; só em tanque/aquário e cesta |
| 18 | Caranguejo de água doce (*Hydrothelphusa madagascariensis*) | Água doce rasa | Onívoro | Endêmico, comum | 10 x 7 | 4 | Fácil silhueta (pinças), caminha de lado |

Candidatos adicionais [NÃO VERIFICADO]: mariposa-cometa (*Argema mittrei*), beija-flor/ *Cinnyris notatus* (sunbird), *Foudia madagascariensis* (fody), peixe-saltador e caranguejo-violinista de manguezal. Antes de usar, buscar fonte específica.

Priorização sugerida (viabilidade 4-5 e valor ecológico): 1, 2, 4, 7, 8, 10, 12, 16, 18, depois 5, 14, 11, 9.

Cuidados: não incluir fossa como animal capturável; não representar caça/abate de lêmures; mostrar tilápia como espécie de manejo controlado, não como "peixe nativo".

---

## PARTE 3 | PixelLab: limites de canvas, animação de animais pequenos e custos

Fontes (oficiais):
- OpenAPI completo (GET gratuito, sem token): https://api.pixellab.ai/v2/openapi.json
- Índice para LLMs: https://api.pixellab.ai/v2/llms.txt (mesmo conteúdo de https://www.pixellab.ai/llms.txt)
- Guia das ferramentas MCP (custos e parâmetros): https://api.pixellab.ai/mcp/docs
- Documentação web: https://www.pixellab.ai/docs ; https://www.pixellab.ai/docs/tools/animate-with-skeleton
- Redoc: https://api.pixellab.ai/v2/redoc ; Docs interativas: https://api.pixellab.ai/v2/docs (apenas título no fetch; usar o OpenAPI)

Observação sobre método: as descrições dos endpoints foram lidas do OpenAPI oficial. Onde a descrição textual e o esquema JSON divergem, ambos são citados.

### 3.1 Limites de canvas por endpoint [FATO, salvo indicação]

**Imagens (um quadro)**

| Endpoint | Tamanho aceito | Observações |
|---|---|---|
| `POST /create-image-pixflux` | Esquema: 16 a 400 por lado; texto: "área mínima 32x32, máxima 400x400" (divergência) | Fundo transparente, imagem inicial, paleta forçada |
| `POST /create-image-bitforge` | Máximo 200x200; esquema 16 a 200 | Imagem de estilo, inpainting, paleta forçada |
| `POST /create-image-pixen` | Lado mínimo 16, área máxima 512x512, múltiplos de 4; **deve ser quadrado se um lado < 32**; esquema até 768 por lado | Suporta contorno/detalhe, view e direction, fundo transparente |
| `POST /generate-image-v2` (Pro) | Mínimo 16x16; máximo depende da proporção (512x512 quadrado, 688x384 em 16:9) | Gera várias candidatas: até 32 px = 64 imagens (grade 8x8); 33-35 px = 49; 36-41 = 36; 42-50 = 25; 51-64 = 16; 65-84 = 9; 86-170 = 4; >170 = 1 |
| `POST /create-image-pro-flash` | Tamanhos nativos 16x16 (experimental), 24x24, 32x32, 32x48, 48x48, 64x64, 96x64, 96x96, 128x128; custom (beta) 16-256 por lado, múltiplos de 4; "sem redimensionamento nativo de imagem" | 5 gerações até 96 px (lado maior), 6 de 100 a 208, 9 de 212 a 256 |
| `POST /create-isometric-tile` | 16 a 64; acima de 24 dá melhor resultado | Não útil para o projeto (vista 3/4 top-down) |
| `POST /map-objects` | 32 a 400 por lado; modo básico até 400x400 de área; com inpainting até 192x192 | Objetos para mapa com fundo transparente |
| `POST /inpaint` | Até 200x200 (16 a 200) | Legado |
| `POST /inpaint-v3` (Pro) | Imagem 32x32 a 512x512; contexto até 1024x1024 | Máscara branca = gerar |
| `POST /inpaint-image-pro-flash` / `/edit-image-pro-flash` | Mesma escada do Pro Flash | Ver `GET /pro-flash/capabilities` (grátis) |
| `POST /resize` | Origem e destino 16 a 200 por lado | Recomenda no máximo 50% de redução ou 2x de ampliação por passo; 1 geração |
| `POST /rotate` | 16 a 200 | |
| `POST /remove-background` | Área máxima 400x400 | |
| `POST /unzoom` | Área mínima 256x256 e lado >= 32; máximo 2048x2048 | Recupera pixel art em resolução nativa; resultado opaco |
| `POST /image-to-pixelart` | 16 a 2048 | |

**Personagens (8 ou 4 direções)**

| Endpoint | Tamanho aceito | Observações |
|---|---|---|
| `POST /create-character-with-4-directions` | `image_size` 16 a 128 por lado; **a tela final fica ~40% maior para dar espaço às animações** (ex.: 64 vira 92x92) | Templates de esqueleto: `mannequin` (humanoide) e `bear`, `cat`, `dog`, `horse`, `lion` (quadrúpedes); vista "oblique" até 128 |
| `POST /create-character-with-8-directions` | 16 a 128; modo `standard` = 1 geração; modo `pro` = 10 a 25 | Idem templates |
| `POST /create-character-v3` | Do zero: 32 a 256 (padrão 64x64), referência até 256x256; em modo referência o `image_size` é apenas indicativo; custo do zero = 1 (pixen) + ceil(s*s*8/65536) | O guia MCP diz que **v3 exige 32 a 256 por lado: "pad a smaller sprite onto a transparent 32px canvas"** |
| `POST /create-character-pro` | `image_size` 32 a 168; a tela persistida é um quadrado >= max(w,h), podendo crescer até 256; 10 a 25 gerações | |
| `POST /create-character-pro-flash` | Mesmos tamanhos nativos do Pro Flash (16-256, múltiplos de 4) | 8 direções: 6 gerações para 16 a 88 px; 7 para 92-96; 8 para 100-128; até 17 em 240-256 (guia MCP). Reusar quadro-sul existente cobra apenas rotações (1 a 8 gerações) |
| `POST /create-1-direction-object` | Quadrado 16 a 256 (padrão 64) | Candidatas: <=42 px gera 64 candidatas; <=85 gera 16; <=170 gera 4; senão 1. Custo 10 ou 15 gerações |
| `POST /create-8-direction-object` | Quadrado 24 a 168 (<24 "os oito ângulos deixam de ser distinguíveis"; para 16 px use 1 direção) | 10 (até 84), 15 (85-112), 25 (113-168) |
| `POST /characters/{id}/canvas` | 8 a 256 por lado, múltiplos de 4 | **Grátis**; adiciona/remove margem transparente; "a arte nunca é escalada nem cortada"; tamanho menor que os limites da arte é recusado. "Animações mantêm o canvas em que foram feitas" |
| `POST /objects/{id}/canvas` | 8 a 400 por lado, múltiplos de 4 | Grátis, mesmo comportamento |

**Animação**

| Endpoint | Tamanho / quadros | Custo documentado |
|---|---|---|
| `POST /animate-character` (modo template) | Mesma tela do personagem; quadros definidos pelo template (tipicamente 4-6) | 1 geração por direção; telas acima de ~100 px rodam em lotes cobrados 1 cada (até 3 em 128 px, 5 em 180 px, um por quadro em 256 px) |
| `POST /animate-character` (modo `v3`) | 4 a 16 quadros (par); tela até 256x256; orçamento: largura x altura x quadros <= 524.288 | ceil(w*h*frames/65536) por direção: 48x48 ou 64x64 em 8 quadros = 1; 96x96 = 2 a 3; 128x128 = 2 a 4 (valores levemente diferentes entre trechos da doc) |
| `POST /animate-character` (modo `pixminimax`, beta) | Múltiplos de 4 de 4 a 40 quadros, "em qualquer tamanho até 256x256" | 1 por direção para qualquer clipe de 4 ou 8 quadros em qualquer tamanho; 64x64: 4/8/16/40 quadros = 1/1/2/6; 32x32 com 4 quadros = 1; teto 6 |
| `POST /animate-character` (modo `skeleton-v3`) | 3 a 15 quadros | 2 a 4 por direção (3 quadros = 2, 8 = 3, 15 = 4) |
| `POST /animate-character` (modo `pro`, legado) | 16 quadros até 64 px; 4/9/16 até 128 px | 10 a 25 por direção |
| `POST /animate-with-text-v3` | Até 256x256; largura x altura x quadros <= 524.288; 4-16 quadros (par) | Não declarado no trecho lido |
| `POST /animate-pixminimax` | `first_frame` PNG até 256x256; 4 a 40 quadros (múltiplos de 4); retorna quadro 0 = sua imagem + os gerados | 1/1/2/6 gerações (64x64: 4/8/16/40); "80x80 em 8 quadros = 1"; "32x32 em 4 quadros = 1"; tamanhos logo acima de 64 ou 128 são mais baratos que logo abaixo |
| `POST /animate-with-text-v2` (Pro) | 32 a 256; 32x32 e 64x64 retornam 16 quadros; 128 a 256 retornam 4 | Não declarado |
| `POST /animate-with-text` (legado) | **Somente 64x64**, sempre 4 quadros | |
| `POST /animate-with-skeleton-v3` (beta) | Quadro de referência até 256x256 (mínimo não declarado); 3 a 15 quadros (1 a 15 com rig personalizado); 18 juntas humanoides ou rig personalizado (asas, cauda, patas extras) | 3 quadros = 2 gerações, 8 = 3, 15 = 4 (cobrança por tempo, não por tamanho) |
| `POST /animate-with-skeleton` (legado) | Esquema 16 a 256; texto lista exatamente 16x16, 32x32, 64x64, 128x128, 256x256; **exatamente 3 quadros**; doc web: precisa de Tier 1 | Não declarado |
| `POST /estimate-skeleton` | Até 256x256; o modelo roda em quadrados 16/32/64/128/256; imagens de outros tamanhos são preenchidas e as coordenadas voltam como fração 0-1 da imagem enviada ("um sprite 40x40 ou 56x56 não precisa de preenchimento") | 0,1 geração por chamada |
| `POST /estimate-custom-skeleton` (beta) | 1 a 16 quadros | 1 geração a cada 8 quadros iniciados |
| `POST /interpolation-v2` | Até 128 | Escada por keyframes |
| `POST /objects/{id}/animations` | v3: 4-16 quadros pares; pixminimax: múltiplos de 4 até 40, até 256x256; `custom_start_frame` define o canvas (máx. 256x256) | v3 = ceil(w*h*frames/65536) por direção; pixminimax 1 por direção em 4 ou 8 quadros; pro = 10 a 25 por direção |

**Tilesets e tiles**

| Endpoint | Tamanho | Custo |
|---|---|---|
| `POST /create-tileset` (top-down, Wang de cantos, 16 tiles; 25 com `transition_size=1.0`) | Tiles de 16, 24 ou 32 (padrão); 16, 32 ou 64 em modo `pro` (exige Tier 1+); vistas "low top-down" e "high top-down" | Padrão = 1 geração; `pro` = 15 gerações até 32 px e 25 acima; jobs que falham não cobram |
| `POST /create-tiles-pro` | 16 a 128 (32 recomendado); conjuntos conectáveis têm faixas menores (a maioria até 96; estradas square_topdown exatamente 32); `tile_feature`: roads (18 configurações), tileset (16 tiles de cantos), building | Não declarado no trecho lido |
| `POST /create-isometric-tile` | 16 a 64 | Não declarado |
| `POST /create-tileset-sidescroller` | 16 ou 32 | Padrão 1; pro 15/25 |
| `POST /tilesets/import`, `/tiles-pro/import` | Importar o seu próprio tileset | **Grátis** |

### 3.2 Pequenos sprites (< 32 px) e animação de animais pequenos

**O que a documentação diz sobre tamanhos pequenos [FATO]:**
1. Geração de imagem estática de **16x16 é possível**: Pixen aceita lado mínimo 16 (quadrado se < 32); Bitforge/Pixflux/Pro aceitam 16; Pro Flash lista 16x16 como "experimental".
2. Personagem de 4/8 direções em modo padrão aceita `image_size` a partir de 16; a tela fica ~40% maior (para um animal de 16 px a tela seria de ~22 px). Esse modo usa os templates de esqueleto `bear`, `cat`, `dog`, `horse`, `lion` (quadrúpedes). Custo 1 geração. [FATO]
3. Personagens **v3** (fluxo de rotações de alta qualidade) exigem **32 a 256 por lado**; o guia MCP orienta preencher sprite menor sobre um canvas transparente de 32 px. [FATO]
4. Animação por esqueleto legada aceita **16x16 nativo** (3 quadros exatos); `estimate-skeleton` roda internamente em 16/32/64/128/256. [FATO]
5. Animação pixminimax aceita "qualquer tamanho até 256x256"; exemplo de custo documentado "32x32 em 4 quadros = 1 geração". O limite inferior de `first_frame` não é declarado. [FATO para 32x32; mínimo abaixo disso NÃO DECLARADO]
6. Canvas pode ser ajustado **sem reescalar**: `POST /characters/{id}/canvas` e `/objects/{id}/canvas` adicionam/removem margem transparente, nunca escalam nem cortam arte; só nas rotações (animações mantêm o canvas original); grátis. [FATO]
7. O Pro Flash declara explicitamente "sem redimensionamento nativo de imagem" e o guia MCP afirma que redimensionar pixel art "nunca é a resposta" para ajustar estilo/âncora (a âncora precisa caber dentro do canvas). [FATO]
8. `POST /resize` existe (16 a 200, 1 geração), mas a própria doc recomenda no máximo 50% de redução por passo. [FATO]

**Estratégia recomendada para animais pequenos [INFERÊNCIA com base nos fatos acima; NÃO TESTADA]**
- **A. Gerar em tela de 32x32 com margem transparente e recortar sem reescalar.** Pedir ao PixelLab um animal que ocupe só parte do canvas (ex.: lêmure-rato ocupando ~10x10 no centro de 32x32). Depois recortar localmente (Pillow) usando a **união das caixas delimitadoras de todos os quadros** da animação, para manter o pivô estável entre quadros. Risco: o modelo pode ignorar a escala pedida e preencher o canvas; é preciso verificar a saída antes de qualquer lote.
- **B. Para quadrúpedes pequenos (tenrec, gecko, camarão não), usar `create-character-with-4-directions` com template `cat` ou `dog` em `image_size` 16 a 32** (1 geração) e animar por template (`walking`, `breathing-idle`) a 1 geração por direção; modo barato e determinístico, mas o resultado visual de "lêmure" ou "tenrec" a partir do esqueleto `cat`/`dog` pode ter proporções erradas (focinho, cauda). Para lêmure-de-cauda-anelada, a cauda longa exige esqueleto personalizado: `estimate-custom-skeleton` + `animate-with-skeleton-v3` (rig personalizado para cauda) [FATO que existe; qualidade NÃO TESTADA].
- **C. Para aves (galinha, galinha-d'angola)**, o esqueleto humanoide ou quadrúpede não se ajusta bem; preferir **animação por quadros-chave**: gerar o quadro base em `create-image-pixen` (16 a 32), e animar com `animate-pixminimax` a 32x32 e 4 ou 8 quadros (1 geração por direção, documentado), ou `animate-with-text-v3`. [INFERÊNCIA]
- **D. Usar quadros de esqueleto/rotação**: com `create-character-pro-flash` ou `create-8-direction-object` (24 a 168), obtém-se 8 rotações; para o jogo em 3/4 bastam 4 direções (sul, leste, norte, oeste) e espelhar oeste a partir do leste (`POST /characters/{id}/animations/{group}/mirror` existe) [FATO que o espelhamento existe]. Para objetos pequenos (ovo, ninho, colmeia) usar `create-1-direction-object` a partir de 16 px (10 gerações para 16-32 px).
- **E. Insetos e polinizadores** (abelha): tratar como **partícula de 2-4 quadros** gerada em 16x16 ou 32x32 com `create-image-pixen`, sem esqueleto.
- **F. Criaturas abaixo de 10 px** (lêmure-rato, camaleão-folha, camarão): gerar em 32x32, recortar e **aprovar por inspeção visual** antes de animar; reduzir a 2 a 4 quadros (piscar, deslocar 1 px). Se a legibilidade falhar, tratar como ícone de coleção, não como sprite andando.
- **G. Não usar `resize` para encolher um sprite 64x64 a 16x16** como atalho: a doc recomenda passos de no máximo 50%, não garante preservar grade de pixels e custa 1 geração por chamada.
- **H. Validar sempre com um lote de 1**: Pixen, Pro Flash e pixminimax têm comportamento diferente em < 32 px; conferir grade (pixels isolados), transparência e consistência de cor entre quadros antes de gerar variações.

**Alinhamento com o projeto (CLAUDE.md IV-21):** 100% de arte final PixelLab e sem cópia de ativos. Os pontos A a H preservam isso. Não foi gerado nada nesta pesquisa.

### 3.3 Custos documentados [FATO]

Unidade: "gerações" de assinatura; em créditos pré-pagos (USD) vale o preço indicado pelo próprio endpoint.

| Operação | Custo em gerações | USD documentado |
|---|---|---|
| Imagem Pro Flash (16 a 96 px) | 5 (6 de 100 a 208; 9 de 212 a 256) | "consultar `GET /pro-flash/cost`" |
| Personagem Pro Flash, 8 direções | 6 (16-88 px), 7 (92-96), 8 (100-128), 9, 10, 11, 12, 15, 16, 17 (até 256) | -- |
| Personagem padrão 4/8 direções | 1 | -- |
| Personagem v3 do zero | 1 (pixen) + ceil(s*s*8/65536); o guia MCP lista 2 para 16-90 px, 3 para 91-128 | -- |
| Personagem pro (8 dir.) | 10 (<=85 px), 15 (86-113), 25 (114-128) | ~US$0,08 / 0,115 / 0,15-0,20 (valores por faixa em outros endpoints Pro) |
| Objeto 1 direção | 10 ou 15 (por faixa de tamanho) | -- |
| Objeto 8 direções | 10 (<=84), 15 (85-112), 25 (113-168) | -- |
| Animação template (personagem) | 1 por direção (<=~92 px) | -- |
| Animação v3 | ceil(w*h*quadros/65536) por direção | -- |
| Animação pixminimax | 1 por direção (4 ou 8 quadros, qualquer tamanho); 2 (16 quadros, 64/128/256); 6 (40 quadros) | -- |
| Animação skeleton-v3 | 2 (3 quadros), 3 (8), 4 (15) | -- |
| `estimate-skeleton` | 0,1 | -- |
| `estimate-custom-skeleton` | 1 por 8 quadros iniciados | -- |
| Tileset top-down padrão | 1 | -- |
| Tileset top-down `pro` | 15 (tiles <= 32 px), 25 (maiores); exige Tier 1+ | -- |
| `resize` | 1 por chamada | ~US$0,0096 típico, 9 em 10 chamadas < US$0,013, máx. US$0,022 |
| Troca de canvas (`/characters/{id}/canvas`, `/objects/{id}/canvas`) | **Grátis** | -- |
| Importar tileset/tiles | **Grátis** | -- |
| Consultar capacidades/custo Pro Flash e saldo (`GET /balance`) | Grátis (leitura) | -- |

Taxa USD por geração: pelos exemplos do próprio OpenAPI (música 10 gerações = US$0,08; sala 20 = US$0,16; sala 25 = US$0,20; fonte Pro 15 = US$0,115), a ordem de grandeza é ~US$0,006 a 0,008 por geração [INFERÊNCIA a partir de endpoints diferentes; confirmar com `GET /balance` e a página de preços].

Planos: uma fonte de terceiros (G2) lista Free Trial US$0, Tier 1 "Pixel Apprentice" US$12/mês, Tier 2 "Pixel Artisan" US$24/mês, Tier 3 "Pixel Architect" US$50/mês; contagem de gerações por plano **não** foi confirmada, e a API parece ser cobrada à parte segundo uma resenha. [NÃO VERIFICADO] (https://ai.g2.com/marketplace/tools/pixellab). `https://www.pixellab.ai/pricing` retornou 404 nesta pesquisa. Recursos Pro (tileset `pro`, esqueleto legado) exigem Tier 1+ segundo a doc oficial. [FATO]

### 3.4 Resumo claro: fato documentado versus inferência

**Documentado (fato):**
- Imagens de 16x16 são aceitas por Pixen, Bitforge, Pixflux (esquema), Pro e Pro Flash (experimental).
- Personagem padrão 4/8 direções: 16 a 128, tela ~40% maior, templates quadrúpedes (bear, cat, dog, horse, lion), 1 geração.
- Personagem v3: 32 a 256 por lado; sprites menores devem ser preenchidos em canvas transparente de 32.
- Animação: pixminimax até 256x256 com 4 a 40 quadros; exemplo de custo para 32x32 em 4 quadros = 1 geração; skeleton-v3 aceita rig personalizado (asas, cauda, patas extras); skeleton legado exige 16/32/64/128/256 e exatamente 3 quadros.
- Troca de canvas grátis, sem escala, só aumenta ou reduz margem transparente (nas rotações; animações mantêm seu canvas).
- Custos por faixa de tamanho listados acima.

**Inferido (não testado):**
- Que gerar em 32x32 com o animal ocupando parte do canvas e recortar localmente produzirá sprites utilizáveis (depende do modelo respeitar a escala).
- Que o esqueleto `cat`/`dog` fornece boa base para lêmures, tenrecs e geco.
- Que 4 direções + espelhamento bastam para o jogo em vista 3/4.
- Tamanhos de sprite em jogo da tabela 2.3 e os valores de partida das checagens 1.3.
- Custo USD por geração (~US$0,006-0,008).

**Não encontrado nesta pesquisa:**
- Limite inferior de `first_frame` para pixminimax, animate-with-text-v3 e animate-with-skeleton-v3 (apenas limite superior de 256 declarado).
- Contagem de gerações por plano e preços oficiais de assinatura.
- Qualidade real de saídas < 32 px para animais; requer um lote de teste de 1 sprite com autorização de créditos.

### 3.5 Próximos passos sugeridos (sem gastar créditos agora)

1. Consultar gratuitamente `GET /pro-flash/capabilities` e `GET /balance` (precisa de token do projeto) para confirmar saldo e preços exatos.
2. Com aprovação de créditos, rodar **um único teste** por estratégia (A, B e C da 3.2) em uma espécie (ex.: galinha-d'angola 14x14 em tela 32x32 e tenrec 12x8 em tela 32x32) e medir: pixels isolados, estabilidade de pivô, cores por quadro, legibilidade a 480x270.
3. Medir nas referências locais do IV-21 as dimensões de árvore, porta, casa e caminho para fechar as checagens da Parte 1.3 (hoje [INFERÊNCIA]).
4. Buscar fontes específicas para os candidatos [NÃO VERIFICADO] (mariposa-cometa, sunbird, fody, caranguejo-violinista) antes de incluí-los no GDD.

---

## Índice de fontes (URLs)

- Stardew: https://stardewvalleywiki.com/Modding:Maps ; https://stardewvalleywiki.com/Modding:NPC_data ; https://stardewvalleywiki.com/Modding:Animal_data ; https://stardewvalleywiki.com/Trees ; https://stardewvalleywiki.com/Coop ; https://stardewvalleywiki.com/Modding:Wild_trees ; https://stardewvalleywiki.com/Modding:Fruit_trees ; https://stardewvalleywiki.com/Modding:Buildings ; https://forums.stardewvalley.net/threads/sprite-sizes-character-sheets-pixel-art.5597/latest ; https://beebom.com/stardew-valley-barn-guide ; https://freegamesprites.com/news/tile-size-2d-game-pixel-art-guide ; https://image-to-pixel-art.pages.dev/blog/stardew-valley-cozy-pixel-art
- Fauna: https://animaldiversity.org/accounts/lemur_catta/ ; https://lemur.duke.edu/discover/meet-the-lemurs/ring-tailed-lemur ; https://www.pbs.org/wnet/nature/ring-tailed-lemur-fact-sheet ; https://animaldiversity.org/accounts/Propithecus_verreauxi/ ; https://pmc.ncbi.nlm.nih.gov/articles/PMC6174962 ; https://primate.wisc.edu/primate-info-net/pin-factsheets/pin-factsheet-mouse-lemur/ ; https://lemur.duke.edu/discover/meet-the-lemurs/grey-mouse-lemur ; https://pmc.ncbi.nlm.nih.gov/articles/pmid/36411297 ; https://doi.org/10.1017/S0266467413000011 ; https://www.kyoto-u.ac.jp/en/research-news/2023-02-13 ; https://brill.figshare.com/articles/journal_contribution/The_role_of_lemur_seed_dispersal_in_restoring_degraded_forest_ecosystems_in_Madagascar/19042457/1 ; https://www.fs.usda.gov/wildflowers/pollinators/animals/unusual.shtml ; https://lemur.duke.edu/eat-me-a-coevolution-story ; https://agritrop.cirad.fr/587912 ; https://madagascar.co.uk/blog/2026/05/madagascars-tiny-helpers-how-beekeeping-helping-farmers-and-nature-thrive ; https://animaldiversity.org/accounts/Tenrec_ecaudatus/ ; https://www.nationalzoo.si.edu/animals/lesser-hedgehog-tenrec ; https://animaldiversity.org/accounts/Numida_meleagris ; https://mpala.org/field_guide/view/helmeted_guineafowl/ ; https://pmc.ncbi.nlm.nih.gov/articles/PMC6775217 ; https://www.fao.org/4/an470e/an470e10.pdf ; https://www.kmae-journal.org/10.1051/kmae/2022025 ; https://link.springer.com/content/pdf/10.1007/s10530-018-1859-0.pdf ; https://europeanjournaloftaxonomy.eu/index.php/ejt/article/view/2995 ; https://sciencepress.mnhn.fr/en/periodiques/zoosystema/24/1/les-crabes-d-eau-douce-de-madagascar-crustacea-decapoda-potamoidea ; https://animaldiversity.org/accounts/Furcifer_pardalis/ ; https://pmc.ncbi.nlm.nih.gov/articles/PMC3279364 ; https://www.dublinzoo.ie/animals/madagascar-giant-day-gecko/
- PixelLab: https://api.pixellab.ai/v2/openapi.json ; https://api.pixellab.ai/v2/llms.txt ; https://api.pixellab.ai/mcp/docs ; https://www.pixellab.ai/docs ; https://www.pixellab.ai/docs/tools/animate-with-skeleton ; https://ai.g2.com/marketplace/tools/pixellab
