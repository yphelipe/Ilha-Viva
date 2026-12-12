# MM32-J | Receitas flexíveis e produção com confirmação

12/12/2026. Base fcd01a2 (identidade individual aprovada na CI 49017177020). Candidata independente do Codex MM32; não avançar a branch ativa antes de conciliar HEAD e validar.

## Nova leitura direta da referência

Nesta sessão foi aberto o split_content.apk de 361.158.047 bytes existente no ambiente local: ZIP com 3561 membros. A cópia do APKS externo disponível está truncada (241.025.024 bytes); não afirmar integridade de todo o APKS. Leitura de Data/CookingRecipes.xnb e Data/CraftingRecipes.xnb, CRC de cada membro pelo zipfile, comprimento XNB, descompressão LZ4, leitores, inteiros de 7 bits e dicionários string/string até EOF, sem chaves repetidas.

- Culinária: 81 registros com cinco campos. 12 receitas têm um par de ingrediente, 25 dois, 36 três e 8 quatro. 21 receitas contêm seletores negativos (22 ocorrências, 3 seletores distintos). Campo de desbloqueio: 36 começam com f, 34 l, 9 s, 1 default, 1 null.
- Fabricação: 150 registros com seis campos. 37 receitas têm um par de ingrediente, 42 dois, 56 três, 14 quatro e 1 cinco. 2 receitas com seletor negativo. Desbloqueio: 71 s, 53 null, 14 l, 11 default e 1 f. O valor do campo não implica que a condição seja executada exatamente da mesma forma em todos os casos.
- Cabeçalhos adicionais: Machines (39 entradas declaradas, 39 leitores), FarmAnimals (14, 24), Crops (50, 18), FishPondData (36, 21), TailoringRecipes (322, 5). Não deserializei integralmente estes catálogos refletivos.
- A documentação https://stardewvalleywiki.com/Modding:Recipe_data identifica seleção por ID e categoria, quantidade e desbloqueio; https://stardewvalleywiki.com/Cooking descreve ingredientes visíveis na interface, fontes de estoque e indicações de falta. Não reproduzir conteúdo comercial, código ou tabelas.

## Implementação autoral

Mantidas as dez receitas básicas e sete técnicas existentes, acrescentando três técnicas (total de dez variantes). Caldo da maré: dois peixes de bagre, carpa ou truta, mais um nabo; culinária 3. Ensopado de raízes: duas raízes de nabo, mandioca ou batata-doce, mais um ovo; culinária 4. Adubo de folhas da mata: duas folhas/flores de aloé ou flor silvestre, mais um ovo; coleta 3. Saídas reutilizam os itens já existentes. Os valores são propostas, não economia integralmente balanceada.

O catálogo aceita grupos explícitos disjuntos, até duas famílias e cinco tipos de ingredientes visíveis, com validação de quantidade, duplicação, sobreposição e autorreferência. O planejador calcula máximo de lotes com a soma das opções, não duplica recursos, prioriza mochila, depois despensa se autorizada, e dentro de cada fonte usa a ordem declarada. Não acessa remessa. Consome somente na transação EstoqueTx, preservando graus, saídas e contadores; sem mudança de schema de save. A cotação de receitas flexíveis usa a composição efetiva, e não apresenta custo exato quando faltam ingredientes. Receitas antigas conservam a cotação hipotética habitual.

Interface Fogão e bancada → Técnicas: Ver preparo abre a composição concreta, com consumo por ingrediente e fonte, falta ou requisito, confirmação explícita e retorno. Mesmo bloqueada, a técnica permite consulta. Se o plano mudou, a confirmação reexibe a composição, sem produzir até nova confirmação.

Testes receitas_flexiveis_tests.gd: 750 combinações de estoque/fonte/lote para capacidade e débitos; catálogo inválido, bloqueio por perícia, fontes, qualidade, cotação, transação, limite de saída, recarga, fabricação, cliques e plano obsoleto. Atualizado teste de contagem de variantes. CI completa ainda necessária. Nenhuma geração de arte nem consumo PixelLab. Não foi executado Godot local nesta sessão.
