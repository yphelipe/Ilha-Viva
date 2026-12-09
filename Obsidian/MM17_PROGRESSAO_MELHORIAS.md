# MM17 | Progressão de melhorias, ferramentas, construções e serviços

Data: 09/12/2026. Yan reforçou que o sistema de melhorias é obrigatório e deve abranger a propriedade, ferramentas e demais sistemas, com Stardew Valley como referência de profundidade. Este documento detalha a direção de design e implementação proposta por Jarbas. Não aprova preços, nomes de materiais, quantidade definitiva de níveis ou gasto adicional PixelLab. Base auditada: a0519ac, branch claude/novo-rpg-base-limpa. CI 48401557188 em execução na consulta; último código com CI confirmada 3e984ca, documentação 144309a também verde.

## Estado real
- Defs.MELHORIAS contém nove famílias: regador, enxada, vara, casa, roça, vigor, lagoa, irrigação e cozinha. Progresso.nivel_mel, proximo_degrau e efeitos são usados pela simulação. O catálogo oferece o próximo nível e esconde pedidos pendentes. FarmSim.comprar cobra moedas; dormir aplica os níveis na manhã seguinte. Alguns níveis exigem perícia. Galinheiro já permite ampliações de +2 vagas até 8. Não reinventar esses sistemas.
- Regador 16/24/36/48 de água, enxada redução 0/1/2/3, vara bônus 0/1/2/3, casa sono tardio 50/70/85/100%, roça 0/10/20 canteiros adicionais, vigor 100/120/140/170, lagoa 6/8/10/12 lançamentos, irrigação manual/8/20 regas, cozinha 0/10/20% de energia adicional e extra de fabricação no último nível.
- ObrasProp e projetos_propriedade.json acrescentaram encomenda persistente com moedas, madeira, pedra e prazo: reforma da cabana, 480 moedas + 10 madeira + 6 pedra em 3 dias; celeiro/silo, 900 + 16 madeira + 10 pedra em 4 dias (requisito: 6 vagas de galinheiro). São valores da versão candidata, não tabela definitiva. Save v12 quando há estado de obras, coleta e/ou produção conforme implementação; conservar compatibilidade. A Casa de Beneficiamento tem duas vagas de processamento e receitas de farinha, fubá e achard. Celeiro/silo atual alimenta o bando; não alegar abrigo interno de bovinos, leite, estufa funcional ou construção livre.
- O renderer _no_sala carrega uma arte fixa para a casa. A melhoria casa ainda não troca planta/mobiliário conforme nível. Ferramentas básicas no HUD: enxada, regador, sementes e mão, com pesca em contexto; machado, picareta e foice com ciclo próprio ainda não comprovados. Galhadas e pedras soltas são coletáveis; não confundir com sistema completo de extração/mineração.
- Oficina de Bento vende melhorias estruturais e materiais; Teo vende vara e lagoa. Ferramentas ainda dependem em parte do catálogo da estrada. A evolução de uma ferramenta deve ter serviço físico, não apenas um item abstrato.

## Regras de qualidade
Cada melhoria precisa entregar benefício verificável e feedback claro: o jogador percebe o que mudou, por que vale a pena e qual próximo objetivo está ao alcance. Quando se tratar de objeto físico ou obra, mostrar estado visual correspondente em escala nativa PixelLab, sem mudar perspectiva. Não exigir arte de transformação para uma estatística abstrata que não tem representação física, mas dar feedback funcional. Não confundir quantidade de níveis com profundidade.
- Usar uma única progressão de níveis e catálogo por ofício. Reaproveitar Defs.MELHORIAS, Progresso, entregas, ObrasProp, layout, renderer e fluxo de serviços. Evoluir para definição orientada a dados com id, alvo/instância, nível anterior/seguinte, serviço, pré-condição, preço, materiais, prazo, efeito, arte/variante, animação, colisão/porta e desbloqueios. Não duplicar fila, moeda, estoque, recompensa ou fonte de preço.
- Para cada compra: conferir presença/horário do serviço, nível anterior, material, saldo, capacidade, ocupação e rota; recusar sem mutação em caso inválido. Mostrar prévia e custo total. Pedido cobra uma vez, tem data de conclusão e estado persistente, entrega ou instalação única. Notificar quando pronto. Se ferramenta fica em manutenção, prever alternativa, previsão de chuva e rotina de jogo; não criar softlock. Uma manutenção temporária é candidata de design, não bloqueio imposto sem teste.
- Melhorias têm progressão sequencial por padrão. Preços e prazos escalam com benefício e disponibilidade de recursos. Não copiar literalmente os preços, metais, nomes ou níveis de Stardew. Garantir rotas alternativas de obtenção de materiais e fornecedores; sem combate.
- Não reduzir ou reatribuir níveis já conquistados. Não cobrar de novo por melhoria pendente em save antigo. Migrar estado explicitamente, preservando dinheiro, itens, capacidades, XP, construções, plantas, animais, missões, datas e posição. Quando necessário, versionar schema e planta; não reverter v12 para APK anterior. Teste de save/carga antes, durante e depois da melhoria, recusa de versão desconhecida, prevenção de duplicação e recuperação após interrupção.

## Matriz de desenvolvimento (prioridades candidatas, integrar ao plano H existente)
| Família | Progressão proposta | Benefício e prova |
| --- | --- | --- |
| Enxada | inicial, reforçada, avançada, superior | reduzir esforço e ampliar faixa de preparo com ação carregada opcional; tiles válidos, sem lavrar obstáculos |
| Regador | níveis já existentes, área de rega progressiva | manter capacidade, rega de vários canteiros, consumo de água proporcional, destacar alvo |
| Machado | ferramenta básica a avançada | cortar galhos/árvores apropriadas, madeira e recursos novos; árvore/solo mudam, queda e regeneração coerentes |
| Picareta | básica a avançada | pedras, minério e depósitos mais duros em áreas permitidas; recursos limitados e geologia |
| Foice | simples e aperfeiçoada | mato/fibra/forragem, área e eficiência; respeitar culturas e habitats |
| Vara e equipamentos | preservar níveis, adicionar isca/acessórios conforme sistema | tempo, controle, seletividade e habitats; estoque ecológico, não captura infinita |
| Mochila/armazenamento | capacidade inicial e expansões | mais espaço, organização e baús úteis; somente após implementar limites e proteção de itens, não impor perdas aos legados |
| Casa | desgastada habitável, reparada, reformada, ampliada | aparência e interior próprios, cama/cozinha, quartos, decoração, espaço familiar quando funcional |
| Galinheiro | básico, ampliado, avançado | capacidade e estrutura física, incubação, alimentação automatizada, novos animais apenas com manejo/arte reais |
| Celeiro e silo | básico, ampliado, automatizado | depósito/ração, abrigo e capacidade por espécie quando implementados, leite/outros produtos e armazenamento |
| Estufa | construir, ampliar, melhorar irrigação | área de cultivo própria e clima controlado; não vender se cultivo não estiver pronto |
| Roça e infraestrutura | liberar lotes, caminhos, cercas, poço/reservatório | espaço útil e circulação, manejo de água, limpeza e implantação livre gradual; proteger rotas |
| Máquinas/beneficiamento | equipamento simples, capacidade e eficiência | tempo, insumo, produto, qualidade, fila, armazenamento e manutenção se fizer sentido |
| Pesca/viveiro | habitat, tanque, manejo e restauração | população real por espécie, recuperação, água e produtividade sustentáveis |
| Comunidade | reformar serviços, praça, pontes e instalações | novos moradores/ofícios/atalhos/eventos, mudanças físicas e interação, não apenas decoração |
| Perícias e conforto | experiência, especializações, vigor, culinária | benefícios próprios, menor repetição e escolhas de profissão; não transformar tudo em bônus comprável |

A proposta de ampliar área de ferramentas exige controle móvel responsivo: indicar área antes de confirmar, impedir consumo duplicado e calcular custo pelos alvos válidos. Não tornar ferramentas novas obrigatórias até haver geração de materiais e recuperação de falhas. Para ferramentas críticas, começar com substituição na retirada/entrega se necessário e só introduzir ausência temporária após simulação de primeira semana. Nome e tier de material devem refletir recursos da ilha e economia própria, não copiar cobre/aço/ouro/irídio como obrigação.

## Implementação prioritária
1. Auditar e preservar as melhorias existentes e encomendas v12. Fazer uma tela de oficina/serviço com nível atual, próximo nível, benefício concreto, prévia, custos, prazo e bloqueios. Encaminhar ferramentas para Bento temporariamente ou ferreiro quando existir como serviço real. Manter Teo responsável por pesca. Não retirar fallback antes de todos os serviços estarem acessíveis.
2. Primeira reforma física da casa, reutilizando mecanismo de obra e níveis existentes. Exterior e interior separados e coerentes; estados distintos, cama, portas, colisão e mobiliário. Não trocar planta sem migração segura. Se não houver arte pronta, manter funcionamento antigo em vez de placeholder.
3. Expandir enxada/regador para uma diferença de ação, não apenas capacidade. Produzir as animações e ícones das variantes necessárias a cada tier, reutilizar quadro/peças apenas com proveniência e teste. Introduzir machado, picareta e foice com ações reais, junto à coleta de madeira/pedra já existente. Não criar botões falsos.
4. Integrar ampliação real do galinheiro, celeiro/silo, irrigação e máquinas; novas espécies e capacidade só quando houver espaço, animação, alimentação, produção e lógica. Ampliar estufa, reformas, decoração, estoque e comunidade por fatias. Usar obras da propriedade como fundação, não recomeçar.
5. Medir progressão em 7/28/112/336 dias: tempo até primeira melhoria, custo, recursos, energia/tempo poupados, produção, receita/despesa/patrimônio e motivação. Incluir estratégias agricultor, pecuarista, pescador e mista, dificuldades e cenários de erro. Corrigir gargalos e loops dominantes, não criar inflação ou grind artificial.
6. Cada entrega: teste real de ação, compare antes/depois em cena, faça save/reload, recuse compra inválida e repetida, teste capacidade/porta/circulação e regressões, CI/APK e teste humano quando disponível. Preservar os gates de arte e orçamento.

## Referência de design
Stardew Valley: ferramentas melhoradas em sequência por dinheiro e barras de metal, prazo de dois dias; construções e reformas por materiais, preço e prazo; melhorias de galinheiro/celeiro adicionam capacidade e automação; reforma da casa amplia o interior. Acesso físico aos serviços, decisões de quando melhorar e economia de tempo sustentam a progressão. Aproveitar esses princípios, sem copiar arte, código, história ou tabelas de custo.
Fontes consultadas em 09/12/2026:
https://stardewvalleywiki.com/Tools
https://stardewvalleywiki.com/Blacksmith
https://stardewvalleywiki.com/Carpenter%27s_Shop
https://stardewvalleywiki.com/Coop
https://stardewvalleywiki.com/The_Farm

## Orçamento
Nenhum crédito novo autorizado. Último saldo registrado observado: 1027,4, reserva 300, H1 44/170. Conferir ledger e CI reais antes de operar. Usar categorias vigentes e assets rastreáveis. Este adendo prioriza design e implementação, não autoriza pagar novas gerações fora do plano H. Manter todas as frentes da MM17.
