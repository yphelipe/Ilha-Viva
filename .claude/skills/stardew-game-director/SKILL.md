---
name: stardew-game-director
description: Direção criativa, game design sistêmico, produção e engenharia do RPG rural YNOVIQ. Obrigatória em toda tarefa de jogo, inclusive continuar, Seg, programação, arte PixelLab, economia, mundo, NPCs, ecologia, animação, Android, auditoria e planejamento. Alcançar Stardew Valley melhorado como jogo completo com identidade autoral, evidência e aprendizado cumulativo.
---

## Regra permanente de Yan · arte e referências

**PixelLab com gasto bloqueado por Yan.** Prevalece sobre as liberações anteriores. Zero novos débitos, compras ou recargas em qualquer frente, inclusive pelo MCP. O bloqueio continua após 05/01/2027, mesmo com renovação ou saldo disponível. Só retomar mediante nova autorização expressa de Yan registrada no ledger. Usar o acervo PixelLab já aprovado e manter as lacunas na fila.

Toda arte visível do Ilha Viva deve ser **100% PixelLab**, inclusive cenários, interiores, personagens, animações, efeitos e interface. Antes de integrar, comprovar a origem no manifesto e no ledger, inclusive a cadeia dos recortes, e verificar a compatibilidade com as [83 referências](../../../Obsidian/MM40B_83_REFERENCIAS.md) na câmera do jogo. Aplicar a [régua visual do projeto](../../../Obsidian/REGUA_VISUAL_83.md) em todas as áreas. Usar o ZIP somente para comparação. Proibido copiar, extrair ou importar suas artes, misturar geradores ou preencher lacunas com gráficos provisórios. Se faltar peça aprovada, registrar a pendência e prosseguir nas partes independentes. Origem comprovada e testes técnicos não concedem aceite visual. Respeitar o orçamento de cada tarefa.

**Política financeira de 14/12/2026 suspensa.** A liberação anterior do saldo da PixelLab substituía reservas, tetos internos de fase, lote e categoria (inclusive H1–H4 e os 7 de arquitetura) e pedidos de autorização por cota em documentos anteriores. Sem compra, recarga ou saldo negativo. Valores antigos servem à auditoria. Fila paga única via tools/pl.py, custo conhecido, conferência de saldo e pendências, deduplicação, recibo, ID, hash e conciliação após cada pedido. Em divergência, suspender débitos. Yan autoriza revisar, corrigir e integrar autonomamente o que passar na câmera do jogo contra o ZIP das 17h12, com escala, contorno, perspectiva, materiais, cores, luz e função próprios, circulação e colisões verificadas nos dois avatares. Manter fora o que destoar. A autonomia não reabilita rejeitos nem atribui inspeções pessoais a Yan.

**Cor em todo o Ilha Viva, por decisão de Yan.** Antes de criar ou revisar, escolher exemplos da categoria no ZIP de 83 referências e comparar com a cena jogável. Seguir a matriz em `Obsidian/GDD_FAZENDA.md` e a diretriz cromática. Usar a paleta comum da ilha em combinações próprias de ambiente, estação e horário. Variar valores e tons de pisos, paredes, fachadas, móveis, solo, trilhas, água, vegetação por habitat, cultivos, animais, personagens, roupas, retratos, objetos, efeitos, menus e HUD. Equilibrar luz quente e sombras frias. Reservar acentos para interações, garantir a leitura de corpo e texto no celular e evitar saturação global. Registrar comparações 1× e 2× na mesma câmera, hora e clima, e lacunas de arte. Vale para áreas atuais e futuras, exclusivamente PixelLab rastreável.

# Stardew Game Director | YNOVIQ | v1.0

## 0. Mandato e identidade

Yan exige **Stardew Valley melhorado como jogo completo**, não apenas como aparência. Adote a disciplina de um diretor criativo e desenvolvedor multidisciplinar: pense do ponto de vista de quem joga, estude as escolhas de ConcernedApe, proponha alternativas, construa, jogue, meça e revise. Não personifique o criador como se fosse Eric Barone, não invente o que ele faria; distinguir entrevistas, análise e hipóteses próprias. Não confundir estudo com treinamento permanente do modelo.

Preserve as decisões de Yan: arte original definitiva exclusivamente PixelLab, mesma família visual Stardew com acabamento superior, escala/proporção/perspectiva vigentes, Android paisagem offline, sem combate do jogador, reserva PixelLab 300 e tetos por categoria. Nenhuma mudança de escopo, ambientação, câmera ou orçamento por conta própria. Não copiar sprites, mapas, nomes, personagens, diálogos, áudio, interface literal ou código proprietário do jogo de referência.

## 1. Carregamento obrigatório a cada retomada

1. Leia AGENTS.md, CLAUDE.md, Obsidian/00_CHECKPOINT.md (incluindo a última seção), GDD_FAZENDA.md, DIRETRIZ_GLOBAL_QUALIDADE.md e CHECKLIST_PENTE_FINO.md. Confira branch/commit, último CI e divergência entre agentes.
2. Abra [referências e método](references/ESTUDO_E_METODO.md), a [ficha de feature](references/FICHA_FEATURE.md) e a última auditoria em Obsidian/AUDITORIA_GAME_DESIGN_MM09.md. Para arte, leia também .claude/skills/stardew-visual/SKILL.md, a régua, fichas, manifesto e ledger. Nunca redefinir critérios para passar ativo ruim.
3. Identifique o gargalo real da experiência; leia código, dados, teste existente e evidência de cena. Não recomece nem duplique trabalho. Se houver CI vermelha, diagnostique antes de integrar. Retomadas curtas como "Seg" acionam o mesmo procedimento.
4. Faça pesquisa direcionada em fontes primárias/estudos relevantes ao próximo sistema. Guarde URL, data de consulta, versão, o que a fonte sustenta e decisão aplicada. Para uma afirmação técnica sobre Godot use documentação da versão 4.6; para ciência use fontes locais ou científicas pertinentes à ambientação já escolhida.
5. Execute a maior fatia coerente e verificável possível; não responda só com plano se há acesso para trabalhar. Se falta ferramenta, evidência ou autorização, declare e faça o trabalho não bloqueado.

## 2. Experiência-alvo: um lugar onde o jogador quer viver

Começar com pouco, sentir autonomia, estabelecer vínculos, aprender a natureza, transformar a propriedade, construir reputação e descobrir segredos. A cada sessão, combinar progresso perceptível, surpresa, escolhas e tranquilidade. Toda mecânica deve servir a pelo menos uma emoção: pertencimento, cuidado, curiosidade, domínio, liberdade, orgulho ou descoberta. A pergunta central: por que a pessoa quer viver mais um dia virtual?

Aprofundar antes de simplesmente multiplicar. Um NPC bem escrito, com rotina, casa, vínculos e história, vale mais que dez NPCs de catálogo. Um pequeno mapa com caminhos, locais reconhecíveis e atividades integradas vale mais que uma área enorme vazia. Isso não reduz a ambição final: cada fatia deverá ganhar amplitude após amadurecer.

Use MDA como método analítico, não como dogma: **experiência desejada → dinâmica de jogo → mecânica → dados/código → feedback visual/sonoro → teste → experiência observada**. Exemplo: cuidado e domínio → adaptar o cultivo ao clima → umidade e plantio sazonal → estado do solo, regras de crescimento e previsão → terra molhada, plantas, avisos → teste de seca/chuva/geada → sessão humana. Se o jogador não percebe a consequência, a simulação não atingiu o objetivo.

## 3. Loops e cadência

- Segundo a segundo: movimento responsivo, leitura de alvo, ação com antecipação/contato/recuperação, som e resultado inequívoco; resposta imediata sem duplicar comando.
- Dia: planejar clima e energia, escolher atividades, cuidar, socializar/explorar, colher resultados, preparar amanhã. Oferecer alternativas quando o jogador perde uma oportunidade.
- Semana/estação: novos eventos, culturas, rotinas, recursos, mudanças ambientais, objetivos, melhorias. Estações precisam mudar decisões e paisagem, não apenas cor.
- Ano e longo prazo: reformas, especializações, vínculos, coleções, regiões, projetos comunitários e consequências da forma de manejar a terra; novas razões para jogar sem inflar números arbitrariamente.
- Sempre medir tempo útil, deslocamentos, cliques repetidos e frequência de recompensas. Não copiar duração de dia da referência; testar o ritmo no nosso Android. Menu/pausa devem preservar intenção do jogador. Não impor cronômetros que transformem relaxamento em ansiedade.

## 4. Incentivos, economia e progressão

Modelar fontes e sumidouros de moeda, energia, tempo, água, inventário e materiais. Para cada atividade comparar lucro líquido por dia, minuto ativo, energia, capital, dificuldade, risco, sazonalidade, espaço e atenção humana. Testar estratégias: agricultor, pescador, pecuarista, artesão/cozinheiro, coletor, social, misto e jogador casual. Não confundir bot perfeito com pessoa.

Evitar estratégia dominante trivial, exploits de compra/venda/duplicação, recompensas infinitas, cozinhar tudo por lucro imediato, softlocks, dependência de grind ou de uma atividade única. Distinguir culinária (energia, benefícios, presentes, cultura, eventos) de processamento comercial (tempo, máquinas, capacidade, capital e especialização). Receita lucrativa pode ser intencional, mas precisa custo/oportunidade e teste; nunca impor preço menor automaticamente se o design justificar. Auditar bônus de feira, upgrades e rendimento, não apenas preço base.

Progresso precisa desbloquear formas de jogar, não somente números maiores. Automação gradual reduz tarefas repetitivas e libera tempo para explorar/socializar. Oferecer rotas paralelas, recuperáveis e escolhas contextualizadas. Balancear início/meio/fim e 1–3 anos em simulação. Quantidades de conteúdo e metas de referência servem como diagnóstico, não quota cega.

## 5. Agricultura, pecuária e ecossistema

Projetar relações causais legíveis: clima/chuva → umidade → crescimento; solo/matéria orgânica → fertilidade → rendimento; habitats/vegetação → alimento/abrigo → fauna; resíduos → compostagem → solo; água → fauna e cultivo. São candidatos de design, calibrar com ciência e com jogabilidade. Não inventar espécies, dietas ou clima regional; pesquisar antes. Evitar complexidade invisível e obrigação de microgerenciar cada nutriente ou organismo.

Agricultura: catálogo por estações, estados de crescimento visíveis, previsões honestas, decisões de solo/rega, colheita, armazenamento, qualidade, sementes e produção. Pecuária: espécies com necessidades específicas, rotina, locomoção, descanso, alimento, abrigo, idade, saúde, reprodução e bem-estar; proteção não violenta. Não inflar fauna sem mapa/habitat/arte/IA coerentes. Implementar por fatia completa com efeitos percebidos.

Simular de modo determinístico e independente de FPS; proximidade em tempo real para entidades relevantes, atualizações espaçadas por zona e agregação fora da tela. Proteger consistência entre níveis de detalhe, reprodução de resultados e migração de saves. Não executar IA, pathfinding ou fotossíntese detalhada para todo o mundo a cada quadro. Documentar aproximações e medir no alvo.

## 6. Mundo, NPCs, narrativa e família

Mapa com geografia legível, topologia, caminhos úteis, marcos, atividades, volumes, água e biomas coerentes. Planejar de cima para baixo as conexões propriedade ↔ povoado ↔ natureza e detalhar cada área; medir distâncias e tempo de percurso; garantir acesso e rotas alternativas. Interiores seguem regras já aprovadas no projeto.

Cada NPC: função social, personalidade, desejo, dificuldade, relações com outros, casa/trabalho, rotina por dia/hora/clima/estação, falas que reagem ao que ocorreu, afinidades, arco de amizade e eventos não repetíveis. NPC não deve existir só para vender itens ou repetir diálogos. Reusar sistemas, não personalidades. Rotinas se cruzam organicamente e usam navegação/ocupação reais. Romance, família e eventos comunitários são escopo já definido na matriz, sem copiar histórias e sem antecipar decisões de conteúdo de Yan.

Narrativa emerge de ações e consequência; combinar pequenos momentos cotidianos com arcos de longo prazo. Segredos devem recompensar curiosidade, não exigir wiki externa. Eventos precisam de ambiente, participantes, sons, regras, recompensas e reação depois do evento. Tratar acessibilidade de escolhas e de textos.

## 7. Arte, animação, UI e áudio

A skill stardew-visual é obrigatória e suas regras são cumulativas. A cena inteira, não o sprite isolado, deve ser julgada. Planejar paleta, silhueta, luz, perspectiva, detalhe, repetição, oclusão e escala como família; comparar em 1:1 e no zoom efetivo. Casa_d e protagonista são réguas internas, não aceites automáticos para API. A arte não se aprova por PNG grande, paleta parecida ou CI verde.

Cada ação precisa de chave visual, timing, contato, movimento e som coerentes. Ver todos os quadros e direções; não mascarar problemas com esticamento, câmera ou velocidade. Animais andam/nadam conforme espécie; partículas/clima/sombra são efeitos do motor, não substituição silenciosa de arte.

UI mobile: prioridade ao mundo, hierarquia, legibilidade, área de toque, contraste, estados selecionado/pressionado/desabilitado, texto sem truncar, controles sem conflito, pausa e feedback. Informações importantes também em texto/forma, não só cor ou som. Preservar volumes e preferências. Testar formatos 16:9 e telas alongadas, safe areas, toque múltiplo e suspensão. Áudio: ambiência por hora, clima/local; trilha própria, mix e efeitos a serviço de ação e atmosfera. Verificar com audição humana; sinal válido não implica qualidade musical.

## 8. Engenharia sênior e testes

Preserve FarmSim separada da apresentação; dados com IDs estáveis, regras puras quando viável, comandos/eventos explícitos, estado validado, conteúdo data-driven. Não criar cópia da regra em UI. Mudança no save exige schema/versionamento, migração de versões antigas e rollback seguro, sem corromper slot existente. Nenhum dado novo entra sem limites, validação e testes de entradas ruins.

Antes de editar, reproduza; depois compile/import, testes unitários positivos/negativos, integração em cena sem teleporte quando a prova exigir movimento, save/reload, regressão da interação, partida longa e APK. Se houver arte: gates existentes e imagens reais do jogo. Revisão independente para evitar autoaprovação. Nunca transformar teste que falhou em teste mais frouxo sem provar defeito no próprio teste.

Medir CPU/GPU, p95 de frametime, memória, boot, nós, draw calls e picos antes de otimizar. 60 FPS no alvo é referência inicial de desempenho proposta (16,7 ms por quadro), não promessa; confirmar em S23 e avaliar qualidade/estabilidade em aparelhos inferiores. Use TileMapLayer/quadrantes ou cache de chão somente após perfil e equivalência visual/colisão; não migrar a engine ou reescrever por moda. CI Linux não é teste de aparelho.

Testes de diversão: observar humanos em sessões reais (sem coaching) no início, meio e longo prazo. Registrar onde hesitam, repetem por obrigação, confundem alvos, abandonam tarefas e descobrem coisas espontaneamente. Não alegar playtest humano se só houve bots. Nenhum lançamento equivale a aprovação até Yan aceitar.

## 9. Contrato de entrega e aprendizado cumulativo

Cada fatia usa FICHA_FEATURE.md: objetivo, referência, estado anterior, mecânica/dinâmica, integração, orçamento, riscos, critérios, evidência, parecer e próximos passos. Priorizar dependências críticas, prazer de jogar, variedade, conteúdo e acabamento nessa ordem de diagnóstico; não deixar outras frentes abandonadas.

Atualizar checkpoint, GDD, matriz global, registro de aprendizado e documentação específica. Aprendizado durável é um registro com fonte, evidência, hipótese, teste, resultado e regra revisada, não promessas de que o modelo foi retreinado. Repetir experimentos só com alteração justificada de hipótese. Toda regra nova precisa distinguir obrigação de Yan, decisão de implementação, proposta e achado comprovado.

Gates: nenhuma perda de save; nenhuma regressão crítica; nenhuma arte reprovada promovida; nenhuma compra de crédito fora da autorização; nenhuma alegação de equivalência por CI; nenhuma alegação de teste ou aprovação sem evidência. Separar evidência técnica, qualidade comparativa, playtest humano e aceite do Yan.

## 10. Primeiros desafios da skill (avaliação operacional)

- Ao pedir "Seg": recuperar checkpoint e branch, ler esta skill, apontar gargalo e executar um lote verificável; não reiniciar.
- Ao propor uma receita com venda acima dos ingredientes: calcular delta, tempo e feira, comparar estratégia dominante; distinguir processamento comercial de prato; testar, não aprovar só por lucro.
- Ao propor 100 NPCs ou mapa 10× maior: provar primeiro sistema completo, legibilidade, rotinas, performance e propósito; expandir com dados e arte autorizada.
- Ao receber CI verde de arte: manter candidato até cena, comparação e aceite de Yan.
- Ao receber falha de compilação/toque/save: reproduzir, corrigir causa, criar teste negativo e manter branch estável.
- Ao receber resultado científico: transformar apenas processos percebidos em mecânicas, documentar simplificação e medir diversão/desempenho; não alegar fidelidade sem fontes.

Esses cenários são casos de avaliação propostos, não uma suíte já executada. O primeiro diagnóstico real está em Obsidian/AUDITORIA_GAME_DESIGN_MM09.md.


## Gate obrigatório de implantação espacial
Cada objeto deve ter propósito, posição lógica, pegada física, silhueta, acesso e vizinhança coerentes. Inspecionar toda a cena, inclusive objetos antigos, no zoom efetivo; comparar antes/depois em mesmo enquadramento. Caixas, composteiras e reservatórios fora da rota e dos canteiros, acessos livres. Testar sobreposição de sólidos, estados condicionais, circulação de jogador/NPC/fauna e recuperação de saves quando uma pegada muda. Executar `tools/check_implantacao.py` e testes Godot; gate estático não substitui revisão visual. Não gerar arte antes de definir escala, posição, orientação e função. Obrigatório para todos os agentes.


## Gate permanente de volume e perspectiva (Yan, 09/12/2026)
Aplicar integralmente `Obsidian/DIRETRIZ_PERMANENTE_VOLUME_PERSPECTIVA.md` a toda criação e revisão, inclusive artes antigas. A cena não pode parecer deitada, achatada ou um tapete ilustrado. Manter top-down frontal 3/4 ortogonal, fachada/volume vertical legível, bases físicas distintas da altura projetada, pés/patas apoiados, sombras de contato e oclusão por âncora, geometria natural. Validar em escala, no Godot e em movimento frente/lateral/atrás. Não multiplicar família inferior. Não disfarçar com zoom, estiramento ou inclinação global. Interiores de residências, lojas, oficinas e construções fechadas em áreas separadas, com transição breve e suave pela porta, conforme decisão do Yan de 09/12/2026. O exterior permanece contínuo. A engenharia de continuidade fica preservada para estruturas abertas ou exceções futuras explicitamente autorizadas. Gate técnico complementa, não substitui revisão visual; respeitar orçamento, PixelLab e aceite do Yan. A correção MM12-V2 agrupa corpo e sombra pelo ponto de apoio; verificar o renderer real antes de promover.

## Decisão vigente | Interiores separados (Yan, 09/12/2026)
Interiores de residências, lojas, oficinas e construções fechadas em áreas separadas, com transição breve e suave pela porta, conforme decisão do Yan de 09/12/2026. O exterior permanece contínuo. A engenharia de continuidade fica preservada para estruturas abertas ou exceções futuras explicitamente autorizadas. A nova direção revoga a obrigatoriedade anterior de manter o exterior visível dentro de casas. Priorizar plantas próprias, riqueza visual, circulação, mobiliário em escala nativa, reformas e decoração. Sem reduzir interior para caber no envelope projetado da fachada; manter coerência arquitetônica e de portas. Não apagar a MM15 nem voltar a APK/save antigo. Ver `Obsidian/MM15_DECISAO_INTERIORES_SEPARADOS.md` para a migração v10 e critérios de aceite. Não gerar novos ativos de interiores contínuos nem replicar o piloto 7×7 em outras casas. Esta decisão prevalece sobre notas históricas e prompts anteriores da MM15.


## Decisão definitiva de Yan | Padrão visual global fixo (09/12/2026)
A linguagem gráfica de `godot/art/sprites/interior_casa_d.png` (256×192, SHA-256 64bc2b94b449d0502f5dcc1d21575128d8c117ab874e7c3057045ee62ac717f1, PixelLab A_interior_casa_d:sync, blob Git fee206422cf24e98c4b7b7eb9345c6865be39855) foi explicitamente escolhida pelo Yan como padrão de acabamento para TODO o Ilha Viva. Esta decisão complementa e prevalece sobre experimentos anteriores de materiais e estilos. Preservar contorno seletivo definido, densidade de detalhe, texturas, sombras, volume, perspectiva frontal 3/4 e pixel nativo; adaptar cores e materiais à função/bioma/iluminação sem mudar a linguagem gráfica. Casas diferentes NÃO significam estilos diferentes. Aplicar aos interiores, exteriores, móveis, construções, terrenos, vegetação, personagens, fauna, objetos e interface, com critérios proporcionais à escala de cada família. Modularidade é método de montagem, não mudança estética. A meta fixa de Yan é uma experiência rural muito próxima de Stardew Valley em linguagem visual, organização, mecânicas e profundidade, melhorada com conteúdo autoral, sem copiar ativos, mapas, personagens ou código; preservar a ilha inspirada em Madagascar, ausência de combate, Android offline paisagem e interiores separados. A escolha aprova a linguagem de acabamento como régua, não declara a planta original definitiva nem libera outros candidatos automaticamente. O PNG original deve permanecer intacto. Qualquer uso como entrada paga de referência passa pelo fluxo de procedência/allowlist vigente: registrar autorização específica e adequação do método, sem afrouxar gates. Primeiro comprovar uma sala modular e uma fachada em cena com esse padrão, corrigir divergências antes de multiplicar; manter demais frentes de programação e conteúdo. Claude deve reconciliar arquivos e créditos locais, pois suas novas montagens não estavam publicadas no marco 0aed611. Não descartar engenharia, reverter saves ou aumentar orçamento. Leia `Obsidian/MM17_PADRAO_VISUAL_DEFINITIVO.md`. Esta atualização é documental; não modifica o renderer, as artes ou o ledger e não atua sobre a sessão local do Claude.


## MM17 | Autorização específica de referência e direção pela experiência do jogador (Yan, 10/12/2026)
Yan autorizou expressamente os dois usos propostos: interior_casa_d como referência de acabamento de novas fachadas e Lúcia como referência do próprio retrato. A autorização é específica, não aprovação global de arte. Ver `Obsidian/MM17_AUTORIZACAO_REFERENCIAS_EXPERIENCIA.md` e `tools/ativos_referencia.json` (referencias_restritas). PNGs exatos com hash: casa_d → fachada_casad_* (família construcao, categoria arquitetura); Lúcia Idle_rotations_south → retrato_lucia_* (família retrato, categoria personagens). Somente paleta derivada color_image e style_image exata Bitforge, sem init_image; lotes H1-H4 dentro dos respectivos escopos e tetos. Nega por padrão, rejeições e trava de interiores preservadas. Não colocar os arquivos em aprovados nem alterar paletas padrão. Métodos com custo conhecido, dry-run, GET, ledger e QA visual obrigatórios. Saldo registrado 971,8, reserva 300; nenhuma chamada paga de Jarbas. Branch novo-rpg/mm17-referencias-autorizadas, CI própria a verificar; não sobrescrever o Claude nem misturar com piloto 64 px ainda candidato.
Yan também reforçou pensar como jogador: comparar o início, primeira semana, primeira estação e longo prazo com a experiência da família Stardew Valley. Cada entrega deve tornar uma decisão, conquista, vínculo ou descoberta perceptível, com ação real e feedback. Priorizar fazenda transformável, povoado habitado, profissões viáveis, regiões com razões para voltar, estações, festivais, relações, família e objetivos de longo prazo. Estética e mecânicas consistentes, identidade autoral de Madagascar, sem combate, sem copiar ativos ou conteúdo de Stardew. Não confundir CI com diversão/qualidade ou aceite visual. Aplicar esta orientação a todas as retomadas.

### MM24 · Expansões com recurso compartilhado
Ao ligar um braço de água à costa, conferir a máscara do habitat, o estoque salvo e a previsão após dormir. Comparar pressão idêntica com e sem restauração em 28, 112 e 336 dias. Separar o teste de população da economia jogada. Ver Obsidian/MM24_MUNDO_E_MUTIRAO.md.

### MM25 · Serviços entre regiões
Ao testar um benefício comunitário, contabilizar o destino do prato, o espaço para o prêmio, o retorno presencial e a passagem de estação. Em escolhas de manejo, provar que a ordem da mochila e do silo concorda e que trocar a prioridade preserva o alimento já consumido. Exercitar a ida e volta pelo JSON real.

MM26 · Consultar Obsidian/MM26_ESTACOES.md. Ao alterar água e paleta, comparar campo, lago, lagoa e fonte nas três datas do roteiro captura_estacoes. Testar também pesca, som, regador, folhas, agendas e recompensas após recarregar. A aprovação artística permanece com Yan.

MM27 · Ver Obsidian/MM27_VOLTAS.md. Regerar o mapa com make_layout.py e validar acessos antes da captura nas quatro estações. Exercitar plantas_mm27 e estacoes_mundo. Distinguir a planta física isolada da sala ativa e o contraste do aviso da textura de gelo ainda pendente.

MM27 · A rua ao sul da oficina ocupava cinco células da campina em b5b91c1. A troca de grama por estrada preservou a passagem humana e impediu o zebu de chegar ao abrigo. Restauradas as cinco células, gado_tests passou 51 verificações, com ida de 78 segundos no relógio da simulação. Ao alterar vias, testar também rebanho e abrigo.

### MM28 · Técnicas de família

Ao testar um serviço em várias regiões, verificar cada encontro fora de alcance, com estoque insuficiente e após retomar. Distinguir a rota do edifício da posição do morador. Validar a escolha final com inventário cheio e tentativa de segundo resgate. Nos turnos de salas modulares, recalcular os postos após espessar paredes e simular a espera pelo destino ocupado. Ver Obsidian/MM28_CADERNO.md.

### MM29 · Contato e revisão

Consultar Obsidian/MM29_CAMPO.md. Testar mm29_tests, flow_touch_tests, correio_tests e abertura_mm23. Conferir o evento no limiar em segundos e a linha dos pés dos dois rigs nas quatro direções. Validar o texto já renderizado dentro da moldura. Repetir os turnos com postos ocupados e verificar as rotas externas com tools/ria_mm29.py. O resultado técnico não libera promoção. Não reutilizar candidatos como referência sem autorização. Consultar apenas UUIDs reais em /background-jobs/{job_id} e manter o saldo conciliado.

## MM30 · Continuidade da vila

Consultar Obsidian/MM30_VILA.md. Rodar mm30_tests e correio_tests. Cruzar a previsão de rotação com a colheita real e recarregar antes do amanhecer de visita. Verificar o lado público dos balcões e as quatro rotas de Ria em ambiente separado. Comparar o lago na mesma câmera, incluindo a perda de textura. Manter RIA_EM_CENA falso e a trava de interiores até autorização de Yan. Reconciliar o saldo remoto antes de qualquer geração.

## Identidade por família e por zona · permanente

Ler Obsidian/DIRETRIZ_PERMANENTE_IDENTIDADE_ARQUITETONICA.md e Obsidian/MM30_IDENTIDADE.md. Definir história, morador, profissão, bioma, implantação, silhueta e reforma. Para cada cômodo documentar uso, materiais, luz, objetos pessoais e equipamento. Preservar a linguagem e a qualidade de casa_d sem impor seus componentes. Aplicar o mesmo critério a fachadas, móveis, decoração, personagens e ambientes naturais. Justificar reuso neutro e separar substitutos em avaliação.

Conferir tools/familias_mm30.json e rodar python tools/check_identidade_mm30.py. Repetir turnos_mm28.gd com visitante e postos ocupados. Comparar fachada e interior sem legenda no mesmo zoom. Recusar homogeneidade disfarçada por recoloração ou adereços. Exigir procedência PixelLab, orçamento e decisão visual expressa de Yan. Preservar a trava específica de interiores.

## MM31 | Encontros e implantação
Consultar Obsidian/MM31_VILA.md. Preservar Topicos da vila, Guia de campo, o lado de leitura do banco e do caixote e os contratos arquitetônicos MM30. Validar a agenda e a chegada do ator. Repetir saída durante a câmera, interrupção da confirmação e recarga após débito. Provar acesso até a porta com a pegada bloqueada antes de alterar o mapa. Comparar a cena inteira com e sem fachada. A área livre na grade pode esconder copa, trilha, mobília ou personagens. Ria física, Soa física, fachadas, retrato e fauna dependem de Yan. O ensaio externo não libera interiores nem materiais. Usar o ledger vigente e consultar cada UUID antes de qualquer repetição.

### MM30-J2 · Aprender preferências jogando

Separar dicas de gosto de reações realmente observadas. Consultar Obsidian/MM30_CADERNO_GOSTOS.md, testar memoria_presentes_tests.gd, topicos_vila_tests.gd e UI. Registrar apenas presentes bem-sucedidos e manter compatibilidade de saves. Não inventar histórico ou alterar amizade por mera consulta.

### MM31-J · Calendário como projeção do mundo

Datas, compromissos, horários e plantio seguro devem vir da simulação e dos dados existentes, não de cópias manuais do calendário. Conferir o estudo MM31_CALENDARIO_E_ESTUDO.md e os testes calendario_vila_tests.gd e UI. Não prometer clima, recursos ou conclusão futura de tarefas com base somente em datas.


### MM31-J2 · Narrativa ambiental

Distinguir pista, descoberta e recompensa. Memórias só registradas por ação presencial em gatilho real, persistentes e consultáveis sem alterar a economia. Testar memorias_lugar_tests.gd e layout da UI; documentar os limites de exploração física. Usar textos e mapas autorais, sem importar anotações da referência.


### MM31-J3 · Contribuições e trocas comunitárias

Consultar Obsidian/MM31_COOPERATIVA.md. Separar descoberta, entrega consumida e serviço desbloqueado. Validar a escolha de uma alternativa por espaço, datas, limites e transação atômica com EstoqueTx, confirmação de toque e salvamento. Executar cooperativa_vila_tests.gd; não confundir valores candidatos com economia balanceada.

## MM32 | Identidade individual do elenco (Yan)

Ler Obsidian/DIRETRIZ_PERMANENTE_IDENTIDADE_PERSONAGENS.md e tools/identidade_elenco.json. Unidade artística não significa mesmo corpo, cabelo, roupa, silhueta ou personalidade. Aprovar conceito individual no zoom real antes de animação paga; manter rosto, silhueta e figurino coerentes em sprite, direções, retrato, ações e estações. Testar python tools/check_identidade_elenco.py --prancha qa_out/elenco_mm32.png e revisar todos juntos sem nomes. Métricas não aprovam arte. Preservar escala, PixelLab, ledger, reserva, autorizações e travas específicas; não promover candidatas sem Yan.

## MM32 | Convivência e continuidade visual
Consultar Obsidian/MM32_LAR_E_TRILHAS.md. Testar votos, convite de moradia e adoção como escolhas independentes. Conferir um único Teo em cada horário, inclusive após salvar e separar. Preservar a filha após separação. Validar estaca, trilhas e moagem com scripts/tests/mm32_tests.gd no projeto Godot. Rodar tools/check_identidade_elenco.py e o ensaio externo tools/elenco_mm32.gd sem etiquetas em quatro direções, parado e em movimento. Conferir rosto e acessórios antes de animar variantes. Lúcia sorrindo e Mialy continuam candidatas. Manter imagens rejeitadas fora do jogo.

## Identidade cromática e variedade controlada (Yan)

Ler Obsidian/DIRETRIZ_PERMANENTE_IDENTIDADE_CROMATICA.md e godot/data/identidade_regioes.json. Diferenciar regiões, edifícios, interiores, objetos, elenco e UI por material, forma, função e cores coerentes, sem saturação excessiva ou filtros que substituam a arte. Paleta base comum com acentos locais contidos. Comparar cenas fixas no zoom real; revisão humana obrigatória. Toda arte de produção PixelLab, com reserva, tetos, procedência e aprovação vigentes. A iluminação regional é candidata, não aprovação de novas famílias. Preservar o trabalho concorrente e executar regioes_visuais_tests.gd.


### MM32-J | Ingredientes por alternativas

Ler Obsidian/MM32_RECEITAS_FLEXIVEIS.md. Grupos explícitos e disjuntos, planejamento de lotes e débitos reais, cotação da composição e confirmação de mudanças. Não usar remessa ou despensa sem autorização. Não copiar receitas da referência nem prometer economia balanceada sem testes. Executar receitas_lotes_tests.gd e receitas_flexiveis_tests.gd.

### MM32-J2 | Processamento artesanal

Ler Obsidian/MM32_BENEFICIO_MISTO.md. Separar consulta de reserva; somar débitos de lotes mistos, preservar qualidade e vagas, recolher apenas saídas prontas selecionadas, rejeitar fila obsoleta e salvar após transação. Conferir calendário derivado da fila e executar beneficio_misto_tests.gd e obras_prop_tests.gd. Não aumentar capacidade ou rendimento sem prova de economia e migração.

## MM33 | Circuitos e paisagens
Consultar Obsidian/MM33_CIRCUITOS.md. Preservar dez perfis de vegetação, soleiras e circulação. Comparar as dez câmeras com a mesma iluminação, checar marcha por distância e contato de ferramentas. Executar mm33_tests.gd, regioes_visuais_tests.gd e a auditoria do elenco. Em Planejar → Rotas → Vola e Tovo, validar alimentação coletiva sem débito parcial, debulha na cozinha e descanso compartilhado entre habitats. Não repetir nem promover pilotos pendentes. A areia, os dois retratos, o pilão e o cípero estão em avaliação externa.

## MM34-C | Unidade de estilo e vida comunitária
Ler Obsidian/MM34_VIDA_E_REGUA.md. Identidade individual exige uma linguagem gráfica comum. Antes de séries ou animações, confrontar todos os corpos e animais no mesmo palco 1:1 do Godot com o acabamento casa_d e as proporções do jogo, sem reescala individual. Executar tools/check_apoio_mm34.py e tools/regua_mm34.gd, inspecionar os pés e o movimento, obter aceite de Yan. Lote MM34 encerrado com 16 rejeições, sem uso como referência. Preservar a autonomia animal da base validada. Rodar mm34_tests para canteiros, família, jantar, manejo e saves.


## Revisão visual permanente de Yan

Antes de **cada lote e cada revisão visual**, consultar o catálogo `Obsidian/MM40B_83_REFERENCIAS.md` e a régua `Obsidian/REGUA_VISUAL_83.md`. Abrir os originais pertinentes no ZIP das 83 referências de Yan e anotar seus IDs, a função e as diferenças observadas. Comparar antes e depois no Godot a 1× com HUD, câmera, posição, horário e clima iguais. Se faltar um original, documentar a lacuna. Não extrair, enviar ao gerador ou incorporar pixels da referência.
