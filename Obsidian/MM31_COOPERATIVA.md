# MM31-J3 | Cooperativa da vila

Candidata sobre 30b1ed4. Branch de produção permanece independente enquanto Codex trabalha.

## Aprendizado verificado nesta sessão

Reaberto via Python o split_content.apk de 361.158.047 bytes, com 3561 membros e 3550 XNB. O APKS externo local está truncado, não é uma cópia integral validada. Descompressão LZ4 e leitura de tipo, tamanho e CRC dos membros estudados. Data/Bundles: 31 registros, todos com sete campos; os grupos de três tokens de requisitos representam 135 alternativas para 115 espaços exigidos, 7 conjuntos com mais alternativas que espaços. Leitura integral até EOF, sem distribuir nomes, valores de itens ou conteúdo comercial. Data/Quests: 66 registros lidos integralmente; 24 ItemDelivery e 24 Basic. Data/SpecialOrders: cabeçalho de dicionário refletivo, 33 registros declarados e 15 leitores, incluindo duração, listas de objetivos e recompensas; não deserializamos integralmente seus registros. Documentação complementar: https://stardewvalleywiki.com/Bundles e https://stardewvalleywiki.com/Modding:Special_orders. A distinção entre contribuição, objetivo, entrega e recompensa motiva um sistema autoral sem copiar catálogos do original.

## Aplicação no jogo

Quadro da praça → Cooperativa. Três projetos independentes: Horta partilhada, Reserva de alimentos e Rede de ofícios. Cada projeto exige três contribuições, com duas alternativas por espaço; o jogador escolhe uma e pode completar em dias/estações diferentes. Nove espaços e dezoito opções autorais. As entregas são definitivas, com dois toques de confirmação, consomem o estoque real e respeitam os graus de qualidade. Não expiram, não dão dinheiro, amizade ou experiência.

Cada projeto concluído libera uma troca de recursos a cada sete dias absolutos, no quadro real, entre 8h e 18h fora de feira: nabos por sementes, ovos por ração e madeira por pedra. Preços e quantidades são propostas de design, não balanceamento comprovado. O sistema não cria recursos sem contrapartida. Reutiliza EstoqueTx para impedir débito sem saída e preservar qualidade. Persiste escolhas, datas e último uso em progresso.stats, sem novo schema. Tentativa remota, opção repetida, falta de itens, saída cheia e troca antes da conclusão não devem alterar o save. Na UI, o primeiro toque confirma e a operação bem-sucedida solicita salvamento. Sem arte nova, sem prédio de cooperativa e sem alteração do mapa. Serviços e interface são candidatos até CI.

Testes: cooperativa_vila_tests.gd cobre presença junto ao gatilho existente, cliques reais, alternativas, qualidade, capacidade máxima, intervalo, feira e migração/validação. Não equivale a caminhada completa, balanceamento econômico de longo prazo ou teste físico S23. Zero créditos PixelLab.

Integrar apenas após verificar CI e o HEAD do Codex; preservar as regras de identidade arquitetônica e todas as funções existentes.
