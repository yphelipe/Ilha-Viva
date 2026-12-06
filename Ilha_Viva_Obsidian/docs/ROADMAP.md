# Roadmap e gates de produção

> **Leitura vigente: PF-41, 06/12/2026.** **TESTADO_LOCALMENTE_CI_PENDENTE**, fonte `cac4bfb8da1f9d3878f1853468c29ac15a443d64`, Godot 4.6.3, M18-PF41. Estado e provas em [[checkpoints/CP-2026-12-06-PF41]].

## Ordem de continuidade PF-41

| Ordem | Frente | Gate necessário |
| --- | --- | --- |
| Em execução | PF41.CI | Dois workflows da fonte cac4bfb8; capturas 640×360/780×360, projeto, APK, fontes, hashes e orientação. |
| Implementada e testada localmente | Moradores e copas | 119/0 na cena dos moradores e 32/0 na cena de copas; confirmar viewport e inspecionar imagens. |
| Próxima correção | Grafo global | 15 arestas com sólidos fora das 59 testadas; incluir outros pares origem/destino e serviços, sem extrapolar aprovação. |
| Em aberto | PF40.A1 | Assinatura persistente e atualização Android que preserve os dados existentes. |
| Em aberto | PF39.L1 | Paridade coletiva nas fronteiras de dia/atividade e predação observada versus LOD. |
| Em aberto | PF39.L2 | População ampliada, renderização, estabilidade prolongada e desempenho no Galaxy S23. |
| Cumulativa | Experiência e arte | Marcha do cardeal, revisão humana e gates históricos; IV-21 não verificado. |

CI da fonte publicada em execução: [nativo](https://github.com/yphelipe/Ilha-Viva/actions/runs/47685396738) e [diagnóstico gráfico](https://github.com/yphelipe/Ilha-Viva/actions/runs/47685396666). A conferência de capturas, projeto e APK PF41 ainda está pendente.

Manter abertas as 15 arestas globais com sólidos fora do corpus, PF40.A1 (assinatura e atualização preservando saves), PF39.L1/L2, marcha do cardeal, revisão humana/IV-21 e teste físico no S23. Zero gasto PixelLab; preservar Campo 20, escala, saves, artes aprovadas e a branch original do Claude.

> **Leitura histórica: PF-40, 06/12/2026.** **VALIDADO_TECNICAMENTE_COM_PENDENCIAS**, fonte `c8a4e2fa`, Godot 4.6.3, M18-PF40. Detalhes em [[checkpoints/CP-2026-12-06-PF40]].

## Ordem de continuidade PF-40

| Ordem | Frente | Gate necessário |
| --- | --- | --- |
| Fechado tecnicamente | PF40.CI | CI, projeto, APK, hashes e manifesto conferidos; ver limite de assinatura e aparelho no snapshot. |
| Confirmada em CI | PF39.V1/V2 | Rótulos 1×/10×/60× e 06:16 visíveis nas duas larguras. |
| Implementada localmente | Carga dos moradores e contrato do QA | Baselines e negativos preservados; resultados e limites no snapshot, sem aprovação visual implícita. |
| 1 | Percurso completo e copas | Morador atravessando portas, trabalho, conversa, pausas e retorno após save; reprodução da queixa de oclusão com o cenário relevante. |
| Em aberto | PF39.L1 | Paridade coletiva nas fronteiras de dia/atividade e predação observada versus LOD. |
| Em aberto | PF39.L2 | População ampliada, renderização, estabilidade prolongada e desempenho no Galaxy S23. |
| Cumulativa | Experiência e arte | Marcha do cardeal, revisão humana e demais gates históricos; IV-21 **Não verificado**. |

<!-- PF40_CI_FECHADO -->
**PF40 validada tecnicamente com pendências.** CI nativo [47680466493](https://github.com/yphelipe/Ilha-Viva/actions/runs/47680466493) e diagnóstico [47680466540](https://github.com/yphelipe/Ilha-Viva/actions/runs/47680466540) concluídos para `c8a4e2fa`. Projeto, APK ARM64, hashes, fontes e paisagem `userLandscape` (11) conferidos; 43 logs distribuídos sem erros, 62 capturas reais catalogadas e fachadas com 309 pontos/zero defeitos. Evidências e limites no snapshot PF40 e em `qa/m18/pf40/ci-final/`. O certificado debug difere do PF39: atualização sobre a instalação anterior e preservação de dados no aparelho não foram validadas. Próxima frente: percurso dos moradores e copas sobrepostas; PF39.L1/L2, arte/IV-21, marcha do cardeal e S23 permanecem abertos.

> **Leitura histórica: PF-39, 06/12/2026.** Estado **VALIDADO_TECNICAMENTE_COM_PENDENCIAS**, fonte `5eb1aa10b9c754f100b9fd070be6a03b3e9f4467`, base `23f6ac57`, Godot 4.6.3. Detalhes em [[checkpoints/CP-2026-12-06-PF39]].

## Ordem histórica de continuidade PF-39

PF-38.L1 foi corrigida nos casos locais de relógio, movimento, passada e consumo: animais 47/0, NPC/visitante 43/0, cena 30/0 e primeiro dia 23/0, com negativo animal 47/22. Manejo PF38 31/0, modal 90/0, sono 5/0 e smoke passaram nesta revisão. A marcha passou no stdout local e teve seu log final persistido pelo CI.

<!-- PF39_CI_FECHADO -->
CI nativo [47613971682](https://github.com/yphelipe/Ilha-Viva/actions/runs/47613971682) e diagnóstico gráfico [47613971666](https://github.com/yphelipe/Ilha-Viva/actions/runs/47613971666) **aprovados para `5eb1aa10`**. APK ARM64, projeto editável, hashes, manifesto `userLandscape` (11) e capturas finais foram conferidos. Cena temporal **33/0 por largura**, com três imagens em 640×360 e três em 780×360; manejo PF38 **37/0 por largura**. O [APK PF39](https://github.com/yphelipe/Ilha-Viva/releases/tag/godot-m05-5eb1aa10) é a entrega técnica vigente. Evidências, escopos e limites estão no snapshot PF39 e em `qa/m18/pf39/ci-final/`.

| Ordem | Frente | Gate necessário |
|---|---|---|
| Fechado | PF39.CI | CI nativo e diagnóstico aprovados; APK, projeto, manifesto, fontes, logs e capturas conferidos para `5eb1aa10`. |
| 1 | PF39.V1/V2 | Atualizar rótulo da fixture e formatação do minuto sem alterar o tempo armazenado. |
| 2 | Percurso do morador e oclusão | Cena completa com portas, trabalho, interação, pausas e retorno após save; revisar a oclusão relatada pelo jogador. |
| Em aberto | PF39.L1 | Paridade coletiva nas fronteiras de dia/atividade e predação observada versus LOD; as provas atuais não sincronizam todos os atores por subpasso. |
| Em aberto | PF39.L2 | Cena normal inicial medida em 60×: 19,565 ms/quadro, 120 quadros headless. População ampliada, renderização, estabilidade e S23 pendentes. |
| Cumulativa | Experiência e arte | Aprovação humana, marcha do cardeal e demais gates históricos, com IV-21 **Não verificado**. |

Preservar Campo 20, saves, escala, artes aprovadas e trabalho original do Claude. Zero gasto PixelLab; a passagem nos testes não amplia automaticamente o escopo de produção.

**Próxima implementação:** PF39.V1/V2, rótulo do botão na fixture de captura e truncamento visual do relógio na fronteira do minuto; depois, percurso completo dos moradores e oclusão. **PF39.L1** mantém aberta a paridade coletiva nas fronteiras de dia/atividade e predação observada/LOD. **PF39.L2** recebeu uma amostra da cena normal com 11 animais e três moradores: 19,565 ms/quadro em média, durante 120 quadros headless em 60×; população ampliada, renderização e S23 continuam pendentes. Arte humana e IV-21 permanecem **Não verificado**. Zero gasto PixelLab; preservar Campo 20, saves, escala, artes e a branch original do Claude.

> **Leitura histórica: PF-38, 06/12/2026.** Fonte `23f6ac57`, Godot 4.6.3, M18-PF38. Detalhes e provas em [[checkpoints/CP-2026-12-06-PF38]].

## Ordem de continuidade PF-38

O manejo espacial e temporal de aves e a correção do HUD PF-37.V5 têm testes direcionados positivos e negativos. O percurso cobre cocho externo, porta, abrigo, sono e save; o ciclo prolongado conserva C/N. Não ampliar a produção antes de fechar os gates desta fonte.

<!-- PF38_CI_FECHADO -->
CI nativo [47610398565](https://github.com/yphelipe/Ilha-Viva/actions/runs/47610398565) **aprovado para `23f6ac57`** em 06/12/2026 às 02h16, horário de Brasília. APK ARM64, projeto editável, hashes e manifesto exportado em `userLandscape` (11) foram conferidos. O manejo renderizado passou com 37/0 e seis capturas em cada largura, 640×360 e 780×360. O fechamento e os limites dos logs estão em [[checkpoints/CP-2026-12-06-PF38]]. O diagnóstico da fonte `a6fc4406` e a primeira falha da comparação temporal permanecem preservados no histórico.

Depois, priorizar **PF-38.L1**: definir e testar o contrato de 1× versus 10×/60× para relógio, física e animação juntos. Manter os gates históricos de oclusão, arte e S23. O roteiro de cena dirige herói/câmera; não substitui playtest livre nem comprova paridade completa de predação observada/LOD. IV-21 segue **Não verificado**, sem aumento de notas.

## Histórico preservado até PF-37

> **Leitura histórica: PF-37, 05/12/2026.** Estado da execução, evidências e próxima ação em [[checkpoints/CP-2026-12-05-PF37]]. As anotações de estado anteriores abaixo são históricas; não reiniciar o projeto a partir delas.

**Vigência CP-32 | Godot M03 validado em CI.** A autorização de migração imediata substitui instruções anteriores de desenvolver em HTML. Godot é a engine principal; Campo 20 é referência imutável de regressão, não runtime. Consultar [[ROTEIRO_MESTRE_GODOT]] para tarefas, prioridades e gates. Vale do Amieiro, cenário rural fictício dos EUA inspirado nos Apalaches. Não reiniciar o projeto.

> **Vigência 27/11/2026 | CP-2026-11-27-01:** região continental fictícia dos EUA, piloto Apalaches, expansão por ecorregiões; Madagascar/Amazônia são históricos. Mundo autônomo e ciência integrada, protagonista preservado. M48-A parcial: célula de solo experimental implementada; novo HTML ainda não existe. Retomar por [[CHECKPOINT_CONTINUIDADE]] e [[AMBIENTACAO_EUA]]. As notas anteriores conflitantes são histórico.




> **Histórico v0.29 (26/11/2026, superado):** Madagascar substitui a ambientação amazônica e qualquer perfil climático anterior. A ilha oceânica fictícia terá biomas regionais, mapa gigantesco expansível e simulação científica offline. A especificação [[docs/MADAGASCAR_v0.29]] prevaleceu naquela versão. Protagonista aprovado preservado; traje de frio pendente (versões rejeitadas não usar). Nenhum código ou arte alterado nesta revisão.


| Missão | Entrega integrada | Gate obrigatório |
|---|---|---|
| M00 Pré-produção | repositório novo, verificação skills, GDD, ADRs, região/escala, CI, esqueleto web e smoke browser | docs consistentes, versões fixadas, build web real |
| M01 Prova visual e técnica | cena rural original, protagonistas, galinha, ferramentas, clima visual, movimento, UI básica, pipeline de arte | review humano de imagens/vídeos, input, câmera, escala e testes |
| M02 Núcleo agrícola | relógio, clima, água/solo, quatro culturas, inventário, rega, colheita, venda, save | cadeia chuva-solo-crescimento testada, 30 dias simulados, build HTML |
| M03 Ecossistema + NPC | galinheiro, alimento/água, pasto básico, polinização, quatro NPCs, IA adaptativa, memória e evento narrativo contextual | cadeia clima-animal-economia, 365 dias simulados, save, review de animações |
| MG Migração | portar núcleo e cena aprovada para Godot, preservar save e arte | replays, paridade funcional, Android smoke, aprovação visual |
| M04 Alpha | quatro fases hidrológicas, 12 culturas, 3 espécies domésticas, pesca, 8 NPCs, floresta, lago, obras | conteúdo rastreável, progressão sem softlock, regressão integral |
| M05 Profundidade | cadeia produtiva, economia regional, projetos, relações, histórias, fauna, clima extremo, balanceamento | playtests de múltiplas rotinas, qualidade de dados e performance |
| M06 Beta | conteúdo alvo, acessibilidade, polimento autoral, áudio, migração save, aparelhos variados | QA de release, auditoria de origem, regressão completa e aprovação visual |
| M07 Lançamento | builds, materiais de divulgação com gameplay real, feedback e atualizações | sem P0/P1, aprovação humana, metas revisadas |

## Regras de execução
Missões devem ter progressão substancial. Não parar em cada microtarefa; paralelizar pesquisa, arte, design, programação e QA quando independentes. Um responsável por área de arquivo, integração em branch com revisão; não sobrescrever progresso aprovado. Evitar fases massivas sem build jogável. Relatório de cada missão: escopo, arquivos alterados, fontes, testes executados e saídas reais, evidência visual/build web ou APK após MG quando aplicável, commit e bloqueios. Se CI falhar, corrigir antes de prosseguir. Se ambiente não permite browser/visual ou Android após MG, relatar impedimento e preservar gate pendente.

## M00 backlog de aceitação
- Verificar instalação e versão do Game Studios no ambiente, mapear comandos/agents locais; não reinstalar se já presente.
- Criar repo novo sem importar código/arte de outros projetos. Versionar docs, decisão técnica e fontes.
- Fixar stack web e criar Canvas, input básico, runner, CI e contratos portáveis; executar build e smoke browser; entregar log e artefato real. Godot e templates no gate MG.
- Definir zona climática de referência e ficha de 4 plantas + galinha + polinizador inicial. Não inventar números científicos.
- Iniciar prova de proporção, paleta e escala em fontes autorais; entregar prancha para gate, não promover placeholders a arte final.
- Criar epics/story IDs e matriz de rastreabilidade requisito -> implementação -> teste -> evidência.

MG ocorre após M03 e aprovação do slice HTML, podendo ser antecipado somente mediante decisão explícita e evidência. M01 inicia memória e decisão de NPC; M02 integra clima à decisão; M03 valida adaptação e narrativa. M05 completa o arco principal e pós-história.


## Gate transversal v0.3
M00 inclui runner sem jogador e contratos do relógio; M01 inclui NPC com decisão autônoma; M02 integra autonomia ecológica; M03 testa cadeia social, produtiva e narrativa sem input; M05 valida longevidade pós-história; MG valida paridade. Critérios detalhados e IDs em MUNDO_AUTONOMO.md. A autonomia é requisito de aprovação da fatia jogável e não expansão tardia.


## Sequência executável v0.4
M00 e a parte piloto de M01 podem ser executadas na mesma sessão se os gates forem respeitados. A primeira cena é propriedade ribeirinha em terreno elevado + caminho + pequeno núcleo habitado. Entregar build web, evidências, log da simulação sem jogador e matriz de ações. A expansão de fauna, elenco e mapa ocorre somente após revisão do padrão piloto; frentes de pesquisa, arquitetura e QA seguem em paralelo. Veja MISSAO_01.md.


## Gate atual v0.5
Antes de M01/Claude Code: corrigir e validar o laboratório HTML 02, registrar aprovação visual do protagonista e resultados reproduzíveis em [[QA_SPRITES]]. Progresso por personagem/ação, sem ampliar escopo antes da aprovação. Obsidian e GDD devem acompanhar cada entrega. A transição para Godot permanece bloqueada.

## Checkpoint v0.10 | 26/11/2026
O usuário aceitou a direção geral do conceito de sítio na mata como referência visual aproximada, não como arte final. Reforçou compatibilidade gráfica com o protagonista e registro contínuo no GDD e Obsidian. A aparência do Campo 01 continua rejeitada. Próximo gate: prova de escala e compatibilidade visual em HTML, com assets autorais modulares. Não alterar o protagonista, reaproveitar apenas a lógica de simulação validada e manter IA/autonomia. Nenhum asset novo, build ou teste de jogo executado neste checkpoint. Ver [[COMPATIBILIDADE_VISUAL]].


## Checkpoint v0.11 | Solo de mata
Nova prancha original e laboratório HTML de trilhas curvas, compactação, serapilheira e cobertura vegetal. 10 testes anteriores e 11 verificações Chromium aprovadas. Direção artística e escala ainda pendentes de aprovação; árvores e vegetação alta não integradas. Ver [[SOLO_MATA]].


## Checkpoint v0.12: perspectiva elevada
Ver [[PERSPECTIVA_TOPDOWN]]. Caminhada top-down experimental integrada ao laboratório de mata 02. Identidade visual preservada como objetivo; validação artística pendente. Não ampliar produção até confirmar escala, ângulo e proporções. Corrida e demais ações ainda precisam de revisão no mesmo ângulo. QA de mata: 11 verificações aprovadas em Chromium.

## v0.15 | 26/11/2026 | Regressão de animação
- Usuário rejeitou laboratório 05: recorte, consistência e realismo. Não promover a arte.
- Restaurar laboratório 03 como referência funcional provisória, sem substituir arquivo original. Manter mestre top-down e corrida 690668.png intactos.
- Laboratório 06 experimental reutiliza o renderizador do 03, recorta células RGBA individuais sem remover fundo por cor, usa escala única por folha e apoio fixo nas ferramentas. 112 quadros/referências, 12 ações, 25 combinações ação/direção testadas no Chromium emulado; nenhum erro JS e posição do machado fixa.
- Caminhada e corrida de referência em quatro direções; novos ciclos de frente separados; ferramentas candidatas apenas frente/costas, pois laterais têm direções inconsistentes. Sono/entrada disponíveis no 03.
- Há avisos de pixels opacos perto de divisórias em algumas folhas (src/lab06/report.json); recorte e realismo biomecânico NÃO aprovados. Não substituir sprites ativos, não migrar Godot ou enviar Claude.
- Próximo gate: corrigir individualmente as animações sem alterar identidade, validar alternância e contato, não apenas reprodução técnica.
- [[QA_LAB06]]


## v0.23 | Checkpoint e definição ecológica (26/11/2026)
- Protagonista v0.22 considerado terminado de momento pelo usuário; falta variante de roupa automática para o frio.
- Antes da produção de roupas e biodiversidade, escolher região-base. Proposta: Serra Catarinense, alternativas Nagano e Cascades. Neve e geografia não decididas.
- A simulação deve respeitar habitats, clima, dieta e reprodução de cada espécie, com autonomia mundial.
- Ver [[BIODIVERSIDADE_REGIAO_v0.23]]. Nenhuma arte ou código alterado nesta etapa.


## v0.25 | Cenário oficial (26/11/2026)
Ilha fluvial amazônica fictícia aprovada pelo usuário; sem neve, friagem episódica, diversidade regional e simulação causal com desempenho Android. Purus/Juruá são referência técnica proposta; localização exata, mapa e limites populacionais permanecem em estudo. A decisão substitui o perfil marítimo temperado e as opções anteriores. Protagonista v0.22 preservado; roupa leve de frio automática pendente. HTML primeiro; sem migração ou envio ao Claude nesta etapa. Ver [[ILHA_AMAZONICA_v0.25]] para arquitetura, metas, testes e próxima missão. Nenhum código ou arte alterado.


## Checkpoint v0.26
Vestuário automático implementado; aprovação artística pendente. Próxima etapa: solo de terra firme e várzea amazônica.


## v0.36 | Próximo gate vigente
Completar fósforo terrestre, hidrologia perene, refúgios e ciclos de vida aquáticos; integrar insetos terrestres à alimentação de peixes. Validar estabilidade plurianual e desempenho Android. Madagascar e regra de escala v0.34 vigentes. Ver [[RIOS_NUTRIENTES_v0.36]].


## v0.38 | Gate vigente
Madagascar é a referência oficial, substitui decisões históricas amazônicas. Melhorar zooplâncton, presas e recolonização aquática pós-seca; testar múltiplos anos e sementes. Depois, anfíbios e aves. Manter arte aprovada e escala v0.34. Ver [[NASCENTES_FOSFORO_v0.38]].


## Marco v0.39
Concluído: recuperação por ovos e dispersão, rãs e aves funcionais. Próximo: calibrar presas e testar equilíbrio, detalhar comportamento e sprites.


## Gate v0.41
Ver [[COMPORTAMENTO_v0.41]]. Próximo: sprites animais individuais, escala, recuperação aquática e equilíbrio plurianual.


## v0.44 | Auditoria de sprites Lemur catta
Recebidas 35 pranchas. Integracao em espera: 24 candidatas transparentes, 11 quadriculadas, nenhuma animacao aprovada automaticamente. Ver [[AUDITORIA_LEMUR_v0.44]]. Campo v0.43 e simulacao preservados.


## v0.45
# v0.45 | Integração visual experimental do lêmure
Quatro poses candidatas da v0.44, recortadas pela caixa alfa e incorporadas no HTML sem redesenhar. Escala provisória de 0,14 pixel de tela por pixel de origem; não validada biologicamente. Posição e identidade derivadas dos animais existentes no núcleo v0.42; direção inferida por deslocamento entre células a cada tick de seis horas. Sem interpolação ou ciclo de caminhada. Demais espécies continuam marcadores. Botão Localizar lêmure reposiciona o jogador explicitamente para diagnóstico; não é mecânica final. Estado e idade exibidos pelo animal mais próximo. Salvamento isolado v45; sem migração de v43. 19 testes Chromium viewport móvel com armazenamento simulado, zero erros JS. Não é teste físico Android. Nenhum módulo ecológico ou arte humana modificado. Pendências: 11 pranchas quadriculadas, revisão anatômica, animações, oclusão, colisão e escala definitiva.


# Ilha Viva v0.46: Campo 04

## Implementado
- Farm: três culturas experimentais (feijão, arroz de sequeiro, batata-doce); parcelas, preparo condicionado à vegetação, sementes finitas, maturação, biomassa, consumo de N, P e água do solo, fotossíntese e respiração contabilizadas separadamente. Morte transfere carbono e N à serapilheira; P implícito no N do núcleo (0,15). Valores normalizados, não calibração agronômica.
- Mochila: 12 slots, pilhas por item, estoque inicial de teste, bloqueio de colheita sem espaço, comida e água potável consumíveis; regador de 10 cargas, 20 unidades de água por carga, recarga a partir do rio contabilizada como saída do núcleo e rega como entrada. Não há sistema de tratamento de água ou produção de sementes agrícolas ainda. Alimentos consumidos sem receitas; conversão biomassa/itens provisória.
- Colisão elíptica nos troncos, teste por células vizinhas e deslizamento por eixo; oclusão parcial do protagonista e contornos orgânicos nas parcelas. Fundo e plantas provisórios. Não são colisões completas do mundo.
- Genética: quatro pares de marcadores neutros por indivíduo, fundadores determinísticos; registro de pai e mãe e transmissão de um marcador por pai por par quando há pais conhecidos. Não há mutação, seleção, fenótipo ou calibração genética. Classificação etária por parâmetros do núcleo, ainda não calibrada. Reprodução pré-existente conservada; teste direto da função de herança, não de todas as linhagens plurianuais.
- Protagonista original (103 sprites) e quatro poses estáticas do lêmure mantidos. Fauna 15 categorias, 52 vertebrados iniciais. Núcleo ecológico v0.42, quatro módulos idênticos, vertebrates.js recebe metadados de parentesco, sem alteração dos parâmetros de reprodução. Save próprio v46; sem migração anterior.

## QA
31 verificações Chromium em viewport móvel, localStorage simulado; 9 verificações Node em clima natural e 9 em chuva contínua. Semente 42. Clima natural: colheita feijão 27,5 dias, 6 itens; batata-doce 35 dias, 8 itens; arroz 44,5 dias, 9 itens. Chuva contínua por 180 dias: 3 falhas, sem colheitas. Erros de balanço dos ticks: máximo agrícola 5,45e-14, núcleo 1,20e-9. Não medimos FPS Android, nem ciclo ecológico plurianual nesta missão.

## Pendências
Drenagem, adubação e rotação, pragas, sementes produzidas e armazenamento, receitas, mapa maior com chunks e LOD ecológico; otimização por regiões ainda não implementada (índice espacial pré-existente preservado). Melhorar terreno e arte, colisões completas; animações do Gemini aguardam correção. Validar reprodução real e crescimento visual por idade, estabilidade plurianual, desempenho em S23 físico. Não declarar arte provisória aprovada.


## v0.46.2
Deslocamento visual continuo dos lemures, orientacao e repouso. Animacoes de patas pendentes. Ver CORRECAO_v0.46.2.md.


# v0.46.3 | Animação candidata de lêmures

Escala visual adulta .14 → .17 (+21,43%), sem modificar a escala ecológica nem o protagonista. Preserva imagens originais e salvamento v46.

32 quadros de locomoção extraídos do arquivo Gemini `lemur_catta_eat_fruit.png`, que visualmente apresenta passadas, não alimentação. Quatro direções, oito quadros cada. Espelhamento corretivo somente no quinto quadro da terceira linha. Âncora calculada a partir do corpo inferior e último pixel opaco. Sem alteração da anatomia. Ritmo por estado: exploração local 5 fps, caminhada 8 fps, fuga 12 fps (mesmo ciclo de caminhada, não corrida biomecânica definitiva).

Alimentação foliar candidata extraída de `lemur_catta_eat_flowers.png`: frente com duas poses distintas, laterais com cinco poses distintas e reaproveitamento espelhado; sequência de retorno com repetição deliberada. Só ativa em estado `comendo leaf` quando parado e direção disponível. Costas, frutas e outras ações continuam em pose estática. Não usar a prancha com nome incorreto como alimentação de frutas. Nenhum novo comportamento biológico criado.

52 verificações Playwright aprovadas, inclusive regressões agrícolas, natação, movimentação e desenho real de quadro com âncora. Sem erros JS. Armazenamento simulado no teste. Validação visual no Android físico ainda necessária. Equilíbrio da passada, bordas, perspectiva, escala absoluta e variantes etárias permanecem experimentais. Não aprovar corrida independente ou alimentação completa nesta entrega.


# v0.46.4 | Lêmure, integração comportamental

Base: Campo 04.3, 127 quadros do protagonista e núcleo ecológico v0.42 preservados. Fonte artística: ZIP original do Gemini, 35 pranchas; reutilização de sete grupos de ações. Nomes de arquivos não correspondem sempre ao conteúdo: idle contém fruta, eat_leaves contém hidratação, drink contém repouso deitado, lie_down contém repouso sentado, eat_insects contém corrida/salto lateral. eat_fruit é a caminhada já integrada. eat_flowers contém folhagem. Seleção manual dos quadros e espelhamento direcional; manifesto de proveniência acompanha o código. Nenhuma imagem original modificada. Os candidatos de fundo transparente da v0.44 foram reutilizados, não houve aprovação definitiva das bordas ou biomecânica.

136 posições de quadros (inclui repetições/espelhamento), sete grupos: caminhada, corrida lateral, fruta, folhas, água, repouso sentado e deitado. Máquina de estados visual separada da ecologia. Caminhada prevalece enquanto deslocando; alimentação/repouso só após rota concluída. Corrida lateral usa sequência com extensão corporal; frente e costas ainda usam caminhada acelerada. Fruta/água/folhas sem direção disponível usam lateral correspondente ao id; não há garantia da orientação do recurso. Repouso deitado corresponde a abrigado, não a uma nova fisiologia do sono. Escala adulta .17 preservada; crescimento linear em duas faixas experimentais até maturidade, sem alteração de metabolismo. Não representa anatomia própria dos filhotes.

QA: 55 verificações do campo, 7 seleções de clipes no visualizador, teste de 16 passos ecológicos com 320 amostras de estados visuais (160 repouso deitado, 124 folhas, 32 fruta, 4 caminhada); zero erros JS nos testes finais. Salvamento com localStorage simulado. Android físico não medido. Pendentes: ciclo completo de corrida frontal/traseira, escalada, flores, interação social, cuidados maternos, anatomia de variantes etárias e validação visual de todas as sequências. Os outros sprites não foram descartados. Não usar movimentos fora de contexto apenas para preencher lacunas.


# Ilha Viva v0.47 | Cognição, escalada e família

Base Campo 04.4; 127 quadros do protagonista e sete grupos de animação preservados. Fonte: output_Lemur_Catta_Completo.zip, 35 pranchas originais. A prancha nurse_infant contém transporte dorsal, não amamentação; selecionados quadros de contorno completo após remoção candidata de checkerboard por máscara de contorno, com risco residual de bordas/pequenas lacunas. jump contém poses de agarrar; climb contém postura sentada de exposição solar. Manifesto registra seleção. 181 posições de sequência, incluindo reutilização e espelhamento, 10 grupos. Escala adulta .17 preservada.

IA: memória individual de até 24 registros, expiração após 30 dias e ameaça penalizada até 3 dias na exploração. Percepção local e retorno a locais conhecidos; nenhum conhecimento exato de alimento distante. Memória de abrigo registrada, seleção atual continua por qualidade local. Co-repouso de pares reais na mesma célula (não é ainda higiene social ou formação de grupos). Acompanhamento materno sincronizado após movimento dos adultos; leite já contabilizado no núcleo; alimentação vegetal complementar experimental após 56 dias; órfão com pelo menos 56 dias pode procurar alimento. Fase ventral <14 dias, dorsal 14–83 dias (um filhote por mãe), acompanhamento 84–149 dias; parâmetros aproximados, não prescrição científica. Transporte dorsal usa arte composta mãe/filhote, suprime renderização duplicada do filhote, mantém agente vivo e metabolismo. Sem sprite ventral ou amamentação visual validado. Variantes etárias continuam por escala, não anatomia definitiva. Sem grupos de escalada para filhotes transportados. Escalada visual até altura proporcional do tronco durante abrigo; descida antes de deslocamento; sem colisão arbórea 3D ou navegação entre galhos. Exposição solar condicional a manhã fria, repouso e terreno aberto; não houve ocorrência no cenário natural de 8 dias. Sem simulação de termorregulação específica nova.

QA: 55 regressões anteriores +17 testes adicionais (14 campo/IA e 3 visualizador). Cenário natural 32 passos/8 dias: 640 amostras: 316 deitado, 2 escalada, 279 folhas, 35 frutas, 1 caminhada, 7 idle; 2660 soma de tamanhos de memórias ao longo das amostras (não são registros únicos). C/N/P/água conservados dentro da tolerância 1e-6; testes maternos induzidos, não evidência de nascimento natural nessa janela. 0 erros JS. Salvamento simulado, Android físico pendente. Ainda precisam revisão visual e biomecânica, amamentação ventral, higiene social, hierarquia, variantes etárias, corrida frontal/traseira, escalada contínua entre árvores, equilíbrio plurianual.

Referências biológicas: Wisconsin National Primate Research Center, https://primate.wisc.edu/primate-info-net/pin-factsheets/pin-factsheet-ring-tailed-lemur/ ; San Diego Zoo Wildlife Alliance https://ielc.libguides.com/sdzg/factsheets/ringtailedlemur/reproduction ; Holding-on: co-evolution between infant carrying and grasping behaviour in strepsirrhines https://pmc.ncbi.nlm.nih.gov/articles/PMC5121892/ ; Duke Lemur Center https://lemur.duke.edu/discover/meet-the-lemurs/ring-tailed-lemur/ .


## Roteiro ativo continental (substitui gates de conteúdo malgaxe)
M48-A parcial: auditar base, calibrar recorte piloto, terreno espacial, clima/água/solo e HTML novo com protagonista. M48-B: microbiologia e flora. M48-C: fauna e pecuária. M48-D: sociedade, IA e economia. Cada gate exige evidência, regressão, HTML funcional quando aplicável e checkpoint conforme [[CHECKPOINT_CONTINUIDADE]].

## M48-A | Laboratório Continental 01 | CP-2026-11-27-03
Prova espacial em `scientific/us/world.mjs` e HTML autônomo `play/Ilha_Viva_Laboratorio_Continental_01.html` (11.310 bytes, blob Git 170de602406d7b03bcb6578bc974c5f792c7f062). Malha visual de 32×24 células (768) de 10 m de lado, relevo sintético, clima diário determinístico, neve, degelo, infiltração e roteamento de água superficial para vizinhos mais baixos; exportação na fronteira e drenagem profunda explicitadas. Fluxos de C/N e água do módulo de solo anterior preservados; nitrogênio lixiviado sai do domínio, não é transportado entre células nesta versão. Mapas diagnósticos de paisagem, relevo, umidade, N e biomassa microbiana; seleção tátil de célula, avanço diário/semanal/anual, simulação automática, tempestade, nevasca e reset. Sem protagonista e sem arte final: o atlas `assets/runtime/ART.json` (1.737.726 bytes, blob a3dac070adb3400e373232affcd6bbed1a84b1f3) foi localizado, mas o conector retornou conteúdo vazio; clone local falhou por DNS. Não substituímos nem alteramos o protagonista. Campo 05 e VERSION 0.47 históricos preservados. O novo laboratório é independente, não uma build jogável completa.
Fontes consultadas: EPA ecorregiões Blue Ridge/Ridge and Valley https://nepis.epa.gov/Exe/ZyPURL.cgi?Dockey=91024W05.TXT ; NOAA normais https://www.ncei.noaa.gov/access/us-climate-normals/index.html ; tabela secundária Asheville Regional Airport https://climate-charts.com/usa-stations/nc/usw00003812.html (rótulos 1991–2020 e 2006–2020 conflitantes; valores mensais arredondados apenas ilustrativos; validar dados primários antes de calibrar); USGS grupos hidrológicos https://pubs.usgs.gov/ds/480/HydrologicSoilGroup.htm . Precipitação aleatória diária sintética, temperatura aproximada com gradiente altitudinal, iluminação sazonal heurística. Não é clima observado nem modelo geológico calibrado.
QA: 1.095 dias × 192 células = 210.240 células-dia; 4.423 verificações aprovadas (balanços água/C/N, finitude/não negatividade, ordem reversa de estados, escoamento, neve, degelo, seca e serialização). 15 verificações do HTML recuperado com DOM/canvas simulados; não Chromium, Android, Node CLI nem regressão histórica. Evidência `qa/continental_01.json`. Commits 4c635eee (motor), 3142c0b8 (teste), bd0539ee (HTML), c47e9f98 (QA). Teste reproduzível: `node scientific/us/world.test.mjs`. A interface não implementa save; apenas teste de serialização de estado do motor. Valores agregados de estoque são somas por célula; multiplicar pela área para total físico, e converter mm×m² em m³ dividindo por 1000. Próximo: obter o atlas original integralmente e executar build/QA real, integrar protagonista e arte de terreno orgânica autoral; melhorar hidrologia espacial e validar clima primário, depois M48-B microbiologia e flora. Não declarar M48-A completa.

## CP-2026-11-27-04 | Entrega ao Codex e economia de sessão
Missão vigente: [[MISSAO_CODEX_M48A]], arquivo `Ilha_Viva_Obsidian/docs/MISSAO_CODEX_M48A.md`. Nova skill `.agents/skills/economia-de-sessao/SKILL.md`: leitura seletiva, trabalho agrupado, testes direcionados e regressão no marco integrado, automação, recuperação de bloqueios e atualização por evidências. Sete skills no total. Base técnica permanece CP-03; nesta revisão apenas procedimentos e documentação, sem novo build, código de jogo, arte ou testes. Próxima ação: executar a missão no checkout do Codex, recuperar atlas original e integrar campo continental em HTML. Não afirmar que Codex executou ou que economia foi medida.

## CP-2026-11-27-06 | IA adaptativa diagnóstica
Laboratório Continental 02 e módulo adaptive_agents.mjs publicados. Seis agentes com percepção local, memória, esquecimento, decisão por utilidade e save local. 1.825 dias, 10.950 decisões, 5.508 verificações de motor e 8 de interface em runtime JS/DOM simulado; diagnóstico de perdas C/N. Sem arte final, protagonista, fauna calibrada ou testes reais de navegador/Android. Consultar [[CHECKPOINT_CONTINUIDADE]] e qa/continental_02.json. Próximo: comparar trabalho Codex quando publicado, campo continental integrado e calibração científica. Commits incrementais obrigatórios.

## CP-2026-11-27-07
Laboratório Continental 03 e `scientific/us/food_world.mjs` publicados: fome, consumo de biomassa conservativo, competição proporcional, respiração, retorno de nutrientes, morte por déficit e colheita com exportação C/N. 11.021 verificações do motor e 8 da UI simulada; cinco anos virtuais. Perda líquida C/N continua; coeficientes sintéticos. Sem novo campo com protagonista ou arte definitiva. Ver [[CHECKPOINT_CONTINUIDADE]] e `qa/continental_03.json` para evidências, limitações e próximos passos.

## CP-2026-11-27-08 | Fertilidade experimental
Laboratório 04 e módulo fertility.mjs publicados. Deposição atmosférica inspirada em Coweeta (6,7 kg N/ha/ano) e estoque orgânico protegido com taxas sintéticas. Dois cenários de 5 anos, 14.674 verificações do motor e 7 da UI simulada. C/N finais maiores na combinação experimental, mas perdas persistem e C colhido menor. Não é calibração de campo nem prova isolada de eficácia. Ver [[CHECKPOINT_CONTINUIDADE]] e qa/continental_04.json. Protagonista e arte final ainda pendentes; preservar históricos. Próximo: teste fatorial, fontes e sumidouros específicos, microbiologia.

## CP-2026-11-27-09 | Simbiose e experimento fatorial
Módulo microbiology.mjs e Laboratório Continental 05 publicados. Nove cenários de 3 anos, 29.708 verificações do motor e 7 de UI simulada. Separados fatores de deposição, dinâmica do estoque protegido e repartição inicial; teste adicional de fixação simbiótica limitada por hospedeiro agregado, C, N, luz, água e temperatura. Fixação total pequena (0,016396 kg N, custo 0,131166 kg C), apenas no primeiro ano. Não representa microbiologia completa nem calibração. Próximo: gramíneas/leguminosas em pools separados, nodulação e fungos/micorrizas/P; campo integrado quando atlas acessível. Ver [[CHECKPOINT_CONTINUIDADE]] e qa/continental_05.json.

## Decisão de plataforma | HTML primeiro, Godot posteriormente
Decisão explícita do usuário: manter HTML5/JavaScript como plataforma atual de desenvolvimento, visualização e testes no celular; usar Godot somente em etapa posterior. Cada missão que alterar comportamento jogável deve publicar um HTML autônomo e atualizado para download/teste, com link direto ao arquivo, identificação da versão, escopo e limitações. Laboratório diagnóstico não substitui o campo jogável. Priorizar integração do campo, protagonista original, animações e cenário em pixel art sem abandonar o motor científico. Separar simulação determinística, dados, assets, saves e apresentação; manter contratos de unidades, ticks, schema e cenários de regressão independentes da engine para futura portabilidade. A migração só começa após decisão explícita do usuário e validação do gameplay em HTML. Godot 4 é a direção prevista; GDScript é sugestão técnica provisória, não linguagem decidida nem versão da engine fixada. Não criar projeto Godot ou APK agora. Esta revisão apenas registra a decisão, sem alteração de código/build/teste.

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

## Estruturas de manejo animal | Lote 01
Fonte integral Gemini 691914.jpg (WebP 1147×1536). Preparados 12 sprites RGBA sem redimensionar, células 400×400, atlas 1200×1600, pivô inferior central provisório [200,388]. Quatro conjuntos: ninho vazio/ovos/cascas; comedouro vazio/parcial/cheio; bebedouro vazio/parcial/cheio; feno inteiro/parcial/restos. Os três primeiros conjuntos têm variação de largura/altura de até 3 px na origem; alinhados pela base. Chroma-key magenta, despill de bordas por pixels vizinhos e preservação de fragmentos significativos de feno. QA: 53 verificações gráficas, 18 testes Chromium 144.0.7559.96 via set_content offline; zero erros JS e requisições externas. HTML Ilha_Viva_Manejo_Animal.html SHA-256 14a786162daa90c609e5837af9b00a9dff497d0b127a03592563a956e5ca1c06; ZIP Ilha_Viva_Manejo_Assets.zip com fonte, PNGs, atlas, manifesto, script e teste. Arte de inspeção, não escala definitiva nem estoques implementados. Binários locais, não sincronizados ao GitHub. Acervo candidato total 181 (142 fauna, 15 flora, 12 decomposição, 12 manejo), sem contar cenário/protagonista. Próxima missão prioriza integrar materiais existentes ao Campo 07 local: estoques reais de água/alimento, consumo e decisões dos animais, estados visuais causais, persistência e QA. Ninhos, incubação e reprodução exigem modelo próprio; arte não implica implementação. Evitar novas gerações até integração e avaliação de lacunas. HTML primeiro, Godot posterior.

## CP-2026-11-28-16 | Campo 08 local: manejo doméstico funcional
Base Campo 07 local CP-15 e assets Gemini curados posteriormente. HTML Ilha_Viva_Campo_Continental_08.html, 2140239 bytes, SHA-256 2c9ad6580d848eaa7b1f4a45542dded8a4442d3d85d9767abfaed596ca796158. Integra galinha, galo e vaca Jersey adultos, três animais (não quatro), atlas compacto de 512×256 derivado dos PNGs candidatos. Alturas lógicas 13/15/29 px, protagonista original 127 imagens preservado. Pátio próximo à casa, quatro fases de decisão por dia, rotas curtas interpoladas visualmente, fome/sede, consumo de ração/feno/água, retorno de matéria ao solo, respiração e evaporação registradas. Estoques iniciais 2 kg C de ração, 20 kg C de feno e 160 L de água; abastecimento usa cisterna e forragem colhida, ração importada explicitamente como entrada externa provisória. Estados de comedouro, bebedouro e feno dependem dos estoques; ninho vazio decorativo nesta fase. Parâmetros sintéticos de manutenção; não é modelo veterinário, dieta completa, produção de leite/ovos, reprodução, mortalidade, pastoreio natural nem navegação livre. Animais percorrem pontos fixos do pátio, sem busca espacial completa. Tempo automático conserva o ritmo do Campo 07 (dia por 6 s); ativar manualmente para acompanhar rotinas. Referências de contexto para futura calibração: Penn State Extension https://extension.psu.edu/the-value-of-water ; UMN Extension https://extension.umn.edu/agriculture/animals-and-livestock/poultry/raising-chickens-for-eggs . Não usar taxas de vaca lactante como calibração deste piloto.
QA real local Chromium 144.0.7559.96 via set_content offline: 23 verificações aprovadas, incluindo três adultos, 127 imagens do herói, pontos do pátio transitáveis, avanço autônomo, consumo dos dois alimentos e água, retorno de C/N, balanços diários e após 21 dias, esgotamento sem negativos, fome/sede em privação, transferência de água da cisterna, forragem colhida, balanço hídrico combinado, importação explícita de ração, save e migração anterior, largura móvel, zero erros JS/requisições externas. Sem regressão histórica completa nem Android físico. Captura confirma animais e recursos no mapa, porém agrupados e ainda pequenos; ajustar disposição, contatos e animações. Pacote Ilha_Viva_Campo_08_Continuidade.zip inclui HTML 07/08, scripts build/test, livestock.js, atlas, QA, capturas e três ZIPs de assets necessários. Binários e integração desta revisão permanecem locais; branch oficial ainda não contém Campo 08 reproduzível. Registro documental não é sincronização de código. Próximo: integrar pacote ao checkout real, publicar assets e código, CI; ampliar navegação/necessidades, integrar fauna selvagem, plantas e decomposição com causalidade. Não criar outro laboratório isolado. HTML primeiro, Godot posterior.

## CP-2026-11-28-17 | Campo 09: navegação e coelhos selvagens
Base local Campo 08 CP-16; HTML Campo 09 entregue em anexo, 2.154.093 bytes SHA-256 8943b64b7e8423a6d62adc69c3d598e0c592eabcdbaeb90ade535bbf78c7ddd3. ZIP Ilha_Viva_Campo_09_Continuidade.zip inclui HTML 08/09, fonte navigation.js e livestock.js, build/test Python, atlas derivado, QA e capturas. Cinco animais: três domésticos anteriores e dois coelhos candidatos. Busca de caminho por grade 8 px, limite 3000 expansões, verificação de segmentos contra blocked do cenário, orçamento de distância por fase e consumo somente após chegada. Quatro fases diárias; coelhos buscam vegetação no amanhecer/entardecer e proximidade de árvores como proxy de cobertura; vaca procura pasto quando feno indisponível. Retira C/N de gramíneas/leguminosas, exclui células agrícolas, retorna nutrientes aos detritos e registra respiração. Conserva recursos e save com migração schema 1→2. Não modela colisão entre animais, footprint integral, predadores, dieta completa, sede dos coelhos, reprodução ou mortalidade. Arte lateral espelhada candidata; coelhos ~10 px, 127 imagens originais do protagonista preservadas. Referências: https://extension.psu.edu/managing-habitat-for-eastern-cottontails e https://dwr.virginia.gov/wildlife/rabbit/eastern-cottontail/. Parâmetros sintéticos, não calibração biológica. QA local Chromium 144.0.7559.96 offline via set_content: 32 verificações, cenário 21 dias e dois percursos determinísticos de 90 dias, conservação C/N/água, desvio da casa, orçamento, destino bloqueado, proteção da horta, migração/save, largura móvel, zero requisições externas e erros JS. Diagnóstico importante: pasto consumido em 21 dias 48,67 kg C e 0,025 kg N, relação C:N implausivelmente alta, portanto corrigir disponibilidade e qualidade nutricional antes de modelar saúde ou crescimento; não mascarar deficiência com criação de N. Sem Android físico nem regressão histórica completa. Captura confirma cenário preservado; coelhos pequenos e parcialmente ocultos por árvores. Código e binários permanecem locais no pacote; registro documental GitHub não equivale a sincronização funcional. Próximo: integrar pacotes ao checkout, corrigir qualidade nutricional, plantas/decomposição causais, fauna adicional e reprodução somente após balanços. HTML primeiro, Godot posterior.

## CP-2026-11-28-18 | Campo 10: correção nutricional e fenologia visual
Base Campo 09 local CP-17. HTML Ilha_Viva_Campo_Continental_10.html, 2161234 bytes, SHA-256 c2e05752cb467464051266cda559007476ba92bbd843e58ee96e1fed2efb065c. ZIP Ilha_Viva_Campo_10_Continuidade.zip contém HTML 09/10, build.py, test.py, atlas 96×32, QA, capturas e ZIP de flora fonte. Corrigida causa do diagnóstico CP-17: em graze, take já estava em kg C, porém N era dividido pela área duas vezes. lvTakePlant calcula N kg = take kg C × N kg/m² / C kg/m²; debita densidades dividindo uma única vez por área. Teste analítico C .2 kg/m², N .008 kg/m², retirada 2 kg C em célula 100 m² => .08 kg N, restante .18 C e .0072 N kg/m². Cenário 21 dias: 48,67 kg C e 1,994272 kg N consumidos do pasto vs 0,024997 kg N no CP-17. Não retrocorrigir saves antigos: estoques históricos permanecem conservados sob modelo anterior. Índice de déficit N e consumo diário C/N por animal, preferência ponderada por N/C. Alvos C:N 20 aves, 30 mamíferos e pesos de utilidade são proxies sintéticos, não nutrição calibrada; não confundir N com proteína ou digestibilidade. Fontes https://extension.oregonstate.edu/catalog/em-9576-nutritional-value-pasture-forages-changes-through-growing-season e https://ask.ifas.ufl.edu/publication/ag332 . Fenologia por célula: calor acumulado ponderado por umidade/luz, reset frio/neve/perda forte de biomassa, cinco estados visuais de leguminosa usando trevo candidato em escala comum. Não há indivíduo, sementes, germinação/reprodução efetiva ou taxonomia validada; floração e pós-floração são potenciais visuais. Sem novos estoques de massa; integra ao mesmo campo. Migração de saves com campos opcionais, validação de fenologia. 38 verificações reais Chromium 144.0.7559.96 offline via set_content, incluindo suíte anterior adaptada, teste unidade N, atlas, migração, estado visual e duas trajetórias de 90 dias via liveStep (fenologia validada), balanços e colisões; zero JS errors/requisições externas. 5 animais e 127 sprites originais preservados. Sem Android físico, regressão histórica integral ou calibração. Código e binários da versão 10 ainda locais, checkpoint não equivale a sincronização funcional. Próximo: integração dos pacotes ao checkout, madeira/detritos com pools reais e fungos candidatos, ciclo de vida vegetal com sementes contabilizadas, ampliação de fauna. HTML primeiro, Godot posterior.

## CP-2026-11-28-19
Campo 11 local: 12 sprites de detritos integrados, estoques separados de madeira e folhas, transferência para microbiologia, cogumelos como proxy visual. 48 testes Chromium, ensaio de 365 dias e dois de 90; cinco animais preservados. HTML/ZIP entregues, integração ao GitHub pendente. Ver checkpoint mestre.

## CP-2026-11-28-20
Campo 12 local: banco de sementes C/N, polinização funcional, maturação, dispersão e germinação condicionadas ao ambiente. 58 verificações Chromium, dois cenários anuais comparativos e regressões anteriores. HTML/ZIP entregues, integração funcional ao GitHub pendente. Ver checkpoint mestre.

## Acervo ecológico | Raposa, fauna aquática e floresta
Fontes Gemini 692156.jpg, 692157.jpg e 692158.jpg, WebP 1536×1147 cada. Extraídos 40 sprites RGBA em células 416×416, sem redimensionamento, três atlas e 11 grupos: raposa 12 (marcha 4, corrida 4, farejar 2, alerta 2); rã/girino/peixe/lagostim 4 cada; recursos vegetais 12 (bolota, noz, sâmara, pinha, quatro estados de amora, germinação de bolota, mudas de carvalho e bordo e samambaia). Limpeza magenta, preservação de componentes próximos, pivôs provisórios terrestres [208,400] e aquáticos [208,208] para girino/peixe; preservar deslocamentos relativos da prancha por linha. Corrida carece de fase estendida, poses repetidas e biomecânica pendentes. Taxonomia de fauna aquática e flora candidata não validada; pinha não equivale a semente comestível e raízes de mudas requerem oclusão no terreno. QA real: 204 verificações gráficas e 42 testes Chromium 144.0.7559.96 offline em viewport móvel, zero erros JS e solicitações externas. HTML Ilha_Viva_Ecossistema_Assets.html SHA-256 532d0cea1712720c4065c4ec4204d60610aa4c81f95c76f13f5342e6923c9bdd; ZIP Ilha_Viva_Ecossistema_Assets.zip com fontes, PNGs, atlas, manifesto, scripts e QA. Total acumulado de candidatos 221, sem contar cenário/protagonista. Não integrado ao Campo 12, binários locais, nenhuma nova espécie simulada nem teste físico Android. Próxima prioridade: integração causal do acervo, com dieta e predadores sem duplicação de massa, habitats aquáticos e recursos florestais contabilizados; não gerar novas pranchas indiscriminadamente. HTML primeiro, Godot posterior.

## CP-2026-11-29-21 | Campo 13 local: fauna florestal e sementes arbóreas
Base Campo 12 local CP-20. HTML Ilha_Viva_Campo_Continental_13.html, 2218997 bytes, SHA-256 816542eea72139f377c4880b410db2d4fa28e6c952f0b0560499c1e85bb7221c. ZIP Ilha_Viva_Campo_13_Continuidade.zip contém HTML 12/13, forest.js, build/test Python, atlas 192×96, fontes ZIP fauna lote 02, cardeal e ecossistema, QA e capturas. Quatro indivíduos novos (dois esquilos, dois cardeais), total nove vertebrados, oito polinizadores funcionais preservados. Estoques mastC/N e cacheC/N kg/m², inicialmente zero. Produção sazonal agosto–novembro por proxy de assimilação de C atmosférico e débito N mineral, não crescimento/estoque de árvore individual. Arte bolota candidata marca recurso, não taxonomia. Esquilos enterram no local visitado e recuperam reservas; transporte interparcelas pendente. Cardeais consomem sementes herbáceas, com débito explícito no balanço do banco. Retorno de matéria orgânica e respiração contabilizados. Fome individual, dieta incompleta, sem sede, reprodução, metabolismo corporal, mortalidade, predação. Voo direto entre pousos com poses candidatas de decolagem, não física de voo. Rotas terrestres verificadas adicionalmente a cada 0,25 px, segmentos inválidos interrompidos; pode parar em vez de recalcular imediatamente. Parâmetros sintéticos. Fontes: https://content.govdelivery.com/accounts/MEDACF/bulletins/32ce5bb ; https://www.allaboutbirds.org/guide/Northern_Cardinal/lifehistory ; https://research.fs.usda.gov/silvics/white-oak . QA Chromium 144.0.7559.96 offline: 25 verificações, 365 dias e 90 dias determinísticos em duplicata, migração, saves, conservação e rotas, zero erros JS/requisições externas. Produção 1,532266596 kg C, armazenamento 0,297589762, recuperação 0,281210226, consumo arbóreo 1,498523274 e herbáceo 0,662593489 kg C; estoque arbóreo próximo de zero ao final. Resíduo máximo 1,29603e-11 kg. Não somar armazenamento e recuperação ao consumo; transferências internas. Sem regressão histórica completa, Android físico ou calibração. Código integrado e binários permanecem no pacote local, registro documental não significa sincronização funcional. Próximo: recursos frutíferos, dispersão real por transporte, reprodução/mortalidade animal e predadores, depois habitat aquático; consolidar código e assets no checkout. HTML primeiro, Godot posterior.

## CP-2026-11-30-22 | Campo 14 local: predação e frutos
Base Campo 13 integral. HTML Ilha_Viva_Campo_Continental_14.html: 2251580 bytes, SHA-256 1f28430d301b323ae4c04c71f726f359636abb1af67b8d777dcde8b160e3f37d. ZIP Ilha_Viva_Campo_14_Continuidade.zip: 5852732 bytes; base13, HTML14, build/test, predator.js, atlas 320x80, 12 recortes originais selecionados de Animais RPG e capturas. Um indivíduo raposa-cinzenta integrado com busca oportunista, repouso, caminhada, captura probabilística após chegada, fuga condicional da presa em rota acessível, consumo de carcaça e frutos. Dois coelhos existentes passam a possuir estoques iniciais explícitos de 0,18 kg C e 0,045 kg N por indivíduo; mortos deixam de agir e não reaparecem. Frutos sazonais por proxy de assimilação de C atmosférico e débito N mineral, sem biomassa arbustiva independente. Retorno da matéria ao solo registrado, balanço animal separado. 23 verificações Chromium 144.0.7559.96 offline, 365 dias e 90 dias determinísticos, migração e save, navegação da raposa, 127 sprites do protagonista preservados, zero erros JS ou requisições externas. Build reproduzido byte a byte. Resultado anual: 5 tentativas, 2 capturas, 3 insucessos; 0 coelhos vivos ao final; 4,926306152 kg C de frutos produzidos, 3,618493251 consumidos, 1,307812902 decompostos; 0,342142366 kg C de carne consumida e 0,017857634 decomposta; resíduo máximo de balanço 1,146378131e-11 kg. Fome da raposa chega a 100%, sem mortalidade própria pois não há estoque corporal ou metabolismo completo; 182 dias finais sem ingestão modelada. Valores experimentais, não calibrados; sem perseguição contínua ou carcaça visual independente; fuga condicional, pose de frutos aproximada; sem Android físico nem regressão histórica completa. Fontes https://cpw.state.co.us/species/gray-fox e https://www.canada.ca/en/environment-climate-change/services/species-risk-public-registry/recovery-strategies/grey-fox-2018.html . Próximo: reprodução e ciclo vital, nascimento com transferência de biomassa, recuperação populacional sem respawn gratuito, reserva corporal e mortalidade por fome, dieta diversificada e depois ambiente aquático. HTML, código e binários integrados permanecem no pacote local, não sincronizados integralmente no GitHub.

## CP-2026-12-01-23 | Campo 15 integrado

A base leve CP-22 foi importada e recompilada com hash idêntico. O Campo 15 usa ciclo vital individual dos coelhos, reservas e mortalidade da raposa e forrageio local com memória curta. Gestação, nascimento, crescimento e carcaça transferem estoques explícitos de C e N. O jogo mantém o mapa, os controles, o manejo e os sprites da base.

Build HTML offline e evidências em `runtime/campo-continental`. Ver [[CAMPO_15_RELATORIO]] e [[checkpoints/CP-2026-12-01-23]]. Próximo marco previsto é água doce com temperatura, oxigênio e recursos finitos. A sustentabilidade alimentar da raposa continua em aberto.

Campo 16 deve validar oxigênio dissolvido e balanços aquáticos antes de adicionar reprodução de raposas.


## CP-24 | Campo 16 em implementação integrada

Módulo `runtime/campo-continental/src/aquatic.js`: sete trechos do riacho, água em L, O₂ em g, C/N em kg, temperatura, entradas externas explícitas, advecção de água/O₂/N, algas, detritos, decomposição aeróbia, evaporação e troca gasosa. Tick diário integrado, painel por linha do mapa e migração de saves Campo 15. O modelo de lagoa é cenário unitário, não mapa jogável. Coleta continua no sistema terrestre anterior, sem conexão com a vazão aquática. Parâmetros sintéticos, sem calibração; sem peixes, pesca, lago visual ou gelo. Modelo executado em V8 nesta sessão: 4810 verificações, 730 dias determinísticos, resíduo máximo 3.3178366720676422e-9 (unidades por balanço); sintaxe do código integrado compilada. Node CLI, HTML 16 e Chromium 16 ainda não verificados nesta sessão; workflow atualizado para gerar e testar, mantendo HTML 14/15. VERSION e último build oficial permanecem Campo 15 até evidência do novo build. Próxima ação: verificar CI, publicar HTML 16, conectar hidrologia/coleta e desenvolver lago/peixes após validação. Preservar os 135 PNGs e investigar extinção no Campo 15.

Referências: https://www.usgs.gov/water-science-school/science/dissolved-oxygen-and-water e https://www.epa.gov/national-aquatic-resource-surveys/indicators-dissolved-oxygen .


## CP-25 | Campo 17, legibilidade e oficina de sprites

Prioridade do usuário: HTML realmente jogável, mapa organizado e arte em paralelo à ciência. UI em quatro abas (Fazenda, Animais, Mapa, Caderno), joystick sobre o cenário, HUD de localização e dicas, controles de tempo separados; relatórios técnicos recolhidos. Mapa de orientação com posição e câmera. Removida duplicação visual dos canteiros e reduzido ruído de grama/decorativos na sede; água visual vinculada ao estoque aquático do trecho, sem alterar coleta ou balanços. Nenhum sprite aprovado alterado; mapa/colisões existentes preservados. art/review.py gera catálogo offline de 135 PNGs com hashes e três candidatos autorais (taboa, junco e boia) não integrados, para revisão. Não há pesca funcional nova. Campo 16 confirmado verde pelo Actions run 46551209035; Campo 17 sintaxe JS validada, build e regressão Chromium pendentes. Workflow reproduz baseline 16 em checkout separado, testa 14/15/16/17 e publica HTMLs de teste como pré-release (não lançamento comercial). VERSION oficial não alterado até validação. Próximo: avaliar screenshots, aprovar lotes de sprite e reconstruir bairros/biomas com rotas, interiores, atividades, NPCs e transição de regiões; resolver equilíbrio fauna antes de adicionar predadores. Não transformar mundo inteiro num único canvas.


## CP-26 | Campo 18: correções de continuidade visual e fuga

Feedback do jogador: sprites piscam/desaparecem, mapa sem organização, falta de interiores e comportamento de fauna indiferente a predadores. Implementados preload de todos os quadros originais HERO, fallback de quadro carregado/último quadro, diagnóstico, atualização da parada, animação contínua durante a janela de rotas, correção de índice florestal, galos parados e marcha visual após fim de deslocamento. Coelhos tentam aumentar distância do predador com rotas navegáveis; rota de fuga após caça é concatenada em vez de sobrescrever; esquilos e cardeais interrompem alimentação próxima à raposa. Parâmetros experimentais, comportamento diário e sem reação em tempo real ainda; galinhas/vaca não receberam fuga nesta revisão. Não declarar piscar resolvido em Android até teste do usuário. Campo 17 aprovado no Actions run 46552414738. Campo 18 sintaxe JS verificada; regressão Chromium/build pendente. Interior contínuo por ocultação de telhado e planejamento regional definidos como prioridade na missão Codex; nenhum interior funcional novo nesta revisão. Nenhuma nova arte aprovada. Manter saves, pivôs, atlas e balanços. VERSION oficial permanece até validar. Ver [[MISSAO_CODEX_CAMPO_19]].

## CP-2026-12-01-27 | Campo 19

Quatro interiores no mesmo mapa, com entradas livres, geometria de paredes e móveis, e corte da cobertura apenas na construção ocupada. A fazenda ganhou acessos entre caminho principal, horta, quintal, pasto e abrigos. O riacho recebeu juncos e taboas da oficina. Atlases originais preservados.

A interface aguarda o fim da rota visual antes de outro avanço de dia. Os atlas de cenário ficam em cache, a direção no analógico tem histerese e as mudanças de população são apresentadas durante a janela de movimento. A fauna reage a distância, visibilidade e fome, com perseguição em subpassos, fuga, voo, abrigo e recuperação do alerta. Ver [[CAMPO_19_RELATORIO]] e [[checkpoints/CP-2026-12-01-27]].

## CP-2026-12-01-28 | Campo 20

Continuação da missão Campo 19 sobre `badbcab`. A fachada oblíqua da casa e do celeiro usa profundidade por coluna derivada da planta. O zoom mantém a mesma rota em exibição. A raposa pode investigar o último ponto observado por dois dias simulados. A versão mantém o mapa, os quatro interiores e os saves do Campo 19. Veja [[CAMPO_20_RELATORIO]] e [[checkpoints/CP-2026-12-01-28]].


## CP-29 | Godot nativo M01
Jogador autorizou migrar agora: ainda percebe raposa piscando no Campo 20 e faltam muitos sprites/conteúdos. Godot torna-se engine principal, HTML Campo 20 (SHA256 a32b1068b5677d76ef4966cf044ed346a569a0fca7aae6d3ba8f6356ae1aa86a) preservado como referência de comportamento e testes. Projeto godot/ em GDScript, Compatibility, Godot 4.6.3 fixado; importador de dados reproduz geometria, 135 PNGs, atlas e pivôs, chão inicial, quatro interiores e animais estáticos. Cena, movimento CharacterBody2D, Y-sort, câmera e controles móveis; sem ecologia nativa, sem save, agricultura ou gameplay equivalente ainda. Workflow independente prepara projeto editável, valida headless e exporta APK debug arm64 se SDK/templates funcionarem. Compilação pendente, nenhuma validação física Android. Foco imediato: paridade visual, portas e raposa, depois simulação e sistemas existentes; lotes de sprites e conteúdo em paralelo. Preservar VERSION Campo 20 enquanto M01 não é validado.


## CP-30 | Godot M02: fauna nativa e correção de SDK
M01 importou 135 PNGs, abriu no Godot 4.6.3 e passou smoke headless; projeto ZIP publicado em Actions 46562621398 artifact 15446876044. APK M01 falhou exclusivamente na etapa SDK: sdkmanager ausente do PATH (exit 127); download e SHA dos templates passaram. M02 adiciona setup-android, publicação do ZIP independente de APK, pacote Android M02 distinto para evitar conflito de chave debug descartável. Importador extrai quadros dos atlas de fauna, valida alfa e limites, mantém escala/pivô de piso e PNGs originais. Raposa usa pose estável em repouso (não alterna poses incompatíveis); nós CharacterBody2D persistentes, cache de textura, animação por distância, física e detecção por raio, alerta, fuga, espreita, investigação e perseguição local. Sem morte, alimentação real ou balanços nativos ainda: comportamento M02 é protótipo, não o motor científico Campo 20. Smoke novo verifica quatro portas por consulta de colisão, visibilidade, 180 frames de física e ausência de recursos faltantes; execução pendente. Não declarar correção definitiva de piscadas nem teste físico Android. Prioridade M03: relógio e módulos ecológicos GDScript com testes de paridade, estado e saves, calibração e novos sprites aprovados em lotes. VERSION Campo 20 preservado.


## CP-31 | Godot M03: água nativa e evidência visual
M02 passou importação e smoke headless em Actions 46563076432; ZIP publicado. M03 porta o modelo aquático do Campo 20 em GDScript puro, com fixture JS de 730 dias de clima sintético e cinco checkpoints de paridade (stocks, temperatura, sombra e ledger). Botão Dia +1 • água avança apenas o cenário de teste hídrico, sem afirmar relógio/ecologia global. Dados de terra, agricultura, inventário, saves e metabolismo de fauna ainda não portados. Pipeline Xvfb renderiza o jogo real em GL Compatibility, captura fazenda, 4 interiores e sequência de 3 imagens da raposa; publica PNGs e ZIP, com validação de dimensões e variedade de cores. Capturas são desktop Linux, não aparelho Android; posições de câmera de QA, não mockups. Testes M03 e exportação pendentes. Preservar Campo 20 como oráculo e continuar portando sistemas; sprites adicionais ainda necessários.


## CP-32 | Retomada vigente
**Vigência CP-32 | Godot M03 validado em CI.** A autorização de migração imediata substitui instruções anteriores de desenvolver em HTML. Godot é a engine principal; Campo 20 é referência imutável de regressão, não runtime. Consultar [[ROTEIRO_MESTRE_GODOT]] para tarefas, prioridades e gates. Vale do Amieiro, cenário rural fictício dos EUA inspirado nos Apalaches. Não reiniciar o projeto.
M03: código 06f76e59cfb76450aa6a3dd5a28c272e3a5486da; Actions 46563471519 e regressão HTML 46563471368 aprovados. 135 PNGs originais, 127 texturas de protagonista, 319 camadas, 7 espécies/67 quadros, 10 animais em movimento, 1870 desenhos sem quadro faltante no smoke, 4 interiores. Água doce: 730 dias, 385 comparações JS/GDScript, erro máximo 7,28e-12. Oito capturas reais Linux/Xvfb, APK debug ARM64 29480369 bytes assinado e ZIP editável. Android físico e avaliação visual ainda pendentes. Release https://github.com/yphelipe/Ilha-Viva/releases/tag/godot-m03-06f76e59 .


## CP-36 | Godot M04 concluído localmente
Feito: relógio, calendário, estações, dia/noite, clima, persistência, água no tick, solo/flora/horta/inventário com paridade, fauna ligada aos estoques, investigação da extinção, piscada medida, mapa da horta e estações. Pendente: publicar a branch e rodar o CI (bloqueio 403), teste no S23 e revisão visual.
Próximo, M05: fenologia, decomposição detalhada, frutos e mastro, rebanho com balanço de pasto, novas culturas e ferramentas, lotes de sprites (Gemini/PixelLab com crédito) e TileMapLayer.

## CP-37 | Godot M05 concluído localmente
Feito: marcha sem deslizamento (testada), rig procedural de 6 espécies, ecologia sustentável com matriz plurianual, arte e cenário em camadas, lanternas e sombras. Pendente: CI do M05, revisão humana de arte, S23.
Próximo, M06: fisiologia e ciclos vitais, cardeal e vistas S/N faltantes, economia de ração, interiores e NPCs, TileMapLayer e chunks.

## PF-36 | Continuidade de execução, 05/12/2026

O ciclo de compras/reservas/retirada, o prazo, as encomendas e o encerramento de áudio foram tecnicamente validados em `93baa61f`. Integrado `47589050259` e diagnóstico `47589050280` aprovados, APK/projeto com hashes conferidos e V1/V2 confirmadas nas dez capturas finais. A falha intermediária e as provas negativas continuam preservadas. Consultar [[checkpoints/CP-2026-12-05-PF36]] antes de retomar.

1. Tratar PF-36.9/10: foco visual do modal em 780×360 e ícone apropriado para a vaca, reaproveitando assets aprovados.
2. Avaliar o primeiro dia completo e realizar playtest no S23 quando disponível, incluindo toque, rolagem, áudio e recarga de save.
3. Preservar e tratar as pendências cumulativas de oclusão, arquitetura, personagens/fauna, interface e autonomia regional.
4. Produzir arte somente pelos gates PixelLab vigentes, após conciliação; não ampliar mapa para substituir a consolidação da base.

## PF-37 | Continuidade de execução, 05/12/2026

Fonte `3ff8d3c`: correções modais, sono, moradores, identidade da madeira, produção por cultura, ícone bovino e legenda da porta. Integrado e diagnóstico concluídos, APK e projeto conferidos. As provas locais, imagens e a distinção entre primeira tentativa e fonte final ficam em [[checkpoints/CP-2026-12-05-PF37]]. Preservar também os resultados PF-36.

1. PF-38: observar uma galinha comprada, sem movê-la artificialmente, desde a entrega até abrigo, cocho e consumo. Comparar simulação observada, passagem da noite, LOD e recarga, preservando matéria e recursos reais.
2. Investigar a continuidade do manejo antes de afirmar saúde ou produção sustentada. O teste de modelos PF-37 termina sem galinhas no dia 136 e não conduz seus nós até a ração.
3. Se for necessário recuperar saves antigos já inválidos pela venda de madeira, exigir evidência suficiente de histórico ou backup. Não afrouxar a identidade de matéria para aceitar discrepâncias.
4. Manter os gates físicos do S23, avaliação humana, arte/animação, oclusão específica e limites regionais. Testes técnicos e capturas não atribuem nota de diversão ou equivalência à referência.
5. Corrigir PF-37.V5 no mesmo trabalho de manejo: o aviso “com sede” encobre a quantidade do cocho em 640×360 e 780×360. Comparação com a base confirma composição preexistente; preservar as imagens e exigir legibilidade das duas informações.
