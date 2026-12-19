---
name: stardew-game-director
description: Direção criativa, game design, engenharia, economia, ecologia, PixelLab e QA do RPG rural YNOVIQ; usar em toda retomada, implementação e auditoria.
---

## Regra permanente de Yan · arte e referências

**PixelLab com gasto bloqueado por Yan.** Prevalece sobre as liberações anteriores. Zero novos débitos, compras ou recargas em qualquer frente, inclusive pelo MCP. O bloqueio continua após 05/01/2027, mesmo com renovação ou saldo disponível. Só retomar mediante nova autorização expressa de Yan registrada no ledger. Usar o acervo PixelLab já aprovado e manter as lacunas na fila.

Toda arte visível do Ilha Viva deve ser **100% PixelLab**, inclusive cenários, interiores, personagens, animações, efeitos e interface. Antes de integrar, comprovar a origem no manifesto e no ledger, inclusive a cadeia dos recortes, e verificar a compatibilidade com as [83 referências](../../../Obsidian/MM40B_83_REFERENCIAS.md) na câmera do jogo. Aplicar a [régua visual do projeto](../../../Obsidian/REGUA_VISUAL_83.md) em todas as áreas. Usar o ZIP somente para comparação. Proibido copiar, extrair ou importar suas artes, misturar geradores ou preencher lacunas com gráficos provisórios. Se faltar peça aprovada, registrar a pendência e prosseguir nas partes independentes. Origem comprovada e testes técnicos não concedem aceite visual. Respeitar o orçamento de cada tarefa.

**Política financeira de 14/12/2026 suspensa.** A liberação anterior do saldo da PixelLab substituía reservas, tetos internos de fase, lote e categoria (inclusive H1–H4 e os 7 de arquitetura) e pedidos de autorização por cota em documentos anteriores. Sem compra, recarga ou saldo negativo. Valores antigos servem à auditoria. Fila paga única via tools/pl.py, custo conhecido, conferência de saldo e pendências, deduplicação, recibo, ID, hash e conciliação após cada pedido. Em divergência, suspender débitos. Yan autoriza revisar, corrigir e integrar autonomamente o que passar na câmera do jogo contra o ZIP das 17h12, com escala, contorno, perspectiva, materiais, cores, luz e função próprios, circulação e colisões verificadas nos dois avatares. Manter fora o que destoar. A autonomia não reabilita rejeitos nem atribui inspeções pessoais a Yan.

**Cor em todo o Ilha Viva, por decisão de Yan.** Antes de criar ou revisar, escolher exemplos da categoria no ZIP de 83 referências e comparar com a cena jogável. Seguir a matriz em `Obsidian/GDD_FAZENDA.md` e a diretriz cromática. Usar a paleta comum da ilha em combinações próprias de ambiente, estação e horário. Variar valores e tons de pisos, paredes, fachadas, móveis, solo, trilhas, água, vegetação por habitat, cultivos, animais, personagens, roupas, retratos, objetos, efeitos, menus e HUD. Equilibrar luz quente e sombras frias. Reservar acentos para interações, garantir a leitura de corpo e texto no celular e evitar saturação global. Registrar comparações 1× e 2× na mesma câmera, hora e clima, e lacunas de arte. Vale para áreas atuais e futuras, exclusivamente PixelLab rastreável.

Leia integralmente a skill canônica na raiz deste repositório: .claude/skills/stardew-game-director/SKILL.md. Leia seus arquivos de apoio em references/ e siga AGENTS.md. Essa é a mesma skill compartilhada com Claude, não uma versão alternativa. Em qualquer agente com acesso ao GitHub, recuperar o arquivo pelo branch e commit vigentes antes de atuar. Se não for possível lê-lo, declare a limitação. Aplicar os requisitos de Yan, preservar orçamento e separar proposta de resultado verificado.

A partir da MM25 consultar também as comparações em Obsidian/MM25_PRACA_E_PAISAGEM.md. As regras de serviços e retomada continuam na skill canônica compartilhada. Verificar separadamente a CI de jogo e o boot Android do mesmo SHA.

MM26 · Consultar Obsidian/MM26_ESTACOES.md. Ao alterar água e paleta, comparar campo, lago, lagoa e fonte nas três datas do roteiro captura_estacoes. Testar também pesca, som, regador, folhas, agendas e recompensas após recarregar. A aprovação artística permanece com Yan.

MM27 · Ver Obsidian/MM27_VOLTAS.md. Regerar o mapa com make_layout.py e validar acessos antes da captura nas quatro estações. Exercitar plantas_mm27 e estacoes_mundo. Distinguir a planta física isolada da sala ativa e o contraste do aviso da textura de gelo ainda pendente.

MM27 · A rua ao sul da oficina ocupava cinco células da campina em b5b91c1. A troca de grama por estrada preservou a passagem humana e impediu o zebu de chegar ao abrigo. Restauradas as cinco células, gado_tests passou 51 verificações, com ida de 78 segundos no relógio da simulação. Ao alterar vias, testar também rebanho e abrigo.

MM28 · Consultar Obsidian/MM28_CADERNO.md. Rodar caderno_tests, receitas_lotes, mesa_praca e estacoes_mundo. Exigir presença, confirmação, estoque atômico e recarga entre serviços. Verificar o SHA do APK com boot. Nunca ativar capturas externas como se fossem assets aprovados.

### MM29 · Contato e revisão

Consultar Obsidian/MM29_CAMPO.md. Testar mm29_tests, flow_touch_tests, correio_tests e abertura_mm23. Conferir o evento no limiar em segundos e a linha dos pés dos dois rigs nas quatro direções. Validar o texto já renderizado dentro da moldura. Repetir os turnos com postos ocupados e verificar as rotas externas com tools/ria_mm29.py. O resultado técnico não libera promoção. Não reutilizar candidatos como referência sem autorização. Consultar apenas UUIDs reais em /background-jobs/{job_id} e manter o saldo conciliado.

## MM30 · Continuidade da vila

Consultar Obsidian/MM30_VILA.md. Rodar mm30_tests e correio_tests. Cruzar a previsão de rotação com a colheita real e recarregar antes do amanhecer de visita. Verificar o lado público dos balcões e as quatro rotas de Ria em ambiente separado. Comparar o lago na mesma câmera, incluindo a perda de textura. Manter RIA_EM_CENA falso e a trava de interiores até autorização de Yan. Reconciliar o saldo remoto antes de qualquer geração.

## Identidade por família e por zona · permanente

Ler Obsidian/DIRETRIZ_PERMANENTE_IDENTIDADE_ARQUITETONICA.md e Obsidian/MM30_IDENTIDADE.md. Definir história, morador, profissão, bioma, implantação, silhueta e reforma. Para cada cômodo documentar uso, materiais, luz, objetos pessoais e equipamento. Preservar a linguagem e a qualidade de casa_d sem impor seus componentes. Aplicar o mesmo critério a fachadas, móveis, decoração, personagens e ambientes naturais. Justificar reuso neutro e separar substitutos em avaliação.

Conferir tools/familias_mm30.json e rodar python tools/check_identidade_mm30.py. Repetir turnos_mm28.gd com visitante e postos ocupados. Comparar fachada e interior sem legenda no mesmo zoom. Recusar homogeneidade disfarçada por recoloração ou adereços. Exigir procedência PixelLab, orçamento e decisão visual expressa de Yan. Preservar a trava específica de interiores.

## MM31 | Encontros e implantação
Consultar Obsidian/MM31_VILA.md. Preservar Topicos da vila, Guia de campo, o lado de leitura do banco e do caixote e os contratos arquitetônicos MM30. Validar a agenda e a chegada do ator. Repetir saída durante a câmera, interrupção da confirmação e recarga após débito. Provar acesso até a porta com a pegada bloqueada antes de alterar o mapa. Comparar a cena inteira com e sem fachada. A área livre na grade pode esconder copa, trilha, mobília ou personagens. Ria física, Soa física, fachadas, retrato e fauna dependem de Yan. O ensaio externo não libera interiores nem materiais. Usar o ledger vigente e consultar cada UUID antes de qualquer repetição.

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
