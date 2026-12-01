# Biblioteca de skills do projeto

## Regra vigente
A biblioteca é memória operacional versionada, complementar ao GDD e ao checkpoint. A cada missão, ler as skills pertinentes antes de trabalhar; ao concluir, transformar aprendizados comprovados em procedimentos reutilizáveis. Não duplicar documentação nem chamar hipótese de solução validada. Registrar gatilho, procedimento, evidência, limitações, falha evitada e commit. Atualizar skill quando uma regressão revelar nova regra. Preservar histórico Git. Nenhuma skill autoriza trocar direção artística ou migrar engine sem aprovação.

## Catálogo inicial (v1)
| Skill | Arquivo |
|---|---|
| Pixel art rural | `.agents/skills/pixel-art-rural/SKILL.md` |
| Animação biomecânica | `.agents/skills/animacao-biomecanica/SKILL.md` |
| Pesquisa ecológica | `.agents/skills/pesquisa-ecologica/SKILL.md` |
| Motor científico | `.agents/skills/motor-cientifico/SKILL.md` |
| IA de mundo autônomo | `.agents/skills/ia-mundo-autonomo/SKILL.md` |
| QA, build e continuidade | `.agents/skills/qa-build-continuidade/SKILL.md` |

As sete skills são procedimentos iniciais, não prova de execução ou certificação. A pasta segue formato SKILL.md com frontmatter name/description; leitura explícita via repositório é obrigatória quando a ferramenta não oferece descoberta automática. Não afirmar instalação global ou treinamento permanente do modelo. Criar novas skills somente quando houver necessidade repetível; próximos candidatos: terreno procedural orgânico, agricultura e pecuária, narrativa contextual, economia e performance mobile.

| Economia de sessão | `.agents/skills/economia-de-sessao/SKILL.md` |

## Aplicação imediata
M48-A usa pesquisa-ecologica, motor-cientifico, pixel-art-rural, animacao-biomecanica quando houver integração do protagonista e qa-build-continuidade. Arte autoral pixel art bem desenhada, realismo anatômico/ecológico seletivo, escala relativa e perspectiva coerentes com protagonista aprovado. Complexidade interna, legibilidade externa.

[[CHECKPOINT_CONTINUIDADE]] | [[GDD]] | [[AMBIENTACAO_EUA]]

## CP-2026-11-27-04 | Entrega ao Codex e economia de sessão
Missão vigente: [[MISSAO_CODEX_M48A]], arquivo `Ilha_Viva_Obsidian/docs/MISSAO_CODEX_M48A.md`. Nova skill `.agents/skills/economia-de-sessao/SKILL.md`: leitura seletiva, trabalho agrupado, testes direcionados e regressão no marco integrado, automação, recuperação de bloqueios e atualização por evidências. Sete skills no total. Base técnica permanece CP-03; nesta revisão apenas procedimentos e documentação, sem novo build, código de jogo, arte ou testes. Próxima ação: executar a missão no checkout do Codex, recuperar atlas original e integrar campo continental em HTML. Não afirmar que Codex executou ou que economia foi medida.

## CP-23

Atualizadas as skills de IA de mundo, motor científico e QA com os procedimentos exercitados em `qa/test15.py`. Ver [[CAMPO_15_RELATORIO]].


## Diretriz complementar | pipeline de arte e aprendizagem
Produzir sprites em paralelo ao roteiro Godot, por lotes ligados a gameplay. Auditar, recuperar Gemini acessível, preservar aprovados, usar ferramentas gratuitas disponíveis, controlar custos e não comprar PixelLab sem autorização. Integrar e validar em Godot; revisão humana e Android físico continuam obrigatórios. Skill canônica `.agents/skills/pipeline-producao-sprites/SKILL.md` e missão [[MISSAO_CLAUDE_ARTE_SKILLS]]. Cada agente mantém skills pertinentes com aprendizados comprovados, evidência, procedimento e limites, sem duplicar longos históricos. Esta proposta é documental, sem novos sprites, build ou testes; integrar após a missão Claude corrente.

## CP-37 | Plano de gameplay integrado (proposta)
Consultar [[PLANO_GAMEPLAY_INTEGRADO]] e `godot/design/layout_m05.json`. A fatia inicial une chegada, recuperação da propriedade, agricultura, comércio, compra de animais, proteção, produção/venda, reforma e estados persistentes. Posições existentes vêm do M04; reservas novas requerem validação de colisão, navegação e habitat. Cada lote de arte inclui integração funcional e captura, sem declarar candidatos aprovados. Próxima prioridade: biomecânica, recuperação vegetal, primeiro ciclo de pecuária/comércio, ambientes e móveis. CI M04 46661034918 aprovado; teste físico e revisão visual pendentes. Proposta documental, sem alteração de runtime. 
