# MM31-J2 | Memórias dos lugares e investigação de conteúdo

Base decaf67, candidata de integração do calendário e do caderno de gostos. Sem modificar a branch de produção do Codex.

## Leitura direta da referência

Nesta sessão, reaberto o split_content.apk completo de 361.158.047 bytes, ZIP com diretório central válido e 3.561 entradas, das quais 3.550 XNB. A cópia do APKS externo disponível nesta sessão está truncada; não se afirma validação integral desse pacote externo. Os XNB consultados foram lidos por zipfile, com CRC do membro, comprimento XNB, descompressão LZ4 quando indicada, leitura dos type readers e dicionários e verificação de fim do payload.

Data/SecretNotes.xnb: 38 registros int/string (27 notas e 11 registros em faixa 1001–1011). Há 10 referências a imagens, 28 textos, incluindo pistas de preferências dos moradores, observação ambiental, narrativa de lugares e instruções. Nenhuma imagem ou texto original foi incorporado. Data/Bundles.xnb: 31 registros string/string, 7 grupos pelo prefixo da chave, sete campos delimitados por barra em todas as entradas. Data/CraftingRecipes.xnb: 150 registros com seis campos. Data/Fish.xnb: 74 registros, dos quais 64 têm 14 campos e 10 têm oito. Data/EngagementDialogue.xnb e ExtraDialogue.xnb: 26 e 147 registros integralmente lidos. Contagens e estrutura não comprovam toda a lógica do jogo original nem significam que os sistemas de casamento, conjuntos comunitários ou pesca do Ilha Viva foram alterados nesta etapa.

## Aplicação

O mundo já possuía gatilhos de leitura sem memória. Agora oito objetos existentes da vila, do pomar, da Mata e do Vale do Sul permitem registrar memórias autorais ao observar com a mão livre. O contexto sinaliza a primeira leitura, o HUD informa a anotação, e Diário → Descobertas → Memórias permite reler, consultar data e ativar uma rota relacionada. Antes de descobrir, há somente pistas de localização; o menu não entrega a memória remotamente. A leitura existente continua funcionando. Não há geração de arte, mudança de mapa, bônus econômico ou obrigatoriedade de completar a coleção.

Dados limitados ao catálogo e ao dia de primeira leitura, em progresso.stats. Validação recusa objetos desconhecidos, datas futuras, valores inválidos e mais memórias do que leituras históricas. Saves antigos não recebem memórias fictícias. Testes incluem gatilho e posição adjacente real, ação de ler, reuso, recarga, ausência de alterações em recursos, consulta de interface e layout. A suíte não comprova caminhada completa desde o spawn nem teste físico Android. A validação final ainda depende da CI.

## Continuidade

Preservar a identidade arquitetônica, orçamento PixelLab e trabalho concorrente do Codex. Usar a branch candidata somente após CI. A investigação de bundles e narrativa social é uma frente de design futura, não uma implementação declarada de casamento ou de centro comunitário.
