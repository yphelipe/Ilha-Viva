# Ilha Viva | Diretrizes permanentes e portões de qualidade
Vigência documental: 02/12/2026, continuidade M16+. YNOVIQ Studios. Registro consolidado das decisões e críticas do usuário, não relatório de implementação ou aprovação de lançamento. A branch de execução observada em 3b9d2ac5e2f9b3bf03e140ad8178d1fdb43e4d11 ainda estava em M16. Sincronizar este registro e seus documentos vinculados em ponto seguro, preservando as versões mais recentes do GDD, AGENTS, skills e código da branch ativa; não substituir arquivos inteiros por versões históricas da branch de planejamento.
## 1. Requisitos permanentes
| ID | Diretriz | Evidência mínima exigida |
|---|---|---|
| IV-01 | RPG rural continental fictício inspirado nos EUA, Vale do Amieiro/Apalaches como início; mundo gigantesco, conectado, variado e expansível, sem mapa vazio | Atlas, regiões exploráveis com atividades, rotas e identidade; extensão e tempo de percurso medidos |
| IV-02 | Geografia física antes da implantação: geologia, relevo, bacias, solos, drenagem, clima, habitats, uso humano | Mapas de camadas, fluxo hídrico e validação de fronteiras; fonte/unidade/hipótese documentadas |
| IV-03 | Arquitetura rural e urbanismo funcionais: plantas, volumes, materiais, fachadas, acessos, interiores, reformas e implantação por relevo e uso | Plantas cotadas e capturas reais, circulação, oclusão, colisões e saves; não manter alinhamento artificial por conveniência |
| IV-04 | Identidade forte e diversidade ambiental: cada região distinguível por paisagem, solo, vegetação, água, arquitetura, som, atividades e marcos | Fichas regionais e comparativos sem HUD, na mesma estação/zoom; revisão humana |
| IV-05 | Pixel art definitiva de origem PixelLab em cenário, personagens, fauna, construções, objetos, mapa, menus e ícones; nenhum placeholder ilustrativo normal | Inventário de procedência e estado, auditoria de fallbacks e cenas reais; efeitos e componentes funcionais por código coerentes |
| IV-06 | Régua física universal, perspectiva top-down oblíqua, proporções, pivôs, volumes, contornos, sombras e coerência do conjunto | Prancha comparativa e auditoria estrita de escala; canvas, área opaca e render distintos |
| IV-07 | Refinamento de personagens e animais; identidade aprovada preservada, marcha natural de ao menos 8 frames coerentes, passos sincronizados, sem deslizar/cintilar, NPCs sem corrida padrão | Vídeos de marcha, corrida, parada, direção, ofícios e ações por espécie; velocidade física e testes |
| IV-08 | Água viva diferenciada: canal, margens, profundidade, tangente local de fluxo, corredeiras/remansos, lagoas, gelo/degelo e qualidade da água | Atlas hídrico e vídeo em trechos distintos, balanços, save/load, simulação única |
| IV-09 | Transição terra/água natural: caminhada rasa, imersão progressiva, braçadas, resistência, respingos, marolas, saída e postura | Vídeos de entrada/saída em direções e profundidades distintas, controle e energia preservados |
| IV-10 | Ecologia integrada e autônoma: flora, fauna, solo, água, matéria, ciclos de vida, comportamento, estações e migrações | Testes de conservação, população, habitat, múltiplas sementes e longo prazo; LOD e persistência |
| IV-11 | Vida rural profunda e divertida: agricultura, criação/manejo, reformas, comércio, pesca, exploração, relações e histórias opcionais | Ciclos completos de jogo, função de equipamentos e construções, escolhas e progresso perceptível |
| IV-12 | Inspiração de experiência em Stardew Valley e Harvest Moon, sem copiar propriedade intelectual; simplicidade, aconchego, liberdade e recompensa com ciência nos bastidores | Playtest dos primeiros minutos, clareza, retorno voluntário, variedade, ausência de burocracia desnecessária |
| IV-13 | Android exclusivamente paisagem nos dois sentidos, S23 como referência; controles duas mãos, área segura, viewport adaptável e pixel art sem deformação | Manifesto do APK, testes de orientação/interface e dispositivo físico quando disponível |
| IV-14 | Engenharia profissional: módulos e contratos claros, dados versionados, testes de comportamento, integridade, desempenho e correções incrementais | Auditoria com arquivo/linha/reprodução/impacto, diff, regressões, métricas e CI; sem reescrita arbitrária |
| IV-15 | Produção artística ampla e alta progressão; medir conteúdo integrado e regiões funcionais, não MB do APK nem número bruto de arquivos | Catálogo por região/tipologia/ação, ativos distintos integrados, evidências e orçamento conciliado |
| IV-16 | Proteger investimento e reputação: licenças, procedência, transparência sobre IA, avaliação crítica independente e lançamento responsável | Checklist de direitos, revisão humana, alfa/beta, playtest externo, ausência de bugs críticos conhecidos e APK validado |
| IV-17 | Continuidade sem repetição: preservar sistemas, arte aprovada, saves, checkpoints e todas as regras anteriores; consolidar missões e evitar microiterações | Leitura prévia de GDD/Obsidian/AGENTS/skills/HEAD, relatório com matriz de cumprimento, evidência e pendências |
## 2. Documentos canônicos e rastreabilidade
- [[GDD]]: visão, requisitos de produto e precedência de decisões atuais sobre histórico.
- [[PLANO_MESTRE_EXPANSAO_E_CONTEUDO]]: escopo, catálogo, orçamento, level design, escala de produção, gate profissional e reputação.
- [[GEOGRAFIA_ARQUITETURA_E_PLANEJAMENTO_TERRITORIAL]]: atlas físico, pedologia, hidrologia, geografia humana, plantas arquitetônicas, diversidade ambiental, solos, rios e imersão.
- [[MUNDO_CONTINENTAL_E_BIODIVERSIDADE]]: macrogeografia, compatibilidade regional, streaming e ecologia por escalas.
- [[DIRECAO_ARTISTICA_E_ACABAMENTO]]: linguagem visual e sazonalidade; complementar às regras posteriores de arte integral.
- [[EXPERIENCIA_DO_JOGADOR_E_RETENCAO]], [[PLAYTEST_E_PUBLICACAO_M13]]: experiência, avaliação e publicação; complementar com gate de reputação mais recente.
- [[CHECKPOINT_CONTINUIDADE]], [[PAINEL_ATUAL]] e ledger PixelLab da branch de execução: fontes de estado, não de aprovação artística.
- AGENTS.md e skills pertinentes: execução obrigatória, incorporar este índice sem sobrescrever atualizações da M16.
Histórico das decisões desta rodada: 4791740 (level design), caa59cb (escala de produção), c43e434 e 9c1f0d6 (geografia/arquitetura), b0773c5 (arte/engenharia), 5c598bf (identidade/solo/água), 53dea29 (reputação/playtest). As referências externas nos estudos devem ser verificadas antes de aplicar parâmetros ou publicar números; não tratá-las como validação de implementação.
## 3. Problemas relatados que não podem ser esquecidos
- Construções em linha, povoado previsível, casa e galinheiro excessivamente próximos, cercas sem função, móveis amontoados, espaços sem identidade.
- Terreno e solo uniformes, paisagens semelhantes, margens/lagoa artificiais, fluxo de rio pouco variado e transições de entrada/saída da água insuficientes.
- Árvore destoante mencionada pelo usuário (possível macieira, ID ainda não confirmado); não substituir indiscriminadamente ativos aprovados. Personagens acelerados, arte inconsistente, animações artificiais e falhas técnicas.
- Mundo pequeno frente à ambição, pouca variedade de conteúdo e uso de créditos aquém da produção desejada. Peso do APK não é indicador confiável de qualidade.
- Risco de rejeição da comunidade a jogos mal acabados, inclusive produzidos com IA; qualidade não elimina toda objeção. Não ocultar processo nem simular aprovação.
Status: reclamações e riscos registrados; não marcar resolvidos sem evidência. Diagnósticos específicos e limitações constam nos documentos vinculados.
## 4. Processo de execução e proteção do investimento
Antes de cada macromissão: ler os documentos vigentes, reconciliar checkpoint/HEAD/ledger, listar IV-01 a IV-17 afetados, ordenar dependências, definir critérios de aceitação e atacar frentes independentes em paralelo. Se uma regra não puder ser atendida, registrar bloqueio com impacto e próximo passo; não ignorar nem rebaixar o requisito. Nenhuma decisão definitiva de elenco, família, dimensão final ou novo orçamento se presume aprovada.
Durante: projetar atlas e plantas antes da geração em série; testar técnica e composição no jogo, reutilizar ativos válidos, revisar tamanho opaco/render, rejeitar incoerências e limitar retrabalho. Manter créditos autorizados por categoria e gates; saldo não equivale a autorização. Reserva de 300 créditos protegida; conciliar cobrança efetiva e jobs antes de regenerar. Não criar arquivos para inflar o APK.
Ao entregar: matriz IV-01 a IV-17 com status não iniciado/em andamento/implementado/testado/aprovado ou não aplicável justificado; links de código, imagens, vídeos, testes e artefato. Atualizar GDD, Obsidian, skills, checkpoint, inventário, ledger e painel. Não confundir CI verde e percentuais internos com qualidade comercial. Não afirmar teste físico ou avaliação independente sem realização.
## 5. Portões de lançamento
A. Revisão técnica: ausência de bloqueadores e críticos conhecidos, código/arquitetura revisados, regressões, saves, migração, desempenho e estabilidade medidos.
B. Revisão artística: consistência da linguagem, cenas regionais, personagens/animações, água, arquitetura e ausência de placeholders; revisão humana.
C. Experiência: alfa fechada e beta propostas, jogadores externos de RPG rural, avaliação técnica independente, feedback sem indução, triagem e reteste; tamanho de amostra a calibrar.
D. Android: APK real em paisagem e teste físico em dispositivos alvo, incluindo S23; CI não substitui.
E. Comercial: licenças e procedência conferidas, declarações exigidas pelas plataformas vigentes, comunicação fiel ao gameplay, sem ocultar uso de IA ou manipular avaliações. Lançamento depende de autorização do usuário e evidências dos portões.
Nenhum lançamento, gasto, teste novo, convite externo ou alteração de gameplay foi realizado por esta consolidação. As diretrizes são permanentes até alteração explícita pelo usuário; o estado de execução é sempre lido do checkpoint mais recente.


## Complemento permanente IV-18 | animação ambiental e detalhamento arquitetônico
Clima, vento, chuva, neve, vegetação e efeitos devem responder de forma coerente à simulação e ao ambiente; casas, interiores e objetos interativos precisam de detalhes legíveis por material, partes móveis com estados reais e animações funcionais. Não animar elementos rígidos sem motivo. Estudar Stardew Valley como referência de legibilidade e acabamento, sem copiar assets. Consultar [[ANIMACAO_AMBIENTAL_E_LEGIBILIDADE_ARQUITETONICA]] para inventário, diagnóstico, referências, pipeline e gates. Incorporar IV-18 à matriz de todas as missões aplicáveis, sem substituir IV-01 a IV-17. Sem novo crédito ou mudança na branch ativa.


### Benchmark arquitetônico reforçado pelo usuário | 02/12/2026
Alcançar nível de acabamento e harmonia de construções e interiores das referências de Stardew Valley, com identidade e artes próprias. Aplicar protocolo de piloto completo, materiais legíveis, silhuetas, plantas e revisão em zoom de jogo descrito em [[ANIMACAO_AMBIENTAL_E_LEGIBILIDADE_ARQUITETONICA]]. A régua de aceitação IV-03/04/05/06/18 foi elevada; arte dimensionalmente correta ou integrada não basta. Não copiar assets nem declarar equivalência estética sem revisão humana. Preservar todas as demais diretrizes e o orçamento vigente.
