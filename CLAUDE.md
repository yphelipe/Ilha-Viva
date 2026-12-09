# Instruções de projeto para Claude Code

## Decisão vigente | Interiores separados (Yan, 09/12/2026)
Interiores de residências, lojas, oficinas e construções fechadas em áreas separadas, com transição breve e suave pela porta, conforme decisão do Yan de 09/12/2026. O exterior permanece contínuo. A engenharia de continuidade fica preservada para estruturas abertas ou exceções futuras explicitamente autorizadas. A nova direção revoga a obrigatoriedade anterior de manter o exterior visível dentro de casas. Priorizar plantas próprias, riqueza visual, circulação, mobiliário em escala nativa, reformas e decoração. Sem reduzir interior para caber no envelope projetado da fachada; manter coerência arquitetônica e de portas. Não apagar a MM15 nem voltar a APK/save antigo. Ver `Obsidian/MM15_DECISAO_INTERIORES_SEPARADOS.md` para a migração v10 e critérios de aceite. Não gerar novos ativos de interiores contínuos nem replicar o piloto 7×7 em outras casas. Esta decisão prevalece sobre notas históricas e prompts anteriores da MM15.

@AGENTS.md

A skill de projeto `stardew-visual` (`.claude/skills/stardew-visual/SKILL.md`, do Jarbas) é de leitura obrigatória em toda tarefa artística, mesmo quando a invocação automática não ocorrer. Ela complementa (não substitui) a diretriz central abaixo; em caso de divergência vale a mais restritiva. Não promova candidato nem altere a régua para aprovar arte rejeitada por Yan. Barreiras automáticas: `tools/check_escala.py` (todos os quadros, altura útil), `tools/check_personagens.py` (geometria idle/walk/ação, do Jarbas) e `tools/check_art.py` (comparação Stardew obrigatória). Estados de arte permitidos: candidato, integrado, teste técnico, aprovado visualmente por Yan, reprovado; CI verde nunca é aprovação artística.


## REGRA CENTRAL PERMANENTE E NÃO NEGOCIÁVEL (decisão do Yan, 09/12/2026): **um Stardew Valley melhorado**
Direção artística **fechada**. Não existe outra direção, não se misturam estilos, nada pode destoar. Não é "inspirado": tem de parecer **claramente da mesma família visual do Stardew Valley**, só que com mais acabamento, riqueza, profundidade e qualidade, de forma autoral (nunca copiando assets: referências servem só de régua).

- Base visual 100% Stardew: mesma linguagem gráfica; mesma coerência de **escala, proporção, perspectiva e composição**; mesma **harmonia** entre ambiente, construções, interiores, NPCs, animais, objetos, interface, retratos, ícones, cutscenes e diálogos.
- **Toda arte nova** é comparada com o Stardew (referências locais em `referencias/stardew_valley/` do repositório Ilha-Viva + internet quando necessário) **e** com as artes já aprovadas antes de ser considerada válida. Sem comparação registrada, a arte não é aprovada (gate automático em `tools/check_art.py`: ativo `aprovado_em_cena` exige `comparacao_stardew`).
- **Critérios eliminatórios imediatos:** escala errada · proporção errada · perspectiva errada · arte destoando · personagem parecendo de outro jogo · construção em outra família visual · interface fora do padrão. Peça eliminada é corrigida **antes de qualquer avanço**.
- Corrigir primeiro com ativos existentes; só então gastar créditos (e só dentro de autorização explícita do Yan; reserva de 300 intocável).
- Personagens, NPCs, animais e **todos os quadros de animação** passam pela régua universal (`tools/check_escala.py`, altura útil dos pixels opacos, nunca o tamanho do PNG) e por **comparação lado a lado dentro do jogo** (`captura_escala.gd`) antes de aprovação.
- Detalhes, matriz de conformidade e pendências: `Obsidian/DIRETRIZ_ARTISTICA_STARDEW.md` (regra central) e `Obsidian/00_CHECKPOINT.md`.
- O Yan não repete esta regra. Aplicar em **toda** decisão artística e integração, em todas as retomadas, inclusive comandos curtos de continuidade.

## Demais regras vigentes
- Sem combate do jogador; ecologia e manejo não violento. Godot 4.6.3, Android paisagem, offline.
- Gate de qualidade (pente-fino): reproduzir, corrigir a causa, provar regressão, validar em cena/aparelho, relatar evidências; nunca declarar conclusão sem prova; pendências cumulativas honestas.
- Não gastar créditos PixelLab sem autorização; registrar tudo no ledger; nunca declarar arte aprovada sem captura real no jogo.
- Commits terminam com os trailers de atribuição da sessão; não criar PR sem pedido.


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


## Arquitetura e melhorias obrigatórias (MM17, decisão de Yan 09/12/2026)
Ler Obsidian/DIRETRIZ_PERMANENTE_ARQUITETURA_ESPACIAL.md, MM17_PROGRESSAO_MELHORIAS.md e MM17_H1_MISSAO_ARQUITETURA_PROGRESSAO.md. Região/lote/função/planta/circulação antes da produção de arte. Interiores separados, mobiliário, ambientes de trabalho e privacidade coerentes. Validar check_plantas_funcionais e gates exteriores. Legado pendente, não aprovado. Preservar obras e níveis, aprimorar ferramentas com ações reais, melhorias físicas e benefícios, sem duplicar sistemas. Não aprovar estufa e celeiro atuais como arte definitiva. Retomada mestre atualizada na branch novo-rpg/mm17-h1-arquitetura-progressao.

## MM17 | Bloqueio de deriva artística dos interiores (09/12/2026)
Yan rejeitou a mudança perceptível da linguagem gráfica nas montagens e kits modulares mostrados na sessão do Claude às 19h29–19h38. Preservar a engenharia modular e o trabalho de plantas/portas/colisões, mas suspender novas gerações pagas dessa família e promoção dos novos kits enquanto a incompatibilidade visual não for revisada. Não descartar ou sobrescrever assets anteriores nem afirmar que algum candidato antigo é aprovado. Arquivar originais, registrar ledger real, comparar as montagens no Godot com as capturas anteriores e referências Stardew, no mesmo zoom e condições de luz: densidade de pixels, contorno seletivo, textura, contraste, paleta autorizada, volume e perspectiva frontal 3/4, escala e âncoras dos móveis. Exigir uma sala-piloto completa e revisada antes de multiplicar famílias. Continuar programação, plantas e outras frentes sem alterar a direção gráfica. A imagem local ainda não foi publicada no GitHub; o marco público é 0aed611, CI verde. Não confundir a aprovação do método modular com aprovação das artes. Ler Obsidian/MM17_CONTROLE_IDENTIDADE_VISUAL.md. Esta medida é documental; não interrompe automaticamente a sessão local nem altera ledger/runtime. Jarbas não gastou créditos. Integrar sem sobrescrever trabalho concorrente.
