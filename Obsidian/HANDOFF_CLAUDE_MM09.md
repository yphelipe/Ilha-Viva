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


## MM09-F | Encerramento técnico e retomada Claude (09/12/2026, Brasília)
CI 48218241193 concluída com sucesso, jobs testes e apk. Culinária 3367/0, solo 47/0, compostagem 45/0, irrigação 34/0, aves 108/0, fluxo por toque 81/0, longrun 65/0, UI 121 checks. Perfil Linux p95 andando 15,06 ms, memória estática 36,2 MB, 354 draw calls, 439 nós. MM09-D/E/F integradas por fast-forward à branch Claude no commit eaeca9a. Save atual v9; sem validação S23 ou aceite visual. Não fazer downgrade. Nenhuma chamada PixelLab nas rodadas Jarbas MM08-C a MM09-F. Último saldo registrado 1208,4, lote D 23/60; conferir ledger/saldo antes de gerar. Restantes registrados por categoria: Teo 6, arquitetura 5, interface 18, vegetação/terreno 8; reserva 300 intocável. Não converter saldo geral em autorização adicional.

## Macromissão MM10 proposta para Claude
Base integrada MM09-F. Prioridade: elevar a primeira região jogável a um padrão visual comparável a Stardew, não apenas adicionar menus. Ler as duas skills obrigatórias, fazer auditoria de cena e comparação em escala antes de gastar. Usar o lote D remanescente apenas dentro das categorias já autorizadas: terreno/vegetação e água/margens, UI/ícones (slot 32, área 28), Teo e arquitetura. Preservar ativos bons e corrigir G8/Teo D conforme fichas. Animações de animais, composteira/irrigação físicas, novas construções, moradores e culturas: planejar e integrar com ativos existentes se possível; geração paga apenas se categoria e teto expressamente cobrem o ativo, caso contrário apresentar lote separado. Corrigir colisão, oclusão, movimentação e interação no cenário; não mascarar faltas com arte de protótipo. Planejar mapa conectado com geografia natural e interiores conforme direção do Yan, expandir por fatias jogáveis. Entregar código, capturas próprias comparativas, testes, APK, ledger, GDD/Obsidian e checkpoint; não chamar candidato de aprovado. Não há nova autorização financeira neste handoff.


## MM11 | Autorização explícita do Yan (09/12/2026)
Yan respondeu **Sim** à autorização da paleta experimental de objetos/vegetação e ao lote E de 22 créditos. Registry libera somente extração de cores da paleta `tools/paletas/objetos_vegetacao_proposta_v1.png`; nenhuma mudança em `aprovados`/`reprovados`, nenhum aceite de G8, Teo D ou arquitetura definitiva. Ledger E: composteira 3, irrigacao 3, vegetacao 4, interface 5, animais 6, correcao 1 (somente correção de família do E). Reserva 300 intacta; saldo registrado 1189,4 (confirmado anteriormente pelo Claude), novo gasto nesta autorização 0. D 42/60 preservado: Teo 6, arquitetura 5, vegetação 7. Sem realocação automática, custo desconhecido, calibração não autorizada ou geração antes do dry-run. Animações animais precisam de método e régua próprios, sem usar o gate de protagonista humana. MM10-A branch `novo-rpg/mm10a-auditoria` commit 139b71d: job testes verde (181 checks UI, paleta 44/6 fontes); APK ainda pendente na consulta. Autorização publicada separadamente sobre MM10 estável para evitar integrar código sem CI completa. Ao integrar MM10-A, preservar ledger, registry e status experimental desta autorização.


## MM12 | Lote F autorizado por Yan (09/12/2026)
Yan respondeu **Sim** à proposta de lote F de 120 créditos. Ledger registra arquitetura 22, vegetacao_terreno 25, personagens 28, culturas 20, fauna 15, objetos_ui 10. Último saldo registrado 1173,4 (não reconfirmado nesta edição), D 46/60, E 12/22; reserva 300. Saldo teórico após F integral 1053,4, ou 1029,4 se também consumir os 24 restantes de D/E. Nenhum crédito gasto por Jarbas. Conciliar lotes existentes, preservar tetos/categorias e não realizar novas calibrações de custo desconhecido. Acelerar por famílias completas, amostra em cena antes das variantes, planejamento e engenharia em paralelo; revisão espacial de cada objeto e conjunto. Ver `MM12_PRODUCAO_EM_FAMILIAS.md`. Aprovação de orçamento não aprova arte. Branch QA `novo-rpg/mm11-integracao-qa` 643fa79 contém remessa reposicionada, sobreposição arbusto/cerca corrigida, inventário e gates espaciais; rebase/merge consciente sobre povoado MM11-6, sem sobrescrever layout, ledger ou novos ativos. CI 48277235379 falhou sem jobs; causa não comprovada, não declarar versão tecnicamente validada. Sem teste S23.
