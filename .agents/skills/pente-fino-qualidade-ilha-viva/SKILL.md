---
name: pente-fino-qualidade-ilha-viva
description: Gate obrigatório compartilhado entre Claude, ChatGPT e Codex para toda missão, correção, arte, gameplay, auditoria ou entrega do Ilha Viva. Exige reprodução, causa, correção, regressão, evidência real e aprovação separada; impede declarar concluídas tarefas não validadas.
---
# Pente-fino permanente | Ilha Viva
Vigente por decisão expressa do usuário em 03/12/2026. Executar automaticamente em cada retomada, durante implementação e antes de entrega. Não pedir ao usuário que repita o checklist. Esta skill coordena as skills de arte, biomecânica, IA e QA existentes; não substitui seus procedimentos específicos. Godot permanece engine principal. Consultar HEAD e instruções vigentes; se houver trabalho concorrente, integrar seletivamente sem sobrescrever.

## 1. Entrada e triagem
- Ler checkpoint mais recente, AGENTS, diretrizes IV vigentes, missão e ledger; confirmar SHA, alterações locais, CI e APK realmente associado ao commit. Não confiar em cabeçalho histórico ou percentual.
- Converter feedback e bugs recorrentes em registros rastreáveis por ID estável: descrição, build, reprodução, localização, impacto, causa confirmada ou hipótese, estado, evidência, teste e responsável pela próxima ação. Preservar pendências anteriores. Reabrir qualquer defeito regressivo.
- P0 bloqueia aceite da entrega: boot/travamento, save, colisão/portal, desaparecimento do jogador, controles básicos, recursos ausentes, perda de dados. P1: arte, escala, legibilidade, animação, experiência, desempenho e sistemas não integrados; P2: melhorias adicionais. Trabalhar frentes independentes em lotes substanciais sem abandonar P0; não ampliar mapa enquanto a base não estiver consolidada.

## 2. Procedimento obrigatório
1. REPRODUZIR em cena real, mesma câmera/estado quando aplicável; guardar evidência antes. Se não reproduzido, declarar hipótese e investigar. Não atribuir causa sem prova.
2. CORRIGIR causa estrutural, não mascarar sintoma com fade, blur, alteração de escala, supressão de log ou tolerância frouxa. Preservar código, saves, assets aprovados e melhorias anteriores.
3. COMPROVAR teste positivo e negativo: quando viável, introduzir defeito controlado em fixture isolada e provar que o teste falha; reverter fixture. Testar caminhos alternativos e casos-limite, não só percurso ideal. Executar regressão integrada, importar recursos do zero, garantir que arte e geradores chegam ao APK. Não excluir testes para obter CI verde.
4. VALIDAR cena e fluxo jogável completos, medir o que mudou, comparar antes/depois. Separar validação automatizada, inspeção visual, revisão humana e aparelho físico. Se ambiente indisponível, registrar bloqueio; não afirmar aprovação.
5. ENTREGAR evidências, commit, CI, artefato com hash/build associado, problemas remanescentes, estado de cada ID e próximo checkpoint. Corrigir relatório que contradiga código ou log. Não encerrar por contagem de commits ou porcentagem. Checkpoint parcial é permitido, conclusão fictícia não.

## 3. Checklist transversal obrigatório (marcar N/A com motivo quando não afetado; não reexecutar investigação concluída sem regressão)
### Arte, escala e composição
- 100% da arte visual definitiva PixelLab, procedência por asset/job/arquivo/uso/estado; auditar recortes, fallback e sprites herdados. Código para física, composição, texto funcional e efeitos não legitima placeholders ilustrativos.
- Padrão visual pretendido Stardew Valley ou superior, identidade própria e sem copiar assets. Validar cena completa antes de gerar em série: arquitetura legível, perspectiva oblíqua, paleta, materiais, luz, sombra, contornos, densidade, diversidade orgânica, transições e estações. Não medir beleza por arquivos PNG.
- Régua canônica godot/design/escala_ativos_m15.json: 20,6 px/m, protagonista 36 px, canvas/pivôs/footprints consistentes. Nenhuma mudança de escala para disfarçar baixa qualidade.
- Personagem-base preservado. Customização: comparar base/neutro/variantes; proteger rosto, traços, contornos, olhos, alpha, sombras, máscaras, passo inteiro de tecido, pivôs e offsets em direções/frames; sem franjas, tremor, recortes, blur. Testar preview, gameplay, save/reload, caminhada de oito quadros e demais clipes reais; validar tamanho nativo junto a móveis, portas, árvores e fauna. Usar checklist detalhado da M18 e IV-20.

### Física, arquitetura, água e território
- Todas as construções e bases sólidas de árvores/props: geometria real, pivô de pé, colisão, ordenação Y/oclusão coerentes; não confundir copa/volume visual com pegada física. Testes varridos em todos os lados/cantos, corrida/diagonal e negativos. Não confundir transparência com colisão.
- Porta e portal: passagem válida pelo vão, estado interior/exterior com histerese, restauração válida no save; corredores livres, mobiliário funcional, paredes e cutaway legíveis. Testar entradas e saídas reais em todos os edifícios e reformas. Nenhum prédio sem acesso; fachada sem interior deve ser declarada.
- Solo, relevo, habitats, água, ponte e trilhas compartilham atlas e planta; verificar costuras, margens, profundidade, correnteza, travessia seca na ponte, nado e retorno à terra, cercas e entulho funcional. Não poluir com objetos repetidos.

### Experiência, simulação e Android
- Testar fluxo de primeiro dia, criação, movimento/ação, plantar/regar/colher, descanso, recursos, animais, serviços/compra/venda, clima, save/reload. Preservar conselhos facultativos e consequências causais; autonomia regional persistente fora da câmera, sem inventar sistemas não implementados.
- Revisar legibilidade de HUD, controles táteis em paisagem, áudio, narrativa, NPCs e economia; priorizar gargalos reais da experiência. Não adicionar telas ou sistemas sem uso jogável.
- Medir boot, FPS/frame time, memória, travessia, retorno ao app quando disponível; manter carregamento por etapas e LOD. CI Linux, emulador e S23 são validações distintas. Não apagar saves. Teste físico e beleza só aprovados com evidência humana.

## 4. Orçamento e continuidade
Conciliar saldo/API/ledger e limites por fase/categoria antes de chamadas pagas; reserva 300 protegida; saldo não é autorização. Não burlar guard nem liberar lote adicional implicitamente. Reutilizar arte aprovada e validar piloto antes de lote; registrar falhas pagas e rejeições. Consertar código sem gastar créditos quando a causa for composição.
Atualizar checkpoint, GDD, Obsidian, painel e skills relevantes com resultado real. Distinguir aberto, reproduzido, implementado, testado, aprovado, bloqueado; não elevar nota só por relatório. O agente implementador documenta e testa; o revisor verifica independentemente a evidência disponível, sem alegar acesso ao ambiente privado do outro. Em toda retomada, consultar versão publicada mais recente e este gate, sem pedir confirmação de regras permanentes.

## 5. Contrato mínimo da entrega
Tabela compacta: ID | defeito/requisito | reprodução | causa | commit | teste positivo/negativo | evidência | estado | pendência. Acrescentar APK/run/hash verificável, desempenho/ambiente medido, mudanças reais por departamento, orçamento e aprovação física/visual separadas. Usar a mesma lista cumulativa, não criar relatórios repetidos.
Referência inicial: Ilha_Viva_Obsidian/docs/AUDITORIA_PENTE_FINO_CP68.md e adendo de customização de MISSAO_M18_RECONSTRUCAO_VISUAL_E_PLAYTEST.md (planejamento). A auditoria é fotografia histórica; conferir estado atual e não presumir que hipóteses ainda valem. Esta skill é procedimento, não prova de que os defeitos foram corrigidos.

## Aprendizados comprovados (M18, referências Stardew)
- **Métrica antes de afirmar defeito.** O primeiro critério de "móvel solto" contava só a parede de fundo e inventou defeitos; só depois de contar todas as arestas e fileiras contínuas sobraram os defeitos reais (banco de ordenha). Corrigir a métrica e documentar o falso positivo antes de mexer na arte.
- **Critério novo que reprova o próprio ajuste é sinal bom.** Aprofundar salas fez a cobertura de mobília cair abaixo de 15%; o teste obrigou a mobiliar em vez de aceitar sala vazia.
- **Conferir a cena real depois de cada correção visual.** Ganho de luminância por multiplicação em material arroxeado deu piso malva (invisível nos números de std/luminância); só a captura mostrou. Métrica numérica não substitui olhar a captura, nem o contrário.
- **Asset regenerado exige `godot --headless --import` antes da captura**, senão a cena mostra "Texture ausente" e a evidência é inválida.
- Verificadores de dados (python, sem Godot) com autoteste positivo+negativo entram no CI barato; fixtures negativas provam que o critério reprova.
- **"Melhor que antes" não é critério (adendo das deformações, 03/12/2026).** Defina a régua pelos corpos aprovados (ex.: crânio lado/frente 0,91-1,01; pés até a âncora 0-2 px) e meça ANTES; o que não passa e não tem correção de pipeline vira **limitação declarada com piso travado no QA** (não relaxar o limite geral). Pranchas antes/depois alinhadas por pivô e linha de base, mais captura na cena real.
- **Um defeito visual pode ter 3 causas independentes** (escala por direção, pivô, chapéu): corrija cada uma no pipeline e prove cada uma com teste positivo e negativo; só a prancha com chapéu mostrou o defeito que os números do corpo não mostravam.

## IV-21 | Teste permanente do jogador Stardew Valley
Aplicar `Ilha_Viva_Obsidian/docs/TESTE_DO_JOGADOR_STARDEW_IV21.md` em todas as tarefas e auditorias. Julgar pela perspectiva do jogador de Stardew Valley: arte, ambiente, personagens, mecânicas, controles, progressão e experiência. Consultar referências locais; inferior exige correção, comparável/superior exige evidência, não verificado não é aprovado. Sem combate do jogador, sem cópia de assets, 100% arte final PixelLab. Melhor que antes não basta. Preservar ecologia e manejo não violento. Vale para todos os agentes.


## Adendo permanente | Qualidade integral, do pixel ao jogo, sem desperdício (07/12/2026)
Diretriz expressa do jogador: a qualidade deve abranger absolutamente todos os componentes, não só o protagonista. Aplicar em cada nova peça, nas peças herdadas ainda em uso e na experiência completa. O objetivo é excelência visual e funcional com eficiência; não confundir perfeccionismo, quantidade de assets, resolução elevada ou consumo de créditos com qualidade. Não substituir arte boa apenas por ser antiga.

### Cinco escalas de inspeção obrigatórias
1. **Pixel e material:** examinar a 1x e ampliação inteira nearest (ex.: 4x/8x): pixels soltos, halos, alfa contaminado, contorno irregular, clusters incoerentes, ruído, banding, rampas de cor, luz e material. Distinguir pixel intencional de defeito; não remover brilho, detalhe anatômico ou antialias seletivo legítimo por regra cega. Usar métricas como alerta, não aprovação artística.
2. **Peça individual e família:** silhueta, anatomia, proporção, pivô, escala, direção, leitura, coerência com peças vizinhas. Inclui cada protagonista, NPC, animal, ferramenta, planta/estágio, folha, pedra, margem, tile, parede, telhado, porta, móvel, ícone, retrato, partícula ilustrada e ornamento. Conferir todos os quadros e transições de animação; evitar variação não intencional da identidade, paleta, iluminação ou contato com o chão.
3. **Cena e região:** construir e validar no Godot em câmera real. Composição, densidade, horizonte visual, costuras, acessibilidade, colisão, ordenação Y, continuidade de interiores/exteriores, rotas, escala e lógica de ocupação; testar estação, horário, chuva, vento e movimento quando afetados. Cena bonita parada não demonstra qualidade em movimento.
4. **Sistemas e experiência:** cada ação precisa ter propósito, resposta, clareza e consequência. Examinar gameplay, controles táteis, menus, timers, áudio e silêncio, narrativa, cutscenes, economia, relações, ecologia, persistência, desempenho, acessibilidade e estabilidade. Testar fluxos completos e combinações, interrupções e bordas; não aprovar pelo volume de conteúdo ou por uma captura.
5. **Produto integrado:** playtest início → rotina → progressão → retorno ao save; revisar build final, assets órfãos/referências, tamanho e boot, FPS/frametime/memória e logs. Comparar com Stardew Valley por frente, sem copiar, e preservar identidade/ecologia autorais. Avaliação artística humana, prova técnica e validação Android são estados separados.

### Política de produção enxuta e créditos PixelLab
- Antes de gastar: localizar peça existente, uso real e evidência do defeito; identificar se é arte, importação, filtro, escala, câmera, pivô, composição, animação, dados ou código. Corrigir a causa sem crédito quando possível, sem fabricar arte final fora do PixelLab.
- Inventariar, deduplicar, reaproveitar peças aprovadas e famílias modulares coerentes. Não rebaixar arte, forçar reaproveitamento inadequado ou reduzir acabamento apenas para poupar. Não introduzir assets sem função prevista; não deletar arquivos sem auditar dependências.
- Para geração necessária: escrever especificação curta com referência autoral aprovada, proporção, canvas, âncora, perspectiva, luz, paleta, ação/direção, critério de rejeição e custo máximo. Consultar MCP, saldo real, limites do guard e autorização vigente. Reserva 300 intocável; saldo disponível não autoriza despesa. Um escritor no ledger, jobs contabilizados uma vez.
- Fazer piloto representativo com menor lote útil, conferir a imagem e a integração antes de multiplicar direções, animações, roupas, espécies ou variantes. Se o piloto falhar, identificar causa, mudar uma hipótese e preferir refino seletivo no PixelLab. Proibidos retries cegos, repetir seed/prompt sem justificativa, gerar vários lotes concorrentes do mesmo ativo ou trocar toda a folha por um defeito localizado. Estimativa de custo por peça aprovada orienta decisões; qualidade continua sendo gate.
- Parar e replanejar quando a geração falhar repetidamente, custo previsto exceder teto, referência estiver insuficiente ou identidade/escala se perder. Não ampliar orçamento nem contratar serviço. Gerar em volume somente após validar a família no jogo, mantendo a especificação e conferindo todas as saídas.
- Registrar no ledger/manifesto e checkpoint: necessidade, alternativa sem gasto, custo estimado/real, saldo antes/depois, job/ID, candidato aceito/rejeitado, motivo e evidência. Consolidar gasto total por frente e custo por peça utilizável (sem maquiar falhas). Separar gasto real de previsão.
- Priorizar pelo impacto no jogo e dependências, não pelo número de pixels ou quantidade de gerações. Enquanto um piloto artístico estiver bloqueado, outra frente pode avançar em engenharia, QA, narrativa ou sistemas usando os ativos aprovados já existentes. Entregar lotes substanciais e jogáveis com regressão integrada.

### Gate de aceite
Cada peça nova/modificada e cada família/fluxo afetado deve ter trilha de evidência: origem PixelLab (arte definitiva), comparação 1x/ampliada, inspeção da cena e animação quando aplicável, resultado de QA, custo e estado. Inventário integral de arte legada em uso deve ser revisado por lotes de risco, sem alegar revisão pixel a pixel de itens não inspecionados. Se houver defeito, corrigir ou registrar explicitamente como pendente; nunca classificar como aprovado por omissão. Revisão técnica independente entre Claude/ChatGPT/Codex, preservando branches, GDD, Obsidian e checkpoints. Nenhuma aprovação de beleza, execução ou economia presumida.
