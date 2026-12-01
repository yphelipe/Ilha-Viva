# Roteiro mestre | Ilha Viva em Godot
**Vigência CP-32 | Godot M03 validado em CI.** A autorização de migração imediata substitui instruções anteriores de desenvolver em HTML. Godot é a engine principal; Campo 20 é referência imutável de regressão, não runtime. Consultar [[ROTEIRO_MESTRE_GODOT]] para tarefas, prioridades e gates. Vale do Amieiro, cenário rural fictício dos EUA inspirado nos Apalaches. Não reiniciar o projeto.

## Evidências verificadas
M03: código 06f76e59cfb76450aa6a3dd5a28c272e3a5486da; Actions 46563471519 e regressão HTML 46563471368 aprovados. 135 PNGs originais, 127 texturas de protagonista, 319 camadas, 7 espécies/67 quadros, 10 animais em movimento, 1870 desenhos sem quadro faltante no smoke, 4 interiores. Água doce: 730 dias, 385 comparações JS/GDScript, erro máximo 7,28e-12. Oito capturas reais Linux/Xvfb, APK debug ARM64 29480369 bytes assinado e ZIP editável. Android físico e avaliação visual ainda pendentes. Release https://github.com/yphelipe/Ilha-Viva/releases/tag/godot-m03-06f76e59 .

## Backlog de produção e paridade
N = nativo testado no escopo indicado; P = parcial; H = existe no HTML, falta portar; F = falta criar. Os testes não substituem aprovação artística.
| Frente | Estado | Entrega restante |
|---|---|---|
| Engine e CI | N | Testar APK no S23, FPS, memória, bateria, assinatura de desenvolvimento persistente segura |
| Protagonista | P | Polir caminhada/corrida, ferramentas, sono, nado e transições da água, pivôs e colisões |
| Fauna visual | P | Revisar raposa piscando, ampliar animações e espécies, comer, beber, descansar, fugir, caçar, filhotes e morte |
| Mapa | P | TileMapLayer, chunks, caminhos, biomas, navegação, escala, oclusão e estações |
| Interiores | P | Casa, celeiro, galinheiro e depósito já acessíveis; polir móveis e interações, cama e armazenamento; demais edifícios |
| Tempo e clima | H | Relógio, calendário, dia/noite, estações, precipitação e tick global |
| Água doce | N/P | Integrar módulo validado ao mundo, balanço terrestre, lago, peixes e pesca |
| Solo, flora e microbiologia | H | Portar grade, água, nutrientes, fotossíntese, decomposição, reprodução, fenologia e balanços |
| Agricultura | H | Portar canteiros, sementes, rega, plantio, colheita, ferramentas, estoque e UI |
| Fauna científica | H/P | Portar metabolismo, alimentação real, reprodução, mortalidade, decomposição; ligar comportamento nativo aos estoques; investigar extinção |
| IA do mundo | P/F | Estados por espécie, percepção, memória, aprendizagem local limitada, autonomia sem jogador, LOD |
| Persistência | H/F | Saves nativos versionados, migração Campo 20, recuperação e testes |
| Arte | P | Recuperar acervo Gemini; curadoria, sprites individuais transparentes, mesma perspectiva e escala; MCP opcional, sem trocar aprovados |
| Vila e NPCs | F | Moradores com horários, casas, profissões, relações, comércio e eventos |
| Economia e progressão | F | Inventário, fabricação, compras/vendas, construção, ferramentas, habilidades |
| História e pós-jogo | F | Arco principal original, escolhas, mundo persistente após final |
| Expansão regional | F | Ecorregiões fictícias dos EUA, conectividade, flora/fauna específicas, sem expandir antes de estabilizar piloto |
| Interface e áudio | P/F | HUD mobile, menus, acessibilidade, sons ambientes, efeitos e música original/licenciada |
| Lançamento | F | Regressão integrada, revisão de arte, Android físico, saves, desempenho, licença e release assinado |

## Ordem das missões (identificadores propostos)
1. M04: relógio global, clima determinístico e persistência versionada; integrar água ao tick; capturas e testes.
2. M05: solo/flora/decomposição, paridade JS, agricultura e inventário; primeiros ciclos jogáveis.
3. M06: fisiologia e ciclos vitais de fauna, acoplamento aos estados comportamentais, cadeias alimentares e equilíbrio plurianual. Revisar extinção sem respawn mágico.
4. M07: polimento visual, mapa por regiões/chunks, colisões, interiores, ferramentas e lotes de sprites em paralelo desde M04. Revisar imagens reais e vídeos, não só contagem de testes.
5. M08+: vila, NPCs, relações, comércio, economia, história, progressão, expansão por ecorregiões, QA e Android. Desdobrar em marcos menores conforme dependências sem perder profundidade.
Sequência de integração é proposta técnica, ajustável mediante decisão registrada. Manter progressão alta, várias frentes coerentes por marco e não prometer data de lançamento.

## Gate obrigatório de cada entrega
- Conferir HEAD e alterações concorrentes; preservar baseline Campo 20 e artes aprovadas.
- Atualizar GDD, ROADMAP, DECISOES quando houver decisão, DIARIO, QA_SPRITES, ESTADO_ATUAL e checkpoint; este roteiro recebe status e próximo passo. Skills/AGENTS atualizados quando necessário.
- Registrar commit, escopo, arquivos, decisões, fontes, limitações, testes reais e falhas. Distinguir nativo, legado e planejado. VERSION histórico Campo 20 preservado; GODOT_VERSION registra versão nativa validada.
- Executar regressão direcionada e CI integrada; publicar ZIP, APK de teste se aprovado e capturas do jogo real. Não afirmar teste físico sem evidência. Guardar links e hash quando disponível.
- Não usar WebView como migração. Offline, Android prioritário, pixel art autoral top-down oblíqua, continuidade de escala, vida autônoma e história concluível com pós-jogo.


## Diretriz complementar | pipeline de arte e aprendizagem
Produzir sprites em paralelo ao roteiro Godot, por lotes ligados a gameplay. Auditar, recuperar Gemini acessível, preservar aprovados, usar ferramentas gratuitas disponíveis, controlar custos e não comprar PixelLab sem autorização. Integrar e validar em Godot; revisão humana e Android físico continuam obrigatórios. Skill canônica `.agents/skills/pipeline-producao-sprites/SKILL.md` e missão [[MISSAO_CLAUDE_ARTE_SKILLS]]. Cada agente mantém skills pertinentes com aprendizados comprovados, evidência, procedimento e limites, sem duplicar longos históricos. Esta proposta é documental, sem novos sprites, build ou testes; integrar após a missão Claude corrente.