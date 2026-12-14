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
