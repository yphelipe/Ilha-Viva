# MM18 | Cultivo, rebrota, qualidade, pomar e automação

Data: 11/12/2026. Pesquisa complementar enquanto Claude executa a missão curta de integração/avatar. Não alterar a branch do Claude nem integrar sistemas experimentais ao runtime sem checkpoint.

## Evidência direta
O APKS montado nesta sessão está truncado (294.453.248 bytes; diretório ZIP externo inválido). A cópia retida de split_content.apk tem 361.158.047 bytes e SHA-256 a90797b428249e040ecfc724168ba1310858855990136b5f813da6d456872d25, igual ao conteúdo conferido na auditoria anterior. ZIP interno legível, 3561 membros. Não declarar nova validação integral do APKS externo.

Foram lidos cabeçalhos e leitores de nove catálogos XNB. O método avançou além de contagens: decodificação dos dicionários refletivos de Crops, FruitTrees e GiantCrops, com índices de leitor locais, escalares binários, listas, valores anuláveis, estruturas herdadas e regras de localização. Todos os 63 registros foram consumidos até o fim do payload, sem chave duplicada nem sobra de bytes. As regras de plantio e o modelo de produção de frutas foram interpretados à luz dos schemas públicos. Os outros seis catálogos (WildTrees, Objects, Machines, Buffs, FloorsAndPaths, Tools) permanecem apenas inspecionados estruturalmente nesta rodada. Métricas, hashes e limites em metricas_cultivos_refletivos.json. Não foram exportados IDs de itens, texturas, coordenadas, textos ou código comercial.

## Resultados do catálogo de cultivos
50 registros. 25 usam cinco fases de crescimento, 20 quatro, quatro duas e um três. Soma das durações varia de 3 a 28 dias, mediana 8. Há 34 cultivos de colheita única e 16 com rebrota (1 a 7 dias). 42 têm uma estação e 8 mais de uma. 49 exigem água, três têm sustentação, dois são adaptados à proximidade da água. 45 usam método de colheita enum 0 (mão) e cinco enum 1 (foice), conforme documentação pública. Dez têm chance de produto adicional e um aumento de rendimento por perícia. Quatro têm pelo menos um campo de pilha maior que um; em dois o mínimo bruto excede o máximo bruto. Não presumir interpretação de rendimento efetivo sem observar código/runtime. Duas culturas têm regra explícita de localização. Todas têm qualidade mínima zero; 48 não declaram teto e duas declaram teto zero. Esses limites não informam a fórmula probabilística de qualidade, que pertence à lógica de jogo.

## Pomar e grandes cultivos
FruitTrees: oito registros integralmente lidos, cada um com uma estação declarada e uma regra de fruta, todas com chance 1. Não confundir estação declarada com todas as exceções de localização e clima que o runtime pode aplicar. O campo ObjectColor introduzido na 1.6.9 foi considerado na leitura da estrutura herdada, evitando desalinhamento. GiantCrops: cinco registros, todos com pegada 3×3, uma regra de colheita e chance bruta aproximadamente 0,01. Isso demonstra combinação de geometria, produto e evento de crescimento. Grandes cultivos fantásticos não são prioridade do Ilha Viva: preservar ecossistema e identidade rural autoral.

## Auditoria da base verde 4ee6768
- Defs.CROPS contém seis culturas, duração total, estações e referência aos quatro estágios de arte. Defs.estagio_visual divide o progresso em três intervalos e estágio maduro. Não há duração individual por estágio.
- ManejoSolo.noite aplica água, saúde do solo, recuperação e adubo de aceleração; adubo atual dura um crescimento e acrescenta uma noite de progresso, além de saúde. ManejoSolo.colher registra rotação, reduz saúde e limpa adubo.
- FarmSim.usar em colher entrega uma unidade e limpa cultura/idade. Todas as culturas atuais são de colheita única. A rebrota exige novo estado, tratamento noturno, lógica de irrigação e ajuste visual; não basta deixar o sprite maduro na tela.
- O inventário, a despensa e a remessa guardam contagens por ID, sem qualidade. FarmSim.valor_item usa categoria, profissão, feira e saturação por item. Introduzir qualidade como item independente no mercado permitiria contornar a saturação. O mesmo problema surgiria se receita e transferência de estoque ignorassem a qualidade de lotes.
- Irrigacao.amanhecer já existe, seleciona cobertura por área válida, água disponível e estágio. Não implementar outro sistema de rega automática. Pomar atual tem coleta de frutas por ID/rebrota, não ciclo de muda persistente completo.
- A Casa de Beneficiamento já tem receitas, fila limitada e planejamento por dias. O catálogo de máquinas da referência oferece regras de entrada e saída, condições, itens adicionais, tempo, qualidade e feedback; reaproveitar nosso motor antes de criar outro.

## Contrato proposto para expansão (ainda não implementado)
1. Catálogo autoral de cultivo com duração por fase, condição de estação/local, política de água, método de colheita, rendimento, rebrota opcional e vínculo de arte PixelLab. Preservar IDs e comportamentos existentes na migração. Não criar culturas sem arte coerente.
2. Estado de canteiro: crescimento inicial distinto da contagem pós-colheita, contador de colheitas e identidade de plantio persistida; planta pronta não pode ser colhida novamente no mesmo ciclo. Rebrota só progride quando as condições são satisfeitas. Colisão de sustentação não depende apenas do sprite; validar circulação e acesso às culturas.
3. Qualidade: lotes por identidade de item, grau e eventual variante. Não copiar categorias, probabilidades ou multiplicadores comerciais. Definir qualidade na colheita/produção e armazená-la, com determinismo por semente da carreira e identidade estável da ação. Separar qualidade, rendimento e velocidade. Propor fertilizantes autorais com papéis distintos (manejo/velocidade, qualidade, retenção de umidade), limites de uso e feedback; não empilhar bônus indefinidamente.
4. Conservação de estoque: migrar contagens antigas para qualidade padrão; preservar transferência, remessa, receitas, cartas, pedidos, presente, alimentação e recompensas. Escolha explícita de lote, ou regra documentada de prioridade para consumo. Saturação por item base, não por grau ou variante. Cotação conjunta, ordem de avaliação determinística e mesmo algoritmo para pagar. Um produto premium jamais deve virar comum só por ser guardado ou reaberto.
5. Pomar: muda, maturação, adulta, frutificação por estação, estoque de fruta com teto e idade produtiva. Pegada física, espaço de crescimento, sombra e oclusão distintos. Usar árvores autorais de biomas já planejados e ajustar ciclos ao calendário e à experiência do nosso jogo, não copiar tempos do Stardew.
6. Produção/automação: catálogo de regras, ID de instância de máquina, reserva de entrada, estado em processamento/pronto e recolhimento. Fixar saída (item, quantidade e qualidade) quando começa um lote, salvo regra autoral explícita. Entrada automática por estoque conectado e limitado, recolhimento só com espaço disponível, nenhum consumo se fila cheia. Automação exige investimento e infraestrutura, reduz ações repetitivas sem gerar recursos gratuitos. Feedback visual/sonoro e posição física antes de arte definitiva.

## Validação exigida para próxima implementação
Testes de fase inicial, rebrota, estação, seca/chuva, irrigação, colheita por ferramenta, fertilizante consumido uma vez, qualidade determinística, migração de v17, conservação de itens em todos os canais, cotação mista e saturação conjunta, pomar bloqueado por obstáculo, capacidade de produção e retomada após fechamento do Android. Balancear lucro de culturas em 28/112/336 dias antes de definir rebrota e preços. Comparar culturas de ciclo único e contínuo com custo de sementes, espaço, tempo, água e saturação. Não usar quantidades de registros como medida de conclusão do jogo. Primeiro candidato: motor de crescimento/colheita sem alterar arte; depois qualidade integrada e expansão gradual, somente sobre uma base consolidada.

## Fontes públicas complementares
Consultadas 11/12/2026:
- https://stardewvalleywiki.com/Modding:Crop_data
- https://stardewvalleywiki.com/Modding:Fruit_trees
- https://stardewvalleywiki.com/Modding:Giant_crops
- https://stardewvalleywiki.com/Fruit_Trees
- https://stardewvalleywiki.com/Fertilizer
- https://stardewvalleywiki.com/Modding:Item_queries
- https://stardewvalleywiki.com/Modding:Migrate_to_Stardew_Valley_1.6.9
- https://stardewvalleywiki.com/Modding:Machines
- https://stardewvalleywiki.com/Hopper

O estudo binário é evidência de estrutura; os comportamentos de qualidade, maturação de árvore e alimentação automática de máquina são interpretação da documentação comunitária, não observação em execução nesta sessão. As decisões do contrato do Ilha Viva são propostas autorais, não alterações prontas. Nenhum crédito PixelLab utilizado. Sem novo APK, teste S23 ou promoção artística.