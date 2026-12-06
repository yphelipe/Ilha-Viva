# Game Design Document | Ilha Viva

> **Leitura vigente: PF-41, 06/12/2026.** **TESTADO_LOCALMENTE_CI_PENDENTE**, fonte `cac4bfb8da1f9d3878f1853468c29ac15a443d64`, Godot 4.6.3, M18-PF41. Estado e provas em [[checkpoints/CP-2026-12-06-PF41]].

## Contratos de circulação e leitura PF-41

As ruas devem respeitar as pegadas canônicas dos interiores. A simplificação visual do caminho só é aceita quando todos os segmentos mantêm a folga; construções não são deslocadas para acomodar caminhos inválidos. O morador percorre os vértices produzidos pelo modelo a 26 px/min, inclui o corredor da porta e pausa somente durante sua conversa. Carga reconcilia o estado apresentado; serviços pagos, necessidades, memória e relações permanecem preservados na migração do grafo.

Copas sobrepostas compõem a opacidade sobre o corpo do herói. Uma copa isolada conserva alfa 0,42; o limite composto vale depois da convergência. Ordem de profundidade, sólidos dos troncos, escala e arte permanecem no contrato existente. Testes de três posições não aprovam toda a floresta ou os estados transitórios.

CI da fonte publicada em execução: [nativo](https://github.com/yphelipe/Ilha-Viva/actions/runs/47685396738) e [diagnóstico gráfico](https://github.com/yphelipe/Ilha-Viva/actions/runs/47685396666). A conferência de capturas, projeto e APK PF41 ainda está pendente.

Manter abertas as 15 arestas globais com sólidos fora do corpus, PF40.A1 (assinatura e atualização preservando saves), PF39.L1/L2, marcha do cardeal, revisão humana/IV-21 e teste físico no S23. Zero gasto PixelLab; preservar Campo 20, escala, saves, artes aprovadas e a branch original do Claude.

> **Leitura histórica: PF-40, 06/12/2026.** **VALIDADO_TECNICAMENTE_COM_PENDENCIAS**, fonte `c8a4e2fa`, Godot 4.6.3, M18-PF40. Estado e provas em [[checkpoints/CP-2026-12-06-PF40]].

## Contratos de apresentação e continuidade PF-40

O relógio exibido trata resíduos de ponto flutuante na fronteira do minuto sem alterar o tempo do mundo, o calendário ou o save. A fixture temporal seleciona a velocidade pelo botão real, mantendo taxa e rótulo coerentes. PF39.V1/V2 estão implementadas e testadas localmente.

Carregar uma partida conserva o modelo salvo dos moradores e inicia seu relógio de runtime naquele instante. Posição visual, presença e quadro inicial correspondem à atividade carregada; tempo já representado no save não é reaplicado. Novo jogo usa a mesma reconciliação, o schema permanece 3 e as cinemáticas conservam o contrato de `snap()` sem argumento.

O QA de oclusão exige pontos válidos, persistência da evidência e ausência de defeitos, com os limiares anteriores. Seu recorte continua sendo fachadas isoladas; a composição de várias copas e a queixa visual histórica exigem prova própria.

<!-- PF40_CI_FECHADO -->
**PF40 validada tecnicamente com pendências.** CI nativo [47680466493](https://github.com/yphelipe/Ilha-Viva/actions/runs/47680466493) e diagnóstico [47680466540](https://github.com/yphelipe/Ilha-Viva/actions/runs/47680466540) concluídos para `c8a4e2fa`. Projeto, APK ARM64, hashes, fontes e paisagem `userLandscape` (11) conferidos; 43 logs distribuídos sem erros, 62 capturas reais catalogadas e fachadas com 309 pontos/zero defeitos. Evidências e limites no snapshot PF40 e em `qa/m18/pf40/ci-final/`. O certificado debug difere do PF39: atualização sobre a instalação anterior e preservação de dados no aparelho não foram validadas. Próxima frente: percurso dos moradores e copas sobrepostas; PF39.L1/L2, arte/IV-21, marcha do cardeal e S23 permanecem abertos.

> **Leitura histórica: PF-39, 06/12/2026.** Estado **VALIDADO_TECNICAMENTE_COM_PENDENCIAS**, fonte `5eb1aa10b9c754f100b9fd070be6a03b3e9f4467`, base `23f6ac57`, Godot 4.6.3. Estado e provas em [[checkpoints/CP-2026-12-06-PF39]].

## Contrato temporal implementado na PF-39

O tempo dos atores autônomos usa minutos de jogo. Animais, moradores e visitantes integram subpassos de 1/60 de minuto e mantêm o restante fracionário; deslocamento físico e fase da passada seguem a distância percorrida. Memória, estados e alimentação consomem o tempo efetivo, mantendo os débitos do cocho. O modelo dos moradores avança em ticks de dois minutos, preservando o resto, inclusive na virada do dia. Durações de visita informadas em horas são convertidas para minutos.

As comparações 1×/10×/60× cobrem pistas dirigidas e uma cena com galinha comprada, cocho real, herói/câmera dirigidos e outras espécies pausadas. A cena compara 16 minutos, mesma posição/distância, mesmo débito C/N e reservas dentro de 1e-7 kg. Não estabelece paridade coletiva de todas as interações. Entrada do jogador, câmera, diálogos e áudio conservam tempo real; posição e recursos permanecem no contrato de save existente.

<!-- PF39_CI_FECHADO -->
CI nativo [47613971682](https://github.com/yphelipe/Ilha-Viva/actions/runs/47613971682) e diagnóstico gráfico [47613971666](https://github.com/yphelipe/Ilha-Viva/actions/runs/47613971666) **aprovados para `5eb1aa10`**. APK ARM64, projeto editável, hashes, manifesto `userLandscape` (11) e capturas finais foram conferidos. Cena temporal **33/0 por largura**, com três imagens em 640×360 e três em 780×360; manejo PF38 **37/0 por largura**. O [APK PF39](https://github.com/yphelipe/Ilha-Viva/releases/tag/godot-m05-5eb1aa10) é a entrega técnica vigente. Evidências, escopos e limites estão no snapshot PF39 e em `qa/m18/pf39/ci-final/`.

**Próxima implementação:** PF39.V1/V2, rótulo do botão na fixture de captura e truncamento visual do relógio na fronteira do minuto; depois, percurso completo dos moradores e oclusão. **PF39.L1** mantém aberta a paridade coletiva nas fronteiras de dia/atividade e predação observada/LOD. **PF39.L2** recebeu uma amostra da cena normal com 11 animais e três moradores: 19,565 ms/quadro em média, durante 120 quadros headless em 60×; população ampliada, renderização e S23 continuam pendentes. Arte humana e IV-21 permanecem **Não verificado**. Zero gasto PixelLab; preservar Campo 20, saves, escala, artes e a branch original do Claude.

> **Leitura histórica: PF-38, 06/12/2026.** Fonte `23f6ac57`, Godot 4.6.3, M18-PF38. Estado e provas em [[checkpoints/CP-2026-12-06-PF38]].

## Contrato implementado na PF-38

Aves próprias buscam o cocho externo existente e o abrigo canônico por rotas. Comer exige acesso ao ponto real; abrigo climático exige posição interna, e proteção contra raposa também exige porta fechada. A cena usa colisores reais; o modelo isolado declara seu fallback geométrico. A alimentação usa minutos efetivos e completa a refeição iniciada até o alvo nutricional existente, sem complemento diário instantâneo. Posição e identidade persistem no save. O HUD mede o texto e separa verticalmente dinheiro, alertas e informação rural.

<!-- PF38_CI_FECHADO -->
CI nativo [47610398565](https://github.com/yphelipe/Ilha-Viva/actions/runs/47610398565) **aprovado para `23f6ac57`** em 06/12/2026 às 02h16, horário de Brasília. APK ARM64, projeto editável, hashes e manifesto exportado em `userLandscape` (11) foram conferidos. O manejo renderizado passou com 37/0 e seis capturas em cada largura, 640×360 e 780×360. O fechamento e os limites dos logs estão em [[checkpoints/CP-2026-12-06-PF38]]. O diagnóstico da fonte `a6fc4406` e a primeira falha da comparação temporal permanecem preservados no histórico.

Os testes direcionados cobrem recursos reais, rotas, alimentação, sono e save, com herói/câmera dirigidos. **PF-38.L1** permanece aberta para 1× versus 10×/60×; não pressupor equivalência em aceleração. Arte, S23 e experiência frente à IV-21 continuam **Não verificado**, sem elevar notas ou encerrar pendências históricas.

## Histórico preservado até PF-37

> **Leitura histórica: PF-37, 05/12/2026.** Estado da execução, evidências e próxima ação em [[checkpoints/CP-2026-12-05-PF37]]. As anotações de estado anteriores abaixo são históricas; não reiniciar o projeto a partir delas.

**Vigência CP-32 | Godot M03 validado em CI.** A autorização de migração imediata substitui instruções anteriores de desenvolver em HTML. Godot é a engine principal; Campo 20 é referência imutável de regressão, não runtime. Consultar [[ROTEIRO_MESTRE_GODOT]] para tarefas, prioridades e gates. Vale do Amieiro, cenário rural fictício dos EUA inspirado nos Apalaches. Não reiniciar o projeto.

> **Vigência 27/11/2026 | CP-2026-11-27-01:** região continental fictícia dos EUA, piloto Apalaches, expansão por ecorregiões; Madagascar/Amazônia são históricos. Mundo autônomo e ciência integrada, protagonista preservado. M48-A parcial: célula de solo experimental implementada; novo HTML ainda não existe. Retomar por [[CHECKPOINT_CONTINUIDADE]] e [[AMBIENTACAO_EUA]]. As notas anteriores conflitantes são histórico.




> **Histórico v0.29 (26/11/2026, superado):** Madagascar substitui a ambientação amazônica e qualquer perfil climático anterior. A ilha oceânica fictícia terá biomas regionais, mapa gigantesco expansível e simulação científica offline. A especificação [[docs/MADAGASCAR_v0.29]] prevaleceu naquela versão. Protagonista aprovado preservado; traje de frio pendente (versões rejeitadas não usar). Nenhum código ou arte alterado nesta revisão.

**Revisão documental CP-2026-11-27-01 • YNOVIQ Studios • Documento vivo**

## 1. Visão
RPG de sobrevivência rural de pixel art 2D numa região continental fictícia habitada, sobre reconstruir uma propriedade rural e estabelecer vínculos com uma comunidade que também está se transformando. A terra não é cenário: tem memória. O jogador observa, aprende, decide e colhe consequências. Realismo funcional sem transformar o lazer em trabalho repetitivo.

**Promessa:** cada estação conta uma história diferente porque o clima, a água, a fauna, a economia e as pessoas respondem umas às outras. O ciclo não acaba com o arco principal.

**Público:** fãs de farming/life sims, RPGs sociais e jogos aconchegantes; jogadores casuais e interessados em sistemas profundos. Protótipo HTML5 offline quando instalado/servido localmente; Android horizontal offline como prioridade final proposta; PC secundário. Single-player primeiro; sem serviços obrigatórios, FOMO ou monetização definida.

## 1A. Identidade vinculante: ecossistema vivo
O mundo existe antes, durante e depois da intervenção do jogador. Clima, hidrologia, solo, microbiologia, flora, fauna, sociedade e economia compartilham estados e fluxos; cada consequência deve ter causa verificável. A simulação distingue energia (dissipada) de matéria (transferida), com fronteiras e balanços explícitos. IA animal e humana respeita percepção local, memória, capacidade cognitiva, necessidades, objetivos e custos. O jogador mantém agência. Complexidade interna, simplicidade externa: evidenciar consequências por comportamento, paisagem e diálogo, sem obrigar o usuário a gerenciar fórmulas. Simular microrganismos em grupos funcionais, indivíduos próximos e coortes distantes com continuidade. A inovação será demonstrada por evidências e playtests, não alegada como inédita. [[AMBIENTACAO_EUA]] define arquitetura; [[CHECKPOINT_CONTINUIDADE]] define retomada obrigatória.

## 2. Pilares e não objetivos
- Ecossistema causal, compreensível, com recuperação possível.
- Liberdade econômica, social, estética e de rotina; sem caminho obrigatório único.
- Personagens autônomos, escrita natural, escolhas e consequências.
- Arte 100% autoral; sprites humanos proporcionais, não cabeçudos; animações legíveis.
- Mundo persistente, manutenção agradável, descoberta orgânica e progressão por domínio.
- Realismo seletivo: modelar o que cria escolhas, não todas as variáveis científicas.
- Não fazer clone, MMO, mundo infinito procedural, combate obrigatório, arte provisória publicada ou rotina excessivamente punitiva. Nenhum material de referência deve ser importado como asset.

## 3. Mercado e hipótese de diferenciação
| Referência | Aprendizado | Aplicação autoral |
|---|---|---|
| Harvest Moon / Story of Seasons | Afeto, calendário, vida rural | Vínculos e eventos comunitários com memória |
| Stardew Valley | Autonomia, exploração e progressão | Múltiplas especializações e objetivos de longo prazo |
| Fields of Mistria | Identidade, romance, eventos | Conversas em grupo, expressões, continuidade de assuntos |
| Roots of Pacha | Comunidade, ambiente e descobertas | Projetos coletivos, técnicas rurais e cooperação |
| Travellers Rest | Cadeias de produção | Ingredientes locais, processamento e comércio |
| Tiny Glade | Satisfação visual da construção | Paisagismo e composição orgânica, sem copiar sua arte 3D |

Dados de sucesso não garantem viralidade. Hipóteses testáveis: histórias emergentes compartilháveis, comparação visual da fazenda entre anos, animais reconhecíveis por personalidade e eventos ambientais memoráveis. Medir retenção consentida ou playtests locais, não viciar jogadores. Fontes em ../research/FONTES.md.

## 4. Mundo e ambientação
Região continental fictícia inspirada nos EUA; piloto proposto nos Apalaches/Blue Ridge e Ridge and Valley, expansão por ecorregiões. Vale agrícola com floresta temperada, pastos, rios, estradas, comunidades e relevo. Quatro estações regionais; neve, gelo e degelo condicionados ao clima. Espécies por ocorrência e habitat verificados. Consulte [[AMBIENTACAO_EUA]].

## 5. Ciclos de jogo
- Minuto: observar, selecionar ferramenta, agir, receber resposta visual/sonora e informação.
- Dia: planejar segundo previsão e agenda, cuidar dos animais e cultivos, negociar, socializar, explorar, descansar.
- Semana: planejar estoque, visitar mercado, acompanhar projetos, corrigir solo/pasto e compromissos.
- Estação: ajustar variedades e infraestrutura, festivais, clima variável, desafios e oportunidades.
- Ano: investimentos, renovação ecológica, histórias novas, desenvolvimento da comunidade e retrospectiva.

Tempo proposto: 28 dias por fase de calendário de jogo (provisório, independente da fase hidrológica); dia ativo 15–22 min reais, ajustável; simulação em ticks de 10 min de jogo. Menus podem pausar no modo solo, eventos e diálogos pausam quando necessário. Dormir não pula regras; executa a mesma simulação agregada. Não avançar tempo real com app fechado. Implementar antes de balancear.

## 6. Sistemas
| Sistema | Mecânicas e conexões |
|---|---|
| Agricultura | Preparar, semear, irrigar, cobrir solo, fertilizar, podar, colher, guardar sementes, rotação; crescimento depende de espécie, fase, água, temperatura e luz |
| Pecuária | Alimentação específica, água, abrigo, saúde, confiança, pasto, higiene, reprodução e produção; cada animal tem estado próprio |
| Meteorologia | Temperatura, umidade, vento, precipitação, nuvens, friagem, seca, tempestades e previsão probabilística; continuidade temporal |
| Hidrologia | Infiltração, drenagem, escoamento, nível hídrico e qualidade da água por zona; irrigação com capacidade limitada |
| Fauna | Polinizadores, pássaros, pequenos mamíferos, anfíbios, peixes, predadores compatíveis; atividade por hora, clima, habitat e alimento |
| Flora | Árvores, arbustos, gramíneas, flores, plantas aquáticas, fenologia e regeneração; sucessão simplificada |
| Pesca | Espécie, horário, estação, habitat, água, isca e esforço; estoque regenerável |
| Silvicultura | Corte, replantio, madeira, habitat, erosão; sem regeneração instantânea |
| Mineração | Recursos, ferramentas, segurança, suporte, luz, acesso gradual; exploração sem combate obrigatório |
| Produção | Conservas, queijos, pães, mel, tecidos e artesanato; insumos, tempo, qualidade, armazenamento |
| Economia | Oferta/demanda agregadas, sazonalidade, qualidade, contratos e feiras; limites para evitar inflação infinita |
| Construção | Casa, depósitos, galinheiro, curral, cercas, poço, estufa, irrigação e paisagismo; custo, tempo, manutenção |
| Personagem | Customização, energia, habilidades por uso, mochila, descanso, alimentação simplificada; modos assistidos |
| Relações | Confiança, afinidade, compromissos, lembranças, romance consensual entre adultos, família opcional |
| Comunidade | Projetos, reuniões, ofícios, conflitos, ajuda, serviços, celebrações; alterações visíveis |
| Jornal/guia | Previsão, registros, avisos, atlas, diário de cultivo, saúde animal e explicação causal |

## 7. Interações e UX
Joystick virtual com corrida opcional, ação contextual com alvo visível, barra rápida, mochila por categorias, mapa e diário. Controles PC via adaptador de input web; InputMap após migração. Não executar ferramenta no alvo errado; prever área, permitir cancelamento. Ferramenta muda alcance e qualidade, não quebra sem aviso; desgaste opcional a validar. Feedback imediato de sucesso/falha e causa. Ações repetitivas automatizáveis, lotes, alimentação coletiva, aspersores e ajuda contratada em progressão. Interface adaptativa, textos legíveis, vibração opcional, contraste e ícones que não dependam só de cor. Sem telas de diagnóstico na UI final.

## 8. Progressão e economia
Início: propriedade pequena, ferramentas simples, sementes e escolha de objetivos; baixo risco de bloqueio. Meio: especializações em horticultura, pecuária, pesca, apicultura, artesanato e gastronomia; cooperativa, irrigação, infraestrutura. Longo prazo: linhagens de animais, qualidade de produtos, paisagem madura, relações complexas e novas histórias. Sem riqueza automática por exploit de compra/revenda; moeda inteira, preços com limites, custos e estoques. Falhas têm alternativas: trabalhos remunerados, venda de excedente, ajuda de vizinhos, renegociação. Sem morte do jogador por errar uma rega. No perfil sobrevivência, riscos graves exigem avisos e recuperação justa.

## 9. Conteúdo e limites
| Etapa | Alvos de escopo (propostas, não promessas) |
|---|---|
| Slice jogável | 2 protagonistas base, 4 NPCs funcionais, propriedade e trecho da vila, 4 cultivos, galinhas, 1 espécie de polinizador, chuva/sol, 1 cadeia de venda, salvamento |
| Alpha | 4 estações, 12 cultivos, 3 animais domésticos, 8 NPCs, floresta e lago, pesca, construção e economia |
| Beta / 1.0 | ~24–36 cultivos, ~6–8 espécies domésticas, ~18–24 NPCs, zonas completas, arcos, festivais, fauna/ecologia rica; números condicionados à qualidade e orçamento |

Fora do slice: multiplayer, gerações completas de filhos, todas as raças, mapa imenso, eventos extremos complexos e automação agrícola avançada. Não anunciar conteúdo que não passou no gate.

## 10. Direção visual e áudio
Pixel art com proporções humanas estilizadas, 32 px por tile como proposta e sprites 32–48 px de altura útil. A grade organiza a lógica, não a aparência. Animar mãos, pés, ferramentas, água, folhas, olhos e animais; paleta controlada, iluminação consistente, sem efeito plástico. Trilha autoral por hora, estação e lugar, transições suaves, ambiência de vento/água/aves; SFX específicos por superfície, animal e ferramenta. Arte e áudio devem ter fonte editável e histórico.

## 11. Narrativa e identidade
Tema: pertencer a um lugar, aprender a cuidar da terra e lidar com mudanças coletivas. O personagem chega ao vale por uma escolha de vida e recebe oportunidade de assumir propriedade antiga da cooperativa; sem copiar a herança narrativa de referências. O conflito principal é a fragilidade do abastecimento e os interesses conflitantes sobre o futuro do vale. Veja NARRATIVA.md. Título público pendente; YNOVIQ Studios é a assinatura de desenvolvimento.

## 12. Potencial de compartilhamento e qualidade
Eventos emergentes com causalidade, composição visual antes/depois, registro de estações e diário de animais, modo foto sem HUD e pequenos relatos de descoberta. Testar se jogadores entendem as consequências e desejam contar suas histórias, sem prometer viralização. Critérios: retorno voluntário, clareza do primeiro dia, diversidade de rotinas, ausência de repetição excessiva, estabilidade e identidade visual. Todo sistema só é considerado pronto após pesquisa, contrato de dados, arte, implementação, testes e revisão manual onde aplicável.

## 13. IA adaptativa e narrativa persistente
O núcleo local combina Utility AI, máquinas de estado/árvores de comportamento, memória limitada, perfil de jogador e diretor narrativo. O perfil é derivado exclusivamente de ações no save e altera ofertas elegíveis, nunca leis naturais ou dificuldade oculta. O arco principal possui capítulos escritos, conclusão e consequências duráveis. Alvo provisório: 2 anos de jogo em ritmo comum, com 12–18 horas de conteúdo narrativo/interações relevantes distribuídas pela rotina (não horas de cutscenes); validar por playtest. Não punir quem avança devagar, nem exigir concluir a história para jogar indefinidamente. Pós-história com projetos e arcos secundários, sem reset do mundo. Atualizações por pacotes de conteúdo versionados. Ver IA_ADAPTATIVA.md e MIGRACAO.md.


## Requisito vinculante v0.3: mundo autônomo
O jogador é integrante e não condição de existência da simulação. NPCs, economia, fauna, flora e comunidade seguem seus próprios objetivos e processos, mesmo fora da câmera e sem input. A campanha preserva decisões do jogador, porém histórias secundárias e eventos mundiais avançam autonomamente. Consulte [MUNDO_AUTONOMO.md](MUNDO_AUTONOMO.md) para contratos, limites e gates MA-001 a MA-010.


## Direção aprovada v0.4
O gênero é sobrevivência rural + farming RPG + mundo autônomo. A ilha é parcialmente habitada, não um cenário de abandono total. Três perfis de severidade (aconchegante, realista e sobrevivência) usam os mesmos contratos de simulação; alteram tolerâncias e recuperação, não a autonomia do mundo. Implementar primeiro perfil realista e parametrizar os demais; ver ILHA_VIVA.md. Nome comercial, geografia de referência e parâmetros seguem provisórios. A versão inicial não exige combate.


## Adendo v0.5 • Produção e validação de sprites
O gate atual é [[QA_SPRITES]]. O protagonista aprovado consta em [[PROTAGONISTA]]. Não criar novos personagens, não enviar ao Claude Code, nem migrar para Godot antes da validação do personagem em HTML. Arte própria com identidade e pivôs consistentes. Nado com roupa e nado só de calça e descalço, com quatro direções, estados de margem, entrada, nado, saída e retorno ao estado terrestre. Profundidade determina transição; roupa e correnteza poderão afetar velocidade/energia depois de pesquisa e balanceamento. O laboratório atual não implementa essas transições completas. Preservar mundo autônomo e testes anteriores. O vault Obsidian é a fonte documental versionada, com [[DECISOES]], [[DIARIO]] e [[QA_SPRITES]] sincronizados a cada entrega. Decisões e status mais recentes prevalecem sobre missões antigas.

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

## M02-A: grama viva (v0.8)
Implementação experimental disponível em [[GRAMA_VIVA]]. Vegetação autônoma, umidade, corte, rebrota e pastoreio abstrato. Arte original provisória, validação móvel pendente.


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


## v0.20: consistência artística do protagonista
Auditoria visual do laboratório 10 registrada em [[QA_VISUAL_v0.20]]. Manter caminhada e referência-mestre como padrão; revisar corrida, enxada, machado e foice sem alterar ações aprovadas. Nenhuma alteração de código ou arte nesta etapa.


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


## v0.26: vestuário por temperatura
Roupa fria experimental <=18 °C, normal >=22 °C, sem neve. Nado sem camisa e descalço e retorno automático ao traje térmico apropriado. [[VESTUARIO_FRIAGEM_v0.26]]


## Atualização v0.27 — roupa de friagem
A versão 13 foi rejeitada. Laboratório 14 usa colete de campo candidato sobre o personagem original, sem alterações no atlas ou nos movimentos. Consulte [[VESTUARIO_FRIAGEM_v0.27]].


## v0.30 | Núcleo ecológico
Laboratório HTML experimental de clima, água, solo, fotossíntese e decomposição. Ver [[LAB_ECOLOGICO_v0.30]]. 10 cenários Node e 11 verificações de interface aprovados; parâmetros não calibrados, sem fauna ou benchmark Android.


## v0.31 | Flora experimental
Ver [[FLORA_v0.31]]: seis perfis vegetais, recrutamento, fenologia, polinizacao e dispersao integrados ao motor ecologico. Calibracao e arte final pendentes. Madagascar continua vigente.


## v0.32 - Insetos e interacoes troficas
Ver [[INSETOS_v0.32]] para implementacao experimental, fontes, QA e pendencias.


## v0.33 | Teia ecológica
Ver [[TEIA_ECOLOGICA_v0.33]] para a integração experimental de quatro vertebrados, oito categorias vegetais, quatro grupos de insetos, transferência de matéria e QA. Madagascar vigente.


## v0.34 | Ciclos de vida e escala
Regra obrigatória do usuário: escala relativa, perspectiva top-down oblíqua, pés e bases no solo, volumes coerentes e geometria orgânica. Ver [[CICLOS_E_ESCALA_v0.34]]. Répteis com incubação, mamíferos com cuidado materno experimental; equilíbrio de três anos falhou, corrigir antes de expansão.


## v0.35 | Equilíbrio ecológico experimental
Ver [[EQUILIBRIO_v0.35]]. Dieta, clima regional, decomposição, carcaças e diagnósticos atualizados. QA anual concluído; estabilidade plurianual pendente.


## v0.36 | Rios e nutrientes
Ver [[RIOS_NUTRIENTES_v0.36]]: 28 trechos fluviais, teia aquática agregada e transporte de C/N/P. Modelo experimental; equilíbrio e arte final pendentes.


## v0.37 | Refúgios e reprodução aquática
Ver [[REFUGIOS_v0.37]]. Sete refúgios com reserva hídrica finita, ovos e juvenis de peixe, migração e transferência de insetos terrestres. Equilíbrio de 30 dias melhorado; seca de 90 dias ainda causa colapso. Madagascar vigente; arte aprovada preservada.


## v0.38 | Nascentes e fertilidade
Ver [[NASCENTES_FOSFORO_v0.38]]. Fósforo terrestre com estoques independentes e P orgânico aproximado por N, associação radicular funcional, três nascentes finitas recarregadas pelo solo. 47 verificações aprovadas; recuperação da fauna aquática ainda insuficiente. Madagascar e escala v0.34 vigentes.


## v0.39 : Fauna ribeirinha e recolonização
Ver [[RECOLONIZACAO_v0.39]]. Novos estoques e interações funcionais; equilíbrio ainda pendente. Arte anterior preservada.


## v0.40 | Fauna e nidificacao
Ver [[FAUNA_NINHOS_v0.40]]. Tenreque, nidificacao funcional, ajustes de dieta aquatica. Equilibrio e arte final pendentes.


## v0.41 | Comportamento e busca espacial
Ver [[COMPORTAMENTO_v0.41]]. Abrigos, torpor, evitação territorial e índice local; 62 verificações. Madagascar e escala v0.34 vigentes.


## v0.42 | Arte em paralelo e recuperacao aquatica
Ver [[ARTE_E_RECUPERACAO_v0.42]]. Piloto Gemini e validador independente; recuperacao parcial dos peixes. Protagonista e escala preservados.


## v0.43 | Campo integrado
Protótipo de exploração integrado ao núcleo v0.42. Ver [[CAMPO_INTEGRADO_v0.43]] para implementação, QA e limites. Madagascar permanece oficial; sprites aprovados preservados.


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

## Adendo obrigatório: MCP artístico e inteligência auxiliar de desenvolvimento
Usar MCPs e ferramentas gratuitas disponíveis quando houver ganho demonstrável em desenho pixel art autoral, pesquisa visual, anatomia, animação, paleta, perspectiva, escala, atlas, alfa, pivôs, oclusão, costuras e QA visual. Verificar compatibilidade, licenças, custo e permissões; não instalar serviços pagos nem pedir segredos. Produzir elementos úteis em lotes sem sacrificar acabamento; preservar protagonista aprovado. Revisar no tamanho de jogo e registrar evidência visual. A IA de mundo aprende localmente no save por experiências e memória limitada; agentes adaptam decisões, sem alterar leis naturais ou agência do jogador. Separadamente, desenvolver ferramentas de diagnóstico da simulação, análise de eventos causais, detecção de desequilíbrios, relatórios e sugestões de melhorias para Codex e skills. Nenhuma alteração autônoma irrestrita de código ou regras científicas; propostas passam por validação, testes e versionamento. Não confundir aprendizado persistente com treinamento global do modelo. Priorizar primeiro um comportamento adaptativo demonstrável e um diagnóstico reproduzível. Atualizar skills com resultados reais e economia observada.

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

## CP-2026-11-29-21 | Campo 13 local: fauna florestal e sementes arbóreas
Base Campo 12 local CP-20. HTML Ilha_Viva_Campo_Continental_13.html, 2218997 bytes, SHA-256 816542eea72139f377c4880b410db2d4fa28e6c952f0b0560499c1e85bb7221c. ZIP Ilha_Viva_Campo_13_Continuidade.zip contém HTML 12/13, forest.js, build/test Python, atlas 192×96, fontes ZIP fauna lote 02, cardeal e ecossistema, QA e capturas. Quatro indivíduos novos (dois esquilos, dois cardeais), total nove vertebrados, oito polinizadores funcionais preservados. Estoques mastC/N e cacheC/N kg/m², inicialmente zero. Produção sazonal agosto–novembro por proxy de assimilação de C atmosférico e débito N mineral, não crescimento/estoque de árvore individual. Arte bolota candidata marca recurso, não taxonomia. Esquilos enterram no local visitado e recuperam reservas; transporte interparcelas pendente. Cardeais consomem sementes herbáceas, com débito explícito no balanço do banco. Retorno de matéria orgânica e respiração contabilizados. Fome individual, dieta incompleta, sem sede, reprodução, metabolismo corporal, mortalidade, predação. Voo direto entre pousos com poses candidatas de decolagem, não física de voo. Rotas terrestres verificadas adicionalmente a cada 0,25 px, segmentos inválidos interrompidos; pode parar em vez de recalcular imediatamente. Parâmetros sintéticos. Fontes: https://content.govdelivery.com/accounts/MEDACF/bulletins/32ce5bb ; https://www.allaboutbirds.org/guide/Northern_Cardinal/lifehistory ; https://research.fs.usda.gov/silvics/white-oak . QA Chromium 144.0.7559.96 offline: 25 verificações, 365 dias e 90 dias determinísticos em duplicata, migração, saves, conservação e rotas, zero erros JS/requisições externas. Produção 1,532266596 kg C, armazenamento 0,297589762, recuperação 0,281210226, consumo arbóreo 1,498523274 e herbáceo 0,662593489 kg C; estoque arbóreo próximo de zero ao final. Resíduo máximo 1,29603e-11 kg. Não somar armazenamento e recuperação ao consumo; transferências internas. Sem regressão histórica completa, Android físico ou calibração. Código integrado e binários permanecem no pacote local, registro documental não significa sincronização funcional. Próximo: recursos frutíferos, dispersão real por transporte, reprodução/mortalidade animal e predadores, depois habitat aquático; consolidar código e assets no checkout. HTML primeiro, Godot posterior.

## CP-2026-11-30-22 | Campo 14 local: predação e frutos
Base Campo 13 integral. HTML Ilha_Viva_Campo_Continental_14.html: 2251580 bytes, SHA-256 1f28430d301b323ae4c04c71f726f359636abb1af67b8d777dcde8b160e3f37d. ZIP Ilha_Viva_Campo_14_Continuidade.zip: 5852732 bytes; base13, HTML14, build/test, predator.js, atlas 320x80, 12 recortes originais selecionados de Animais RPG e capturas. Um indivíduo raposa-cinzenta integrado com busca oportunista, repouso, caminhada, captura probabilística após chegada, fuga condicional da presa em rota acessível, consumo de carcaça e frutos. Dois coelhos existentes passam a possuir estoques iniciais explícitos de 0,18 kg C e 0,045 kg N por indivíduo; mortos deixam de agir e não reaparecem. Frutos sazonais por proxy de assimilação de C atmosférico e débito N mineral, sem biomassa arbustiva independente. Retorno da matéria ao solo registrado, balanço animal separado. 23 verificações Chromium 144.0.7559.96 offline, 365 dias e 90 dias determinísticos, migração e save, navegação da raposa, 127 sprites do protagonista preservados, zero erros JS ou requisições externas. Build reproduzido byte a byte. Resultado anual: 5 tentativas, 2 capturas, 3 insucessos; 0 coelhos vivos ao final; 4,926306152 kg C de frutos produzidos, 3,618493251 consumidos, 1,307812902 decompostos; 0,342142366 kg C de carne consumida e 0,017857634 decomposta; resíduo máximo de balanço 1,146378131e-11 kg. Fome da raposa chega a 100%, sem mortalidade própria pois não há estoque corporal ou metabolismo completo; 182 dias finais sem ingestão modelada. Valores experimentais, não calibrados; sem perseguição contínua ou carcaça visual independente; fuga condicional, pose de frutos aproximada; sem Android físico nem regressão histórica completa. Fontes https://cpw.state.co.us/species/gray-fox e https://www.canada.ca/en/environment-climate-change/services/species-risk-public-registry/recovery-strategies/grey-fox-2018.html . Próximo: reprodução e ciclo vital, nascimento com transferência de biomassa, recuperação populacional sem respawn gratuito, reserva corporal e mortalidade por fome, dieta diversificada e depois ambiente aquático. HTML, código e binários integrados permanecem no pacote local, não sincronizados integralmente no GitHub.

## CP-2026-12-01-23 | Campo 15 integrado

A base leve CP-22 foi importada e recompilada com hash idêntico. O Campo 15 usa ciclo vital individual dos coelhos, reservas e mortalidade da raposa e forrageio local com memória curta. Gestação, nascimento, crescimento e carcaça transferem estoques explícitos de C e N. O jogo mantém o mapa, os controles, o manejo e os sprites da base.

Build HTML offline e evidências em `runtime/campo-continental`. Ver [[CAMPO_15_RELATORIO]] e [[checkpoints/CP-2026-12-01-23]]. Próximo marco previsto é água doce com temperatura, oxigênio e recursos finitos. A sustentabilidade alimentar da raposa continua em aberto.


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


## CP-36 | Godot M04 (sistemas nativos)
- **Tempo:** 1 min de jogo por segundo (10× e 60× opcionais); ano de 365 dias; início em 10 de abril; estações pelo mês; luz pela altura do sol a 35,4° N; dormir na casa avança até 06:00.
- **Clima:** normais NOAA de Asheville com anomalias determinísticas por semente; chuva nas horas sorteadas de cada dia úmido; neve a ≤ 0,5 °C.
- **Horta:** cercada ao sul da estrada (células 36/37/44). Plantar (mudas de leguminosa), regar com a cisterna, levar água do córrego com balde, colher 35% da biomassa e cobrir com forragem. Tudo troca C/N com os estoques do solo.
- **Fauna:** cada refeição, morte, nascimento e dispersão move estoques reais. Coelhos são crepusculares e a raposa noturna, com território maior que o vale; galinhas, vaca, esquilos e cardeais são diurnos.
- **Saves:** automáticos ao fim de cada dia, com verificação de integridade e balanços.
Detalhes em [[GODOT_M04_RELATORIO]].

## CP-37 | Godot M05 (realismo físico, artístico e ecológico)
- **Locomoção:** a fase da marcha avança com a distância percorrida (px por ciclo = comprimento de passo ÷ fração de apoio). Raposa anda, troa e galopa; vaca anda e troa; galinha e galo andam e correm; coelho e esquilo saltam. Vistas E/W/S/N, sombra de contato, aceleração, frenagem e giro por espécie.
- **Ecologia:** biomassa vegetal sustentada (mín. 228 kg C na seca em 5 anos). Pasto com resíduo mínimo e cercado; banco de sementes e regeneração; fenologia; mastro com safras variáveis; frutos silvestres; decomposição de madeira e folhas. A vaca depende de feno comprado e a raposa da paisagem (fronteiras explícitas, sem compensação por fome).
- **Cenário vivo:** gramado em camadas por estação, flores, samambaias, arbustos, juncos, rochas, objetos de trabalho, lanternas que acendem à noite e sombras das árvores seguindo o sol.
Detalhes em [[GODOT_M05_RELATORIO]].


## CP-38 | Abertura: propriedade comprada e degradada
Decisão aprovada em 01/12/2026: protagonista compra lote barato e parcialmente abandonado no Vale do Amieiro, cercado pela floresta fictícia dos EUA; recuperação, personalização e expansão são o eixo do gameplay. Não é herança nem propriedade pronta. Especificação e propostas de balanceamento: [[ABERTURA_PROPRIEDADE_M06]]. Preservar M05 ecológico, protagonista e arte anterior; rig procedural rejeitado como arte definitiva. M06 ainda documental nesta branch; não declarar implementação.


## CP-40 | Produção artística PixelLab
PixelLab contratada conforme usuário, com 2000 gerações mensais informadas. Pipeline e orçamento em [[PIXELLAB_PIPELINE_M06]], catálogo em `godot/design/pixellab_catalog_m06.json`. Preservar arte aprovada, desacoplar biomecânica da textura, conferir saldo e custo real, aprovação visual antes de lotes. Moradores, sítios vizinhos e família continuam em aberto.


## CP-41 | Construção e sobrevivência rural
Direção confirmada: sobrevivência, progressão rural inspirada em Harvest Moon e mundo interativo autônomo. Especificação candidata [[CONSTRUCAO_INTERIORES_M06]] define reformas por componente, interiores, instalações, obras, necessidades e contratos de integração. `godot/design/construction_catalog_m06.json` complementa catálogo artístico CP-40. Manter decisões sociais abertas, sem gastos/implementação nesta revisão.


## CP-42 | Regra central: jogo sem fim obrigatório
Ilha Viva é sandbox permanente. História opcional, sem bloqueio de funções essenciais por campanha, continuidade no mesmo save após qualquer desfecho. Atualizações futuras expandem sistemas, ambientes e moradores. Especificação [[SANDBOX_PERMANENTE_EXPANSOES]]; IDs estáveis, conteúdo orientado a dados, migrações versionadas e regressões de longa duração. Escopo social inicial e família continuam em aberto. Esta etapa é documental.


## CP-43 | Ciclo rural integrado
[[PRODUCAO_RURAL_M06]] define agricultura, pecuária, genética candidata, economia e proteção baseadas no motor M05. Primeira fatia duas culturas e galinha, compra/estoque/produção/venda reais; ração gratuita proibida na campanha, perfil QA legado preservado. Contratos candidatos `godot/design/rural_contract_m06.json`. Espécies, preços e coeficientes a calibrar. Nenhum código alterado.


## CP-44 | Execução M06 consolidada
[[MISSAO_CLAUDE_M06]] é a especificação de execução vigente, consolidando CP-38 a CP-43. Primeira fatia rural funcional, preservando M05, sandbox permanente, economia real, arte aprovada, piloto PixelLab com gates e testes. Esta revisão não altera runtime nem confirma execução do Claude.


## CP-48 | Expansão ecológica M07
[[EXPANSAO_ECOLOGICA_M07]] especifica habitats, corredores, fauna/flora candidata, comportamento offline e exploração. Espécies grandes exigem escala territorial e fluxos plausíveis. ChatGPT facilita com pesquisa/design/auditoria; Claude executa arte e código Godot. M07 condicionado à validação M06, sem gastos novos ou elenco social definido.


## CP-49 | Mundo continental expansível
Aprovado mundo gigante, fauna diversificada, inclusive espécies de outras origens quando ecologicamente compatíveis. [[MUNDO_CONTINENTAL_E_BIODIVERSIDADE]] estabelece ecorregiões, fichas, fluxos, streaming e LOD. Escala e espécies finais ainda não congeladas; preservar M06 e saves.


## CP-50 | Sem sistema de combate tradicional
Decisão do usuário: proteger propriedade e afastar fauna por prevenção, barreiras, armazenamento, alerta, manejo e retirada segura. Predação natural permanece. Dicas contextuais de moradores quando incluídos; alternativa acessível sem NPC. [[CONVIVENCIA_FAUNA_SEM_COMBATE]] define comportamento e critérios. Não introduzir armas/XP de abate. 


## CP-51 | Fechamento de pré-produção M06
[[FECHAMENTO_PRE_PRODUCAO_M06]] consolida ordem de produção de sprites, integração e entrega jogável. [[MISSAO_CLAUDE_M06]] com complementos vigentes é a missão de execução. Não bloquear M06 por decisões sociais, mapa continental completo ou catálogo futuro; preservar autonomia ecológica, arte aprovada, sandbox e ausência de combate. Nenhum runtime alterado nesta etapa.


## Direção de arte final (M06)
Identidade única PixelLab: base em `create-character-v3` (8 direções), animação por esqueleto com referências, escala de cena no pós-processo, oeste espelhado do leste, vistas ruins substituídas por perfil. Arte antiga somente como fallback temporário durante a transição.


## Escala e personalização (M06)
Régua única de 20,6 px por metro (`ESCALA_REFERENCIA_M06.md`). Protagonista personalizável (3 corpos masculinos + 3 femininos, cabelo, pele, roupas, acessórios) por perfil versionado e catálogo data-driven; aparência é só visual e nunca altera mecânicas. Corpos e peças sem arte usam substituto reversível até serem gerados e aprovados.


## Interiores e protagonista (rodada 3)
Interiores medem footprint no chão projetado (não bbox do sprite); circulação, porta, cama e ponto de acordar são validados com colisores reais. O protagonista final só será animado após aprovação visual das bases masculina e feminina; seis modelos futuros terão corpos próprios, não só recoloração.


## Progressão e referências (rodada 4)
Habilidades por uso (Agricultura, Pecuária, Coleta, Construção, Comércio, Pesca) com bônus de tempo, madeira e preço — nunca de matéria —, metas com prêmio único e culturas liberadas por nível, inspiradas em Stardew Valley e Harvest Moon; a sobrevivência e a economia seguem a disciplina de conservação de Vintage Story/Eco. Protagonistas masculino e feminino animados; ações com arte pendente nunca misturam estilos.

## Cutscenes, personalização e estados de construção (M07)
Cutscenes são curtas, in-engine, puláveis e persistidas; a história é opcional e o jogo é sandbox (ver `CUTSCENES_M07`). O protagonista é personalizável (corpo, conjunto rural, chapéu, penteado, cores) com perfil versionado e o fazendeiro tradicional como padrão. Construções têm estados visuais distintos (abandono, deterioração, reforma, melhoria) por dados; a arte final por estado depende do próximo lote autorizado.

## Mundo, comunidade e áudio (M08)
Estados visuais de construção são arte própria por estado (abandono, remendo, reforma, melhoria). O vale muda por estação em terreno, árvores, flores e vento. Moradores vivem rotinas, só sabem o que viram ou ouviram, conversam entre si e com o jogador sem repetir falas; a história é opcional (cenas emocionais puláveis). O ciclo rural inclui conservar alimentos na despensa. A experiência abre num menu sobre o vale real, com música contextual e áudio ambiente por barramentos independentes. Detalhes: `PRODUCAO_MUNDO_M08`, `COMUNIDADE_IA_M08`, `AUDIO_E_MENU_M08`.

## Profissões e aldeia viva (M09)
Os moradores prestam serviços reais (compra de produtos, ajuda em obras, consulta veterinária) ligados à economia e ao estado do mundo, e a aldeia vive acontecimentos e conversas mesmo sem o jogador. Ver `COMUNIDADE_IA_M08` (atualização M09).

## Vacas, leite e pesca (M09.2)
A vaca leiteira exige pasto cercado e depósito; só dá leite se bem alimentada (feno quando o pasto não basta) e se for ordenhada; leite vira queijo (dura mais). O riacho tem peixes que vivem do detrito da água; pescar tira peixes reais do estoque e o riacho se recupera com o tempo. A aldeia tem aba própria para serviços e encomendas.

## Exigências permanentes de qualidade (M09.2, diretriz do usuário em 2026-12-02)
1. **Escala única**: toda dimensão vem de `godot/design/escala_referencia_m06.json` (régua). Nenhum ativo recebe fator manual: animais usam `"alvo"` em `pixellab_sets.json`; props usam a régua em `paisagem_props.py`. `escala_tests.gd` (CI) falha se animal, protagonista, morador, porteira ou prop sair da tolerância (comprimento ±12%, altura ±30%, pivô nos pés, sombra proporcional, ordem de tamanhos).
2. **Corrigir antes de gerar**: escala, pivô, sombra, colisão, máscara e composição são ajustados por renderização e pós-processamento antes de qualquer geração PixelLab; regenerar só o que não puder ser recuperado. Nenhuma nova autorização de créditos; reserva de 300 intocada.
3. **Leitura em vários zooms** (jogo 1,35x, 3x e superior) sem alterar a câmera definitiva; evidência em `qa/m09/evidencias/`.
4. **Qualidade profissional**: sem aparência genérica, movimentos artificiais ou detalhe em excesso; não substituir arte satisfatória por inferior (hen aprovada preservada).
5. Entregar sempre: prancha de escala, antes/depois, capturas reais, vídeos de animação, testes de regressão (escala, colisão, animação), progresso por departamento, saldo real e APK quando validado.

## Água, vida social e catálogo (M10)
Vau e nado dependem da profundidade (distância à margem): vadear reduz a velocidade a 72%, nadar a 48%, gasta energia (mais no frio) e o herói exausto não consegue entrar em água funda. Os moradores têm relações em três dimensões (afinidade, confiança, conflito) que evoluem por tarefas conjuntas, aniversários, desentendimentos e pazes; o catálogo central guarda a identidade e deriva a idade do calendário. O galo guarda o galinheiro (alarme em cerca de 45% das noites). Parentescos, novos moradores, envelhecimento, casamento e filhos são propostas pendentes de decisão.

## Economia regional e interiores (M11)
Os moradores abrem encomendas pequenas e com prazo do que o jogador já produz (ovos, leite, queijo, peixe, madeira, hortaliças); entregar traz 30% sobre o preço de mercado, melhora a relação e retira a matéria do mundo pelo mercado. Celeiro, galinheiro e depósito têm interiores com baias, bancada, poleiros, prateleiras, barris e equipamentos. Interface com identidade rural única (painéis de madeira, medidores, ícones).

## Diretriz central permanente (M12, do usuário em 2026-12-02)
**Máximo de realismo possível em todos os sistemas, respeitando jogabilidade e desempenho.** Tudo tem origem, função, influência e consequência no mundo: nenhum sistema isolado, recurso sem fonte ou animação desconectada de acontecimentos reais. Referência de beleza e harmonia: Stardew Valley, com identidade autoral e simulação ecológica mais profunda. Cadeia obrigatória: clima → solo → plantas → animais → matéria devolvida ao ambiente, e o jogador também a modifica. Efeitos visuais e sonoros só existem com causa real (fumaça só com casa habitada, borboleta só em dia quente e seco perto de flores, passo conforme o solo). Usar a simulação existente como fonte de verdade (nunca uma segunda simulação desconectada), preservar balanços de matéria e testes de longo prazo, não confundir excesso de detalhe com qualidade, uniformizar perspectiva/paleta/contorno/iluminação/escala, manter a origem PixelLab da arte definitiva, oferecer "reduzir movimento". Entregas obrigatórias por missão: comparativos de solo, capturas antes/depois, vídeo real, demonstração de menus, testes de causalidade/escala/colisão/desempenho e APK; painel com pesos fixos; sem declarar aprovação artística nem teste físico sem evidência.

## Solo vivo (M12)
Cada célula do solo tem substrato (areia/argila/cascalho), compactação, fator de infiltração e erosão acumulada além de água, poça, serapilheira, matéria orgânica e vegetação já existentes. O pisoteio do herói e dos animais (grade de 16 px) compacta o chão e abre trilhas de terra batida que a vegetação recupera quando há umidade; a compactação reduz a infiltração, a mesma chuva escorre mais e forma poças e lama; o escoamento em declive leva serapilheira (C e N juntos) para baixo, mais em solo nu. Um shader lê esses estados e altera o chão da arte PixelLab (seco, úmido, chuvoso, pisoteado), sem tempo nem cintilação.

## Oportunidades emergentes e fogo real (M13)
O mundo oferece, sem obrigar: ovos de sobra (vender à Helena, presentear o Tobias ou guardar), leite sobrando (queijo, venda ou deixar estragar), canteiro encharcado (abrir valeta ou esperar). Cada decisão altera estados reais (dinheiro, relação, infiltração do solo, estoque) e vira memória no diário; as oportunidades somem sozinhas quando o fato desaparece. A casa só solta fumaça quando há fogo: cozinhar ou aquecer queimando lenha do estoque.

## Estações, identidade e história (M14)
O cenário tem paleta própria por estação e por material, lida de `linguagem_artistica_m13.json` (grama, terra, água, folhagem, luz de dia/crepúsculo/noite). A primavera é a estação mais florida; o inverno é frio com acentos quentes dos lampiões e das casas. A flora muda por estação (espécies e densidade). Há nove oportunidades emergentes em rotação (no máximo duas abertas), todas ligadas a fatos reais da fazenda ou das relações, com alternativas e consequências persistentes, sem missões obrigatórias nem punição por ignorar. Tobias e Clara têm cenas pessoais disparadas por gestos reais do jogador (nunca por sorteio) e nenhuma delas aprova romance, casamento, filhos ou sucessão. O mapa é uma ilustração do vale; os controles de toque aceitam escala, modo canhoto, texto maior e alto contraste.

## Escala universal (M15, regra permanente)
Todo ativo visual segue a régua única: 20,6 px/m e protagonista de 36 px. Cada novo ativo tem dimensão física, exagero justificado e alvo de renderização; o canvas de geração é calculado pela régua e a arte nunca é ampliada. Ver `ESCALA_UNIVERSAL_M15.md`. Nenhum ativo é concluído sem passar pelo teste de escala de sua categoria.

## Expansão, biodiversidade e organização espacial (M15)
Toda arte definitiva é pixel art PixelLab (inclusive mapa, ícones e placa do título); o código só controla composição, luz, animação e efeitos. A propriedade é organizada em zonas funcionais (quintal, pátio produtivo, horta, pomar, pasto natural e mata) com acesso garantido a todos os destinos e vegetação decidida por zona. Rios e lagos têm correnteza por trecho e gelo que depende da temperatura, da duração do frio, da profundidade, da velocidade e da neve. A fauna regional tem ficha ecológica por espécie, população persistente e presença condicionada a estação, temperatura, chuva, horário, alimento, abrigo e água; migração é contabilizada (nada some sem causa). Interiores da casa têm cozinha, sala e quarto. Quatro ações novas do protagonista (ordenhar, carregar, beber, comer). Ver `PLANTA_PROPRIEDADE_M15.md`, `ESCALA_UNIVERSAL_M15.md` e `INVENTARIO_ATIVOS_M15.md`.

## Orientação horizontal e adaptação gráfica (M16, regra permanente)
Jogo exclusivamente em paisagem (Godot e exportação Android, ambos os sentidos, `orientation=4`), da abertura aos menus, mapa, inventário, diálogos e cutscenes. Viewport de altura 360 e largura expansível (640 em 16:9; 780 no Galaxy S23, 19.5:9, escala inteira 3,0), pixel art nítido (NEAREST, sem esticar), HUD para as duas mãos com margens de segurança (`ui_layout.gd`), painéis de design 640×360 centralizados, sem faixas pretas desnecessárias. Validação no APK exportado: o CI confere o `screenOrientation` do manifesto; evidências em `qa/m16/horizontal/` (2340×1080). Não há teste físico no S23 ainda.

## Reestruturação territorial (M16)
O mundo cresceu de 1536×784 para 3072×784 px (≈ 74 m → 149 m de extensão, 20,6 px/m): região 1 propriedade (casa, celeiro, galinheiro, depósito, horta, pomar, pasto, córrego) e região 2 **povoado** com praça, poço, estrada, ruas de acesso às portas, consultório da Clara, venda da Helena, oficina do Tobias, mercado comunitário (arte PixelLab da M15 reaproveitada), mata com 100+ árvores sólidas em volta e uma lagoa de 150×64 px de raio (ponto de água da fauna). Planta em `godot/design/povoado_planta_m16.json` e `PLANTA_TERRITORIAL_M16.md`; chão composto nas 4 estações pelo mesmo compositor da região 1; mapa do menu com abas Propriedade/Povoado.
Moradores moram e trabalham no povoado (grafo v2 com migração de saves): Helena na venda da praça, Tobias na oficina (vai à propriedade para a obra encomendada, ≈ 53 min a pé), Clara no consultório (rota que inclui a propriedade); caminham de verdade os 1374 px entre a casa do jogador e a praça. Fauna e visitantes continuam usando as bordas da região 1.

## Movimento natural (M16, regra permanente)
Velocidades físicas: protagonista passeio 1,0 / caminhada 1,5 / corrida 3,4 m/s com aceleração e desaceleração e passada sincronizada à distância (sem patinar; tolerância proporcional ao passo); moradores 26 px/min de jogo (≈ 1,3 m/s) e nunca correm por padrão; animais por espécie (`movimento_m16.json`). Detalhes e testes em `ORIENTACAO_E_MOVIMENTO_M16.md`.

## Reconstrução territorial, boot e previsão (M17)
- **Boot:** inicialização em etapas com tela de progresso; água em blocos de 128 px construídos sob demanda (1 por quadro).
- **Portas e colisores:** um registro canônico por lote (pé, porta = pé + 6 px, colisor 80% × 14 px); interiores do povoado ainda como fachada de serviço.
- **Previsão do tempo (IV-19):** previsão de 4 dias no HUD (alternável), determinística e pura; a incerteza cresce com o horizonte e converge ao dia; conselhos facultativos em tom de possibilidade (chuva na horta, frio e lenha, chuva forte), sem obrigar o jogador.
- **Arte:** ponte, placas e macieira em PixelLab, vista ortogonal; inventário em `INVENTARIO_ARTE_M17.md`.
- **Pendente:** portas animadas, lama/poças, fluxo de água tangente, interiores do povoado, autonomia regional completa.



## Interface, personagem e vegetação (M18 lote 3)
- **HUD:** um bloco de data/estação/hora/clima/previsão; objetivo em chip que esmaece; moedas sob a barra superior (1× e Menu); Salvar/Carregar na aba Você do menu. Em cena fechada a troca fachada/interior usa fade de 0,22 s.
- **Personagens (IV-20):** exigência permanente de refino (rosto, cabelo, contorno, sombreamento, proporção, consistência entre frames/direções) preservando a régua de 36 px e validado em cena real ao lado de construções, portas, móveis, árvores e animais. O recolor por material usa tecido em passo inteiro e 6 degraus; o contorno seletivo da arte PixelLab nunca é recolorido.
- **Vegetação:** arbustos em família (antigo, floral, largo, espinhoso) por estação; banco rural no quintal. Inventário em `INVENTARIO_ARTE_M18.md`.

## PF-36 | Logística e economia rural, 05/12/2026

A compra compromete a capacidade conjunta de estoque, carga em trânsito e caixa pronta; animais ocupam a criação. A chegada anunciada para amanhã ocorre na próxima virada do calendário, preservando datas salvas. A caixa permite retirar a parte que cabe, conservando quantidade e C/N. A loja mostra o espaço comprometido e oferece ração/feno em 1 ou 10 kg. Cotação das encomendas inclui quantidade e relação e é a mesma aplicada na entrega; vencimento e mudanças de pedido/preço são revalidados no toque.

Limites preservados: coletas posteriores ainda podem ocupar espaço reservado; produtos na caixa não envelhecem; compra fracionária mantém arredondamento legado. Não há retirada remota, nova arte ou mudança de schema. Evidências e pendências em [[checkpoints/CP-2026-12-05-PF36]].

## PF-37 | Contratos rurais e interface, 05/12/2026

O menu de campanha continua usando o relógio real da simulação, mas oculta o HUD e bloqueia movimento, toque e ações até terminar o fechamento. O título permanece pausado. O descanso não pode receber uma segunda execução enquanto a primeira está em andamento. Cancelar obra pelo menu respeita o mesmo bloqueio.

Uma colheita só comprova a produção daquela cultura. A venda de madeira por encomenda registra a saída específica de matéria e continua permitindo salvar; não alterar a origem da madeira nem presumir vendas em saves já inconsistentes. A legenda da porta anuncia a ação disponível: Abrir quando fechada, Fechar quando aberta. O ícone da vaca reutiliza um frame PixelLab existente, sem nova geração ou aprovação artística.

Evidências, versão, resultados e limites em [[checkpoints/CP-2026-12-05-PF37]]. O percurso dirigido do primeiro dia não prova a rota espontânea do animal ou a experiência no S23.
