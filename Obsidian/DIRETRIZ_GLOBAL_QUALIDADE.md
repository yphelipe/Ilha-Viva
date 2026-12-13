# Diretriz global de qualidade | Stardew Valley melhorado

## MM54 | Da praça ao canteiro

13/12/2026. Comparar meta cumprida e previsão de colheita sem contar o mesmo canteiro duas vezes. A orientação precisa levar a uma posição de trabalho. Repetir com prazo vencido, chuva, regador vazio, planta madura e outra rota manual. Não confundir os testes de geometria com aprovação artística. [Regras e provas](MM54_SETE_DIAS.md).

### MM54 | Retomada em outro processo

Testar o salvamento do editor com máquinas ocupadas e vasos plantados. Reabrir por outro processo e testar a transação seguinte, além de testar a pausa no Android. Registrar separadamente a validação de atualização e de fluidez no aparelho. [Método e casos](MM54_RETOMADA_ENTRE_PROCESSOS.md).

## MM53 | A janela de Almir e a vida da vila

13/12/2026. Conferir o encaixe dos dois vasos no peitoril em todos os estágios e o alcance a partir do piso. A ação agrícola deve preceder o efeito, sem duplicar o gasto. O movimento da prensa, do tecido e das franjas conserva a geometria de toque e o apoio. Os recortes da prova local precisam ser confrontados com a captura da câmera. Sem novos créditos nesta etapa. Ver [[MM53_JANELA]].

## MM52 | Um único Ilha Viva

13/12/2026. A partir desta integração, manter uma linha cumulativa em `novo-rpg/mm17-android-boot-oficios-na-roca`. A MM51 continua com a troca da vila, as duas rotas da primeira semana, o ajuste de toque da prensa e os guias da MM51B. As provas da vila também entram no mesmo fluxo. [Decisão e testes](MM52_INTEGRACAO.md).

### Continuidade da MM52

A revisão de integração incorpora também os bilhetes, a gravação dos caminhos e a validação do plantio da MM50C (e71a2c4). Mantém a troca da vila e a identidade do aplicativo. Ver [[MM52_INTEGRACAO]] e [[MM50C_BILHETES]].

## MM51B | Troca da vila e dois percursos iniciais

[Regras, experiência, fontes e provas](MM51B_TROCA_DA_VILA.md). A partir da MM51 bdd1e30, a primeira semana tem dois caminhos verificados para a prensa e o cais. Separar o teste das máquinas com ingredientes preparados do teste de uma partida nova que precisa obter tudo. Os dois entram no teste automático. Medição do APK e avaliação humana seguem independentes.

## MM51 | Ofícios da ilha

Conferir a leitura da prensa vazia, em cura e pronta na mesma escala. Conferir também o tanque antes e depois de bombear. Os quatro PNGs PixelLab estreiam em jogo e vieram do acervo. A bancada é uma composição de peças existentes. Veja [[MM51_OFICIOS]].

## MM50B | Sete dias na vila

Validar os dois caminhos, expiração, estoque cheio, reabertura, duplo toque e alvos de coleta. O APK deve conter os dois originais PixelLab com uso demonstrado na banca e no pomar. [Percurso e medições](MM50B_SETE_DIAS.md).

## MM50 | Produção na vila e no cais

Conferir os dois percursos com toque na cena principal e os dois avatares. Medir o conteúdo contra a MM48, verificar a abertura Android e separar teste técnico de aceite visual. [Regras e provas](MM50_PRODUCAO.md).

## Decisão obrigatória de Yan, 08/12/2026 (horário de Brasília)

O nível de qualidade de Stardew Valley, melhorado, é requisito do **jogo completo**: jogabilidade, direção artística, conteúdo, sistemas, narrativa, áudio, controles, estabilidade, profundidade, progressão e experiência a longo prazo. Não é apenas uma meta gráfica e não é opcional. Vale para Claude, Jarbas, Codex e qualquer agente, em toda retomada.

Preservar identidade autoral, arte final 100% PixelLab, perspectiva/régua vigentes, Android paisagem offline e ausência de combate do jogador. A equivalência é de qualidade, não de reprodução literal de assets, mapas, personagens, nomes, textos ou minijogos. Multiplayer não entra automaticamente no escopo offline; mudança de escopo exige decisão do Yan. Ecologia e manejo não violento, exploração, relações e decisões rurais devem ocupar a profundidade de gameplay de sistemas que não serão copiados.

## Referências de estudo (consultadas em 08/12/2026)

- https://www.stardewvalley.net/about/ — agricultura, ofícios, comunidade, histórias pessoais, calendário, exploração, projetos comunitários, família, pesca, fabricação, decoração e música.
- https://www.stardewvalley.net/press/ — amplitude da experiência e adaptação de interface/controles para mobile.
- https://stardewvalleywiki.com/Perfection — variedade de objetivos de longo prazo e acompanhamento de coleção/progresso; não copiar requisitos nem percentuais.
- https://www.stardewvalley.net/media/ — estudo visual obrigatório, sem redistribuição de assets.

Usar referências atuais para investigar cada sistema antes de projetar ou concluir. Não converter números de conteúdo da referência em alegações de implementação nossa.

## Matriz de entrega global (estado inicial: checkpoint MM08-B; qualidade ainda NÃO aprovada)

| Frente | Evidência existente registrada | Lacuna que impede paridade | Critério de conclusão observável |
|---|---|---|---|
| Arte/cena | casa_d, galinheiro G8 e Teo D candidatos | acabamento, vegetação repetitiva, água/solo, densidade, famílias incompletas | comparativos em cena à mesma escala, arte original, todas as categorias coerentes; aceite Yan |
| Movimento/controle | deslocamento contínuo, toque nativo, testes de fluxo | animações/interações específicas, leitura e sensação no celular | caminho, ação, contato, interrupção, feedback e uso real em Android sem regressões |
| Agricultura | nabo, tomate, ferramentas, estações | variedade, calendário, solo, irrigação, processamento, inverno e decisões de cultivo | ciclo completo de cada cultura, etapas visuais, restrições climáticas, estratégias rentáveis variadas, save |
| Pecuária | galinhas, ovos, humor do bando, reprodução | variedade, abrigos, ações/animações, dieta, saúde, crescimento e manejo | animais com estados e necessidades próprios, interação, circulação, consequências e recuperação; sem combate |
| Ecologia/clima | clima por estação, chuva/neve, rebrote e limite de pesca | biodiversidade, habitats, causalidade e simulação perceptível | cadeias causais verificáveis entre água, solo, clima, alimentação, fauna e flora; simulação com orçamento de desempenho, sem tarefas maçantes |
| Comunidade | Teo, rotina, presentes, amizade, pedidos | povoado habitado, NPCs distintos, relações, diálogos e histórias | rotinas por horário/clima, trajetos e encontros, personalidade, mudanças relacionais, eventos com consequências e persistência |
| Família | nenhuma implementação comprovada neste checkpoint | romance, casamento, filhos, dinâmica doméstica | arco próprio de relacionamento, escolhas e vida familiar, sem copiar personagens/histórias |
| Propriedade | casa, galinheiro, roça, melhorias | reforma visual progressiva, construções adicionais, interiores e decoração | comprar/construir/reformar, usar acessos reais, colocar móveis, conservar objetos no save e verificar colisões/oclusão |
| Economia/progressão | catálogo, remessa, perícias, missões e melhorias | caminhos alternativos de progresso, sumidouros significativos e equilíbrio multianual | bots com estratégias diferentes, testes de anos/estações/save, sessões humanas de início/meio/fim, decisões econômicas não dominadas por uma atividade |
| Exploração/coleções | mapa inicial 40×26 | mundo conectado, lugares, descobertas e objetivos próprios | regiões distintas acessíveis por caminhos lógicos, descobertas e coleções com recompensas, retorno persistente |
| Pesca/ofícios | duelo de pesca, cozinha, fabricação | espécies/habitats, ferramentas, animações, máquinas e variedade | mecânicas completas com feedback, dificuldade calibrada, escolhas de produção e receitas úteis |
| Festivais/narrativa | feiras, concursos, cenas Teo, diário | eventos habitados, cenário festivo, histórias e arcos próprios | eventos sazonais jogáveis, rotinas especiais, consequências, cenas/diálogos/áudio e recompensas integrados |
| UI/acessibilidade | grade, catálogo, diálogos, HUD, controles | ícones, acabamento, legibilidade, feedback e fluxos mobile | toque, navegação, estados vazios/cheios, textos, interrupção e tamanhos de tela sem transbordo; comparação visual e aparelho |
| Áudio | sons sintéticos provisórios | trilha e efeitos de qualidade profissional, mixagem | audição humana, música/ambiência coerentes por local/estação/hora e controle de volume |
| Engenharia/Android | CI, testes, APK ARM64, save versionado | teste em S23, desempenho real, estabilidade e recuperação | APK de release validável, boot/frametime/memória em aparelho, toque, sessões longas, suspensão/retorno, save/carga e recuperação |
| Experiência completa | fatia vertical inicial | começo, meio e fim integrados, longevidade, diversão | sessões reais com caminhos de jogo variados e avaliação do Yan; ausência de bloqueios críticos e sistemas centrais aprovados |

## Gate obrigatório em todos os checkpoints

Para cada frente alterada, documentar: referência concreta, lacuna anterior, decisão de design, implementação, prova técnica, evidência de cena/uso, avaliação qualitativa comparativa e pendências. Usar estados: não iniciado, protótipo, integrado, tecnicamente validado, candidato de qualidade, aprovado por Yan. CI verde não muda automaticamente o estado artístico nem comprova diversão, riqueza, acabamento ou qualidade final.

Critérios eliminatórios: regressão funcional, perda/corrupção de save, ação/colisão incoerente, interface inacessível, arte de outra família, sistemas centrais sem profundidade, ausência de evidência ou aprovação fabricada. Corrigir antes de promover; não esconder pendência nem baixar testes para passar.

A entrega final não se declara equivalente/superior enquanto as frentes centrais tiverem lacunas impeditivas. Não inventar percentuais de progresso sem métricas e evidências; contagem de testes, PNGs e commits não substitui qualidade. O tamanho de cada lote deve priorizar fatias jogáveis completas, não expansão de conteúdo sobre uma base reprovada.

## Orçamento e continuidade

Manter ledger e tetos autorizados por categoria, reserva de 300 e fluxo PixelLab. A autorização geral de objetivo não libera gastos fora do lote aprovado. Atualizar GDD, Obsidian, skill, checkpoint e matriz em cada integração; manter a branch principal protegida de trabalho experimental. Validação e aceite de Yan permanecem necessários.


### MM08-C2 (candidato)
Agricultura/UI: planejamento de sete dias e risco sazonal propostos em código; comprovar CI, leitura em cena e S23 antes de promover. As lacunas de variedade, arte, economia e profundidade continuam abertas.


### MM09 | Direção de jogo
MM08-C2 tecnicamente validada (CI 48206822789, UI 120 checks, APK debug exportado). Não há validação S23 nem aceite visual. Aplicar `.claude/skills/stardew-game-director/SKILL.md` a todas as frentes. Primeira auditoria de culinária aponta 7/8 receitas com margem positiva sobre os insumos e falta de bot cozinheiro; não demonstra ainda dominância. Lacunas da matriz seguem abertas; verificar `AUDITORIA_GAME_DESIGN_MM09.md`.


### MM09-A (candidato)
Culinária: novos preços-base e cotação contextual propostos; teste anual de cesta idêntica e vendas reais incorporados à CI. Ainda não validado no Godot/aparelho neste commit. Estratégias de produção completas e processamento com máquinas continuam pendentes.


## MM09-B | Manejo do solo e retenção de água (candidato)
- Referências consultadas: USDA NRCS https://www.nrcs.usda.gov/conservation-basics/soil/soil-health/soil-health-for-water-quality-and-quantity e https://www.nrcs.usda.gov/getting-assistance/other-topics/organic/nrcs-assistance-for-organic-farmers/healthy-soils. Matéria orgânica, estrutura e rotação influenciam retenção e saúde do solo. Índice 0–100 e coeficientes são decisões de gameplay, não medições científicas. Descanso até o neutro pressupõe resíduos implícitos; solo nu real não é recomendado.
- Índice neutro 50; colheita repetida −8, alternada/primeira −4; adubo consumido em crescimento +12 e mantém bônus de crescimento existente; repouso recupera 2 até 50. A partir de 80, água nova pode sustentar uma noite adicional, exceto inverno e verão ensolarado. Reserva é consumida uma vez, chuva/rega renovam. Sem penalidade nova de crescimento por índice baixo: benefício opcional, sem grind obrigatório. Geada limpa adubo pendente. Aba Planejar informa plantas úmidas e solo bem cuidado. Não há irrigador físico ou arte nova.
- Save v6: novo campo manejo_solo separado, valida um registro por canteiro, coordenadas, faixa, última cultura e reserva. v1–v5 migram para índice neutro mantendo as antigas linhas de solo, umidade e culturas. Não fazer downgrade de v6 para versão anterior. Testes de fluxo, clima, adubação, rotação, limite, migração, estado inválido sem mutação, continuidade e CI. Validação ainda pendente; sem PixelLab gasto.


## MM09-C | Compostagem e reciclagem rural (candidato)
- Base de estudo: EPA https://www.epa.gov/sustainable-management-food/composting (resíduos vegetais e esterco, decomposição aeróbica); UMN Extension https://extension.umn.edu/agriculture/animals-and-livestock/poultry/raising-chickens-for-eggs (manejo da cama). Processo real leva semanas/meses e exige controle de umidade, aeração e segurança; os 3 dias virtuais são abstração de gameplay, não instrução de compostagem real.
- A colheita gera 1 unidade de resíduos, cada noite gera uma unidade de cama a cada duas galinhas alimentadas; estoques internos de 12. Um lote mistura 3+3, matura em 3 noites e rende 2 adubos existentes; um lote ativo/pronto por vez; sem produção infinita. Sem novo sprite/ícone, preço ou XP. Manejo via Planejar → Compostagem: consulta em qualquer lugar, iniciar/recolher só diante da porta do galinheiro; sem alegar objeto físico existente. Composteira PixelLab, posicionamento e animação pendentes. Adubo mantém integração com crescimento, saúde do solo e retenção.
- Save v7 preserva v6 e migra anteriores com compostagem vazia; campo e transições validados; não fazer downgrade. Testes reais de colheita, alimentação, tela, tempo de maturação, save/reload, recusa remota/duplicação, limites e migração. CI pendente, sem inspeção no S23, zero créditos. Não representa paridade Stardew.


## MM09-D | Irrigação localizada (candidato, 08/12/2026 Brasília)
- Referência técnica: FAO https://www.fao.org/4/s8684e/s8684e07.htm (irrigação localizada) e University of Minnesota Extension https://extension.umn.edu/natural-resources/conservation/agricultural-soil-and-water/irrigation (programação conforme umidade/clima). Coeficientes, preços e capacidades são decisões de gameplay, não parâmetros agronômicos.
- Rede de gotejo comprada no catálogo: 1.800 moedas/agricultura 3, 3×3, até 8 regas por manhã, reservatório 24; expansão 5.500/agricultura 6, 5×5, até 20, reservatório 60. Configuração pelo Planejar → Irrigação: olhar para canteiro válido para marcar centro; olhar para água da lagoa para abastecer (-4 energia por enchimento); sem rega instantânea ou consumo do regador. Na manhã, ordena por proximidade do centro e coordenadas, rega apenas cultivos não maduros/secos/da estação, respeita água e limite; chuva, neve, inverno e solo ainda úmido poupam reserva. A lagoa ainda não possui volume ecológico simulado.
- Save v8 preserva campos e migra v1–v7; valida nível/centro/capacidade, expansão e coordenada real do mapa, incluindo estados inválidos sem mutação. Testes de compra, entrega, localização, chuva, umidade retida, planta madura, esgotamento, continuidade, UI e migração. Bot de partida longa cultiva com rede (marca e abastece), casual não compra. A arte física de tubulação, reservatório/emitidores e leitura visual da cobertura ainda não existem; usar umidade dos tiles existentes, não alegar irrigador físico integrado. Nenhum crédito PixelLab consumido. Branch novo-rpg/mm09d-irrigacao, dependente da CI MM09-C e de sua própria CI. Não fazer downgrade de saves v8.


## MM09-E | Aves individuais e vínculo (candidato)
- Estudo: https://www.extension.umd.edu/resource/sickness-behavior-chickens-fs-1178 e https://www.msdvetmanual.com/behavior/behavior-of-poultry/behavior-of-poultry; aves têm comportamentos naturais e diferenças individuais. Perfis, pontos e reações aqui são abstrações autorais, não diagnóstico veterinário nem IA que aprende.
- Adultas recebem ID estável, nome padrão, perfil (curiosa/tranquila/sociável), dias desde registro adulto, bem-estar e vínculo. Compra/amadurecimento acrescentam registros; ração coletiva é distribuída por prioridade rotativa determinística, sem alterar quantidade consumida, ovos ou felicidade coletiva. Aves curiosas/tranquilas têm velocidade e pausas distintas no mesmo modelo de circulação com colisão; sociáveis ganham vínculo mais rapidamente. Aba Animais permite consultar em qualquer lugar e cuidar opcionalmente uma vez por dia junto ao galinheiro. Sem recompensa material ou obrigação de carinho. Nomes ainda não editáveis; pintos não têm ficha; necessidades de água, abrigo, banho de poeira, forrageio e ninho individual, animações e interação física pendentes. Não afirmar que a idade registrada é biológica ou que vínculo muda produção.
- Save v9 preserva v8 e anteriores, novos registros validados por contagem/ID/faixa/dia; antigos começam com registro neutro. Testes de compra/amadurecimento, ração parcial, cuidado, migração, recusa atômica, UI e continuidade. Branch novo-rpg/mm09e-aves, depende da CI da irrigação e de sua própria CI. Zero créditos, nenhuma aprovação artística; não fazer downgrade do save.


## MM09-F | Interação direta com aves (candidato)
- Circulação passa a pertencer à FarmSim, com posição compartilhada pela visão e pelo contexto de ação; o relógio avança as aves apenas uma vez. Posição é transitória, reconstruída no carregamento; identidade/vínculo continuam persistidos no save v9, sem novo schema. Mão + ave na célula à frente e distância inferior a 28 px permite carinho individual; prioridade anterior de NPC, gatilho, água, flor e cultura preservada. A ação usa a mesma trava diária do menu, sem energia/recurso extra, e causa pausa curta no local. Feedback com nome da ave; correção do aviso de colheita que dizia nabo mesmo ao colher outra cultura.
- Estendido o teste integrado de toque para caminhar até uma ave real, verificar a mesma referência da cena, interagir e impedir duplicação. Gate de CI obrigatório; ainda sem teste de aparelho, animação PixelLab de carinho, colisão jogador/ave ou comportamento de aprendizagem. Sem créditos consumidos. Branch novo-rpg/mm09f-interacao-aves depende de MM09-E e sua própria CI.


## MM09-F | Encerramento técnico e retomada Claude (09/12/2026, Brasília)
CI 48218241193 concluída com sucesso, jobs testes e apk. Culinária 3367/0, solo 47/0, compostagem 45/0, irrigação 34/0, aves 108/0, fluxo por toque 81/0, longrun 65/0, UI 121 checks. Perfil Linux p95 andando 15,06 ms, memória estática 36,2 MB, 354 draw calls, 439 nós. MM09-D/E/F integradas por fast-forward à branch Claude no commit eaeca9a. Save atual v9; sem validação S23 ou aceite visual. Não fazer downgrade. Nenhuma chamada PixelLab nas rodadas Jarbas MM08-C a MM09-F. Último saldo registrado 1208,4, lote D 23/60; conferir ledger/saldo antes de gerar. Restantes registrados por categoria: Teo 6, arquitetura 5, interface 18, vegetação/terreno 8; reserva 300 intocável. Não converter saldo geral em autorização adicional.


## MM11 | Autorização explícita do Yan (09/12/2026)
Yan respondeu **Sim** à autorização da paleta experimental de objetos/vegetação e ao lote E de 22 créditos. Registry libera somente extração de cores da paleta `tools/paletas/objetos_vegetacao_proposta_v1.png`; nenhuma mudança em `aprovados`/`reprovados`, nenhum aceite de G8, Teo D ou arquitetura definitiva. Ledger E: composteira 3, irrigacao 3, vegetacao 4, interface 5, animais 6, correcao 1 (somente correção de família do E). Reserva 300 intacta; saldo registrado 1189,4 (confirmado anteriormente pelo Claude), novo gasto nesta autorização 0. D 42/60 preservado: Teo 6, arquitetura 5, vegetação 7. Sem realocação automática, custo desconhecido, calibração não autorizada ou geração antes do dry-run. Animações animais precisam de método e régua próprios, sem usar o gate de protagonista humana. MM10-A branch `novo-rpg/mm10a-auditoria` commit 139b71d: job testes verde (181 checks UI, paleta 44/6 fontes); APK ainda pendente na consulta. Autorização publicada separadamente sobre MM10 estável para evitar integrar código sem CI completa. Ao integrar MM10-A, preservar ledger, registry e status experimental desta autorização.


## MM12 | Lote F autorizado por Yan (09/12/2026)
Yan respondeu **Sim** à proposta de lote F de 120 créditos. Ledger registra arquitetura 22, vegetacao_terreno 25, personagens 28, culturas 20, fauna 15, objetos_ui 10. Último saldo registrado 1173,4 (não reconfirmado nesta edição), D 46/60, E 12/22; reserva 300. Saldo teórico após F integral 1053,4, ou 1029,4 se também consumir os 24 restantes de D/E. Nenhum crédito gasto por Jarbas. Conciliar lotes existentes, preservar tetos/categorias e não realizar novas calibrações de custo desconhecido. Acelerar por famílias completas, amostra em cena antes das variantes, planejamento e engenharia em paralelo; revisão espacial de cada objeto e conjunto. Ver `MM12_PRODUCAO_EM_FAMILIAS.md`. Aprovação de orçamento não aprova arte. Branch QA `novo-rpg/mm11-integracao-qa` 643fa79 contém remessa reposicionada, sobreposição arbusto/cerca corrigida, inventário e gates espaciais; rebase/merge consciente sobre povoado MM11-6, sem sobrescrever layout, ledger ou novos ativos. CI 48277235379 falhou sem jobs; causa não comprovada, não declarar versão tecnicamente validada. Sem teste S23.


## MM17-H1-C5-R | Ciclo de vida das cutscenes (Jarbas, 09/12/2026 BRT, candidato)
Base 875cf0a. Auditoria estática: quando confirmar() entra diretamente em fim, avancar() retornava vazio e CenaView nunca recebia o evento que descongela o jogo; cena instantânea tinha o mesmo problema. Flags de emissão também sobreviviam a iniciar() no mesmo objeto. Passo fim cortava movimentos paralelos; pular() deixava índice após o último passo, incompatível com de_dict. Correção candidata preserva entrega de fim exatamente uma vez mesmo fora do avanço temporal, reinicializa flags, aguarda movimentos paralelos, mantém índice terminal válido, recusa camera_inicial malformada e passos após fim. 14 regressões explícitas adicionadas à suíte existente. Nenhuma mudança na cena autoral, save do jogo, preços, mapa, arte, controles ou ledger. Objetivo: narrativa com retorno confiável à autonomia do jogador, sem softlock em eventos futuros. Fonte: inspeção de cena_dirigida.gd e cena_view.gd na base indicada; não houve execução local Godot. CI e APK do candidato ainda exigem validação, bem como cena no S23. Não declarar paridade ou aprovação. Branch isolada novo-rpg/mm17-cutscene-lifecycle; integrar apenas sobre head atualizado com CI verde, sem sobrescrever Claude. Arte casa_d, piloto modular e fachada permanecem prioridades e trava vigente; zero créditos PixelLab.


## MM17-H1-C5-R | Integração após CI verde (09/12/2026 BRT)
875cf0a e 1c9916d validados independentemente: runs 48446904584 e 48447465398, testes e APK success. 92f2bca (run 48448125123 success) acrescentou somente documentação do Claude em MM17_RESULTADO_CLAUDE.md, sem sobreposição com as sete alterações de Jarbas. Integração com ambos os pais e CI própria. Não considerar validação combinada antes do novo run, nem S23 ou aceite artístico. Zero créditos. Decisão operacional de Jarbas: aproveitar/corrigir exterior atual antes de novas tentativas pagas; autorização de casa_d como fonte de paleta/entrada em ativos_referencia.json não foi concedida nesta rodada. Não alterar a trava de interiores. Separar serviço físico de ferramentas da reforma visual: prazo, custódia e retirada podem ser implementados sem arte nova, com interface existente; ainda pendentes. A nova cena de chegada não torna todo o sistema narrativo concluído.


## MM17 | Caderno de descobertas (Jarbas, candidato)
Base 6b07b6d (CI 48452683502 success), branch novo-rpg/mm17-caderno-descobertas. Nova página Diário > Descobertas, com grupos Fazenda, Natureza, Pesca, Cozinha e Ofícios, baseada no catálogo real (26 entradas no snapshot), progresso único e dicas; ícones existentes no tamanho nativo/siglas, sem novo asset. Reusa Progresso.stats para evidência de colheita, pesca, coleta, ovos e receitas; acrescenta somente stats específicas para colheita na estufa e retirada de beneficiados, sem alterar contadores antigos de missão. Compras/presentes/posse não comprovam descoberta. Saves antigos preservam evidências disponíveis; produtos de estufa/benefício já recolhidos sem registro específico terão de ser registrados novamente (não inventar histórico). Consulta não muda estado, nenhum prêmio/moeda/XP novo, nenhuma obrigação de completar. Extensível a novos itens e regiões; não é museu, doação física, bestiário científico nem sistema de coleções completo. Testes UI e obras ampliados com unicidade, acesso, layout, troca de grupo, persistência, ausência de efeito e eventos reais. CI candidata pendente, sem execução local Godot, sem S23 ou aceite visual. Nenhum crédito PixelLab e sem alteração no ledger. Escolha operacional de Jarbas para ampliar objetivos de longo prazo sem bloquear a produção gráfica.


## MM17 | Consolidação técnica de 10/12/2026
Base Claude ed98408, CI 48468437195 success. Candidatos Jarbas 32fa680 e 5764b37, CIs 48454241584 e 48455350649 success. Candidato combinado exige CI própria; não modificar versão estável até validar. Saldo registrado 971,8, reserva 300, H1 70,4 restantes, H total 580,4 restantes. Reforma visual, padrão casa_d, fauna pequena e S23 ainda pendentes; zero créditos ou mudança de ledger nesta consolidação.


## MM17 | Parede alta do piloto casa_d (Jarbas, candidato, 10/12/2026)
Base Claude 0dedcea, CI 48553640996 success. UI corrigida, 474 objetos preservados no mapa publicado, saldo registrado 971,8 e reserva 300. Branch novo-rpg/mm17-casad-parede-alta: piloto não ativo passa de 16x14 para 16x18, altura das faces 32→64 px; viga/rodapé únicos e miolo em recortes 1:1 dos componentes existentes, vigas de canto; demais pilotos usam a altura anterior. Planta e móveis remapeados; análise independente 134 células de piso, 106 livres e alcançáveis, 2 cômodos. A geometria mista acrescenta piso à sala ao elevar o fundo do quarto; não é migração de save nem planta aprovada. Gate e testes de pixels adicionados, CI produz `qa_out/casa_d_piloto_64.png` pela composição headless (não captura de gameplay). Não houve execução Godot local nem revisão dessa imagem nova; CI a confirmar. Comparativo prévio inspecionado: chaminé incompleta, porta lateral sem moldura, tapete, iluminação e composição permanecem pendentes. Nenhuma geração, mudança de arte original, ledger, allowlist, layout ativo ou save; nenhum crédito gasto. Não ativar piloto antes de validação funcional, arte, portais (fora da fixture não corresponde à porta da casa), migração e S23. Autorização específica para uso pago de casa_d/Lúcia não concedida. Ver Obsidian/MM17_PAREDE_ALTA_CASA_D.md.


## MM17 | Bem-estar e produção leiteira (10/12/2026)
Base 89e576e, CI 48693774708 success (CRIAS 31/0, QA_FIM 0, PERF_TESTES_OK, APK 16479815080). Estudo complementar da documentação de Animal data e Animals; evidência binária anterior em 21_ANIMAIS_NUTRICAO_CRIAS.md, sem nova extração nesta sessão por indisponibilidade do ambiente local. Ver 22_BEM_ESTAR_PRODUCAO_LEITE.md. Carreiras configuradas: bem-estar bovino 0..100 (inicial 60), alimentação +4/noite e escovação +2 quando alimentada, fome -12 e afeto -1; leite básico se alimentada e espaço, bônus fixado na produção com afeto >=8 e bem-estar >=75, teto de 2 lotes regulares com até 1 extra por lote. Ficha, previsão pura e ação contextual usam a mesma regra; HUD de fome; silo alterna prioridade entre zebus. Save v16 validado, coexistente com v14/15, migração no primeiro ciclo preserva produto disponível, legado inalterado. Nova suíte gado_bem_estar_tests com ciclo de 112 dias integrada à CI. Valores autorais candidatos, balanço longitudinal/qualidade visual ainda pendentes. Zero créditos, nenhuma arte nova ou bezerro, sem validação S23. Branch novo-rpg/mm17-bem-estar; próxima frente: comportamento e abrigo/pasto, sem teleporte ou sprites provisórios.


## MM17 | Rotinas climáticas e repouso animal (10/12/2026)
Base f366c24 CI 48697233196 falhou na jogada em cena (GADO_BEM_ESTAR 203/0; QA_FIM 4, caminho da cozinha bloqueado, APK pulado). Novo trabalho: rotina_animais.gd, galinhas voltam andando a pontos existentes no terreiro em chuva/neve, janela diurna mais curta no inverno; zebus buscam pontos físicos de descanso próximos de árvores no calor, chuva/frio e domésticos à noite, com BFS limitado, reserva, subpassos e espera. FarmSim transmite clima/estação; fichas mostram estado real. Aves usam retângulos dos demais atores na movimentação real, preservando colisão e reservas estáticas. QA candidato recupera rotas pelo pé real e evita repetir arestas bloqueadas, sem teleporte, com diagnóstico; causa exata do bloqueio anterior não comprovada. Nova suíte rotina_animais_tests. Ver referencias/stardew_valley/biblioteca_mm17/23_ROTINAS_CLIMA_ANIMAIS.md; fontes públicas complementam relatório binário 21 (sem nova extração, ambiente local indisponível). Sem alterações de mapa/arte/save/preços/créditos; não é abrigo fechado nem reprodução bovina. Nova branch candidata novo-rpg/mm17-rotinas-animais; CI pendente e S23 não testado.


## MM18 | Auditoria macro e expansão sistêmica (11/12/2026)
Base 64026b7 CI 48699123689 success (ROTINA_ANIMAIS 22/0, GADO_BEM_ESTAR 203/0, QA_FIM 0, PERF_TESTES_OK, APK 16481856017). APKS completo reaberto e três splits conferidos pelo manifesto. 3.550 XNB identificados, 3.533 cabeçalhos lidos, 17 fontes LZX pendentes; 2.179 dicionários primitivos integralmente lidos com 162.893 registros (inclui traduções); 69 catálogos principais, 20 integralmente lidos (1.978 registros). Métricas, matriz de lacunas e evidências em referencias/stardew_valley/biblioteca_mm17/24_AUDITORIA_MACRO_E_CORREIO.md e metricas_macro_catalogos.json. Scanner agregado tools/lab_xnb_catalogos.py (versão publicada ainda não executada; método local executado). Não equivale a decodificação de todos os catálogos refletivos ou lógica em execução. Ilha Viva: 35 itens, 6 culturas, 10 receitas, 34 missões. Implementação candidata de correspondência: dez cartas autorais, três anexos únicos, condições ampliadas por estatística/amizade/clima/local/hora, correção de estação JSON, entrega no amanhecer, leitura no Diário, persistência e validação dos marcadores em stats, testes de UI/save/condições e gate APK. Sem novo schema, bloqueio de receitas, mapa, arte ou créditos. Branch novo-rpg/mm18-sistemas; CI candidata pendente, sem S23. Prioridades macro: abrigo físico, mundo conectado, comunidade/família, ofícios, expansão de conteúdo, arte/masculino e integração da linha Claude sem sobrescrever trabalho.


## MM18 | Cozinha, despensa, lotes e aprendizado (11/12/2026)
Base 05618ca, CI 48749079218 success (CORREIO 27/0, QA_FIM 0, PERF_TESTES_OK, APK 16503835419). APKS completo reaberto (419.940.074 bytes, SHA-256 36339b68b29f150bb1381ebddc2de3aecd0c60691265ef87af5521307673ef4a). Leitura integral de 81 receitas culinárias e 150 de fabricação, contagens de ingredientes, campos e prefixos de desbloqueio; evidências em referencias/stardew_valley/biblioteca_mm17/25_RECEITAS_LOTES_APRENDIZADO.md. Aplicação: receitas.gd planeja transação atômica até 20 lotes, mochila primeiro, despensa somente por opt-in, remessa isolada, validação de quantidade, saída, acesso físico para lotes/despensa/técnicas, eventos e XP por lote. Cotação por quantidade respeita saturação e feira. UI mantém 1 lote e despensa desligada no início. Quatro técnicas opcionais nas carreiras configuradas (caldo de bagre, salada com laranja, ração de milho, adubo vegetal) com desbloqueios por leitura de carta/perícia, mesmas saídas e arte autoral existentes, sem retirar 10 receitas anteriores. Catálogo JSON, aba Técnicas, rastreio em stats, testes de lote, conservação, save, UI e margens de 112 dias, gate APK. Não muda schema, mapa, arte, preço-base ou créditos. Candidata novo-rpg/mm18-cozinha; CI pendente, Godot local indisponível, S23 e revisão visual pendentes. Próxima frente: profissões, cadeias produtivas, mundo e consolidação com Claude.


## MM18 | Especializações profissionais e cotação eficiente (11/12/2026)
Base 4a99741, CI 48751673494 ainda em execução no QA ao fechar; última base verde 05618ca (48749079218). APKS original reaberto, hash 36339b68b29f150bb1381ebddc2de3aecd0c60691265ef87af5521307673ef4a. Inspeção estrutural de Achievements.xnb (39 registros raiz, 3 leitores) e Powers.xnb (36 registros raiz, 6 leitores); documentação de Skills consultada. Ver referencias/stardew_valley/biblioteca_mm17/26_PROFISSOES_PROGRESSAO.md. Oito especializações autorais (duas por perícia), escolha no nível 5, benefício evolui no 10, sem bloquear outros ofícios ou impor escolha a saves. Integração com venda, janela de pesca, coleta de madeira/pedra, energia de pratos e rendimento de fabricação; interface Perícias/Especializações com confirmação. Save v17 apenas com escolhas, compatível com v14-v16, valida XP e IDs. Otimização exata da cotação de mercado (320.000 comparações independentes Python sem divergência; não é execução Godot). Nova suíte profissoes_tests.gd na CI, catálogo obrigatório no APK. Candidata novo-rpg/mm18-profissoes; testes Godot, visual, S23 e balanceamento pendentes. Sem arte, créditos, preço-base ou mapa novo; branch Claude não alterada. Próxima frente: cadeia produtiva e contratos por ofício, análise longitudinal e integração das candidatas.

## MM22-C | Estoque, qualidade e bancadas · 12/12/2026

[Decisões técnicas, matriz por chamada, regressões e balanço](MM22C_ESTOQUE_QUALIDADE_PRODUCAO.md). Base 6111d448, branch novo-rpg/mm22c-codex. Prêmios e encomendas persistem quando não cabem. Nabo selecionado por manejo conserva grau na transferência e compartilha demanda. Duas bancadas com reserva e saída persistida. Schemas condicionais v18–20. Simulação de 336 dias mostrou vantagem da pesca e dificuldade de iniciar só com aves sob reserva do bot. Rebrota segue experimental por arte e economia. Conferir CI e artefatos do HEAD. Nenhum gasto PixelLab, mudança de mapa ou aceite S23/visual.

## MM23 · Evidência exigida na candidata

| Frente | Verificação reproduzível | Limite |
|---|---|---|
| Entrada | abertura_mm23, criação, marcha, enxada, planejamento, sementes, água, save e retomada | Xvfb não mede conforto de toque |
| Retorno | economia_mm23_tests, 8 políticas × 3 dificuldades × 2 sementes, dias 28/112/336 | estimativa de percurso |
| Conservação | qualidade_tests, conservacao_tests e obras_prop_tests, migração, transações e recusa atômica | manter estoque por ID e normal derivado |
| Pesca | mata_baobas_tests, lagoa_estoque_tests, ui_tests, trilhas reais, origem e previsão | pesos candidatos |
| Visual | [auditoria de 516 quadros e controles negativos](MM23_ARTE_FILA.md) | inspeção parcial, sem aceite de família |

Comparar as capturas abertura_mm23, manejo_mm23, pesca_mm23, qualidade, oferta_mm23 e bancadas do artefato qa-capturas. A produção de tomateiro adulto colhido continua condicionada ao preflight autenticado e à revisão da amostra em escala e em cena. Preservar as travas de interiores e famílias reprovadas.

## MM24 · Circulação e serviços

Exigir correspondência entre água e máscara, conectividade dos 20 destinos nos 444 estados, percurso físico sob chuva e neve, acesso do morador e saída de visitante em save antigo. Conferir transações, atraso, limite diário, reabastecimento, retomada e orientação no HUD. Evidências em [MM24](MM24_MUNDO_E_MUTIRAO.md) e qa-capturas. A planta SVG não substitui capturas no zoom do jogador. Aceite de arte, uso físico no S23 e playtest permanecem independentes.

## MM25 · Testes de integração
Conferir o percurso da cozinha entre os 21 destinos, o toque com confirmação, o cardápio nas quatro estações, o reencontro após a virada do mês e a prioridade de alimentação após recarregar JSON. Comparar as mesmas cenas [antes e depois](MM25_PRACA_E_PAISAGEM.md). Distinguir renderização por software, tradução de ABI em emulador e aparelho físico.

## MM26 · [Estações e evidências](MM26_ESTACOES.md)

Validar mudança sazonal também pelo solo, som, coleta, disponibilidade de água e acesso à economia. Comparar dia 68, 91 e 113 com céu e hora iguais. A fonte deve permanecer livre.


## MM27 · [Voltas da ilha](MM27_VOLTAS.md)

Regerar o mapa, validar o hash com reversão do pavimento e testar passagens de equipe e visitantes. Cobrir transição anual e pilha cheia no prêmio.

## MM34-H | Projeção na rua, 12/12/2026

Verificar a peça junto a uma fachada em escala nativa e no enquadramento final. As linhas da frente, os vãos, o contato dos pés e o terreno visível ao redor vêm antes do detalhe de superfície. A escala sozinha deixava passar tablado em diamante e pontos de vista incompatíveis. A direção da fachada não se aplica à marcha dos animais. [Teste, exemplos e uso do gerador](MM34_HARMONIA_VISUAL.md).

## MM35 | Leitura do solo e do caminho

Comparar o mesmo terreno antes de lavrar, após plantar e após regar. Conservar a textura fora do alvo e a leitura dos pés. Na cerca e nas portas, testar movimento real pelos dois lados. Na tela do Android, conferir que os comandos mudam o estado do jogo e que o save corresponde à partida. Um aviso do sistema pode produzir uma imagem colorida mesmo quando a fazenda está inacessível. [Exemplos e limites](MM35_MAPA_E_CULTIVO.md).

## MM37 | Evidências da rodada

| Sistema | Prova | Ponto em aberto |
|---|---|---|
| Leitura do espaço | Mesmo enquadramento em três estados e saída com HUD nos dois Android | Avaliação de Yan sobre a identidade da fachada e das massas de folhagem |
| Controle e resposta | Caminhada por toque interrompida pelo analógico, quatro colheitas, toque repetido sem cobrança extra | Conforto no telefone físico |
| Rotina e recompensa | Acesso compartilhado, pasto finito, cocho, fardo e carga após recarregar | Leitura da portinhola à distância |
| Persistência e estabilidade | Cinco arquivos legados e slot real no emulador | Fluidez com GPU móvel, p95 local acima da meta |

[Comparações e protocolo da MM37](MM37_QUINTAL.md). Aceite artístico pendente.

## MM39A | O caminho antes da casa

| Sistema | Prova | Falta verificar |
|---|---|---|
| História e recompensa | Duas ações no mundo, páginas de reencontro, leitura repetida sem pagamento adicional, carta e quatro finais | Descoberta das pistas sem abrir o mapa |
| Interface e navegação | Prévia reversível, 230 passos com atores, página dentro da carta e nome da Foz acima da marca | Percurso integral nas duas origens por toque no aparelho |
| Persistência | Oito arquivos da MM38, leitura da pista pendente e dois perfis no emulador | As instalações usam diretórios privados separados |
| Exterior | Seis caminhadas de referência, ilhotas e passagens após coleta, rebrota no dia 8 | Construir travessias da costa e testar chuva e feira |
| Áudio e desempenho | Mídia inalterada por hash, abertura e plantio em Android 15 | Caminhada lenta no emulador, áudio e desempenho físico pendentes |

[Relatório da MM39A](MM39A_PRIMEIRAS_PISTAS.md). A direção visual continua sujeita a avaliação de Yan.

## MM39B | Caminhos da roça

| Sistema | Prova | Ainda aberto |
|---|---|---|
| Cultivo e desenho | 60 alvos, três modelos, toque livre, enxada, nabo regado e desenho salvo | Orientação do editor no contexto da fazenda |
| Ambiente | 29 flores colhíveis, seis caminhos da costa, margem e duas expansões | Flor sob a copa em (31,4), variação do pomar e portas do galinheiro |
| Leitura e movimento | Comparações no Godot a 1152 × 648 e percurso no Android a 1170 × 540 | Contraste de cada ação e fluidez no telefone |
| Compatibilidade | Oito casos de cada uma das versões MM38 e MM39A | A instalação separada não transfere a partida automaticamente |

[MM39B](MM39B_CAMINHOS.md) · [MM40](MM40_MISSAO_CODEX.md). Revisão artística pendente.


## MM40 · 13/12/2026

[Quintal](MM40_QUINTAL.md) · Circulação, recarga, reação de Lúcia, apoio e alvo foram exercitados no Godot. A cena e o filme orientam a revisão. Arte inédita, leitura espontânea, áudio e desempenho em aparelho físico continuam abertos.

## MM40B · 13/12/2026

Ao estudar uma captura, indicar o número da fonte, a observação e o que será verificado em jogo. Conservar câmera, hora e progresso na comparação entre versões. Separar controles de iluminação de comparações entre APKs. Julgar cor sazonal no cenário e medir a interface em testes próprios. Conferir o toque e a partida recarregada além da imagem. [Exemplos e limites](MM40B_VARANDAS.md).

## MM40C · 13/12/2026

Na [partida com Lúcia](MM40C_PASSAGEM.md), a posição dos pés era válida e uma ave ocupava o centro de referência do caminho. Reproduzir a posição exata revelou um desvio lateral possível. Verificar os dois trechos pelo corpo inteiro antes de orientar o próximo passo. A confirmação exige saída livre, bloqueio das alternativas proibidas e chegada sem teletransporte. O teste com o analógico e o toque ao solo exercitam canais diferentes.
