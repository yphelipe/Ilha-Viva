# Costa Viva • Ponta da Costa

## 1 • Praia de areia coral

| Entrada MM58 | Malha MM60 |
|---|---|
| [![](evidencias/mm60/antes/caminho_1x.png)](evidencias/mm60/antes/caminho_2x.png) | [![](evidencias/mm60/coral/caminho_1x.png)](evidencias/mm60/coral/caminho_2x.png) |

Base f0a4c3f. O [catálogo de Yan](MM40B_83_REFERENCIAS.md) foi a referência disponível. O ZIP não estava montado. A leitura de floresta e areia do item 49 orientou a divisão entre oeste sombreado e enseada leste. Os itens 46, 50 e 77 orientaram curvas que conduzem às placas, ao mirante e ao bosque. Os itens 62, 64 e 70 orientaram a remoção da franja verde na beira de areia sem alterar as águas, as colisões ou a profundidade. As vistas mostram o dia 7 às 10h, com o mesmo foco e escala, no Godot 4.6.3. O alinhamento usa o pé dos personagens e a malha de 16 px.

H3 vegetação e terreno, H3_tileset_coral_mm60, job 1bd99243-8891-4a52-bbec-05cfbdd12281, conjunto b330d793-9c18-4c7e-b850-eb36634500e3. Saldo 776,6 → 775,6. Uma chamada de 1 crédito para os 16 cantos Wang. Os hashes ficam no manifesto. O original llll é areia, uuuu é a amostra de grama usada para separar o fundo. Na primeira vista a repetição dos grãos denunciou a malha. A versão integrada varia a origem de amostragem só nos interiores, preserva as junções e usa os pixels da água já ativa. Integração técnica para inspeção independente, sem aceite artístico definitivo.

## 2 • Ensaios no lugar de uso

| Antes | Ensaio antes de montar o estrado |
|---|---|
| [![](evidencias/mm60/coral/mirante_1x.png)](evidencias/mm60/coral/mirante_2x.png) | [![](evidencias/mm60/ensaio/mirante_1x.png)](evidencias/mm60/ensaio/mirante_2x.png) |
| [![](evidencias/mm60/coral/margem_1x.png)](evidencias/mm60/coral/margem_2x.png) | [![](evidencias/mm60/ensaio/margem_1x.png)](evidencias/mm60/ensaio/margem_2x.png) |

Cada imagem abre a vista 2×. H3_veludo_praia_mm60 (26 × 28, 775,6 → 774,6) tem recorte transparente, mas o volume esférico e a base marrom parecem um torrão sobre a areia. Rejeitado, arquivado fora do jogo. H3_vigia_mare_mm60 (40 × 34, 774,6 → 773,6) tem frente nivelada, apoios e livro distinguíveis contra a água. Selecionado para teste com estrado e serviço de maré. Ambos custaram 1 crédito, via PixFlux síncrono. Guias geométricas próprias em tools/guias, recibos em godot/art/_respostas e SHA256 no manifesto. Sem uso das sete saídas MM58. As referências 28, 37 e 78 exigem continuidade de identidade. Sem garantia do busto de Lúcia, mantivemos o retrato e evitamos o débito.

## 3 • Mapa de habitats e usos antes do novo lote

Revisão 2513586. Câmeras de teste das 10h, sol, dia 7. As vistas 09, 30, 46, 49, 50 e 77 orientam a altura das massas. As vistas 03, 06, 24, 52 e 65 orientam a hierarquia do pátio. Os mapas 13, 19, 55, 72 e 82 orientam ligações e áreas de serviço.

| Ambiente | Domínio e uso | Transição e limite |
|---|---|---|
| Ponta | Coqueiros recuados, aloé e pervinca, galhos na areia, gramínea de duna ceifável em 114,57 | Entrada oeste 98,60. Placas em 103,61, 110,55 e 112,66. Da copa para o chão aberto, sem taboa no sal. Vigia de frente para 112,52 |
| Mata | Baobás, tamarindos e ravenalas em camadas sobre o sub-bosque | Manter o vazio junto da bifurcação da clareira 99,11 e o caminho ao banco |
| Lago | Margem doce com juncos, taboas e folhas na água | Preservar o pesqueiro 108,10, borda úmida e espaço para lançar |
| Fazenda | Pomar, sombra na casa e canteiros limpos | Acesso à varanda e portinhola do terreiro. A separação física já controla aves e manejo |
| Vila | Praça pública, jardim entre casas e pátios de serviço | Teo entra pelo 60,12. Recuo para barco e redes. Bento entra pelo 69,19, via carroçável para pilhas de madeira e barril a leste. Preservar vizinhança, fonte e acessos pela lateral |

O primeiro passeio completo em carreira Vida livre confirmou três dias sem injetar itens, 3704 passos de simulação no exterior com a protagonista, entrega de carpa e retorno ao quarto amanhecer. Em fecd8b2 foram incorporados os testes de c68e1fe sem alterar a branch MM59B após passar em hidrografia (184), guias 47/48 e UI (400).

## 4 • Linha de vento

[![](evidencias/mm60/ensaio/duna_1x.png)](evidencias/mm60/ensaio/duna_2x.png)

H3_graminea_duna_mm60. 30 × 28 px. Saldo 773,6 → 772,6. O primeiro plano de areia deixa as espigas visíveis e não há chão colado. Seleção para teste de corte com a foice e recuperação após seis noites. A pervinca de 103,56 é rasteira e atravessável. A palmeira do primeiro estudo não serve para essa âncora. A moita salina substitui a pervinca da areia, mantendo a passagem. Para proteger a margem alta da floresta no noroeste e distinguir o bosque da palma solitária a leste, o piloto de copa de tamanu deve usar o apoio já sólido de 107,53 e deixar livre o aloé.

[![](evidencias/mm60/ensaio/tamanu_1x.png)](evidencias/mm60/ensaio/tamanu_2x.png)

H3_tamanu_mm60. 50 × 65 px. Saldo 772,6 → 771,6. O piloto perdeu a irregularidade da copa e a escala das folhas. Rejeitado. A composição usa um tamarindo do acervo no apoio de 107,53. Não houve série. Cinco chamadas H3 na missão, quatro em vegetação e terreno, uma em objetos. Nenhuma chamada H4.

## 5 • Prancha para revisão da issue 12

[Vídeo de 23,1 s pelo centro da vila](evidencias/mm60/portoes.mp4) · [24 testes e percursos](evidencias/mm60/regressao.txt) · [log feminino](evidencias/mm60/vigia_feminino.log) · [log masculino](evidencias/mm60/vigia_masculino.log)

Cada miniatura aponta para a vista Godot a 2×. As duas colunas usam o mesmo foco, iluminação, zoom e avatar. Abra a imagem da tabela em outra guia para ver 576 × 324 a 1×. Base MM58 df61f19 e código jogável de4d9c3.

| Ambiente | Antes | Depois |
|---|---|---|
| Restinga | [![](evidencias/mm60/base58/restinga_1x.png)](evidencias/mm60/base58/restinga_2x.png) | [![](evidencias/mm60/jogo/restinga_1x.png)](evidencias/mm60/jogo/restinga_2x.png) |
| Mata | [![](evidencias/mm60/base58/mata_1x.png)](evidencias/mm60/base58/mata_2x.png) | [![](evidencias/mm60/jogo/mata_1x.png)](evidencias/mm60/jogo/mata_2x.png) |
| Lago de água doce | [![](evidencias/mm60/base58/lago_1x.png)](evidencias/mm60/base58/lago_2x.png) | [![](evidencias/mm60/jogo/lago_1x.png)](evidencias/mm60/jogo/lago_2x.png) |
| Fazenda | [![](evidencias/mm60/base58/fazenda_1x.png)](evidencias/mm60/base58/fazenda_2x.png) | [![](evidencias/mm60/jogo/fazenda_1x.png)](evidencias/mm60/jogo/fazenda_2x.png) |
| Vila | [![](evidencias/mm60/base58/vila_1x.png)](evidencias/mm60/base58/vila_2x.png) | [![](evidencias/mm60/jogo/vila_1x.png)](evidencias/mm60/jogo/vila_2x.png) |
| Dois lotes contíguos | [![](evidencias/mm60/base58/vizinhos_1x.png)](evidencias/mm60/base58/vizinhos_2x.png) | [![](evidencias/mm60/jogo/vizinhos_1x.png)](evidencias/mm60/jogo/vizinhos_2x.png) |
| Quintal de Teo | [![](evidencias/mm60/base58/teo_1x.png)](evidencias/mm60/base58/teo_2x.png) | [![](evidencias/mm60/jogo/teo_1x.png)](evidencias/mm60/jogo/teo_2x.png) |
| Oficina e moradia de Bento | [![](evidencias/mm60/base58/bento_1x.png)](evidencias/mm60/base58/bento_2x.png) | [![](evidencias/mm60/jogo/bento_1x.png)](evidencias/mm60/jogo/bento_2x.png) |
| Trilha | [![](evidencias/mm60/antes/caminho_1x.png)](evidencias/mm60/antes/caminho_2x.png) | [![](evidencias/mm60/jogo/caminho_1x.png)](evidencias/mm60/jogo/caminho_2x.png) |
| Margem | [![](evidencias/mm60/antes/margem_1x.png)](evidencias/mm60/antes/margem_2x.png) | [![](evidencias/mm60/jogo/margem_1x.png)](evidencias/mm60/jogo/margem_2x.png) |
| Mirante | [![](evidencias/mm60/antes/mirante_1x.png)](evidencias/mm60/antes/mirante_2x.png) | [![](evidencias/mm60/jogo/mirante_1x.png)](evidencias/mm60/jogo/mirante_2x.png) |
| Bosque | [![](evidencias/mm60/antes/bosque_1x.png)](evidencias/mm60/antes/bosque_2x.png) | [![](evidencias/mm60/jogo/bosque_1x.png)](evidencias/mm60/jogo/bosque_2x.png) |
| Retorno | [![](evidencias/mm60/antes/retorno_1x.png)](evidencias/mm60/antes/retorno_2x.png) | [![](evidencias/mm60/jogo/retorno_1x.png)](evidencias/mm60/jogo/retorno_2x.png) |

As folhas correm com a proximidade física. A abertura considera também cada morador, antes que o pé encoste na passagem. As travessas fixas acompanham os apoios sólidos dos cafeeiros, barril e lenha. A rua lateral fica livre. Em tools/passagens_mm60.gd, Teo cruza o portão vindo da praça e sai novamente. A jogadora atravessa os dois lotes. Os 231 quadros a 10 Hz são de desktop com HUD, sem saltos entre os dois pátios. Bento trabalha dentro da oficina.

### Vigia das correntes

| Antes | Medição | Montagem | Mesa | Serviço |
|---|---|---|---|---|
| [![](evidencias/mm60/jogo/mirante_1x.png)](evidencias/mm60/jogo/mirante_2x.png) | [![](evidencias/mm60/jogo/marca_1x.png)](evidencias/mm60/jogo/marca_2x.png) | [![](evidencias/mm60/jogo/obra_1x.png)](evidencias/mm60/jogo/obra_2x.png) | [![](evidencias/mm60/jogo/livro_1x.png)](evidencias/mm60/jogo/livro_2x.png) | [![](evidencias/mm60/jogo/aberta_1x.png)](evidencias/mm60/jogo/aberta_2x.png) |

Os cinco enquadramentos acima isolam as fases para inspeção. As capturas a seguir são da partida contínua e comprovam o acesso real. A rota usa o tempo de simulação acelerado. Avisos em tempo de tela, como a carpa, podem permanecer em imagens posteriores.

[Diário](evidencias/mm60/rota/feminino_diario.png) · [Pesca na chuva](evidencias/mm60/rota/feminino_fisgada.png) · [Secador](evidencias/mm60/rota/feminino_redes_secar.png) · [Entrega](evidencias/mm60/rota/feminino_redes_entregar.png) · [Foice](evidencias/mm60/rota/feminino_ceifa.png)

| Ação | Protagonista feminina | Protagonista masculino |
|---|---|---|
| Dia 1 • baixa | [![feminino](evidencias/mm60/rota/feminino_vigia_baixa.png)](evidencias/mm60/rota/feminino_vigia_baixa.png) | [![masculino](evidencias/mm60/rota/masculino_vigia_baixa.png)](evidencias/mm60/rota/masculino_vigia_baixa.png) |
| Dia 2 • Bento | [![feminino](evidencias/mm60/rota/feminino_bento2.png)](evidencias/mm60/rota/feminino_bento2.png) | [![masculino](evidencias/mm60/rota/masculino_bento2.png)](evidencias/mm60/rota/masculino_bento2.png) |
| Dia 2 • Teo | [![feminino](evidencias/mm60/rota/feminino_teo2.png)](evidencias/mm60/rota/feminino_teo2.png) | [![masculino](evidencias/mm60/rota/masculino_teo2.png)](evidencias/mm60/rota/masculino_teo2.png) |
| Dia 3 • alta | [![feminino](evidencias/mm60/rota/feminino_vigia_alta.png)](evidencias/mm60/rota/feminino_vigia_alta.png) | [![masculino](evidencias/mm60/rota/masculino_vigia_alta.png)](evidencias/mm60/rota/masculino_vigia_alta.png) |
| Dia 3 • abrir o livro | [![feminino](evidencias/mm60/rota/feminino_teo3.png)](evidencias/mm60/rota/feminino_teo3.png) | [![masculino](evidencias/mm60/rota/masculino_teo3.png)](evidencias/mm60/rota/masculino_teo3.png) |
| Dia 4 • recuperar energia | [![feminino](evidencias/mm60/rota/feminino_vigia_pausa.png)](evidencias/mm60/rota/feminino_vigia_pausa.png) | [![masculino](evidencias/mm60/rota/masculino_vigia_pausa.png)](evidencias/mm60/rota/masculino_vigia_pausa.png) |

A prova de compatibilidade usa duas partidas produzidas pelo executável Godot 4.6.3 com os scripts MM58 df61f19. tools/legado_costa_mm60.gd com CRIAR58 grava nas soleiras de Teo e Bento após uma memória. Sem a variável, lê pela versão nova, testa 12 sementes, ouro, posição livre e uma lembrança, grava em outro slot e confere todo o estado após a segunda leitura. A suíte de memórias também percorre os 15 gatilhos e conserva as 12 lembranças do cenário antigo. A inspeção visual independente ainda está pendente.

### Correção do vínculo entre planta e coleta

A CI de de4d9c3 encontrou 26 sprites cuja espécie substituía o identificador físico. A revisão preserva o tipo do mapa para sombra, coleta e reaparecimento, e separa a escolha da textura. Os cinco antigos girassóis da mata aparecem como flores silvestres baixas e continuam no ciclo da coleta. O ensaio de apoio passou em 3310 verificações sem alterar a suíte. A prancha de ambientes foi recapturada. As fotos da rota são do checkpoint de4d9c3. A CI Costa Viva gera as fotos da rota também no código corrigido.

A regressão adicional inclui os pontos de toque do Diário e a passagem dos moradores pelos portões. O boot da MM60 testa a entrada em Diário → Descobertas → Memórias → Vigia, a ativação da rota e o retorno ao mundo, além das verificações anteriores. O aceite depende dos resultados do próprio SHA e da revisão humana das imagens.

### Retorno da coleta e revisão pendente

A CI de d1e52c1 passou nos percursos da fazenda e da Costa Viva, mas o laboratório de economia parou na caixa de remessas. Reproduzido também na MM58 df61f19, dias 187 e 57 das sementes 2301 e 2302. A estratégia de coleta viajava até a Ponta sem reservar o tempo da volta. Agora calcula o custo até o apoio livre da caixa e os cinco minutos da remessa antes de sair. Mantidos os 1100 minutos, os oito planos de trabalho, a jornada de 336 dias, a conferência de crédito e a retomada. Em Godot 4.6.3 passaram 48 medições por dificuldade, 144 no total. Nenhuma mudança nos preços ou no relógio de jogo. A revisão da prancha solicitou ajustes. O aceite visual continua em aberto.

## 6 • Revisão da aprovação parcial

[Vídeo da visita aos dois quintais](evidencias/mm60/revisao/portoes.mp4) · [Trajeto do jogador e de Teo](evidencias/mm60/revisao/portoes.log)

Comparação com a seção 5. O Godot 4.6.3 registrou o mesmo foco, dia, horário e escala. Abra as miniaturas para 2×. Cada vista a 1× tem 576 × 324 pixels. O vídeo é do desktop com HUD a 1170 × 540, 279 quadros em 27,9 segundos. A revisão do novo conjunto continua aberta.

| Local | Aprovação parcial | Ajustes em jogo |
|---|---|---|
| Restinga | [![restinga](evidencias/mm60/jogo/restinga_1x.png)](evidencias/mm60/jogo/restinga_2x.png) | [![restinga](evidencias/mm60/revisao/restinga_1x.png)](evidencias/mm60/revisao/restinga_2x.png) |
| Margem | [![margem](evidencias/mm60/jogo/margem_1x.png)](evidencias/mm60/jogo/margem_2x.png) | [![margem](evidencias/mm60/revisao/margem_1x.png)](evidencias/mm60/revisao/margem_2x.png) |
| Caminho | [![caminho](evidencias/mm60/jogo/caminho_1x.png)](evidencias/mm60/jogo/caminho_2x.png) | [![caminho](evidencias/mm60/revisao/caminho_1x.png)](evidencias/mm60/revisao/caminho_2x.png) |
| Bosque | [![bosque](evidencias/mm60/jogo/bosque_1x.png)](evidencias/mm60/jogo/bosque_2x.png) | [![bosque](evidencias/mm60/revisao/bosque_1x.png)](evidencias/mm60/revisao/bosque_2x.png) |
| Retorno | [![retorno](evidencias/mm60/jogo/retorno_1x.png)](evidencias/mm60/jogo/retorno_2x.png) | [![retorno](evidencias/mm60/revisao/retorno_1x.png)](evidencias/mm60/revisao/retorno_2x.png) |
| Mata | [![mata](evidencias/mm60/jogo/mata_1x.png)](evidencias/mm60/jogo/mata_2x.png) | [![mata](evidencias/mm60/revisao/mata_1x.png)](evidencias/mm60/revisao/mata_2x.png) |
| Lago | [![lago](evidencias/mm60/jogo/lago_1x.png)](evidencias/mm60/jogo/lago_2x.png) | [![lago](evidencias/mm60/revisao/lago_1x.png)](evidencias/mm60/revisao/lago_2x.png) |
| Fazenda | [![fazenda](evidencias/mm60/jogo/fazenda_1x.png)](evidencias/mm60/jogo/fazenda_2x.png) | [![fazenda](evidencias/mm60/revisao/fazenda_1x.png)](evidencias/mm60/revisao/fazenda_2x.png) |
| Vila | [![vila](evidencias/mm60/jogo/vila_1x.png)](evidencias/mm60/jogo/vila_2x.png) | [![vila](evidencias/mm60/revisao/vila_1x.png)](evidencias/mm60/revisao/vila_2x.png) |
| Vizinhos | [![vizinhos](evidencias/mm60/jogo/vizinhos_1x.png)](evidencias/mm60/jogo/vizinhos_2x.png) | [![vizinhos](evidencias/mm60/revisao/vizinhos_1x.png)](evidencias/mm60/revisao/vizinhos_2x.png) |
| Teo | [![teo](evidencias/mm60/jogo/teo_1x.png)](evidencias/mm60/jogo/teo_2x.png) | [![teo](evidencias/mm60/revisao/teo_1x.png)](evidencias/mm60/revisao/teo_2x.png) |
| Bento | [![bento](evidencias/mm60/jogo/bento_1x.png)](evidencias/mm60/jogo/bento_2x.png) | [![bento](evidencias/mm60/revisao/bento_1x.png)](evidencias/mm60/revisao/bento_2x.png) |
| Mirante | [![mirante](evidencias/mm60/jogo/mirante_1x.png)](evidencias/mm60/jogo/mirante_2x.png) | [![mirante](evidencias/mm60/revisao/mirante_1x.png)](evidencias/mm60/revisao/mirante_2x.png) |
| Marca | [![marca](evidencias/mm60/jogo/marca_1x.png)](evidencias/mm60/jogo/marca_2x.png) | [![marca](evidencias/mm60/revisao/marca_1x.png)](evidencias/mm60/revisao/marca_2x.png) |
| Obra | [![obra](evidencias/mm60/jogo/obra_1x.png)](evidencias/mm60/jogo/obra_2x.png) | [![obra](evidencias/mm60/revisao/obra_1x.png)](evidencias/mm60/revisao/obra_2x.png) |
| Livro | [![livro](evidencias/mm60/jogo/livro_1x.png)](evidencias/mm60/jogo/livro_2x.png) | [![livro](evidencias/mm60/revisao/livro_1x.png)](evidencias/mm60/revisao/livro_2x.png) |
| Aberta | [![aberta](evidencias/mm60/jogo/aberta_1x.png)](evidencias/mm60/jogo/aberta_2x.png) | [![aberta](evidencias/mm60/revisao/aberta_1x.png)](evidencias/mm60/revisao/aberta_2x.png) |

### Ações com HUD no percurso de quatro dias

| Ação | Antes | Agora |
|---|---|---|
| feminino • baixa | ![antes](evidencias/mm60/rota/feminino_vigia_baixa.png) | ![depois](evidencias/mm60/revisao/feminino_vigia_baixa.png) |
| feminino • alta | ![antes](evidencias/mm60/rota/feminino_vigia_alta.png) | ![depois](evidencias/mm60/revisao/feminino_vigia_alta.png) |
| feminino • pausa | ![antes](evidencias/mm60/rota/feminino_vigia_pausa.png) | ![depois](evidencias/mm60/revisao/feminino_vigia_pausa.png) |
| masculino • baixa | ![antes](evidencias/mm60/rota/masculino_vigia_baixa.png) | ![depois](evidencias/mm60/revisao/masculino_vigia_baixa.png) |
| masculino • alta | ![antes](evidencias/mm60/rota/masculino_vigia_alta.png) | ![depois](evidencias/mm60/revisao/masculino_vigia_alta.png) |
| masculino • pausa | ![antes](evidencias/mm60/rota/masculino_vigia_pausa.png) | ![depois](evidencias/mm60/revisao/masculino_vigia_pausa.png) |

### Critérios e procedência

* Restinga e mata, referências 09, 30, 46, 49, 50 e 77. A praia contorna o bosque sul, a abertura para a água usa a textura seca de grass_dirt junto dos cantos de coral e a relva alta dispersa sai da areia. Os grupos baixos ficam nos pés já existentes. Juncos e taboas acompanham o lago. Hibiscos e pervincas preservam a coleta das flores.
* Mirante, referências 62, 64 e 70. O piso naval A e B, os apoios de moirao_amarra_mm48 e a sombra do estrado permanecem nas cinco fases. O acesso a pé continua em 112,52. A bancada aparece depois de dormir e o cesto retorna na fase de serviço.
* Lotes, referências 03, 06, 24, 52 e 65. Teo usa malha_pendente_mm48 e teo_int_cesto na parede do alpendre. Bento usa a parte superior do painel de ferramentas mov_oficina_painel_serra e o barril de aduelas mov_naval_barril. As peças pertencem aos grupos das fachadas sólidas. O piso de serviço desemboca na praça. As duas folhas auxiliares abrem de acordo com a aproximação. Em 61,15 a verificação física detectou a folhagem baixa e a passagem foi mantida sem travessa.
* Avisos. A captura de peixe e a próxima ação usam a mesma faixa. Na Vigia o detalhe contextual aguarda a confirmação se apagar. A rota verifica o enquadramento da mensagem e a ausência de texto simultâneo nas duas leituras e no descanso.
* Acervo PixelLab do jogo, em escala nativa. Sem novos pedidos ou geração a partir de peças recusadas. Custo adicional da revisão zero. Último saldo conciliado 771,6 após os cinco débitos H3. A comparação utiliza o catálogo textual MM40B.

[Resultados locais](evidencias/mm60/revisao/testes.txt) · [Rota feminina](evidencias/mm60/revisao/vigia_feminino.log) · [Rota masculina](evidencias/mm60/revisao/vigia_masculino.log) · [Portões com a jogadora](evidencias/mm60/revisao/portoes_feminino.log) · [Portões com o jogador](evidencias/mm60/revisao/portoes_masculino.log)
