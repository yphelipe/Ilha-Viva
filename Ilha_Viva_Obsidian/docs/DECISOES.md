# Registro de decisões

> **Leitura vigente: PF-41, 06/12/2026.** **TESTADO_LOCALMENTE_CI_PENDENTE**, fonte `cac4bfb8da1f9d3878f1853468c29ac15a443d64`, Godot 4.6.3, M18-PF41. Estado e provas em [[checkpoints/CP-2026-12-06-PF41]].

## Decisões PF-41

| ID | Decisão | Limite |
| --- | --- | --- |
| PF41.R1 | Usar pegadas canônicas e validar segmentos após simplificação do atlas. Corrigir banco e acesso ao poço. | 59 arestas no corpus; 15 arestas estáticas restantes seguem abertas. |
| PF41.R2/R3 | Apresentar a polilinha efetiva, incluir o corredor de porta e pausar apenas o interlocutor. | NPC Node2D; a sonda física do teste não é resolução de colisão em produção. |
| PF41.R4 | Migrar grafo v4 para v5 preservando serviço pago, progresso e estado válido. | Sem mudança no envelope do save; continuidade no Android exige resolver assinatura. |
| PF41.C1/C2 | Compor alfa das copas sobrepostas e comparar baseline/correção no mesmo viewport. | Sem elevar o herói em produção; resultados estabilizados em três pontos. |
| PF41.P1 | Recuperar somente quatro pisos originais importados, validar bytes RGBA e regenerar saídas com a fonte corrente. | Cache de APK não substitui importação limpa do pipeline nativo. |

CI da fonte publicada em execução: [nativo](https://github.com/yphelipe/Ilha-Viva/actions/runs/47685396738) e [diagnóstico gráfico](https://github.com/yphelipe/Ilha-Viva/actions/runs/47685396666). A conferência de capturas, projeto e APK PF41 ainda está pendente.

Manter abertas as 15 arestas globais com sólidos fora do corpus, PF40.A1 (assinatura e atualização preservando saves), PF39.L1/L2, marcha do cardeal, revisão humana/IV-21 e teste físico no S23. Zero gasto PixelLab; preservar Campo 20, escala, saves, artes aprovadas e a branch original do Claude.

> **Leitura histórica: PF-40, 06/12/2026.** **VALIDADO_TECNICAMENTE_COM_PENDENCIAS**, fonte `c8a4e2fa`, Godot 4.6.3, M18-PF40. Provas e limites em [[checkpoints/CP-2026-12-06-PF40]].

## Decisões PF-40 | 06/12/2026

| ID | Decisão implementada | Limite preservado |
| --- | --- | --- |
| PF40.1 / PF39.V2 | Tratar resíduo numérico com tolerância absoluta de `1e-7` minuto somente ao formatar o HUD. | Não mudar tempo, calendário, frações reais ou save para corrigir apresentação. |
| PF40.2 / PF39.V1 | Selecionar a taxa da cena de prova pelo sinal do botão real e conferir rótulo/relógio. | A captura dirigida continua distinta do playtest livre. |
| PF40.3 | Reconciliar relógio e apresentação dos moradores a partir do modelo carregado, também no início e no novo jogo. | Schema 3 preservado; não inventar frações ausentes nem reaplicar minutos salvos; `snap()` antigo das cinemáticas preservado. |
| PF40.4 | Rejeitar defeitos, amostra vazia, evidência inválida e falha de escrita no QA arquitetônico; restaurar os campos registrados. | Manter o grep externo já existente, limiares e escopo de fachadas; controle sintético não comprova copas reais. |

<!-- PF40_CI_FECHADO -->
**PF40 validada tecnicamente com pendências.** CI nativo [47680466493](https://github.com/yphelipe/Ilha-Viva/actions/runs/47680466493) e diagnóstico [47680466540](https://github.com/yphelipe/Ilha-Viva/actions/runs/47680466540) concluídos para `c8a4e2fa`. Projeto, APK ARM64, hashes, fontes e paisagem `userLandscape` (11) conferidos; 43 logs distribuídos sem erros, 62 capturas reais catalogadas e fachadas com 309 pontos/zero defeitos. Evidências e limites no snapshot PF40 e em `qa/m18/pf40/ci-final/`. O certificado debug difere do PF39: atualização sobre a instalação anterior e preservação de dados no aparelho não foram validadas. Próxima frente: percurso dos moradores e copas sobrepostas; PF39.L1/L2, arte/IV-21, marcha do cardeal e S23 permanecem abertos.

> **Leitura histórica: PF-39, 06/12/2026.** Estado **VALIDADO_TECNICAMENTE_COM_PENDENCIAS**, fonte `5eb1aa10b9c754f100b9fd070be6a03b3e9f4467`, base `23f6ac57`, Godot 4.6.3. Provas e limites em [[checkpoints/CP-2026-12-06-PF39]].

## Decisões PF-39 | 06/12/2026

| ID | Motivo e decisão implementada | Efeito e limite |
|---|---|---|
| PF39.1/2 | O relógio acelerava sem acelerar igualmente os corpos observados. Converter para minutos e integrar subpassos fixos de 1/60 de minuto, preservando frações e varrendo colisões. | Distância, fase e colisões equivalentes nos casos dirigidos de 1×/10×/60×; 47/0 contra 47/22 no negativo. |
| PF39.3 | Alimentação e decisões misturavam unidades e cadência. Consumir pelo tempo efetivo no estado de comer, envelhecendo estados/memória no mesmo relógio. | Cena com ave comprada 30/0; 44,05103 px e mesmo débito C/N nos três ritmos. Reserva C dentro de 1e-7 kg, sem afirmar identidade binária. |
| PF39.4/5 | Rotinas, apresentação e duração das visitas usavam unidades divergentes. Modelo de moradores em ticks de dois minutos com resto; apresentação e visitantes no relógio de jogo; horas de visita convertidas para minutos. | 43/0, incluindo meia-noite e pausa; percurso completo em cena ainda pendente. |
| PF39.L1/L2 | Testes isolados não encerram a simulação coletiva nem seu custo. Manter gates explícitos de paridade global e desempenho com população completa. | Fronteiras de dia, predação observada/LOD, jogo completo em 60× e S23 abertos. |

<!-- PF39_CI_FECHADO -->
CI nativo [47613971682](https://github.com/yphelipe/Ilha-Viva/actions/runs/47613971682) e diagnóstico gráfico [47613971666](https://github.com/yphelipe/Ilha-Viva/actions/runs/47613971666) **aprovados para `5eb1aa10`**. APK ARM64, projeto editável, hashes, manifesto `userLandscape` (11) e capturas finais foram conferidos. Cena temporal **33/0 por largura**, com três imagens em 640×360 e três em 780×360; manejo PF38 **37/0 por largura**. O [APK PF39](https://github.com/yphelipe/Ilha-Viva/releases/tag/godot-m05-5eb1aa10) é a entrega técnica vigente. Evidências, escopos e limites estão no snapshot PF39 e em `qa/m18/pf39/ci-final/`.

**Próxima implementação:** PF39.V1/V2, rótulo do botão na fixture de captura e truncamento visual do relógio na fronteira do minuto; depois, percurso completo dos moradores e oclusão. **PF39.L1** mantém aberta a paridade coletiva nas fronteiras de dia/atividade e predação observada/LOD. **PF39.L2** recebeu uma amostra da cena normal com 11 animais e três moradores: 19,565 ms/quadro em média, durante 120 quadros headless em 60×; população ampliada, renderização e S23 continuam pendentes. Arte humana e IV-21 permanecem **Não verificado**. Zero gasto PixelLab; preservar Campo 20, saves, escala, artes e a branch original do Claude.

> **Leitura histórica: PF-38, 06/12/2026.** Fonte `23f6ac57`, Godot 4.6.3, M18-PF38. Requisitos, testes e limites em [[checkpoints/CP-2026-12-06-PF38]].

## Decisões PF-38 | 06/12/2026

| ID | Motivo e decisão implementada | Efeito e estado |
|---|---|---|
| PF-38.1/2/3/4 | Cocho, abrigo e lacres não formavam um percurso acessível. Reutilizar geometria canônica e cocho existente; conceder acesso específico ao galinheiro, com rotas varridas e nascimento seguro somente para novas entregas. | Alimentação/abrigo dependem da posição; paredes, porta e saves existentes permanecem respeitados. Testes direcionados de modelo e cena registrados. |
| PF-38.5/6 | A virada acrescentava alimentação sem tempo, e a saciedade interrompia refeições. Debitar minutos e estoque e completar o alvo nutricional já existente. | C/N, determinismo e produção prolongada verificados sem alterar preços ou probabilidades de postura/predação. |
| PF-37.V5 | Dinheiro e alertas sobrepunham a informação rural. Medir texto e organizar blocos do HUD verticalmente. | 314/0 no teste local, incluindo fonte, margens e duas larguras; avaliação humana permanece aberta. |

<!-- PF38_CI_FECHADO -->
CI nativo [47610398565](https://github.com/yphelipe/Ilha-Viva/actions/runs/47610398565) **aprovado para `23f6ac57`** em 06/12/2026 às 02h16, horário de Brasília. APK ARM64, projeto editável, hashes e manifesto exportado em `userLandscape` (11) foram conferidos. O manejo renderizado passou com 37/0 e seis capturas em cada largura, 640×360 e 780×360. O fechamento e os limites dos logs estão em [[checkpoints/CP-2026-12-06-PF38]]. O diagnóstico da fonte `a6fc4406` e a primeira falha da comparação temporal permanecem preservados no histórico.

**PF-38.L1 fica aberta:** definir conjuntamente relógio, corpos e animações em 1× versus 10×/60× antes de afirmar equivalência. Herói/câmera dirigidos não provam playtest livre; arte, S23 e demais gates históricos continuam abertos. IV-21 permanece **Não verificado**, sem elevar notas. Nenhuma arte nova ou despesa PixelLab foi autorizada por essas decisões.

## Histórico preservado até PF-37

> **Leitura histórica: PF-37, 05/12/2026.** Estado da execução, evidências e próxima ação em [[checkpoints/CP-2026-12-05-PF37]]. As anotações de estado anteriores abaixo são históricas; não reiniciar o projeto a partir delas.

**Vigência CP-32 | Godot M03 validado em CI.** A autorização de migração imediata substitui instruções anteriores de desenvolver em HTML. Godot é a engine principal; Campo 20 é referência imutável de regressão, não runtime. Consultar [[ROTEIRO_MESTRE_GODOT]] para tarefas, prioridades e gates. Vale do Amieiro, cenário rural fictício dos EUA inspirado nos Apalaches. Não reiniciar o projeto.

> **Vigência 27/11/2026 | CP-2026-11-27-01:** região continental fictícia dos EUA, piloto Apalaches, expansão por ecorregiões; Madagascar/Amazônia são históricos. Mundo autônomo e ciência integrada, protagonista preservado. M48-A parcial: célula de solo experimental implementada; novo HTML ainda não existe. Retomar por [[CHECKPOINT_CONTINUIDADE]] e [[AMBIENTACAO_EUA]]. As notas anteriores conflitantes são histórico.


> **Histórico v0.29 (26/11/2026, superado):** Madagascar substitui a ambientação amazônica e qualquer perfil climático anterior. A ilha oceânica fictícia terá biomas regionais, mapa gigantesco expansível e simulação científica offline. A especificação [[docs/MADAGASCAR_v0.29]] prevaleceu naquela versão. Protagonista aprovado preservado; traje de frio pendente (versões rejeitadas não usar). Nenhum código ou arte alterado nesta revisão.

[[INICIO]] | [[GDD]]

| ID | Decisão | Estado |
|---|---|---|
| D01 | Ilha parcialmente habitada, fazenda e sobrevivência configurável | Aprovada |
| D02 | Pixel art 2D original, sem pacotes externos, anatomia humanizada | Aprovada |
| D03 | Mundo autônomo sem protagonista, IA local adaptativa e memória | Aprovada |
| D04 | História principal com final e pós-jogo persistente | Aprovada |
| D05 | HTML primeiro, validar aqui, Claude Code e Godot somente depois | Aprovada |
| D06 | Criar e testar um personagem por vez, preservar identidade | Aprovada |
| D07 | Protagonista masculino com camisa azul, calça marrom, botas | Aprovada |
| D08 | Nado com roupa e variante só de calça/descalço | Aprovada como requisito |
| D09 | Atualizar Obsidian e GDD em toda entrega | Obrigatória |
| D10 | Nome Ilha Viva; perfil marítimo temperado histórico | Clima substituído por D11 |
| D11 | Ilha fluvial amazônica fictícia, sem neve, com friagem e fluidez Android | Aprovada em 26/11/2026 |

Toda nova decisão precisa de ID, data, motivo, efeito, estado e links para requisito e teste. Nunca substituir silenciosamente arte aprovada.

## v0.6 | Ancoragem de animações e deslocamento
- Ações estacionárias (enxada, machado, foice, regador, repouso, sono, entrada na água de teste) não alteram a posição lógica do personagem durante a reprodução. Os movimentos de tronco e membros devem preservar o apoio dos pés, sem centralizar pela ferramenta ou partículas.
- Andar, correr e nadar permitem deslocamento por comando. Nado usa referência no tronco.
- Pivôs por quadro foram revisados manualmente; originais artísticos preservados. Uma pose inicial da enxada à direita foi espelhada para corrigir orientação.
- Laboratório HTML 03 contém 124 quadros (incluindo poses reutilizadas), com controles táteis, marca de apoio e inspeção quadro a quadro.
- Validação Chromium via carregamento do conteúdo HTML (file:// bloqueado pela política do ambiente): sete ações estacionárias mantiveram x/y sob comando de movimento; quatro ações móveis deslocaram-se; imagens carregadas e zero erros JavaScript.
- Pendente: aprovação visual no Android, refinamento de contato individual dos pés e integração das transições de água e ferramentas no mundo jogável. Não encaminhar ao Claude Code antes da aprovação.

## Checkpoint v0.7 | 26/11/2026
- O usuário decidiu manter o protagonista e as animações do laboratório 03 como estão por enquanto. Aceitação provisória para continuidade do projeto, não certificação final de qualidade.
- Preservar integralmente os sprites, a ancoragem, as quatro direções e as duas variantes de nado já integradas. Nenhuma nova arte ou alteração de código nesta entrega.
- Próximo elemento a criar: ainda não definido; aguardar decisão do usuário, sem iniciar produção por conta própria.
- Pendências técnicas e artísticas continuam registradas em [[QA_SPRITES]], especialmente validação no Android, transições de água e integração com o mundo. Não encaminhar ao Claude Code nem migrar para Godot sem autorização.

## v0.8
Grama é primeiro asset ambiental; comportamento autônomo obrigatório; coeficientes provisórios e sem calibração por espécie.


## Checkpoint 0.9: revisão ambiental
O visual de Campo 01 foi rejeitado. A direção proposta agora é sítio cercado de mata natural, com clareiras e vegetação em camadas. Ver [[DIRECAO_SITIO_MATA]]. Arte conceitual pendente de aprovação; nenhum novo mapa funcional ou teste de regressão executado nesta etapa. A simulação e o protagonista anteriores permanecem preservados.

## Checkpoint v0.10 | 26/11/2026
O usuário aceitou a direção geral do conceito de sítio na mata como referência visual aproximada, não como arte final. Reforçou compatibilidade gráfica com o protagonista e registro contínuo no GDD e Obsidian. A aparência do Campo 01 continua rejeitada. Próximo gate: prova de escala e compatibilidade visual em HTML, com assets autorais modulares. Não alterar o protagonista, reaproveitar apenas a lógica de simulação validada e manter IA/autonomia. Nenhum asset novo, build ou teste de jogo executado neste checkpoint. Ver [[COMPATIBILIDADE_VISUAL]].


## Checkpoint v0.11 | Solo de mata
Nova prancha original e laboratório HTML de trilhas curvas, compactação, serapilheira e cobertura vegetal. 10 testes anteriores e 11 verificações Chromium aprovadas. Direção artística e escala ainda pendentes de aprovação; árvores e vegetação alta não integradas. Ver [[SOLO_MATA]].


## Checkpoint v0.12: perspectiva elevada
Ver [[PERSPECTIVA_TOPDOWN]]. Caminhada top-down experimental integrada ao laboratório de mata 02. Identidade visual preservada como objetivo; validação artística pendente. Não ampliar produção até confirmar escala, ângulo e proporções. Corrida e demais ações ainda precisam de revisão no mesmo ângulo. QA de mata: 11 verificações aprovadas em Chromium.


## Checkpoint v0.13 (26/11/2026)
A referência-mestre do protagonista top-down foi fixada em [[REFERENCIA_MESTRE_PROTAGONISTA]]. Fundo PNG transparente obrigatório. Machado e ambos os nados permanecem pendentes; gerações que mudaram a identidade foram rejeitadas. Nenhuma arte anterior foi substituída.

## 2026-11-26 | v0.14 | Laboratório 04
- Referência-mestre: segunda imagem escolhida pelo usuário (`690668.png`). A primeira define a lista de ações, não a identidade gráfica.
- Requisitos: alternância contralateral das pernas e braços em caminhada/corrida; natação bilateral, com roupa e sem camisa, de calça e descalço; machado com fio orientado ao alvo; fundo PNG transparente.
- Teste frontal de 9 ações: 8 andar, 12 correr, 8 descalço, 12 nado vestido, 12 nado sem camisa, 11 machado, 11 enxada, 8 foice, 8 regador. Machado/enxada têm 11 poses observadas, não 12.
- Prancha opaca experimental: remoção de fundo por GrabCut pode cortar botas e contornos. Quatro folhas individuais transparentes disponíveis para comparação. Nenhuma pose inventada; recorte e redimensionamento apenas. A alternância ainda não é consistente em todos os quadros; nado sem camisa na prancha não permite verificar pés/calça submersos.
- QA Chromium mobile via set_content: 18 combinações ação/versão, avanço/retorno manual, contagem de miniaturas, reprodução automática; sem erros JS. Navegação file:// bloqueada no ambiente, teste Android físico pendente.
- Status: candidato experimental, NÃO substituir sprites ativos. Somente frente; outras direções, validação biomecânica e arte pendentes. Sem envio ao Claude ou migração Godot. Preservar arte anterior.
- [[docs/QA_LAB04|Registro completo]] · `builds/Ilha_Viva_Laboratorio_04.html`

## v0.15 | 26/11/2026 | Regressão de animação
- Usuário rejeitou laboratório 05: recorte, consistência e realismo. Não promover a arte.
- Restaurar laboratório 03 como referência funcional provisória, sem substituir arquivo original. Manter mestre top-down e corrida 690668.png intactos.
- Laboratório 06 experimental reutiliza o renderizador do 03, recorta células RGBA individuais sem remover fundo por cor, usa escala única por folha e apoio fixo nas ferramentas. 112 quadros/referências, 12 ações, 25 combinações ação/direção testadas no Chromium emulado; nenhum erro JS e posição do machado fixa.
- Caminhada e corrida de referência em quatro direções; novos ciclos de frente separados; ferramentas candidatas apenas frente/costas, pois laterais têm direções inconsistentes. Sono/entrada disponíveis no 03.
- Há avisos de pixels opacos perto de divisórias em algumas folhas (src/lab06/report.json); recorte e realismo biomecânico NÃO aprovados. Não substituir sprites ativos, não migrar Godot ou enviar Claude.
- Próximo gate: corrigir individualmente as animações sem alterar identidade, validar alternância e contato, não apenas reprodução técnica.
- [[QA_LAB06]]

## v0.19 | Laboratório 10 | 26/11/2026
- Enxada aprovada em seis poses por direção, mantida sem alteração.
- Machado: edição localizada da cabeça metálica nas poses de impacto lateral e de costas; 6 quadros laterais/de costas e 7 frontais anteriores. Não houve redesenho do protagonista. A orientação frontal e a biomecânica completa ainda exigem validação visual.
- Água líquida: entrada automática sem camisa e descalço, saída restaura camisa e botas; versões manuais mantidas para revisão. Gelo no laboratório bloqueia entrada e natação; não representa espessura ou resistência do gelo.
- Neve é opção em avaliação, não aprovada. Se escolhida, roupa térmica automática por condições ambientais; reutilizar identidade e animações, não redesenhar personagem. Neve e congelamento de rios são fenômenos distintos; a simulação final deverá considerar temperatura persistente e correnteza. Nenhum traje de inverno criado nesta versão.
- QA Chromium via conteúdo HTML: 212 verificações de ação/direção, travessia, gelo e bloqueio de deslocamento; nenhum erro JavaScript observado. Não valida naturalidade do desenho nem execução no Android real.
- Próximo: aprovação visual do laboratório pelo usuário antes de avançar aos assets do ambiente.


## v0.21 | Laboratório 11 | 26/11/2026
- Caminhada mantida byte a byte como referência-mestre. 83 quadros de corrida, enxada, machado e foice ajustados diretamente: aproximação cromática seletiva por direção à caminhada; escala constante por direção; correção de pivôs por medição visual. Corrida lateral: alcance horizontal das pernas reduzido gradualmente em até 12%, sem novas poses.
- Enxada mantém seis poses em quatro direções e a cadência da v10. Machado e foice mantêm poses e cadências anteriores. Nenhum redesenho de rosto/cabelo; diferenças de desenho anatômico ainda podem existir. Não houve validação biomecânica completa.
- Demais animações, arquivos de origem e versões antigas preservados. V10 selecionável no HTML com travessia automática. Neve permanece em avaliação, sem roupa de inverno nova.
- QA: 581 verificações estáticas (incluindo comparação de bytes, contagens, transparência e pivôs) e 289 no Chromium em viewport móvel. Seleção, avanço de quadros, bloqueio de deslocamento nas ferramentas, entrada automática sem camisa, restauração da roupa e bloqueio pelo gelo. Sem erros JS. Aprovação visual e Android físico pendentes.
- Status: candidato, não promover a arte final nem migrar para Godot/Claude Code até aprovação. Ver [[QA_VISUAL_v0.21]].


## v0.23 | Checkpoint e definição ecológica (26/11/2026)
- Protagonista v0.22 considerado terminado de momento pelo usuário; falta variante de roupa automática para o frio.
- Antes da produção de roupas e biodiversidade, escolher região-base. Proposta: Serra Catarinense, alternativas Nagano e Cascades. Neve e geografia não decididas.
- A simulação deve respeitar habitats, clima, dieta e reprodução de cada espécie, com autonomia mundial.
- Ver [[BIODIVERSIDADE_REGIAO_v0.23]]. Nenhuma arte ou código alterado nesta etapa.


## v0.25 | Cenário oficial (26/11/2026)
Ilha fluvial amazônica fictícia aprovada pelo usuário; sem neve, friagem episódica, diversidade regional e simulação causal com desempenho Android. Purus/Juruá são referência técnica proposta; localização exata, mapa e limites populacionais permanecem em estudo. A decisão substitui o perfil marítimo temperado e as opções anteriores. Protagonista v0.22 preservado; roupa leve de frio automática pendente. HTML primeiro; sem migração ou envio ao Claude nesta etapa. Ver [[ILHA_AMAZONICA_v0.25]] para arquitetura, metas, testes e próxima missão. Nenhum código ou arte alterado.


- v0.26: sem neve; vestuário frio por temperatura, limiares experimentais com histerese; sem substituir base aprovada.

## CP-2026-11-27-01 | 27/11/2026
| ID | Decisão | Estado |
|---|---|---|
| D-EUA-01 | Região continental fictícia dos EUA, Apalaches como piloto, outras ecorregiões em expansão; arquivar Madagascar/Amazônia | Aprovada; substitui decisões geográficas anteriores |
| D-EUA-02 | Preservar protagonista; reconstruir cenário e dados ecológicos; auditar algoritmos genéricos | Aprovada |
| D-EUA-03 | Ecossistema autônomo multiescala, da microbiologia à sociedade; causalidade, realismo funcional, IA offline, agência do jogador | Aprovada como objetivo; implementação parcial |
| D-EUA-04 | Atualizar GDD/Obsidian e manter checkpoint mestre mais snapshots históricos a cada missão | Obrigatória |
Referências: [[AMBIENTACAO_EUA]], [[CHECKPOINT_CONTINUIDADE]]. Gate técnico: M48-A; não confundir documentação com entrega jogável.

## Biblioteca de skills | CP-2026-11-27-02
Ler `Ilha_Viva_Obsidian/docs/SKILLS_PROJETO.md` e `.agents/skills/` antes de cada missão. Seis skills iniciais versionadas: pixel art rural, animação biomecânica, pesquisa ecológica, motor científico, IA autônoma e QA/build/continuidade. Atualizar procedimentos com aprendizado comprovado e regressões; criar skills novas quando houver necessidade reutilizável. Não assumir descoberta automática. Preservar pixel art autoral, realismo, escala e protagonista. Nesta revisão, somente documentação/procedimentos; M48-A continua parcial, sem novo HTML, arte ou testes executados.

## Decisão de plataforma | HTML primeiro, Godot posteriormente
Decisão explícita do usuário: manter HTML5/JavaScript como plataforma atual de desenvolvimento, visualização e testes no celular; usar Godot somente em etapa posterior. Cada missão que alterar comportamento jogável deve publicar um HTML autônomo e atualizado para download/teste, com link direto ao arquivo, identificação da versão, escopo e limitações. Laboratório diagnóstico não substitui o campo jogável. Priorizar integração do campo, protagonista original, animações e cenário em pixel art sem abandonar o motor científico. Separar simulação determinística, dados, assets, saves e apresentação; manter contratos de unidades, ticks, schema e cenários de regressão independentes da engine para futura portabilidade. A migração só começa após decisão explícita do usuário e validação do gameplay em HTML. Godot 4 é a direção prevista; GDScript é sugestão técnica provisória, não linguagem decidida nem versão da engine fixada. Não criar projeto Godot ou APK agora. Esta revisão apenas registra a decisão, sem alteração de código/build/teste.


## CP-32 | Retomada vigente
**Vigência CP-32 | Godot M03 validado em CI.** A autorização de migração imediata substitui instruções anteriores de desenvolver em HTML. Godot é a engine principal; Campo 20 é referência imutável de regressão, não runtime. Consultar [[ROTEIRO_MESTRE_GODOT]] para tarefas, prioridades e gates. Vale do Amieiro, cenário rural fictício dos EUA inspirado nos Apalaches. Não reiniciar o projeto.
M03: código 06f76e59cfb76450aa6a3dd5a28c272e3a5486da; Actions 46563471519 e regressão HTML 46563471368 aprovados. 135 PNGs originais, 127 texturas de protagonista, 319 camadas, 7 espécies/67 quadros, 10 animais em movimento, 1870 desenhos sem quadro faltante no smoke, 4 interiores. Água doce: 730 dias, 385 comparações JS/GDScript, erro máximo 7,28e-12. Oito capturas reais Linux/Xvfb, APK debug ARM64 29480369 bytes assinado e ZIP editável. Android físico e avaliação visual ainda pendentes. Release https://github.com/yphelipe/Ilha-Viva/releases/tag/godot-m03-06f76e59 .


## CP-36 | Decisões técnicas M04
1. **Save com payload binário exato** (`var_to_bytes` + base64 + SHA-256) e resumo JSON. O parser JSON do Godot 4.6.3 alterou o último bit de 30% dos doubles num teste com 20 000 valores, o que quebrava a retomada determinística.
2. **Raposa com território além do mapa:** fronteira explícita de importação e exportação, e visitas episódicas. **Recolonização** por dispersores registrada no razão, sem reaparecimento sem massa.
3. **Horta** nas células 36/37/44, fora da estrada; a paridade com o oráculo continua testada nas células originais 28/29/36.
4. **Consumo em tempo real:** o animal só come o que existe na célula onde está. O LOD diário completa a ração de quem foi pouco observado.
5. **Pose parada da raposa em pé;** a pose deitada é só para o sono. A pose enrolada fica excluída por escala.
6. **Ração comprada** para vaca e aves como fronteira explícita, até existir o balanço de pasto do rebanho.

## CP-37 | Decisões técnicas M05
1. **Fase da marcha pela distância percorrida**, não pelo tempo: sem deslizamento por construção; a cadência surge da velocidade.
2. **Rig procedural como conjunto candidato** carregado quando a espécie o possui; sprites aprovados preservados para o cardeal e como fallback.
3. **Fronteiras classificadas:** ecológica (paisagem, migração), manejada (feno/ração comprados) e artificial (proibida e testada com valor zero).
4. **Sem geração externa:** PixelLab (1 geração) e Higgsfield (0,55 crédito) não foram usados; arte original em Pillow.
5. **Save schema 2** com migração do schema 1 (M04 continua sem camada de ecologia).
6. **Luz noturna por PointLight2D** sob CanvasModulate, em vez de sprites de brilho.


## CP-38 | 01/12/2026
Aprovado pelo usuário: protagonista compra lote barato, degradado e parcialmente abandonado na floresta fictícia dos EUA e melhora progressivamente. Aprovada continuidade de planejamento e registro persistente. Propostas ainda ajustáveis (saldo, calendário, preços, upgrades, mapa e sequência): [[ABERTURA_PROPRIEDADE_M06]]. Rejeitada qualidade artística procedural M05; recuperar arte anterior sem perder evolução biomecânica/ecológica; PixelLab ainda não contratada nem autorizada para gastos.


## CP-42 | 01/12/2026
Aprovado: jogo sem final obrigatório, história opcional, continuidade livre e futuras atualizações com novos conteúdos/moradores. Não confundir com mapa literalmente infinito. Quantidade de moradores no lançamento, sítios vizinhos, família, envelhecimento humano e sucessão ainda em aberto. Ver [[SANDBOX_PERMANENTE_EXPANSOES]].


## CP-48 | Divisão de trabalho
Usuário definiu ChatGPT como direção, pesquisa, planejamento, documentação, auditoria e apoio auxiliar; Claude Code responsável por criação de artes PixelLab/MCP, implementação Godot, integração e builds/testes. Evitar código paralelo descartável e gastos por este ambiente. M07 é planejamento futuro, não substitui missão M06 CP-44.


## CP-49 | Escala e biodiversidade
Usuário aprovou mapa gigante e muitos animais, permitindo espécies de outras regiões se compatíveis. Apalaches são ponto de partida do continente fictício, não fronteira do jogo. Tamanho físico e elenco final pendentes; novas artes não autorizadas nesta revisão.


## CP-50 | Manejo não letal
Usuário definiu afastamento de animais e proteção da propriedade em vez de combate; moradores poderão ensinar dicas. Elenco, família e quantidade inicial permanecem abertos. Ver [[CONVIVENCIA_FAUNA_SEM_COMBATE]].

## PF-36 | Decisões de implementação, 05/12/2026

- Continuidade na branch `claude/chatgpt-m18-continuidade` durante a indisponibilidade do Claude, com código incremental, testes e documentação sincronizados; nenhuma reinicialização ou merge em main.
- Reserva de compras é calculada sobre inventário, trânsito e caixa. Coleta/colheita posteriores continuam possíveis; retirada parcial conserva o restante em vez de descartá-lo.
- `due_day` representa o dia que começa na virada. Datas legadas são preservadas; a fixture de pecuária observa 20 dias completos após a chegada real.
- Consulta de compra e cotação de encomenda compartilham as regras da transação. Mudança de preço ou de pedido durante menu aberto exige conferir a informação atual antes do novo toque.
- Preços, envelhecimento da caixa, schema e arte foram preservados. Não promover aprovação IV-21 a partir de testes automáticos.
- Dummy explícito permanece nos renders de CI sem dispositivo. O encerramento espera a liberação dos playbacks próprios e falha em caso de timeout, preservando streams compartilhados e o caminho normal de áudio. Integrado e diagnóstico estrito confirmados em `93baa61f`; manter guardas e provas PF-36.11/12 do snapshot.

Contexto, causas e provas: [[checkpoints/CP-2026-12-05-PF36]].

## PF-37 | Decisões de implementação, 05/12/2026

- A autoridade do modal fica no Vale. Menu controla visibilidade/animação; HUD, toque e movimento seguem a mesma condição, inclusive até o fim do fechamento e após cancelar uma obra.
- Sono marca estado antes de aguardar a animação. Novas ações durante esse intervalo são recusadas; uma conclusão corresponde a uma noite.
- A atualização diária dos moradores recebe o estado raiz. A passagem da noite não cria outro subestado de moradores.
- A saída de madeira por encomenda recebe contadores específicos de C/N e entra na identidade da madeira. Não reduzir o histórico de coleta nem relaxar validação de saves.
- Produção agrícola é registrada por item. Saves antigos usam evidência específica disponível, sem inventar histórico e sem alterar encomendas abertas.
- A vaca usa o frame PixelLab existente de 51 px; a interface não amplia sua resolução nativa. Não houve nova arte ou consumo de créditos.
- A legenda da porta acompanha o estado físico e anuncia a próxima ação. O gate de captura exige os rótulos de porta fechada e aberta.
- As provas separam modelo, cena dirigida, renderização e aparelho físico. A rota da galinha até o alimento permanece por verificar.

Fontes e resultados: [[checkpoints/CP-2026-12-05-PF37]].
