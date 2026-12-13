# MM39 | O arroz da baixada e o amendoim da encosta

**Proposta para o viveiro · 13/12/2026 · Base MM38 em `44ad9f8`**

Na manhã seguinte à chuva, o jogador encontra uma poça no caminho do viveiro. Se abrir o escoadouro, a água da chuva sai do canteiro alto e chega à baixada. As mudas de arroz ganham água e a terra do amendoim volta a drenar. Quem chega pelo caminho alto consegue voltar mesmo com a passagem baixa alagada.

## Por que essas duas culturas

A [FAO descreve Menabe](https://www.fao.org/4/w4442f/w4442f14.htm), na costa oeste de Madagascar, como uma região de planícies irrigáveis, com chuva sazonal e intervalos secos. Os calendários malgaxes de 2025/26 incluem as duas culturas na região de Morondava, Manja e Belo-sur-Tsiribihina. A ilha fictícia pode aproveitar essa combinação em dois níveis de terreno acima da influência da maré. O canal agrícola recebe água doce do rio e da chuva.

| Cultura anual | O que as fontes sustentam | O que o jogador reconhece |
| --- | --- | --- |
| Arroz de baixada (*Oryza sativa*) | O [calendário de arroz do FOFIFA, p. 46](https://www.fofifa.mg/wp-content/uploads/2025/01/Livre-Riz-2025-2026_VM-2.pdf#page=46) lista variedades de ciclo curto. A [edição 2024/25, p. 3](https://www.fofifa.mg/wp-content/uploads/2025/01/Livre-Riz-2024-2025.pdf#page=3) situa essa categoria entre 90 e 110 dias. O [guia de arroz irrigado](https://www.fofifa.mg/wp-content/uploads/2026/02/Roll-up-Bonne-Pratique-Agricole-Riz-Irrigue-DRR_actualise.pdf) recomenda transplantar mudas, ajustar o nível da água e permitir a drenagem. | Mudas finas em tufos, folhas altas, formação das panículas e grãos dourados que curvam a haste. Soa oferece mudas para a baixada. |
| Amendoim (*Arachis hypogaea*) | O [calendário de amendoim do FOFIFA, p. 30](https://www.fofifa.mg/wp-content/uploads/2025/01/Livre-Arachide-2025-2026_VM-2.pdf#page=30) inclui a variedade [Fleur 11, com cerca de 90 dias](https://www.fofifa.mg/larachide/). A [FAO](https://www.fao.org/4/X7660E/x7660e0a.htm) destaca solo leve e bem drenado e tempo seco na colheita. | Semeadura direta, broto baixo, folhagem aberta e folíolos mais claros na maturação. As vagens aparecem ao arrancar a planta. Soa oferece sementes para levar à fazenda. |

As datas dos calendários dependem do ano agrícola e do lugar. Os intervalos acima descrevem a lavoura real. Os dias e preços abaixo são hipóteses de jogo.

## Uma escolha na primeira colheita

**Em casa**, cozinhar um bolinho da Foz com uma porção de arroz e uma de amendoim. O [turismo oficial de Madagascar](https://madagascar-tourisme.com/fr/activities/gastronomie/?ontm_categorie=0&ontm_recherche=&ontm_region=) descreve o *koba ravina* com arroz glutinoso, banana e amendoim em folha de bananeira. O bolinho é uma criação da ilha com dois ingredientes. A MM38 ainda não oferece banana no catálogo de itens.

**Na vila**, Ria pede duas porções de arroz para o almoço da escola. Se o jogador entregar, no dia seguinte chega uma carta com a contagem das porções e aparece uma bandeja na banca. A primeira entrega fica registrada. Vender a produção ou guardar para cozinhar mantém o pedido disponível. Em Vida livre, a mesma oportunidade aparece pelo correio.

## Números para ensaio

| Cultivo de verão | Custo unitário | Venda base | Noites com umidade | Margem por canteiro e noite |
| --- | ---: | ---: | ---: | ---: |
| Arroz | 35 | 84 | 7 | 7 |
| Amendoim | 30 | 78 | 6 | 8 |
| Milho atual | 28 | 70 | 6 | 7 |

A conta considera uma unidade vendida por colheita, sem bônus, adubo, saturação, deslocamento ou energia. O arroz poupa regas com o canal e o amendoim retorna mais cedo. Comparar a margem efetiva com o milho e a mandioca do [catálogo atual](../godot/scripts/sim/defs.gd) antes de fixar os valores.

## Cuidados de implementação

- A [simulação da MM38](../godot/scripts/sim/farm_sim.gd) guarda a umidade como um valor de sim ou não. A proposta inicial aplica a água do canal uma vez no ciclo diário. Chuva, regador e canal juntos contam como uma noite de crescimento. A chuva comum continua regando o amendoim. O represamento afeta a passagem e sinaliza o manejo, sem matar plantas automaticamente.
- A seleção de sementes pode trocar uma opção indisponível por outra em estoque. Ao restringir o arroz à baixada, conferir a cultura efetiva e o terreno antes de consumir energia ou item. Explicar a recusa na tela. Repetir com o último pacote, solo errado, mochila cheia e toque duplo.
- Testar o dia da primeira entrega e o seguinte com recarga, mudança de estação e ausência do jogador. Medir deslocamentos, regas poupadas e ganho líquido. Conferir uma única baixa de estoque e uma única resposta da escola.
- As duas culturas exigem estágios próprios em PixelLab e avaliação no Godot. Esta pesquisa não acrescentou arte, consumiu créditos nem alterou o catálogo jogável.
