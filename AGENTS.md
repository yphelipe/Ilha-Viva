# Instruções permanentes do projeto

## Decisão vigente | Interiores separados (Yan, 09/12/2026)
Interiores de residências, lojas, oficinas e construções fechadas em áreas separadas, com transição breve e suave pela porta, conforme decisão do Yan de 09/12/2026. O exterior permanece contínuo. A engenharia de continuidade fica preservada para estruturas abertas ou exceções futuras explicitamente autorizadas. A nova direção revoga a obrigatoriedade anterior de manter o exterior visível dentro de casas. Priorizar plantas próprias, riqueza visual, circulação, mobiliário em escala nativa, reformas e decoração. Sem reduzir interior para caber no envelope projetado da fachada; manter coerência arquitetônica e de portas. Não apagar a MM15 nem voltar a APK/save antigo. Ver `Obsidian/MM15_DECISAO_INTERIORES_SEPARADOS.md` para a migração v10 e critérios de aceite. Não gerar novos ativos de interiores contínuos nem replicar o piloto 7×7 em outras casas. Esta decisão prevalece sobre notas históricas e prompts anteriores da MM15.

Antes de qualquer trabalho visual, geração PixelLab ou revisão de cena, ler e aplicar integralmente [skill stardew-visual](.claude/skills/stardew-visual/SKILL.md). O objetivo do Yan é **Stardew Valley melhorado**, na mesma família visual, com arte original PixelLab e sem combate. Não mudar direção, escala ou perspectiva sem decisão explícita do Yan. CI verde não é aprovação artística. As regras de orçamento permanecem no ledger e na autorização explícita do usuário. A skill e os testes são obrigatórios para Claude, Jarbas e qualquer agente que trabalhe neste repositório.

Ler também [GDD](Obsidian/GDD_FAZENDA.md), [régua](Obsidian/REGUA_ESCALA_E_CHECKLIST_PERMANENTE.md) e [checklist](Obsidian/CHECKLIST_PENTE_FINO.md). Teo e galinheiro do piloto B devem ser reavaliados antes de novas famílias de arte.


## REGRA GLOBAL OBRIGATÓRIA | Qualidade de jogo completo
Por determinação explícita de Yan (08/12/2026, Brasília), **Stardew Valley melhorado é requisito do jogo inteiro, não só dos gráficos**. Aplicar [diretriz global](Obsidian/DIRETRIZ_GLOBAL_QUALIDADE.md) e sua matriz a toda tarefa, inclusive programação, simulação, conteúdo, narrativa, controles, economia, áudio e estabilidade. Cada checkpoint deve demonstrar a qualidade de cada sistema alterado, não apenas que funciona. Sem combate, arte autoral PixelLab, Android paisagem offline e orçamento vigente permanecem. Não copiar conteúdo nem aprovar por CI. Todas as lacunas impeditivas devem estar resolvidas e a experiência validada pelo Yan antes de declarar o objetivo atingido.


## Skill global de direção de jogo (obrigatória, Yan 08/12/2026)
Leia e aplique integralmente `.claude/skills/stardew-game-director/SKILL.md` em **toda** retomada, programação, arte, auditoria, conteúdo, pesquisa ou comando curto de continuidade. A skill inclui corpus, ficha de feature e cenários de avaliação. Claude pode invocar `/stardew-game-director`; Jarbas/ChatGPT/Codex usam o arquivo canônico no GitHub (alias em `.agents/skills/stardew-game-director/SKILL.md`). Ela complementa `stardew-visual` e a matriz global, não revoga decisões, orçamento ou gates. Atualize `Obsidian/REGISTRO_APRENDIZADO_GAME_DESIGN.md` com achados comprovados e hipóteses testadas. Primeira auditoria em `Obsidian/AUDITORIA_GAME_DESIGN_MM09.md`.


## Gate permanente de volume e perspectiva (Yan, 09/12/2026)
Aplicar integralmente `Obsidian/DIRETRIZ_PERMANENTE_VOLUME_PERSPECTIVA.md` a toda criação e revisão, inclusive artes antigas. A cena não pode parecer deitada, achatada ou um tapete ilustrado. Manter top-down frontal 3/4 ortogonal, fachada/volume vertical legível, bases físicas distintas da altura projetada, pés/patas apoiados, sombras de contato e oclusão por âncora, geometria natural. Validar em escala, no Godot e em movimento frente/lateral/atrás. Não multiplicar família inferior. Não disfarçar com zoom, estiramento ou inclinação global. Interiores de residências, lojas, oficinas e construções fechadas em áreas separadas, com transição breve e suave pela porta, conforme decisão do Yan de 09/12/2026. O exterior permanece contínuo. A engenharia de continuidade fica preservada para estruturas abertas ou exceções futuras explicitamente autorizadas. Gate técnico complementa, não substitui revisão visual; respeitar orçamento, PixelLab e aceite do Yan. A correção MM12-V2 agrupa corpo e sombra pelo ponto de apoio; verificar o renderer real antes de promover.


## MM17 | Produção em escala (Yan, 09/12/2026)
Ler e executar `Obsidian/MM17_PRODUCAO_MASSIVA_JOGO_COMPLETO.md` em toda retomada. Teto H de 680 em quatro ondas, além de lotes anteriores aceitos, reserva 300. Registrar H1-H4 via script seguro na sessão autenticada, não substituir ledger. Integrar perfis de carreira ao código MM16-E (campo inicio=classico é legado, não dificuldade nova). Preparar famílias em paralelo, serializar chamadas pagas, validar amostra em cena e multiplicar candidatas adequadas sem pedir autorização por imagem dentro dos tetos. Preservar gates, aprovação Yan e custos observados. Desenvolver o jogo inteiro, não limitar a uma casa. Ver MM17_AUDITORIA_INICIO_E_ECONOMIA.md para cautelas de balanceamento.


## Retomada MM17 (09/12/2026)
Ler `Obsidian/00_RETOMADA_PROJETO.md`, `Obsidian/MM17_AUDITORIA_PARIDADE_STARDEW.md` e `Obsidian/MM17_H1_PROXIMA_MISSAO.md` se presentes. O snapshot está em novo-rpg/mm17-retomada-h1; conferir head e CI do Claude antes de integrar. A próxima prioridade é construção e reforma persistentes com geografia/composição, produção artística em famílias, agricultura/pecuária, fauna e narrativa, sem perder nenhuma frente. Não iniciar do zero nem confundir avaliação de maturidade com aprovação. Atualizar o checkpoint mestre ao fechar cada entrega.


## Progressão de melhorias (Yan, 09/12/2026)
Ler `Obsidian/MM17_PROGRESSAO_MELHORIAS.md` em toda tarefa de ferramentas, obras, máquinas, economia ou desenvolvimento da propriedade. Preservar Defs.MELHORIAS e ObrasProp; evoluir níveis com benefício perceptível, custos, materiais, prazo, serviço, feedback e arte/colisão quando pertinente. Não limitar melhorias a atributos; não duplicar sistemas nem cobrar novamente por progresso salvo. Integrar o adendo à MM17 sem abandonar as outras frentes ou aumentar o orçamento.


## Arquitetura espacial obrigatória (Yan, 09/12/2026)
Ler `Obsidian/DIRETRIZ_PERMANENTE_ARQUITETURA_ESPACIAL.md` em toda tarefa de mapa, construção, interior, mobiliário ou reforma. Projetar região, lote, função, vizinhança e planta antes de PixelLab. Cada construção terá ambientes e circulação próprios; exigir ficha, planta e evidência em cena. Executar check_plantas_funcionais e gates exteriores, preservar legado como pendência, nunca atualizar snapshot para esconder deficiência. Não replicar caixas genéricas, não aprovar por CI. Integração cumulativa com MM17_PROGRESSAO_MELHORIAS.md; demais frentes seguem.
