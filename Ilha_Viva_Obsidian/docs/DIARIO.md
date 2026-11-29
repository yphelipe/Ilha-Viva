# Diário de desenvolvimento

> **Vigência 27/11/2026 | CP-2026-11-27-01:** região continental fictícia dos EUA, piloto Apalaches, expansão por ecorregiões; Madagascar/Amazônia são históricos. Mundo autônomo e ciência integrada, protagonista preservado. M48-A parcial: célula de solo experimental implementada; novo HTML ainda não existe. Retomar por [[CHECKPOINT_CONTINUIDADE]] e [[AMBIENTACAO_EUA]]. As notas anteriores conflitantes são histórico.


> **Histórico v0.29 (26/11/2026, superado):** Madagascar substitui a ambientação amazônica e qualquer perfil climático anterior. A ilha oceânica fictícia terá biomas regionais, mapa gigantesco expansível e simulação científica offline. A especificação [[docs/MADAGASCAR_v0.29]] prevaleceu naquela versão. Protagonista aprovado preservado; traje de frio pendente (versões rejeitadas não usar). Nenhum código ou arte alterado nesta revisão.

[[INICIO]] | [[DECISOES]] | [[QA_SPRITES]]
## 2026-11-26 • Pré-produção e laboratório
- v0.1: GDD inicial de fazenda, ecossistema integrado, arte própria, pesquisa e regressão.
- v0.2: HTML antes de Godot; IA adaptativa; história com final e pós-jogo.
- v0.3: autonomia mundial obrigatória.
- v0.4: conceito de ilha viva aprovado, planejamento inicial para Claude Code; posteriormente usuário determinou validação HTML aqui primeiro.
- Protótipo HTML 01: simulação inicial e arte experimental rejeitada visualmente. Relatório anterior informou 156 colheitas, 333 transações, 60 ovos em 30 dias e 11 verificações; não reexecutado nesta entrega. Salvar/carregar pendente de verificação.
- Arte: base masculina aprovada, caminhada, regador, descanso/água, corrida, machado e foice; versões com chapéu/roupa diferente rejeitadas e excluídas do catálogo. Corrida com fundo não transparente substituída.
- Laboratório 01: primeira revisão visual. Usuário pediu melhoria da enxada e dois nados.
- Laboratório 02: novas folhas integradas no HTML offline, renderização headless não concluída. Aguardando validação visual. Ver [[QA_SPRITES]].
- v0.5: consolidação Obsidian, GDD e catálogo, registro de pendências técnicas, sem alterar sprites ou builds existentes.

## Modelo para cada próxima entrega
Data, versão, objetivo, arquivos alterados, decisões, fontes, testes executados/resultados, evidências, falhas, próxima ação. Diferenciar declarado, reproduzido e aprovado visualmente.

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

## 2026-11-26 | v0.8
M02-A: criado campo experimental e atlas original; 10 testes Node aprovados e testes Chromium executados. Aguardando aprovação visual. [[GRAMA_VIVA]]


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

## Checkpoint v0.17 | Laboratório 08 (26/11/2026)

Base: HTML 07 enviado pelo usuário. Preservados os atlas Original 02 e Top-down 07 e todas as imagens anteriores. Novas versões candidatas na variante Top-down 08.

- Enxada (capinar), machado e foice: seis poses laterais originais geradas para esta revisão (direita e esquerda espelhada), pivô de apoio e cadência variável. Frente/costas conservam três poses do 07, com ajuste de cadência. A orientação do fio, consistência visual e realismo ainda dependem de aprovação. O machado novo representa golpe descendente, não valida corte de tronco em pé.
- Dormir na mata: pano anterior preservado. Dormir na cama: duas poses de repouso com remoção manual do pano e cama como camada independente, provisória; não há animação completa de deitar na cama.
- Entrada/saída com roupa: cinco poses (inclui pose seca). Sem camisa, calça e descalço: seis poses novas. Saídas usam sequência inversa, provisória; transições param no último quadro e podem ser repetidas. Margem do rio ilustrativa no visor, não sistema físico de água.
- Não foram alteradas as animações de locomoção e natação já existentes. Não foi enviado ao Claude Code nem migrado para Godot.
- QA Chromium: 163 verificações aprovadas de seleção, direção, bloqueio de deslocamento, movimento e conclusão/reinício das transições; sem erros de JavaScript observados. Abertura file:// bloqueada pelo ambiente; teste executado carregando HTML diretamente no navegador em viewport mobile. Android real e avaliação artística pendentes.
- Fonte nova PNG com alfa real, 24 recortes sem divisões cruzando pixels de alfa >128. Recortes e relatório versionados.

[[QA_LAB08]]


## Checkpoint v0.18 | 26/11/2026
- Enxada: nova folha de 6 poses por direção aprovada visualmente pelo usuário; integração final ainda depende de QA.
- Machado: usuário rejeitou a orientação da lâmina. A tentativa seguinte também mantém o fio orientado para baixo no impacto lateral. Não promover nenhuma dessas folhas a arte oficial. O fio deve tocar a face do tronco, não a lateral cega da cabeça do machado. Validar com alvo visível e pés estáveis.
- Água: entrada automática sem camisa e descalço, mantendo calça; roupa normal restaurada em terra firme. No gelo, natação e troca de roupa bloqueadas. Roupa de frio ainda pendente.
- Laboratório 09 é experimental e não é uma entrega aprovada. Preservar a versão 08 e demais artes sem alteração.

## v0.19 | Laboratório 10 | 26/11/2026
- Enxada aprovada em seis poses por direção, mantida sem alteração.
- Machado: edição localizada da cabeça metálica nas poses de impacto lateral e de costas; 6 quadros laterais/de costas e 7 frontais anteriores. Não houve redesenho do protagonista. A orientação frontal e a biomecânica completa ainda exigem validação visual.
- Água líquida: entrada automática sem camisa e descalço, saída restaura camisa e botas; versões manuais mantidas para revisão. Gelo no laboratório bloqueia entrada e natação; não representa espessura ou resistência do gelo.
- Neve é opção em avaliação, não aprovada. Se escolhida, roupa térmica automática por condições ambientais; reutilizar identidade e animações, não redesenhar personagem. Neve e congelamento de rios são fenômenos distintos; a simulação final deverá considerar temperatura persistente e correnteza. Nenhum traje de inverno criado nesta versão.
- QA Chromium via conteúdo HTML: 212 verificações de ação/direção, travessia, gelo e bloqueio de deslocamento; nenhum erro JavaScript observado. Não valida naturalidade do desenho nem execução no Android real.
- Próximo: aprovação visual do laboratório pelo usuário antes de avançar aos assets do ambiente.


## 26/11/2026 | v0.20
Auditoria visual solicitada pelo usuário. Comparação de sprites em quatro direções; divergências registradas em [[QA_VISUAL_v0.20]]. Laboratório 10 e artes preservados.


## v0.21 | Laboratório 11 | 26/11/2026
- Caminhada mantida byte a byte como referência-mestre. 83 quadros de corrida, enxada, machado e foice ajustados diretamente: aproximação cromática seletiva por direção à caminhada; escala constante por direção; correção de pivôs por medição visual. Corrida lateral: alcance horizontal das pernas reduzido gradualmente em até 12%, sem novas poses.
- Enxada mantém seis poses em quatro direções e a cadência da v10. Machado e foice mantêm poses e cadências anteriores. Nenhum redesenho de rosto/cabelo; diferenças de desenho anatômico ainda podem existir. Não houve validação biomecânica completa.
- Demais animações, arquivos de origem e versões antigas preservados. V10 selecionável no HTML com travessia automática. Neve permanece em avaliação, sem roupa de inverno nova.
- QA: 581 verificações estáticas (incluindo comparação de bytes, contagens, transparência e pivôs) e 289 no Chromium em viewport móvel. Seleção, avanço de quadros, bloqueio de deslocamento nas ferramentas, entrada automática sem camisa, restauração da roupa e bloqueio pelo gelo. Sem erros JS. Aprovação visual e Android físico pendentes.
- Status: candidato, não promover a arte final nem migrar para Godot/Claude Code até aprovação. Ver [[QA_VISUAL_v0.21]].


## v0.22 | Ferramentas na mesma prancha
- Referência artística direta: foice da v0.21, preservada integralmente no laboratório.
- Prancha compartilhada: 67 quadros (18 foice, 24 enxada, 25 machado), células 128 × 128, pivô (64,101), transparência alfa e quatro direções.
- 49 quadros de enxada/machado ajustados a partir dos desenhos existentes: proporção por direção, cores quentes e azuis aproximadas à paleta da foice, pivôs uniformizados. Cadência e ordem preservadas.
- Candidata gerada descartada por inconsistência de orientações e lâmina. Sem substituir o personagem-mestre.
- A prancha exportada inclui as três ferramentas; o laboratório preserva a renderização anterior exata da foice e usa os novos quadros normalizados nas duas outras ferramentas.
- 187 verificações no Chromium, via conteúdo HTML carregado na página (acesso file:// bloqueado no ambiente). Posição fixa, todas as poses, versões 11/12, rio, roupa e gelo. Sem erros de JavaScript.
- Aprovação visual pendente: identidade anatômica não é necessariamente idêntica entre as folhas de origem. Nenhuma migração Godot/Claude Code.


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


## 26/11/2026 — v0.26
Laboratório 13: vestuário automático, sem gelo, 70 testes de navegador aprovados. Ver [[VESTUARIO_FRIAGEM_v0.26]].

## 27/11/2026 | CP-2026-11-27-01
Mudança continental registrada; célula de solo experimental já implementada em commits anteriores c1385aa e 6422b75, 4.387 verificações em 1.095 dias sintéticos na sessão anterior (não reexecutadas). Nesta entrega documental, checkpoint mestre e snapshot, regras de continuidade e GDD alinhados. Sem código, sprites, build ou testes novos. Próximo: M48-A espacial e HTML continental. [[CHECKPOINT_CONTINUIDADE]].

## Biblioteca de skills | CP-2026-11-27-02
Ler `Ilha_Viva_Obsidian/docs/SKILLS_PROJETO.md` e `.agents/skills/` antes de cada missão. Seis skills iniciais versionadas: pixel art rural, animação biomecânica, pesquisa ecológica, motor científico, IA autônoma e QA/build/continuidade. Atualizar procedimentos com aprendizado comprovado e regressões; criar skills novas quando houver necessidade reutilizável. Não assumir descoberta automática. Preservar pixel art autoral, realismo, escala e protagonista. Nesta revisão, somente documentação/procedimentos; M48-A continua parcial, sem novo HTML, arte ou testes executados.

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

## Preparação de fauna | Cervo, após CP-15
Prancha integral Gemini 691735.jpg (WebP, 1536×857), 24 quadros laterais em quatro grupos de seis: pastar, beber, repousar, correr. Recortes RGBA 256×224, pivô 128×218, fundo branco removido, baseline comum por linha. 52 verificações de arquivos e 5 do visualizador em Chromium 144.0.7559.96 offline. Pacote local Ilha_Viva_Cervo_Assets.zip contém PNGs, atlas, manifesto, fonte, script, QA e visualizador HTML. Repouso pouco variável; corrida e continuidade biomecânica não aprovadas. Falta prancha integral de marcha frontal, traseira e lateral (opção B anterior); não usar captura. Ainda não integrado ao Campo 07, nenhuma fauna nova simulada nesta entrega. Binários permanecem nos anexos, não no GitHub. Próximo: curadoria da marcha e integração do cervo com necessidades reais e escala coerente; preservar arte e HTML existente.

## Fauna lote 02 | Curadoria e qualidade das próximas gerações
Fontes integrais Gemini 691743.jpg (esquilo), 691744.jpg (coelho), 691745.jpg (insetos), todas WebP 1536×857. Preparados 70 quadros RGBA em células 256×240 sem redimensionamento: esquilo 24, coelho 22 (excluídos quadros 2/3 de comer por vegetação sobreposta), borboleta 6, abelha 12 em duas sequências alternativas, libélula 6. 12 sequências candidatas; pivôs terrestres 128×230, voo provisório 128×150. 152 verificações de arquivos/organização e 6 de visualizador HTML offline Chromium 144.0.7559.96. Sem integração ao Campo 07, escala final, validação biomecânica ou Android físico. ZIP Ilha_Viva_Fauna_Lote_02_Assets.zip e visualizador Ilha_Viva_Fauna_Lote_02.html entregues no chat, binários ainda locais. Regra do usuário: melhorar contornos, aumentar resolução útil por sprite, evitar serrilhado grosseiro e blur; pedir menos quadros por prancha, máxima resolução nativa, fundo transparente ou magenta puro, mesma identidade e perspectiva, sem ampliação artificial. Preservar pixel art e revisar em escala real de gameplay; não usar suavização global. Adiar polimento dos sprites anteriores para avançar catálogo. Próximos: cardeal e vistas direcionais/poses faltantes, flora e estados de crescimento; integrar posteriormente em simulação causal, não decoração estática.

## Fauna lote 03 | Cardeal-do-norte
Prancha integral Gemini 691761.jpg, WebP 1536×652. 12 quadros RGBA em células 256×352, sem redimensionamento: seis poses de solo (repouso/salto/bicar) e seis de decolagem. Removido fundo magenta, ruído isolado e sementes desconectadas; pivôs provisórios [128,315] no solo e [128,220] no voo. Sequência não é ciclo de voo biomecanicamente validado; falta batimento completo. 26 verificações de arquivos/organização, 6 testes Chromium 144.0.7559.96 offline, zero erros JS e requisições externas. HTML Ilha_Viva_Cardeal_Animacoes.html e ZIP Ilha_Viva_Cardeal_Assets.zip entregues localmente, binários não sincronizados ao GitHub. Não integrado ao Campo 07. Total fauna candidata acumulada 106 quadros (24 cervo + 70 lote 02 + 12 cardeal). Próximo: flora funcional em pranchas menores, mesma identidade por estágio, sem cenário, alta resolução nativa e contornos limpos; priorizar plantas que forneçam alimento e abrigo, não decoração desvinculada. Polimento da fauna adiado conforme usuário.

## Flora lote 01 | Estágios de crescimento
Fonte Gemini 691766.jpg (WebP 1536×857). Preparados 15 sprites RGBA em células 320×304, atlas 1600×912, pivô provisório [160,294], sem redimensionamento e com limpeza de contaminação magenta. Três linhas de cinco estágios: trevo-branco, morangueiro-silvestre candidato (Fragaria sp.) e asterácea candidata sem identificação específica validada. A última linha mistura traços de serralha e dente-de-leão; não atribuir parâmetros de Sonchus ou Taraxacum sem correção artística. Referências morfológicas: https://cals.cornell.edu/weed-science/weed-profiles/dandelion e https://extension.umn.edu/natural-resources/forestry-and-wildlife/invasive-species/perennial-sowthistle. 49 verificações gráficas e 20 do visualizador offline Chromium 144.0.7559.96, sem erros JS/pedidos externos. HTML Ilha_Viva_Flora_Estagios.html e ZIP Ilha_Viva_Flora_Lote_01.zip entregues localmente; arte não integrada ao Campo 07 nem sincronizada como binário ao GitHub. Escala entre espécies e botânica ainda pendentes. Próxima geração: flora de sub-bosque, madeira e detritos em estágios de decomposição; menos elementos por prancha para resolução útil e contorno limpo. Integrar estados biológicos, não apenas sprites decorativos.

## Decomposição lote 01 | Curadoria de madeira, cogumelos e serapilheira
Fonte integral Gemini 691772.jpg (WebP 1536×1147). Preparados 12 sprites RGBA sem redimensionamento em células 400×416, atlas 1600×1248, pivô provisório [200,404], três grupos de quatro estágios: madeira caída, cogumelos candidatos sem taxonomia validada, serapilheira. Chroma-key e limpeza de contaminação das bordas; preservação de fragmentos desconectados acima do limiar de ruído. 52 verificações gráficas e 19 testes Chromium 144.0.7559.96 offline (estágios, zoom inteiro, comparação e layout móvel, zero JS errors/requisições externas). HTML Ilha_Viva_Decomposicao_Estagios.html e ZIP Ilha_Viva_Decomposicao_Assets.zip entregues no chat, binários ainda locais. Escala final e pontos de contato pendentes; estágio visual não implica duração, taxa de decomposição ou quantidade de matéria. Não confundir cogumelo com toda biomassa fúngica. Sem integração ao Campo 07 nesta etapa. Acervo candidato acumulado: 106 quadros de fauna, 15 estágios vegetais, 12 de decomposição. Próximo: integrar candidatos ao mundo jogável com estados causais; completar marcha integral do cervo e validar comportamento/escala antes de polimento final. Evitar novas pranchas indiscriminadas e preservar pipeline HTML.

## Animais domésticos lote 01 | Galinha e vaca Jersey
Fontes Gemini 691841.jpg (WebP 1536×1147) e 691842.jpg (WebP 1536×857). Preparados 24 quadros RGBA, 12 por animal, células 384×400 e 384×320 respectivamente, sem redimensionar a fonte. Pivôs provisórios [192,386] e [192,306], baseline comum por linha. Remoção do fundo magenta e componentes externos desconectados; despill limitado à borda. Galinha: caminhada 4, alimentação 4, repouso 2, asas abertas 2 (separadas no visualizador para não simular transição inexistente). Vaca: caminhada 4, pastoreio 4, repouso 4. Poses repetidas, contornos e biomecânica pendentes; apenas vista lateral, não escala final. QA local: 52 verificações gráficas, 9 testes Chromium 144.0.7559.96 offline, sem requisições externas ou erros JS. HTML Ilha_Viva_Domesticos_Animacoes.html e ZIP Ilha_Viva_Domesticos_Assets.zip entregues no chat; não integrados ao mundo nem sincronizados como binários. Acervo candidato fauna 130 quadros, flora 15, decomposição 12 (157 no total). Próximo: integração causal ao campo, complementar ciclo de vida doméstico com galo/pintinho/bezerro; limitar novas gerações e separar arte de regras de reprodução, dieta e manejo. Não inferir taxas biológicas a partir dos desenhos.

## Animais domésticos lote 02 | Galo, pintinho e bezerro
Fonte integral Gemini 691893.jpg (WebP 1536×1147). Preparados 12 quadros RGBA sem redimensionamento em células 384×416, quatro poses laterais de caminhada por animal; pivôs provisórios [192,404] e baseline comum por linha. Remoção de fundo magenta, componentes externos e despill limitado às bordas. 39 verificações gráficas e 9 testes Chromium 144.0.7559.96 offline, sem erros JS ou requisições externas. HTML Ilha_Viva_Domesticos_Lote_02.html (SHA-256 3860765fc5fd68f29683710dace24214f5ef426808ee88c89ceb2343e5093a45) e ZIP Ilha_Viva_Domesticos_Lote_02_Assets.zip entregues no chat. Poses repetidas, escala relativa e validação biomecânica pendentes; sem integração ao campo nem sincronização dos binários. Acervo candidato: fauna 142 quadros, flora 15, decomposição 12, total 169. Próxima curadoria sugerida: ovos, ninhos, comedouros e bebedouros com estados distintos, depois priorizar integração causal ao mundo em HTML. Não confundir arte de filhote com reprodução simulada.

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
