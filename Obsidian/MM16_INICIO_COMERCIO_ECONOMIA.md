# MM16-E | Abertura, comércio do povoado e economia inicial
Status: proposta de design de Jarbas, 09/12/2026. Base auditada e08a81a. Yan solicitou estudar Stardew Valley e definir com que o jogador começa e como compra no povoado. Os valores abaixo são candidatos de balanceamento, não aceite definitivo nem alteração de código. Não autoriza novos créditos.

## Referências e princípios
Stardew Valley começa com 500g, 15 sementes de chirívia na maioria dos mapas, ferramentas básicas e casa simples. Meadowlands é exceção: galinheiro e duas galinhas. A primeira colheita amadurece em 4 dias; o diário ensina ações reais. Pierre vende sementes conforme estação, insumos, compra produtos; Marnie vende animais se houver instalação adequada; Robin vende obras com prazo e custo. Willy apresenta pesca no segundo dia. A caixa de remessa paga na manhã seguinte. Estudar o ciclo, não copiar preços, nomes, história, assets ou recompensas.
Fontes consultadas em 09/12/2026:
https://stardewvalleywiki.com/Getting_Started
https://stardewvalleywiki.com/Gold
https://stardewvalleywiki.com/Quests
https://stardewvalleywiki.com/Pierre%27s_General_Store
https://stardewvalleywiki.com/Shop_Schedules
https://stardewvalleywiki.com/Marnie%27s_Ranch
https://stardewvalleywiki.com/Carpenter%27s_Shop
https://stardewvalleywiki.com/Tools

## Diagnóstico real
FarmSim: dia 1, 06h, 100 moedas, 12 sementes de nabo, seis rações, duas galinhas, capacidade 4, energia 100, água 16. Spawn exterior; carta do tio Almir e diário já existem. Manter identidade narrativa autoral. Defs: pacote de nabo x5=90, milho x5=140, ração x6=24, galinha=300; nabo vende 40, milho 70. Enxada custa 4 energia e regador 2 por tile. Regador, enxada, sementes e mão são os slots atuais; pesca funciona sem slot dedicado. Não afirmar machado/picareta/foice implementados. Catálogo geral inclui tudo, mercearia chama o mesmo catalogo(), e comprar() enfileira todos os itens para a manhã seguinte. Oficina filtra obras, compra de estabelecimento valida local/horário/alcance. Não duplicar economia. Compra de sementes fora da estação ainda não é filtrada pelo catálogo. A remessa já exige caixa e paga ao dormir. A missão de ovos assume duas galinhas iniciais; revisar se a nova abertura começa sem aves. MM16-A e08a81a restaura sala separada do Teo com migração rev2, candidato a validar; não desfazer.

## Abertura proposta para simulação
Primavera, dia 1, 06h; criação de personagem, carta autoral do tio Almir, chegada ao lote herdado e controle imediato após introdução curta/pulável. Casa modesta habitável (cama, caixa de armazenamento, fogão simples existente, sem reforma), propriedade em recuperação visual, caixa de remessa, água acessível, área inicial utilizável. Candidato A: 250 moedas, 12 sementes de nabo, enxada/regador simples, mochila/armazenamento existente; galinheiro vazio e sem galinhas, sem ração grátis. Comparar com baseline de 100/12/2 galinhas e alternativa B 300/12/0 galinhas. Primeira compra de animal deve ser conquista acessível, não obrigação de sobrevivência. Se optar por galinheiro que precisa de reforma, implementar e precificar requisito real antes de bloquear compra; não criar softlock ou destruir aves de saves existentes.
Machado, picareta e foice devem ser ferramentas futuras se implementadas com arte, ações e recursos reais; não criar botões falsos. Desbloqueio/entrega de vara simples por Teo no dia 2 é proposta narrativa; só restringir pesca inicial após provar disponibilidade, fluxo e salvamento. Preservar pesca existente enquanto isso. Não transformar ecologia em combate ou grind.
Hipótese aritmética A: 12 tiles lavrados e regados =72 energia, 12 de água, sem energia de desmatamento; 250 permite 1 pacote de nabo e 1 de milho, deixando 20, ou outras decisões. Não obrigar plantar 22 no dia 1. Primeira colheita de 12 nabos no dia 5 após quatro noites regadas =480 moedas brutas, pagamento da remessa na manhã do dia 6. Sem considerar recompensas, compras, perdas, bônus ou consumo; não é simulação nem preço aprovado. Testar seis sementes, doze, compras, chuva, sem dinheiro, pesca/coleta, rotas de loja e erros. Manter pelo menos uma faixa inicial de 12 células acessíveis sem consumir a energia do dia só em limpeza.

## Comércio: funções e economia de fato
- Lúcia/mercearia: sementes, ração e insumos comuns; estoque sazonal e preços claros por unidade/pacote; compra imediata de consumíveis comuns no balcão (proposta), entrega especial explícita. Previsão de plantio visível. Não vender obras da oficina pelo catálogo comum.
- Bento/oficina: obras, reparos, reformas, mobiliário e melhorias estruturais; pedidos com prazo, custo, materiais quando o sistema de materiais existir e efeito físico. Preservar serviço atual.
- Teo/pesca: equipamento/iscas quando implementados e produtos do ofício; usar ponto físico e horário, sem duplicar NPC. Não criar loja fantasma.
- Animais: comerciante próprio futuro, ou balcão de encomenda da Lúcia temporariamente, com abrigo, capacidade, alimentação e entrega no dia seguinte. Não exigir construir novo estabelecimento nesta fase se a arte não estiver pronta.
- Caixa de remessa permanece útil (paga na manhã seguinte); venda imediata ao lojista pode ser proposta opcional com margem menor ou outra diferenciação testada. Não gerar lucro circular compra/venda. Comércio usa uma fonte única de preço, estoque, inventário, entrega e validação; placa da estrada vira indicação/consulta, ou mantém fallback até que todas as compras necessárias tenham substituto acessível. Não retirar rota de compra antes do teste. Estoque/fila/prazo/horário persistentes e feedback claro; recusar compra remota, fechada, sem dinheiro, categoria incorreta, abrigo cheio; sem pagamento duplo.

## Primeira semana e progressão
Dia 1: introdução curta, plantar e regar, conhecer Lúcia/Bento/Teo e comprar se desejar; diário oferece objetivos paralelos sem prender socialização à primeira venda.
Dia 2: Teo apresenta pesca, água e coleta; jogador escolhe renda complementar.
Dias 3–4: rotina, conhecer comerciantes, quadro comunitário, planejamento por estação e tempo.
Dias 5–6: primeira colheita e venda, decidir reinvestir ou poupar para primeira galinha/reforma.
Dias 7–28: progressão de animais, ferramentas, reformas e expansão conforme escolhas e orçamento. Foco em autonomia; nenhum prazo artificial obrigatório ou recompensa infinita. Tornar visível o efeito das reformas no ambiente. Ajustar tarefas atuais de ovos e catálogo da estrada; não forçar cadeia incompatível com novo estado inicial.

## Aceitação
1. Modelar início A/B e baseline com regras reais; simular 7, 28, 112 e 336 dias, sementes/clima variados e estratégias novato, agricultor, pescador e mista. Registrar receita, despesa, saldo, tempo, energia, estoque, dia da primeira compra/reforma/animal; não escolher só por média de ouro. Evitar falência sem saída e enriquecimento sem esforço.
2. Testar jogo novo sem usar teleporte ou injetar dinheiro, criação, tutorial, entrada/saída de salas separadas, primeira compra física e colheita, save/reload, loja fechada e inventário. Testar quem não planta no dia 1 e quem perde colheita. Não impedir recuperar-se por coleta/pesca.
3. Proteger partidas existentes: defaults novos somente em nova carreira, não resetar dinheiro, estoque, animais, missões, planta ou posição dos saves v9/v10. Se novos campos forem necessários, migração explícita. Ajustar bot e QA com cenários novos e manter regressão legada; não relaxar gates.
4. Trabalhar com ativos PixelLab existentes e orçamento vigente; não gastar lote adicional nesta proposta. Publicar evidência e resultados, atualizar GDD/Obsidian, revisão Yan antes de fixar valores ou aprovar arte. Não abandonar frentes gráficas, fauna e moradores da MM16.
