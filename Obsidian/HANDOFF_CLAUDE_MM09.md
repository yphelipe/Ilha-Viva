# Retomada Claude | próximos trabalhos após MM09-C

Base técnica mais recente: MM09-B `3caa3da` e candidata MM09-C, branch `novo-rpg/mm09c-compostagem`. Consultar Actions e 00_CHECKPOINT antes de integrar; só fast-forward depois dos gates, se a branch principal não tiver divergido. Ler stardew-game-director e stardew-visual integralmente.

## Foco de produção visual (dentro dos tetos já autorizados)
- Interface: agora slots 32 px, área útil 28 px. Validar amostra original na cena. Não reduzir pixel art por razão não inteira. Verificar carpa e outros ícones existentes primeiro; não gerar lotes antes de vencer comparação.
- Ambiente: priorizar densidade, transições orgânicas, água/margens, variações de vegetação e composição na mesma família visual da casa. Conferir saldo e autorizações por categoria, não presumir crédito extra.
- Galinheiro G8 e Teo D continuam candidatos; preservar comparações e aceite Yan. Corrigir abertura de aves/telhado se houver margem autorizada; testar acesso/colisões e silhueta.
- Composteira física é dependência de arte futura; estudar dimensão, material e localização junto ao galinheiro, integração com estado pronto/em maturação e acesso real. Não gerar fora de teto ou usar placeholder como final. Atualmente a interação é por menu localizado, sem objeto físico.

## Foco paralelo de programação
- Integrar apenas versões comprovadas e verificar v6/v7, sem downgrade; registrar logs e APK.
- Dar leitura do solo por canteiro, estudar irrigador como construção/equipamento com arte autorizada, prova de água/cobertura e economia de ações.
- Expandir diversidade de culturas, NPCs e mundo com fatias jogáveis completas. Evitar acumular sistemas textuais sem integração visual e revisão em cena.
- Ampliar bots de produção e testar incentivo real da compostagem; cesta anual de culinária não substitui esse teste.

Prioridades propostas por Jarbas; não representam nova autorização financeira, aceite artístico ou ordem irreversível. Meta obrigatória: Stardew Valley melhorado no jogo inteiro.


## Adendo MM09-D
Candidato em novo-rpg/mm09d-irrigacao (dependente MM09-C), rede localizada 3×3/5×5, reservatório e integração com solo/clima. Priorizar representação física autoral coerente com a lagoa/roça, não criar tubulação ou objeto invisível como entrega final. Preços e regras candidatos; testar em cena, CI, Android e validar com Yan. Não gastar créditos fora de teto.


## Adendo MM09-E
Aves individuais candidatas na branch novo-rpg/mm09e-aves: ID/perfil e dados de cuidado, UI e variação da circulação. Priorizar animações PixelLab de andar, ciscar, descansar e demais comportamentos com coerência física; não prometer sprites existentes. A futura IA deve associar necessidades e locais reais do mapa, sem tornar o jogador escravo de cliques diários.


## MM09-F | Interação direta com aves (candidato)
- Circulação passa a pertencer à FarmSim, com posição compartilhada pela visão e pelo contexto de ação; o relógio avança as aves apenas uma vez. Posição é transitória, reconstruída no carregamento; identidade/vínculo continuam persistidos no save v9, sem novo schema. Mão + ave na célula à frente e distância inferior a 28 px permite carinho individual; prioridade anterior de NPC, gatilho, água, flor e cultura preservada. A ação usa a mesma trava diária do menu, sem energia/recurso extra, e causa pausa curta no local. Feedback com nome da ave; correção do aviso de colheita que dizia nabo mesmo ao colher outra cultura.
- Estendido o teste integrado de toque para caminhar até uma ave real, verificar a mesma referência da cena, interagir e impedir duplicação. Gate de CI obrigatório; ainda sem teste de aparelho, animação PixelLab de carinho, colisão jogador/ave ou comportamento de aprendizagem. Sem créditos consumidos. Branch novo-rpg/mm09f-interacao-aves depende de MM09-E e sua própria CI.
