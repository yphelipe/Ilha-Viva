# MM18 | Auditoria macro do APK e expansão sistêmica

## Evidência direta (11/12/2026)
O APKS original pôde ser reaberto completo nesta sessão. 419.940.074 bytes, SHA-256 36339b68b29f150bb1381ebddc2de3aecd0c60691265ef87af5521307673ef4a. Os três splits conferem em tamanho e SHA-256 com o manifesto. Não houve instalação, teste de assinatura/proveniência ou execução de Stardew. Varredura direta: 3550 XNB, 3533 cabeçalhos decodificados; 3524 LZ4, 9 sem compressão, 17 fontes LZX não suportadas. 2179 dicionários primitivos integralmente consumidos, sem sobras: Characters 657 arquivos/40033 registros, Data 802/23458, Strings 720/99402. Total 162893 incluindo traduções. Catálogos principais neutros: 69, 20 integralmente lidos (1978 registros), os demais têm cabeçalho e contagem da raiz quando aplicável. 179 cartas (107 com marcador de anexo), 81 receitas de cozinha (1–4 pares de ingredientes), 150 de fabricação (1–5). Os números não são mecânicas distintas; não representam domínio integral da lógica do executável. Ver metricas_macro_catalogos.json. Nenhum texto, ID de conteúdo, sprite, som ou mapa comercial foi copiado para o jogo. Scanner agregado reutilizável tools/lab_xnb_catalogos.py baseado no método executado nesta sessão; a versão publicada ainda não foi executada como arquivo do repositório. Requer Python e lz4 e o APKS local, que não está no Git.

## Base tecnicamente validada
64026b7, CI 48699123689: ROTINA_ANIMAIS 22/0, GADO_BEM_ESTAR 203/0, QA_FIM 0, PERF_TESTES_OK, APK 16481856017. A base de Claude ainda está ce0de85, branch claude/novo-rpg-base-limpa. Não confundir candidata Jarbas com integração ao ramo Claude ou aprovação visual.
Contagem independente do código do Ilha Viva: Defs.ITENS 35; CROPS 6; RECEITAS 10 (8 cozinha, 2 fabricação); CATALOGO 12 itens fixos (não inclui melhorias); Progresso.MISSOES 34. Três NPCs sociais, duas famílias de animais domésticos, seis interiores legados. As contagens não medem qualidade nem percentual de conclusão.

## Aplicação: condições + correspondência
Referência pública: https://stardewvalleywiki.com/Modding:Trigger_actions e https://stardewvalleywiki.com/Modding:Game_state_queries (consultadas 11/12/2026). O primeiro separa gatilho, condição, ação e marcador de execução única; o segundo oferece condições de estado. A implementação do Ilha Viva é autoral, sem interpretar comandos externos. condicoes_mundo.gd acrescenta clima, estatística, amizade, horário e local; corrige comparação de estação com número JSON integral. Validação de tipos, limites, duplicatas e IDs.
correio.json: 10 cartas próprias de Lúcia, Teo e Bento, disparadas no amanhecer após as condições. 3 anexos modestos (1 adubo, 3 rações, 1 flor); não há nova moeda, item, arte, loja ou bloqueio de receita existente. correio.gd: catálogo validado, chegada e leitura persistidas em stats (prefixos correio_chegou_/correio_lida_), leitura uma vez, anexos recolhidos no mesmo comando, consultas defensivas, ordem estável, validação de ID e datas antes de mutar save. Sem novo schema de save, pois stats já preservam chaves arbitrárias em versões anteriores; legado sem correspondência nova. Não há caixa de correio física: é uma seção paginada do Diário. HUD avisa ao amanhecer e UI pede salvamento após leitura. Se gravação falhar, a leitura e inventário permanecem consistentes em memória; nenhuma promessa de gravação bem-sucedida. Testes verificam condições, entrega, releitura, reabertura, estado inválido, legado e interface. Gate do APK exige o JSON. CI candidata ainda pendente; sem execução local Godot.

## Matriz de aprofundamento (não é percentual nem promessa de paridade)
| Frente | Evidência de referência | Próxima lacuna concreta no Ilha Viva |
|---|---|---|
| Mundo/arquitetura | 259 mapas tBIN, 91 Locations, 25 Buildings, 18 HomeRenovations; corpos refletivos pendentes | topologia de regiões, portas e abrigos animais, plantas compartimentadas, reforma física e decoração aprovada |
| Economia | 77 Shops, 39 Machines, 807 Objects; leitura raiz | catálogos e condições por ofício, balanceamento de 1–3 anos, cadeias completas e variedade sem grind |
| Cultivo | 50 Crops, 8 FruitTrees, 11 WildTrees, 5 GiantCrops; leitura raiz | famílias de culturas, estações e biomas, arte de crescimento, decisões de manejo |
| Animais | 14 FarmAnimals, 3 Pets; leitura raiz | abrigo físico, crias visuais, reprodução bovina, outras espécies por habitat |
| Comunidade | 48 Characters, 39 GiftTastes integral, agendas e eventos estudados | aprofundar três moradores, escolhas, amizade, romance/família e novos NPCs com arte/rotina próprias |
| Narrativa | 179 cartas e 66 missões integrais; 31 TriggerActions raiz | correspondência candidata agora; eventos encadeados, escolhas, objetivos comunitários, cenas com ações e recuperação |
| Fabricação/culinária | 150/81 receitas integralmente lidas | variedade autoral por ofício, aprendizado de novas receitas, UI paginada, precificação e processamento |
| Pesca/exploração | 74 Fish integral, 36 FishPondData raiz, 38 SecretNotes integral | habitats, espécies, descoberta ambiental e progressão de longo prazo |
| Personalização | 645 Furniture integral; roupas, pisos e paredes identificados | avatar masculino completo, arte PixelLab autorizada, móveis e acabamentos persistentes |
| Áudio/UI/Android | bancos de áudio identificados, 105 descrições de animação integrais, 17 fontes LZX pendentes | UX real Android, sons próprios, capturas e teste S23; não confundir CI Linux/boot emulador com aceite humano |

## Sequência de produção
1. Validar e consolidar as candidatas na linha de produção sem sobrescrever Claude.
2. Prioridade de jogabilidade: abrigo físico, narrativa/relacionamentos e mundo conectado em paralelo com catálogo de profissões e fabricação.
3. Prioridade visual: completar avatar masculino e famílias de arte obrigatórias pela régua casa_d, sem liberar kits reprovados.
4. Fazer novas fatias completas por sistema com testes de integração, economia, salvamento e cena. Não multiplicar conteúdo sobre base reprovada nem usar quantidades do Stardew como quota de cópia.
5. Engenharia reversa remanescente: interpretar os tipos refletivos dos principais catálogos, cruzar metadados e comportamento observado, distinguir dados estáticos de regras em execução. Foco nas mecânicas relevantes ao RPG rural sem combate, não nos sistemas de combate/multiplayer.

Nenhum gasto PixelLab. Sem novo APK aprovado desta candidata nem teste físico S23. A interface e os anexos são decisões candidatas de implementação; aceite visual e balanceamento permanecem abertos.
