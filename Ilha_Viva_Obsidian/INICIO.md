---
tags: [ilha-viva, indice]
versao: "CP-2026-12-06-PF41"
---

## Retomada vigente | PF-41, 06/12/2026

Começar por [[docs/checkpoints/CP-2026-12-06-PF41]] e [[docs/CHECKPOINT_CONTINUIDADE]]. **TESTADO_LOCALMENTE_CI_PENDENTE**, Godot 4.6.3, branch `claude/chatgpt-m18-continuidade`, fonte `cac4bfb8da1f9d3878f1853468c29ac15a443d64`, base `7f68745f`.

- [QA PF41](../qa/m18/pf41/README.md): moradores, copas, recuperação dos pisos e regressões, com positivos e negativos.
- [[docs/ROADMAP]]: fechar CI e capturas; continuar pelas pendências geométricas globais e demais gates cumulativos.
- [[docs/checkpoints/CP-2026-12-06-PF40]]: fechamento anterior e limite de assinatura Android.

CI da fonte publicada em execução: [nativo](https://github.com/yphelipe/Ilha-Viva/actions/runs/47685396738) e [diagnóstico gráfico](https://github.com/yphelipe/Ilha-Viva/actions/runs/47685396666). A conferência de capturas, projeto e APK PF41 ainda está pendente.

Manter abertas as 15 arestas globais com sólidos fora do corpus, PF40.A1 (assinatura e atualização preservando saves), PF39.L1/L2, marcha do cardeal, revisão humana/IV-21 e teste físico no S23. Zero gasto PixelLab; preservar Campo 20, escala, saves, artes aprovadas e a branch original do Claude.

## Retomada histórica | PF-40, 06/12/2026

Começar por [[docs/checkpoints/CP-2026-12-06-PF40]] e [[docs/CHECKPOINT_CONTINUIDADE]]. **VALIDADO_TECNICAMENTE_COM_PENDENCIAS**, Godot 4.6.3, M18-PF40, branch `claude/chatgpt-m18-continuidade`, fonte publicada `c8a4e2fa`, base de fechamento `e02a72f8`.

- [QA PF40](../qa/m18/pf40/README.md): relógio/rótulos, carga dos moradores e contrato de oclusão, com baselines e negativos.
- [[docs/ROADMAP]]: percurso completo, copas, paridade e desempenho; CI PF40 fechado.
- [[docs/checkpoints/CP-2026-12-06-PF39]]: APK e evidências históricos preservados.

<!-- PF40_CI_FECHADO -->
**PF40 validada tecnicamente com pendências.** CI nativo [47680466493](https://github.com/yphelipe/Ilha-Viva/actions/runs/47680466493) e diagnóstico [47680466540](https://github.com/yphelipe/Ilha-Viva/actions/runs/47680466540) concluídos para `c8a4e2fa`. Projeto, APK ARM64, hashes, fontes e paisagem `userLandscape` (11) conferidos; 43 logs distribuídos sem erros, 62 capturas reais catalogadas e fachadas com 309 pontos/zero defeitos. Evidências e limites no snapshot PF40 e em `qa/m18/pf40/ci-final/`. O certificado debug difere do PF39: atualização sobre a instalação anterior e preservação de dados no aparelho não foram validadas. Próxima frente: percurso dos moradores e copas sobrepostas; PF39.L1/L2, arte/IV-21, marcha do cardeal e S23 permanecem abertos.

## Retomada histórica PF-39, 06/12/2026

Começar por [[docs/checkpoints/CP-2026-12-06-PF39]] e [[docs/CHECKPOINT_CONTINUIDADE]]. **VALIDADO_TECNICAMENTE_COM_PENDENCIAS**, Godot 4.6.3, branch `claude/chatgpt-m18-continuidade`, M18-PF39. Fonte `5eb1aa10b9c754f100b9fd070be6a03b3e9f4467`, base publicada `23f6ac57`. Animais, moradores e visitantes compartilham a conversão de tempo; movimento, passada e consumo acompanham os minutos de jogo nos casos testados.

Matriz animal 47/0 contra 47/22 no negativo, NPC/visitante 43/0, cena 30/0 e preparação do primeiro dia 23/0. Manejo PF38, modal e sono foram reexecutados nesta revisão com 31/0, 90/0 e 5/0. Smoke passou; marcha passou no stdout local e agora tem log independente preservado pelo CI. O snapshot distingue modelos, cena dirigida, reserva C dentro da tolerância e limites dos saves.

<!-- PF39_CI_FECHADO -->
CI nativo [47613971682](https://github.com/yphelipe/Ilha-Viva/actions/runs/47613971682) e diagnóstico gráfico [47613971666](https://github.com/yphelipe/Ilha-Viva/actions/runs/47613971666) **aprovados para `5eb1aa10`**. APK ARM64, projeto editável, hashes, manifesto `userLandscape` (11) e capturas finais foram conferidos. Cena temporal **33/0 por largura**, com três imagens em 640×360 e três em 780×360; manejo PF38 **37/0 por largura**. O [APK PF39](https://github.com/yphelipe/Ilha-Viva/releases/tag/godot-m05-5eb1aa10) é a entrega técnica vigente. Evidências, escopos e limites estão no snapshot PF39 e em `qa/m18/pf39/ci-final/`.

**Próxima implementação:** PF39.V1/V2, rótulo do botão na fixture de captura e truncamento visual do relógio na fronteira do minuto; depois, percurso completo dos moradores e oclusão. **PF39.L1** mantém aberta a paridade coletiva nas fronteiras de dia/atividade e predação observada/LOD. **PF39.L2** recebeu uma amostra da cena normal com 11 animais e três moradores: 19,565 ms/quadro em média, durante 120 quadros headless em 60×; população ampliada, renderização e S23 continuam pendentes. Arte humana e IV-21 permanecem **Não verificado**. Zero gasto PixelLab; preservar Campo 20, saves, escala, artes e a branch original do Claude.

## Retomada histórica PF-38, 06/12/2026

Começar por [[docs/checkpoints/CP-2026-12-06-PF38]] e [[docs/CHECKPOINT_CONTINUIDADE]]. Fonte publicada `23f6ac57ce21e0bf226f593da559d982e5050186`, branch `claude/chatgpt-m18-continuidade`, Godot 4.6.3 e marco M18-PF38. A ave entregue busca o cocho externo e o abrigo por rotas, respeita a porta e mantém posição no save. O avanço fora da câmera usa minutos efetivos; a virada não acrescenta refeições sem tempo. O HUD acomoda dinheiro e alertas sem sobreposição com a informação rural.

<!-- PF38_CI_FECHADO -->
CI nativo [47610398565](https://github.com/yphelipe/Ilha-Viva/actions/runs/47610398565) **aprovado para `23f6ac57`** em 06/12/2026 às 02h16, horário de Brasília. APK ARM64, projeto editável, hashes e manifesto exportado em `userLandscape` (11) foram conferidos. O manejo renderizado passou com 37/0 e seis capturas em cada largura, 640×360 e 780×360. O fechamento e os limites dos logs estão em [[checkpoints/CP-2026-12-06-PF38]]. O diagnóstico da fonte `a6fc4406` e a primeira falha da comparação temporal permanecem preservados no histórico.

Retomar pela prioridade **PF-38.L1**, contrato 1× versus 10×/60×. Os testes locais de manejo, rota, HUD e ciclo prolongado têm provas positivas e negativas no snapshot. Herói/câmera dirigidos e capturas Linux não equivalem a playtest livre, aprovação artística ou teste no S23. IV-21 permanece **Não verificado**, com pendências históricas preservadas e zero gasto PixelLab. Não reiniciar o projeto nem substituir o trabalho do Claude ou Campo 20.

## Retomada histórica PF-37, 05/12/2026

Começar por [[docs/checkpoints/CP-2026-12-05-PF37]] e [[docs/CHECKPOINT_CONTINUIDADE]]. Fonte de código `3ff8d3c`, branch `claude/chatgpt-m18-continuidade`; Godot 4.6.3 e marco M18-PF37. Controles modais, ícone bovino, descanso, moradores e saves da venda de madeira corrigidos, com testes positivos e negativos. A legenda da porta foi corrigida depois da inspeção da primeira tentativa. O snapshot concentra CI, APK, projeto, capturas, hashes e limites.

A cena dirigida comprovou recursos reais, entrada no galinheiro, ração e recarga. Integrado e diagnóstico concluíram com sucesso; APK ARM64 em paisagem e ZIP editável foram baixados e conferidos por hash. O percurso espontâneo da galinha até o abrigo e o alimento é a prioridade seguinte, junto da sobreposição preexistente PF-37.V5 entre sede e cocho no HUD. S23, arte humana e pendências históricas continuam abertas. Zero gasto PixelLab e nenhuma reinicialização do projeto.

## Retomada histórica PF-36, 05/12/2026

Começar por [[docs/checkpoints/CP-2026-12-05-PF36]] e [[docs/CHECKPOINT_CONTINUIDADE]]. Branch ativa `claude/chatgpt-m18-continuidade`, fonte tecnicamente validada `93baa61f`. Integrado `47589050259` e diagnóstico estrito `47589050280` passaram; pedidos 98/0, UI 42/0, áudio 9/0 e fluxo sem erros de limpeza. APK/projeto e hashes conferidos; dez capturas finais confirmam V1/V2. O snapshot preserva a falha intermediária `54f16db` e identifica os artefatos atuais. Próximo: V3/V4 e primeiro dia completo, mantendo S23 e aprovação humana pendentes.

Godot 4.6.3 é a engine principal e Campo 20 continua o oráculo. Madagascar e as decisões de plataforma superadas abaixo são registros históricos. Não reiniciar o projeto. S23 e revisão humana continuam pendentes; nenhum crédito PixelLab foi consumido na PF-36.

## Índice e registros históricos

> **Vigência 27/11/2026 | CP-2026-11-27-01:** região continental fictícia dos EUA, piloto Apalaches, expansão por ecorregiões; Madagascar/Amazônia são históricos. Mundo autônomo e ciência integrada, protagonista preservado. M48-A parcial: célula de solo experimental implementada; novo HTML ainda não existe. Retomar por [[CHECKPOINT_CONTINUIDADE]] e [[AMBIENTACAO_EUA]]. As notas anteriores conflitantes são histórico.




> **Histórico v0.29 (26/11/2026, superado):** Madagascar substitui a ambientação amazônica e qualquer perfil climático anterior. A ilha oceânica fictícia terá biomas regionais, mapa gigantesco expansível e simulação científica offline. A especificação [[docs/MADAGASCAR_v0.29]] prevaleceu naquela versão. Protagonista aprovado preservado; traje de frio pendente (versões rejeitadas não usar). Nenhum código ou arte alterado nesta revisão.

# Ilha Viva | Central do projeto
YNOVIQ Studios • 26/11/2026

**Fase atual:** Godot M03 validado. [[docs/ROTEIRO_MESTRE_GODOT]] é o roteiro vigente. Retomar por [[docs/CHECKPOINT_CONTINUIDADE]] e [[docs/CAMPO_20_RELATORIO]].

## Navegação
- [[docs/SKILLS_PROJETO]] • biblioteca de procedimentos reutilizáveis
- [[docs/CHECKPOINT_CONTINUIDADE]] • retomada obrigatória
- [[docs/checkpoints/CP-2026-11-27-01]] • snapshot imutável inicial
- [[docs/AMBIENTACAO_EUA]] • ambientação e ciência vigentes
- [[GDD]] • especificação principal
- [[ARTE]] • direção artística
- [[PROTAGONISTA]] • catálogo de sprites com imagens
- [[QA_SPRITES]] • evidências e pendências
- [[DIARIO]] • histórico de entregas
- [[DECISOES]] • regras aprovadas
- [[ROADMAP]] • fases e gates
- [[MUNDO_AUTONOMO]] • simulação sem jogador
- [[IA_ADAPTATIVA]] • inteligência local
- [[SIMULACAO]] • ecologia e agricultura
- [[NARRATIVA]] • história e pós-jogo
- [[ARQUITETURA_QA]] • engenharia e testes
- [[MIGRACAO]] • transição HTML para Godot
- [[FONTES]] • pesquisa
- [[CLAUDE]] • instruções futuras (envio bloqueado)

## Builds
- [Campo Continental 20](../runtime/campo-continental/Ilha_Viva_Campo_Continental_20.html) (offline)
- [Campo Continental 19](../runtime/campo-continental/Ilha_Viva_Campo_Continental_19.html) (offline, interiores contínuos)
- [Campo Continental 15](../runtime/campo-continental/Ilha_Viva_Campo_Continental_15.html) (jogável offline)
- [Laboratório 03](builds/Laboratorio_03.html) (base atual preservada)
- [Laboratório 02](builds/Laboratorio_02.html) (histórico)
- [Laboratório 01](builds/Laboratorio_01.html) (histórico)
- [Protótipo 01](builds/Prototype_01.html) (histórico)

Abra os HTMLs no navegador, não no editor Markdown. O manifesto JSON contém dimensões, hashes e situação de cada asset. A pasta archive é histórica, não deve ser importada no jogo.

## Atualização v0.6
Laboratório atual: [Laboratório 03](builds/Laboratorio_03.html). Consulte [[docs/QA_SPRITES]] e [[docs/DIARIO]].

## Checkpoint v0.7 | 26/11/2026
- O usuário decidiu manter o protagonista e as animações do laboratório 03 como estão por enquanto. Aceitação provisória para continuidade do projeto, não certificação final de qualidade.
- Preservar integralmente os sprites, a ancoragem, as quatro direções e as duas variantes de nado já integradas. Nenhuma nova arte ou alteração de código nesta entrega.
- Próximo elemento a criar: ainda não definido; aguardar decisão do usuário, sem iniciar produção por conta própria.
- Pendências técnicas e artísticas continuam registradas em [[QA_SPRITES]], especialmente validação no Android, transições de água e integração com o mundo. Não encaminhar ao Claude Code nem migrar para Godot sem autorização.

## Checkpoint v0.8
[[GRAMA_VIVA]] | [[builds/Ilha_Viva_Campo_01.html|Campo experimental 01]]. Próximo gate: validar terreno.


## Checkpoint 0.9: revisão ambiental
O visual de Campo 01 foi rejeitado. A direção proposta agora é sítio cercado de mata natural, com clareiras e vegetação em camadas. Ver [[DIRECAO_SITIO_MATA]]. Arte conceitual pendente de aprovação; nenhum novo mapa funcional ou teste de regressão executado nesta etapa. A simulação e o protagonista anteriores permanecem preservados.

## Checkpoint v0.10 | 26/11/2026
O usuário aceitou a direção geral do conceito de sítio na mata como referência visual aproximada, não como arte final. Reforçou compatibilidade gráfica com o protagonista e registro contínuo no GDD e Obsidian. A aparência do Campo 01 continua rejeitada. Próximo gate: prova de escala e compatibilidade visual em HTML, com assets autorais modulares. Não alterar o protagonista, reaproveitar apenas a lógica de simulação validada e manter IA/autonomia. Nenhum asset novo, build ou teste de jogo executado neste checkpoint. Ver [[COMPATIBILIDADE_VISUAL]].


## Checkpoint v0.11 | Solo de mata
Nova prancha original e laboratório HTML de trilhas curvas, compactação, serapilheira e cobertura vegetal. 10 testes anteriores e 11 verificações Chromium aprovadas. Direção artística e escala ainda pendentes de aprovação; árvores e vegetação alta não integradas. Ver [[SOLO_MATA]].


## v0.12
[[docs/PERSPECTIVA_TOPDOWN]] · Correção experimental de caminhada, aguardando aprovação.


- [[REFERENCIA_MESTRE_PROTAGONISTA]] — checkpoint v0.13

## 2026-11-26 | v0.14 | Laboratório 04
- Referência-mestre: segunda imagem escolhida pelo usuário (`690668.png`). A primeira define a lista de ações, não a identidade gráfica.
- Requisitos: alternância contralateral das pernas e braços em caminhada/corrida; natação bilateral, com roupa e sem camisa, de calça e descalço; machado com fio orientado ao alvo; fundo PNG transparente.
- Teste frontal de 9 ações: 8 andar, 12 correr, 8 descalço, 12 nado vestido, 12 nado sem camisa, 11 machado, 11 enxada, 8 foice, 8 regador. Machado/enxada têm 11 poses observadas, não 12.
- Prancha opaca experimental: remoção de fundo por GrabCut pode cortar botas e contornos. Quatro folhas individuais transparentes disponíveis para comparação. Nenhuma pose inventada; recorte e redimensionamento apenas. A alternância ainda não é consistente em todos os quadros; nado sem camisa na prancha não permite verificar pés/calça submersos.
- QA Chromium mobile via set_content: 18 combinações ação/versão, avanço/retorno manual, contagem de miniaturas, reprodução automática; sem erros JS. Navegação file:// bloqueada no ambiente, teste Android físico pendente.
- Status: candidato experimental, NÃO substituir sprites ativos. Somente frente; outras direções, validação biomecânica e arte pendentes. Sem envio ao Claude ou migração Godot. Preservar arte anterior.
- [[docs/QA_LAB04|Registro completo]] · `builds/Ilha_Viva_Laboratorio_04.html`

- [[QA_LAB06|v0.15: restauração e regressão]]


## Checkpoint v0.16
[[CHECKPOINT_v0.16]]: laboratório 07 com base no HTML 02, variantes de arte separadas, apoio fixo durante ferramentas, QA técnico aprovado e validação artística pendente.

## Checkpoint v0.17 | Laboratório 08 (26/11/2026)

Base: HTML 07 enviado pelo usuário. Preservados os atlas Original 02 e Top-down 07 e todas as imagens anteriores. Novas versões candidatas na variante Top-down 08.

- Enxada (capinar), machado e foice: seis poses laterais originais geradas para esta revisão (direita e esquerda espelhada), pivô de apoio e cadência variável. Frente/costas conservam três poses do 07, com ajuste de cadência. A orientação do fio, consistência visual e realismo ainda dependem de aprovação. O machado novo representa golpe descendente, não valida corte de tronco em pé.
- Dormir na mata: pano anterior preservado. Dormir na cama: duas poses de repouso com remoção manual do pano e cama como camada independente, provisória; não há animação completa de deitar na cama.
- Entrada/saída com roupa: cinco poses (inclui pose seca). Sem camisa, calça e descalço: seis poses novas. Saídas usam sequência inversa, provisória; transições param no último quadro e podem ser repetidas. Margem do rio ilustrativa no visor, não sistema físico de água.
- Não foram alteradas as animações de locomoção e natação já existentes. Não foi enviado ao Claude Code nem migrado para Godot.
- QA Chromium: 163 verificações aprovadas de seleção, direção, bloqueio de deslocamento, movimento e conclusão/reinício das transições; sem erros de JavaScript observados. Abertura file:// bloqueada pelo ambiente; teste executado carregando HTML diretamente no navegador em viewport mobile. Android real e avaliação artística pendentes.
- Fonte nova PNG com alfa real, 24 recortes sem divisões cruzando pixels de alfa >128. Recortes e relatório versionados.

[[QA_LAB08]]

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


## v0.24 | Proposta amazônica (26/11/2026)
- Usuário propôs ambientação na floresta amazônica, destacando biodiversidade e dispensando neve; região específica ainda em avaliação.
- Candidata recomendada: território fluvial fictício inspirado no sudoeste amazônico, bacia do Purus, com referências complementares do Juruá.
- Clima tropical, chuva, vazante/cheia, estiagem e episódios de friagem. Sem neve ou congelamento sazonal dos rios nesta proposta.
- Vestuário automático: preservar roupa-base; variante de frio leve, condicionada à temperatura; natação sem camisa e descalço apenas em água e condições adequadas, com restauração do vestuário ao sair.
- Mundo autônomo, agrofloresta, fauna regional e ecologia interligada. Espécies precisam de confirmação local e ficha científica antes de produção.
- Proposta, não implementação: nenhum sprite, código ou teste de jogo alterado. Ver [[BIOMA_AMAZONICO_v0.24]].


## v0.25 | Cenário oficial (26/11/2026)
Ilha fluvial amazônica fictícia aprovada pelo usuário; sem neve, friagem episódica, diversidade regional e simulação causal com desempenho Android. Purus/Juruá são referência técnica proposta; localização exata, mapa e limites populacionais permanecem em estudo. A decisão substitui o perfil marítimo temperado e as opções anteriores. Protagonista v0.22 preservado; roupa leve de frio automática pendente. HTML primeiro; sem migração ou envio ao Claude nesta etapa. Ver [[ILHA_AMAZONICA_v0.25]] para arquitetura, metas, testes e próxima missão. Nenhum código ou arte alterado.


## Atualização v0.26
[[docs/VESTUARIO_FRIAGEM_v0.26]] • Laboratório 13 e relatório QA.


## Marco atual v0.41
Madagascar oficial desde v0.29. [[docs/COMPORTAMENTO_v0.41]]; laboratório 12 em prototypes/ecology_12.


## v0.43 | Campo integrado
Protótipo de exploração integrado ao núcleo v0.42. Ver [[CAMPO_INTEGRADO_v0.43]] para implementação, QA e limites. Madagascar permanece oficial; sprites aprovados preservados.

## Prova técnica inicial do motor continental | 27/11/2026
M48-A parcial, sem alteração do Campo 05. `scientific/us/soil_cell.mjs` implementa uma célula diária isolada com água, neve, degelo, infiltração, escoamento, drenagem, evaporação, estoques de C/N vegetal, detritos, biomassa microbiana e N mineral, decomposição, respiração e crescimento limitado por água/luz/temperatura/N. Coeficientes ilustrativos não calibrados; transpiração explícita, fósforo, pH, grupos microbianos distintos, transporte espacial, terreno visual, fauna, IA, save e interface ainda pendentes. Teste `scientific/us/soil_cell.test.mjs`: 1.095 dias sintéticos, 4.387 verificações de conservação de água/C/N, determinismo, neve/degelo, seca e ausência de luz; aprovadas na execução das mesmas funções em JavaScript nesta sessão. Não foi executado Node CLI, CI, suite antiga, HTML ou Android. Commits c1385aa3bab322dd150939bd12b1e5ecc7bc668e (módulo) e 6422b75fd54700e750ae2249322936140041cb40 (teste). Não declarar a simulação completa ou validada cientificamente. O build v0.47 permanece histórico, não entregar como cenário EUA.

## Biblioteca de skills | CP-2026-11-27-02
Ler `Ilha_Viva_Obsidian/docs/SKILLS_PROJETO.md` e `.agents/skills/` antes de cada missão. Seis skills iniciais versionadas: pixel art rural, animação biomecânica, pesquisa ecológica, motor científico, IA autônoma e QA/build/continuidade. Atualizar procedimentos com aprendizado comprovado e regressões; criar skills novas quando houver necessidade reutilizável. Não assumir descoberta automática. Preservar pixel art autoral, realismo, escala e protagonista. Nesta revisão, somente documentação/procedimentos; M48-A continua parcial, sem novo HTML, arte ou testes executados.

## M48-A | Laboratório Continental 01 | CP-2026-11-27-03
Prova espacial em `scientific/us/world.mjs` e HTML autônomo `play/Ilha_Viva_Laboratorio_Continental_01.html` (11.310 bytes, blob Git 170de602406d7b03bcb6578bc974c5f792c7f062). Malha visual de 32×24 células (768) de 10 m de lado, relevo sintético, clima diário determinístico, neve, degelo, infiltração e roteamento de água superficial para vizinhos mais baixos; exportação na fronteira e drenagem profunda explicitadas. Fluxos de C/N e água do módulo de solo anterior preservados; nitrogênio lixiviado sai do domínio, não é transportado entre células nesta versão. Mapas diagnósticos de paisagem, relevo, umidade, N e biomassa microbiana; seleção tátil de célula, avanço diário/semanal/anual, simulação automática, tempestade, nevasca e reset. Sem protagonista e sem arte final: o atlas `assets/runtime/ART.json` (1.737.726 bytes, blob a3dac070adb3400e373232affcd6bbed1a84b1f3) foi localizado, mas o conector retornou conteúdo vazio; clone local falhou por DNS. Não substituímos nem alteramos o protagonista. Campo 05 e VERSION 0.47 históricos preservados. O novo laboratório é independente, não uma build jogável completa.
Fontes consultadas: EPA ecorregiões Blue Ridge/Ridge and Valley https://nepis.epa.gov/Exe/ZyPURL.cgi?Dockey=91024W05.TXT ; NOAA normais https://www.ncei.noaa.gov/access/us-climate-normals/index.html ; tabela secundária Asheville Regional Airport https://climate-charts.com/usa-stations/nc/usw00003812.html (rótulos 1991–2020 e 2006–2020 conflitantes; valores mensais arredondados apenas ilustrativos; validar dados primários antes de calibrar); USGS grupos hidrológicos https://pubs.usgs.gov/ds/480/HydrologicSoilGroup.htm . Precipitação aleatória diária sintética, temperatura aproximada com gradiente altitudinal, iluminação sazonal heurística. Não é clima observado nem modelo geológico calibrado.
QA: 1.095 dias × 192 células = 210.240 células-dia; 4.423 verificações aprovadas (balanços água/C/N, finitude/não negatividade, ordem reversa de estados, escoamento, neve, degelo, seca e serialização). 15 verificações do HTML recuperado com DOM/canvas simulados; não Chromium, Android, Node CLI nem regressão histórica. Evidência `qa/continental_01.json`. Commits 4c635eee (motor), 3142c0b8 (teste), bd0539ee (HTML), c47e9f98 (QA). Teste reproduzível: `node scientific/us/world.test.mjs`. A interface não implementa save; apenas teste de serialização de estado do motor. Valores agregados de estoque são somas por célula; multiplicar pela área para total físico, e converter mm×m² em m³ dividindo por 1000. Próximo: obter o atlas original integralmente e executar build/QA real, integrar protagonista e arte de terreno orgânica autoral; melhorar hidrologia espacial e validar clima primário, depois M48-B microbiologia e flora. Não declarar M48-A completa.

## CP-2026-11-27-04 | Entrega ao Codex e economia de sessão
Missão vigente: [[MISSAO_CODEX_M48A]], arquivo `Ilha_Viva_Obsidian/docs/MISSAO_CODEX_M48A.md`. Nova skill `.agents/skills/economia-de-sessao/SKILL.md`: leitura seletiva, trabalho agrupado, testes direcionados e regressão no marco integrado, automação, recuperação de bloqueios e atualização por evidências. Sete skills no total. Base técnica permanece CP-03; nesta revisão apenas procedimentos e documentação, sem novo build, código de jogo, arte ou testes. Próxima ação: executar a missão no checkout do Codex, recuperar atlas original e integrar campo continental em HTML. Não afirmar que Codex executou ou que economia foi medida.

## Laboratório 02
[HTML no GitHub](https://github.com/yphelipe/Ilha-Viva/blob/main/play/Ilha_Viva_Laboratorio_Continental_02.html) | [[CHECKPOINT_CONTINUIDADE]] (CP-06). Não é o novo campo completo.

## CP-2026-11-27-07
Laboratório Continental 03 e `scientific/us/food_world.mjs` publicados: fome, consumo de biomassa conservativo, competição proporcional, respiração, retorno de nutrientes, morte por déficit e colheita com exportação C/N. 11.021 verificações do motor e 8 da UI simulada; cinco anos virtuais. Perda líquida C/N continua; coeficientes sintéticos. Sem novo campo com protagonista ou arte definitiva. Ver [[CHECKPOINT_CONTINUIDADE]] e `qa/continental_03.json` para evidências, limitações e próximos passos.

## CP-2026-11-27-08 | Fertilidade experimental
Laboratório 04 e módulo fertility.mjs publicados. Deposição atmosférica inspirada em Coweeta (6,7 kg N/ha/ano) e estoque orgânico protegido com taxas sintéticas. Dois cenários de 5 anos, 14.674 verificações do motor e 7 da UI simulada. C/N finais maiores na combinação experimental, mas perdas persistem e C colhido menor. Não é calibração de campo nem prova isolada de eficácia. Ver [[CHECKPOINT_CONTINUIDADE]] e qa/continental_04.json. Protagonista e arte final ainda pendentes; preservar históricos. Próximo: teste fatorial, fontes e sumidouros específicos, microbiologia.

## CP-2026-11-27-09 | Simbiose e experimento fatorial
Módulo microbiology.mjs e Laboratório Continental 05 publicados. Nove cenários de 3 anos, 29.708 verificações do motor e 7 de UI simulada. Separados fatores de deposição, dinâmica do estoque protegido e repartição inicial; teste adicional de fixação simbiótica limitada por hospedeiro agregado, C, N, luz, água e temperatura. Fixação total pequena (0,016396 kg N, custo 0,131166 kg C), apenas no primeiro ano. Não representa microbiologia completa nem calibração. Próximo: gramíneas/leguminosas em pools separados, nodulação e fungos/micorrizas/P; campo integrado quando atlas acessível. Ver [[CHECKPOINT_CONTINUIDADE]] e qa/continental_05.json.

## CP-2026-11-27-10 | Flora funcional
Laboratório Continental 06 e flora.mjs publicados. Gramíneas/leguminosas possuem C/N próprios, competição, nodulação funcional e crescimento com fixação de N/custo C. 17.683 verificações do motor e 7 da interface simulada; 4 cenários de 3 anos. Mistura fixou 6,184 kg N continuamente nos três anos; sem hospedeiro, zero. Parâmetros sintéticos e agentes abstratos. Atlas original inacessível pelo conector, preservado. Campo jogável e arte final ainda pendentes. Ver [[CHECKPOINT_CONTINUIDADE]] e qa/continental_06.json. HTML primeiro, Godot posterior.

## CP-2026-11-28-11
Branch missao/campo-continental: Campo 02 preservado e código Campo 03 com rega conservativa, corrida tátil e proteção durante animações. 29 verificações de modelo aprovadas (runtime JS); build/Chromium pendentes por bloqueio de acesso ao atlas/HTML grande. Pipeline CI criado, sem execução confirmada. Consultar [[CHECKPOINT_CONTINUIDADE]]. Não afirmar que Campo 03 foi empacotado; continuar na branch ativa e validar antes de merge.

CP-11 confirmado: Campo 03 compilado e entregue como HTML/artefato CI; run 46151967224, SHA-256 77fc75da07e8cb05c8a0a282b54184d9b1f60ccd85cfcd2cfce49ccd4dd9752a. 20 testes Chromium e testes Node/atlas aprovados. Sem teste Android físico. Ver checkpoint mestre para evidências e limites.

## CP-2026-11-28-12
Campo 04: coleta de água conservativa, cobertura orgânica, colheita condicionada a 14 dias/biomassa, analógico tátil, zoom, destaque e progresso do canteiro. 64 verificações de modelo; QA real/artefato pendentes de confirmação CI. Preserva artes e Campo 03. Ver checkpoint mestre.

CP-12 confirmado: Campo 04 compilado e entregue; CI 46154034962, 26 testes Chromium, 64 verificações agrícolas e 17.683 de flora. Ver checkpoint mestre; Android físico pendente.

## CP-2026-11-28-13
Prévia gráfica local Campo 05: 21 recortes de captura Gemini; alternância entre arte original e candidata; 9 testes locais Chromium. Assets/HTML/ZIP entregues no chat, binários ainda não sincronizados ao GitHub por limitação de transferência. Campo 04 permanece build oficial. PNG original necessário para acabamento final. Ver checkpoint mestre.

## CP-2026-11-28-14
Campo 06 local usa prancha integral Gemini 1536×857, 29 objetos recortados e cinco referências de água. Escala revista com protagonista como referência, colisões poligonais, zoom inteiro e câmera ajustada; 12 verificações Chromium. HTML e pacote entregues no chat, ainda não sincronizados ao GitHub. Campo 04 permanece oficial; ver checkpoint mestre. Arte candidata, não aprovação final.

## CP-2026-11-28-15
Campo 07 local: água superficial evapora, chuva/neve visual, poças, vegetação dependente de biomassa, analógico proporcional. 18 verificações Chromium e dois cenários anuais de balanço hídrico. Fontes e limites no checkpoint. Código físico/UI principal sincronizado; atlas Gemini ainda local. HTML primeiro.

## CP-2026-11-28-19
Campo 11 local: 12 sprites de detritos integrados, estoques separados de madeira e folhas, transferência para microbiologia, cogumelos como proxy visual. 48 testes Chromium, ensaio de 365 dias e dois de 90; cinco animais preservados. HTML/ZIP entregues, integração ao GitHub pendente. Ver checkpoint mestre.

## CP-2026-11-28-20
Campo 12 local: banco de sementes C/N, polinização funcional, maturação, dispersão e germinação condicionadas ao ambiente. 58 verificações Chromium, dois cenários anuais comparativos e regressões anteriores. HTML/ZIP entregues, integração funcional ao GitHub pendente. Ver checkpoint mestre.


## CP-24 | Campo 16 em implementação integrada

Módulo `runtime/campo-continental/src/aquatic.js`: sete trechos do riacho, água em L, O₂ em g, C/N em kg, temperatura, entradas externas explícitas, advecção de água/O₂/N, algas, detritos, decomposição aeróbia, evaporação e troca gasosa. Tick diário integrado, painel por linha do mapa e migração de saves Campo 15. O modelo de lagoa é cenário unitário, não mapa jogável. Coleta continua no sistema terrestre anterior, sem conexão com a vazão aquática. Parâmetros sintéticos, sem calibração; sem peixes, pesca, lago visual ou gelo. Modelo executado em V8 nesta sessão: 4810 verificações, 730 dias determinísticos, resíduo máximo 3.3178366720676422e-9 (unidades por balanço); sintaxe do código integrado compilada. Node CLI, HTML 16 e Chromium 16 ainda não verificados nesta sessão; workflow atualizado para gerar e testar, mantendo HTML 14/15. VERSION e último build oficial permanecem Campo 15 até evidência do novo build. Próxima ação: verificar CI, publicar HTML 16, conectar hidrologia/coleta e desenvolver lago/peixes após validação. Preservar os 135 PNGs e investigar extinção no Campo 15.

Referências: https://www.usgs.gov/water-science-school/science/dissolved-oxygen-and-water e https://www.epa.gov/national-aquatic-resource-surveys/indicators-dissolved-oxygen .


## CP-25 | Campo 17, legibilidade e oficina de sprites

Prioridade do usuário: HTML realmente jogável, mapa organizado e arte em paralelo à ciência. UI em quatro abas (Fazenda, Animais, Mapa, Caderno), joystick sobre o cenário, HUD de localização e dicas, controles de tempo separados; relatórios técnicos recolhidos. Mapa de orientação com posição e câmera. Removida duplicação visual dos canteiros e reduzido ruído de grama/decorativos na sede; água visual vinculada ao estoque aquático do trecho, sem alterar coleta ou balanços. Nenhum sprite aprovado alterado; mapa/colisões existentes preservados. art/review.py gera catálogo offline de 135 PNGs com hashes e três candidatos autorais (taboa, junco e boia) não integrados, para revisão. Não há pesca funcional nova. Campo 16 confirmado verde pelo Actions run 46551209035; Campo 17 sintaxe JS validada, build e regressão Chromium pendentes. Workflow reproduz baseline 16 em checkout separado, testa 14/15/16/17 e publica HTMLs de teste como pré-release (não lançamento comercial). VERSION oficial não alterado até validação. Próximo: avaliar screenshots, aprovar lotes de sprite e reconstruir bairros/biomas com rotas, interiores, atividades, NPCs e transição de regiões; resolver equilíbrio fauna antes de adicionar predadores. Não transformar mundo inteiro num único canvas.


## CP-26 | Campo 18: correções de continuidade visual e fuga

Feedback do jogador: sprites piscam/desaparecem, mapa sem organização, falta de interiores e comportamento de fauna indiferente a predadores. Implementados preload de todos os quadros originais HERO, fallback de quadro carregado/último quadro, diagnóstico, atualização da parada, animação contínua durante a janela de rotas, correção de índice florestal, galos parados e marcha visual após fim de deslocamento. Coelhos tentam aumentar distância do predador com rotas navegáveis; rota de fuga após caça é concatenada em vez de sobrescrever; esquilos e cardeais interrompem alimentação próxima à raposa. Parâmetros experimentais, comportamento diário e sem reação em tempo real ainda; galinhas/vaca não receberam fuga nesta revisão. Não declarar piscar resolvido em Android até teste do usuário. Campo 17 aprovado no Actions run 46552414738. Campo 18 sintaxe JS verificada; regressão Chromium/build pendente. Interior contínuo por ocultação de telhado e planejamento regional definidos como prioridade na missão Codex; nenhum interior funcional novo nesta revisão. Nenhuma nova arte aprovada. Manter saves, pivôs, atlas e balanços. VERSION oficial permanece até validar. Ver [[MISSAO_CODEX_CAMPO_19]].


## CP-29 | Godot nativo M01
Jogador autorizou migrar agora: ainda percebe raposa piscando no Campo 20 e faltam muitos sprites/conteúdos. Godot torna-se engine principal, HTML Campo 20 (SHA256 a32b1068b5677d76ef4966cf044ed346a569a0fca7aae6d3ba8f6356ae1aa86a) preservado como referência de comportamento e testes. Projeto godot/ em GDScript, Compatibility, Godot 4.6.3 fixado; importador de dados reproduz geometria, 135 PNGs, atlas e pivôs, chão inicial, quatro interiores e animais estáticos. Cena, movimento CharacterBody2D, Y-sort, câmera e controles móveis; sem ecologia nativa, sem save, agricultura ou gameplay equivalente ainda. Workflow independente prepara projeto editável, valida headless e exporta APK debug arm64 se SDK/templates funcionarem. Compilação pendente, nenhuma validação física Android. Foco imediato: paridade visual, portas e raposa, depois simulação e sistemas existentes; lotes de sprites e conteúdo em paralelo. Preservar VERSION Campo 20 enquanto M01 não é validado.


## CP-30 | Godot M02: fauna nativa e correção de SDK
M01 importou 135 PNGs, abriu no Godot 4.6.3 e passou smoke headless; projeto ZIP publicado em Actions 46562621398 artifact 15446876044. APK M01 falhou exclusivamente na etapa SDK: sdkmanager ausente do PATH (exit 127); download e SHA dos templates passaram. M02 adiciona setup-android, publicação do ZIP independente de APK, pacote Android M02 distinto para evitar conflito de chave debug descartável. Importador extrai quadros dos atlas de fauna, valida alfa e limites, mantém escala/pivô de piso e PNGs originais. Raposa usa pose estável em repouso (não alterna poses incompatíveis); nós CharacterBody2D persistentes, cache de textura, animação por distância, física e detecção por raio, alerta, fuga, espreita, investigação e perseguição local. Sem morte, alimentação real ou balanços nativos ainda: comportamento M02 é protótipo, não o motor científico Campo 20. Smoke novo verifica quatro portas por consulta de colisão, visibilidade, 180 frames de física e ausência de recursos faltantes; execução pendente. Não declarar correção definitiva de piscadas nem teste físico Android. Prioridade M03: relógio e módulos ecológicos GDScript com testes de paridade, estado e saves, calibração e novos sprites aprovados em lotes. VERSION Campo 20 preservado.


## CP-31 | Godot M03: água nativa e evidência visual
M02 passou importação e smoke headless em Actions 46563076432; ZIP publicado. M03 porta o modelo aquático do Campo 20 em GDScript puro, com fixture JS de 730 dias de clima sintético e cinco checkpoints de paridade (stocks, temperatura, sombra e ledger). Botão Dia +1 • água avança apenas o cenário de teste hídrico, sem afirmar relógio/ecologia global. Dados de terra, agricultura, inventário, saves e metabolismo de fauna ainda não portados. Pipeline Xvfb renderiza o jogo real em GL Compatibility, captura fazenda, 4 interiores e sequência de 3 imagens da raposa; publica PNGs e ZIP, com validação de dimensões e variedade de cores. Capturas são desktop Linux, não aparelho Android; posições de câmera de QA, não mockups. Testes M03 e exportação pendentes. Preservar Campo 20 como oráculo e continuar portando sistemas; sprites adicionais ainda necessários.


## CP-32 | Retomada vigente
**Vigência CP-32 | Godot M03 validado em CI.** A autorização de migração imediata substitui instruções anteriores de desenvolver em HTML. Godot é a engine principal; Campo 20 é referência imutável de regressão, não runtime. Consultar [[ROTEIRO_MESTRE_GODOT]] para tarefas, prioridades e gates. Vale do Amieiro, cenário rural fictício dos EUA inspirado nos Apalaches. Não reiniciar o projeto.
M03: código 06f76e59cfb76450aa6a3dd5a28c272e3a5486da; Actions 46563471519 e regressão HTML 46563471368 aprovados. 135 PNGs originais, 127 texturas de protagonista, 319 camadas, 7 espécies/67 quadros, 10 animais em movimento, 1870 desenhos sem quadro faltante no smoke, 4 interiores. Água doce: 730 dias, 385 comparações JS/GDScript, erro máximo 7,28e-12. Oito capturas reais Linux/Xvfb, APK debug ARM64 29480369 bytes assinado e ZIP editável. Android físico e avaliação visual ainda pendentes. Release https://github.com/yphelipe/Ilha-Viva/releases/tag/godot-m03-06f76e59 .


## Diretriz complementar | pipeline de arte e aprendizagem
Produzir sprites em paralelo ao roteiro Godot, por lotes ligados a gameplay. Auditar, recuperar Gemini acessível, preservar aprovados, usar ferramentas gratuitas disponíveis, controlar custos e não comprar PixelLab sem autorização. Integrar e validar em Godot; revisão humana e Android físico continuam obrigatórios. Skill canônica `.agents/skills/pipeline-producao-sprites/SKILL.md` e missão [[MISSAO_CLAUDE_ARTE_SKILLS]]. Cada agente mantém skills pertinentes com aprendizados comprovados, evidência, procedimento e limites, sem duplicar longos históricos. Esta proposta é documental, sem novos sprites, build ou testes; integrar após a missão Claude corrente.

## CP-38 | Planejamento de abertura M06
Retomar por [[docs/ABERTURA_PROPRIEDADE_M06]] e [[docs/checkpoints/CP-2026-12-01-38]]. Branch `planejamento/m06-propriedade-abandonada`, base M05 `badf4b3`. Decisão: compra de lote degradado na floresta, recuperação e evolução. Não enviar missão antes de fechar planejamento. A branch do Claude permanece intacta.


## CP-39 | Autonomia e orçamento artístico
[[docs/ESCOPO_SOCIAL_E_ORCAMENTO_ARTE]] registra orçamento hipotético de 2000 gerações, mundo autônomo e decisões sociais pendentes (moradores, sítios, família). Não assumir comunidade aprovada nem gastar créditos. Retomar CP-38 e CP-39 juntos.


## CP-40 | PixelLab contratada
Retomar por [[docs/PIXELLAB_PIPELINE_M06]] e `godot/design/pixellab_catalog_m06.json`. Usuário informou 2000 gerações/mês e MCP no Claude; saldo não verificado. Piloto máximo 100, lote 1 condicional máximo 400 adicionais, 1500 retidas. Nenhuma geração nesta etapa. CP-38/39 seguem vigentes exceto status de contratação.


## CP-41 | Construção, interiores e sobrevivência
Retomar por [[docs/CONSTRUCAO_INTERIORES_M06]] e `godot/design/construction_catalog_m06.json`. Reformas por componentes, instalações funcionais, sobrevivência calibrável e construção modular. Catálogo complementar de 20 grupos; não gerar antes dos gates CP-40. Comunidade e família em aberto. Nenhum runtime alterado.


## CP-42 | Sandbox permanente
Decisão explícita: jogo sem final obrigatório, história opcional e expansões futuras com novos moradores e conteúdos. Retomar [[docs/SANDBOX_PERMANENTE_EXPANSOES]]. Quantidade inicial de moradores, propriedades vizinhas e família ainda em aberto. Preservar saves e núcleo autônomo. Planejamento, sem implementação.


## CP-43 | Produção rural integrada
Retomar [[docs/PRODUCAO_RURAL_M06]] e `godot/design/rural_contract_m06.json`. Auditoria M05 identificou ração externa sem economia; separar campanha e QA legado. Agricultura, pecuária, genética, mercado e proteção planejados; próxima etapa consolidar missão M06. Nenhum runtime/arte/teste executado.


## CP-44 | Missão M06 pronta para execução
Abrir [[docs/MISSAO_CLAUDE_M06]]. Base M05 badf4b3517ce21fa63eeec10098fe76dc3689ec2, branch de planejamento descendente direto verificada. Integrar após conferir HEAD. A missão consolida CP-38 a CP-43, com programação em paralelo ao piloto PixelLab (até 100 gerações, lote posterior até 400 somente após aprovação visual). Não alterar main, não reiniciar, não declarar build/teste/gasto antes de execução. Próximo: usuário enviar comando ao Claude e avaliar entregas.


## CP-45 | Guarda de orçamento PixelLab
[[docs/checkpoints/CP-2026-12-01-45]]: ferramenta offline `tools/pixellab_budget_m06.mjs`, modelo `godot/design/pixellab_ledger_template.json`, 33 verificações V8 aprovadas. CLI/MCP/CI pendentes. Missão M06 CP-44 permanece vigente; sem gasto ou alteração de runtime.


## CP-46 | QA de sprites
[[docs/checkpoints/CP-2026-12-01-46]]: validadores de PNG/manifesto, 29 verificações JS e 9 Python com dados sintéticos aprovadas. Risco de ZIP editável sem godot/data registrado. Nenhuma geração ou alteração do runtime. Missão CP-44 permanece vigente.


## CP-47 | Referência de mercado animal
[[docs/checkpoints/CP-2026-12-01-47]]: `tools/reference_animal_market_m06.mjs`, reserva/entrega/cancelamento com 35 verificações V8 aprovadas. Modelo isolado, sem integração Godot, sem gasto. Missão M06 CP-44 vigente.


## CP-48 | Planejamento M07: mundo vivo
[[docs/EXPANSAO_ECOLOGICA_M07]] reúne referências científicas, habitats, fauna/flora candidata, IA, LOD e exploração. Divisão aprovada: ChatGPT pesquisa, planeja e audita; Claude implementa Godot, gera artes via MCP e testa. CP-44 permanece missão vigente M06; M07 não autoriza execução ou gastos. Nenhum runtime alterado.


## CP-49 | Mundo continental gigantesco
[[docs/MUNDO_CONTINENTAL_E_BIODIVERSIDADE]]: decisão do usuário de mapa gigante, muitas espécies e inclusão de outras regiões mediante compatibilidade. Apalaches são ponto inicial, não limite. M06 vigente, M07 planejamento, sem gasto.


## CP-50 | Convivência com fauna sem combate
[[docs/CONVIVENCIA_FAUNA_SEM_COMBATE]] registra proteção não letal, atrativos, barreiras, dissuasão segura, memória e dicas dos moradores. M06: proteção básica; M07+ expansão. Nenhum gasto/implementação nesta revisão.


## CP-51 | Pré-produção encerrada, Claude liberado
Retomar [[docs/FECHAMENTO_PRE_PRODUCAO_M06]] e [[docs/MISSAO_CLAUDE_M06]]. Fila P0-P5, integração dos sprites, critérios de entrega e escopo não bloqueante consolidados. CP-45/46/47 são ferramentas de apoio, CP-48/49/50 diretrizes de expansão e convivência. Não acumular documentação como requisito para iniciar execução. Nenhum runtime ou gasto nesta revisão.


## Painel e M07 | CP-56
[[docs/PAINEL_PRODUCAO_E_CONCLUSAO]] (revisão CP-56, 49,45% por evidência), [[docs/CUTSCENES_M07]], [[docs/PROPOSTA_PROXIMO_LOTE_M07]] (aguarda autorização), [[docs/ARQUITETURA_COMUNIDADE_FAUNA_M07]]. Orçamento: piloto 122/122, saldo real 1.878, reserva 300 intocada, lote de 400 fechado.


## M08 | CP-57
[[docs/PAINEL_PRODUCAO_E_CONCLUSAO]] (59,64%), [[docs/PRODUCAO_MUNDO_M08]], [[docs/COMUNIDADE_IA_M08]], [[docs/AUDIO_E_MENU_M08]]. Orçamento: piloto 122 + lote 2 em 51 de 80; saldo real 1.827; reserva 300 intocada; lote de 400 fechado.

## Retomada coordenada Claude + ChatGPT | 08/12/2026
- [[docs/MISSAO_M18_RETOMADA_CLAUDE_20261208]]: macromissão, pesquisa PixelLab MCP, critérios, frentes e responsáveis.
- [[docs/GALERIA_STARDEW_M18_RETOMADA]]: 63 referências selecionadas de 466 existentes, 14 categorias e fontes de mecânicas/cutscenes.
- [[docs/checkpoints/CP-2026-12-07-M18-RETOMADA-ARTE]]: snapshot documental, sem alteração do runtime. O checkpoint técnico vigente prevalece.
