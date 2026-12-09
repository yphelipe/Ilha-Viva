# Instruções permanentes do projeto

Antes de qualquer trabalho visual, geração PixelLab ou revisão de cena, ler e aplicar integralmente [skill stardew-visual](.claude/skills/stardew-visual/SKILL.md). O objetivo do Yan é **Stardew Valley melhorado**, na mesma família visual, com arte original PixelLab e sem combate. Não mudar direção, escala ou perspectiva sem decisão explícita do Yan. CI verde não é aprovação artística. As regras de orçamento permanecem no ledger e na autorização explícita do usuário. A skill e os testes são obrigatórios para Claude, Jarbas e qualquer agente que trabalhe neste repositório.

Ler também [GDD](Obsidian/GDD_FAZENDA.md), [régua](Obsidian/REGUA_ESCALA_E_CHECKLIST_PERMANENTE.md) e [checklist](Obsidian/CHECKLIST_PENTE_FINO.md). Teo e galinheiro do piloto B devem ser reavaliados antes de novas famílias de arte.


## REGRA GLOBAL OBRIGATÓRIA | Qualidade de jogo completo
Por determinação explícita de Yan (08/12/2026, Brasília), **Stardew Valley melhorado é requisito do jogo inteiro, não só dos gráficos**. Aplicar [diretriz global](Obsidian/DIRETRIZ_GLOBAL_QUALIDADE.md) e sua matriz a toda tarefa, inclusive programação, simulação, conteúdo, narrativa, controles, economia, áudio e estabilidade. Cada checkpoint deve demonstrar a qualidade de cada sistema alterado, não apenas que funciona. Sem combate, arte autoral PixelLab, Android paisagem offline e orçamento vigente permanecem. Não copiar conteúdo nem aprovar por CI. Todas as lacunas impeditivas devem estar resolvidas e a experiência validada pelo Yan antes de declarar o objetivo atingido.


## Skill global de direção de jogo (obrigatória, Yan 08/12/2026)
Leia e aplique integralmente `.claude/skills/stardew-game-director/SKILL.md` em **toda** retomada, programação, arte, auditoria, conteúdo, pesquisa ou comando curto de continuidade. A skill inclui corpus, ficha de feature e cenários de avaliação. Claude pode invocar `/stardew-game-director`; Jarbas/ChatGPT/Codex usam o arquivo canônico no GitHub (alias em `.agents/skills/stardew-game-director/SKILL.md`). Ela complementa `stardew-visual` e a matriz global, não revoga decisões, orçamento ou gates. Atualize `Obsidian/REGISTRO_APRENDIZADO_GAME_DESIGN.md` com achados comprovados e hipóteses testadas. Primeira auditoria em `Obsidian/AUDITORIA_GAME_DESIGN_MM09.md`.


## Gate permanente de volumetria e perspectiva (Yan, 09/12/2026)
Aplicar integralmente `Obsidian/DIRETRIZ_PERMANENTE_VOLUME_PERSPECTIVA.md` em toda criação e revisão, inclusive das artes antigas. A cena não pode parecer deitada, achatada ou um tapete ilustrado. Manter top-down frontal 3/4 ortogonal: fachadas e volumes verticais legíveis, bases físicas distintas da altura projetada, pés/patas apoiados no chão, oclusão por âncora, iluminação e sombras coerentes, geometria e transições naturais. Casas, quintais e interiores devem ter forma e função próprias. Validar em escala e movimento, no Godot, frente/lateral/atrás e quatro direções, antes de multiplicar a família. Reprovar perspectivas incompatíveis e corrigir a causa; não disfarçar por zoom, estiramento, inclinação ou sombra. Respeitar câmera, PixelLab, orçamento e regras de aceitação existentes.
