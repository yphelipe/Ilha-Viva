# GDD vivo — Fazenda YNOVIQ

**Direção artística permanente de Yan:** Stardew Valley melhorado. Mesma linguagem gráfica, perspectiva, proporções e composição em toda a cena, sem mistura de estilos, com ativos originais exclusivamente PixelLab. Aplicar [skill stardew-visual](../.claude/skills/stardew-visual/SKILL.md) e seus critérios eliminatórios em todas as tarefas. CI não implica aprovação visual. Não gastar sem autorização. Teo e galinheiro do piloto B exigem reavaliação.

Pilares: vida de fazenda, agricultura, animais, moradores e relações, clima/estações, progressão, narrativa, ecologia, mundo vivo. **Sem combate do jogador.**
Fatia 1: propriedade pequena (casa, galinheiro, vegetação, terreno, caminhos), interior funcional, UI mínima. Loop: andar → ferramenta (enxada/regador/sementes/mão) → lavrar → plantar → regar → dormir (cresce o que foi regado; vende a remessa; ovos) → salvar.
Energia 100 (enxada 4, regador 2, sementes 1); passar de 26:00 = desmaio (50% de energia no dia seguinte). Detalhes de números: `godot/scripts/sim/defs.gd`.

## Atualização MM02 — tempo, clima e economia rural (implementado e testado)
- **Calendário:** 4 estações × 28 dias (Primavera/Verão/Outono/Inverno), semana de 7 dias, ano. HUD: data, dia da semana, hora e clima; previsão de amanhã ao dormir.
- **Clima:** determinístico por dia (sem estado a salvar). Pesos por estação: primavera 55/15/30 (sol/nublado/chuva), verão 70/10/20, outono 45/25/30, inverno 35/30/35 (neve). Dia 1 sempre sol. Chuva rega o canteiro; neve congela o solo (não lavra).
- **Culturas:** nabo (primavera–outono). Plantio fora de época é recusado; na virada para uma estação fora da lista as plantas morrem e o jogador é avisado. Mais culturas dependem de arte (lote B).
- **Galinhas:** 1 ração/galinha/dia; só as alimentadas botam ovo na noite; ovos acumulam (2/vaga). Vagas 4 → 8 por ampliação (+2).
- **Catálogo da estrada (placa):** sementes ×5 (90), ração ×6 (24), galinha (300), ampliar galinheiro (600). Pagamento imediato, entrega na manhã seguinte; recusas não cobram.
- **Sem combate.** Pilares: vida na fazenda, ecologia e manejo não violento.
- **Pendente (precisa de arte aprovada):** moradores (personalidade, rotinas, diálogos, relações), pesca, mais culturas, reformas visuais, ícones de clima/estação, arte sazonal definitiva.

## Atualização MM03 — vida, ofícios e vizinhança (implementado e testado; arte dos novos sistemas é PROVISÓRIA)
- **Perícias (4):** agricultura, pesca, coleta, culinária; níveis 0–10 por XP (15/40/80/140/220/320/450/600/800/1000). Efeitos: agricultura −1 energia a cada 3 níveis nas ferramentas (nunca abaixo de 1); pesca alarga a janela de reação (0,7 s +0,08/nível) e aumenta a chance de truta; coleta +1 flor a cada 4 níveis; culinária +5%/nível de energia nos pratos.
- **Comer:** nabo +12, ovo +6, peixes +8…14, pratos +30…55 (culinária melhora só pratos). Recusa energia cheia, item ausente ou não comestível sem alterar o estado.
- **Cozinha:** fogão na casa (interior). Receitas: omelete (2 ovos), ensopado de nabo (2 nabos + 1 ovo), salada de flores (3 flores + 1 nabo). Pratos vendem 50/110/70 e restauram 35/55/30.
- **Coleta:** flores silvestres do mapa (mão); rebrotam em 3 dias; não existem no inverno.
- **Pesca:** mão de frente para a água; custa 2 energia; espera 1,5–4 s, "!" e janela curta: cedo/tarde = escapa. Espécies por estação/clima/nível (carpa 45, truta 80, bagre 30; sem bagre no inverno; chuva favorece truta). Sorteio determinista pela semente do lançamento.
- **Pecuária:** humor do bando 0–10 (+1 se todas alimentadas, −2 se esquecidas); humor ≥ 8 rende +1 ovo a cada 4 galinhas; **chocar** (1 ovo no ninho, 4 dias) → pintinho (5 dias) → galinha; compra considera ninho/pintinhos nas vagas.
- **Moradores (Teo, vizinho pescador):** rotina por tipo de dia (útil/fim de semana/abrigo na chuva e neve), caminha 34 px/s pelo mesmo mapa (BFS), entra/sai pela borda leste, **nunca pisa na célula do jogador, espera e contorna** se ele estiver no caminho. Conversa (+20 amizade/dia; falas por nível, clima e estação), presentes (1/dia, 2/semana; adora 80 / gosta 45 / neutro 20 / não gosta −20; aniversário Verão 12 ×4), níveis desconhecido→conhecido→amigo→próximo.
- **Interface:** menu (mochila com comer, perícias, amigos, opções com volumes e salvar), diálogo, cozinha, mini-jogo de pesca (desenhado pelo motor), criação (nome da fazendeira e da fazenda, validados), botão de menu tátil.
- **Áudio (provisório, sintético):** passos por superfície (grama/terra/madeira), ferramentas, colheita, ovos, moedas, pesca, cozinha, UI; ambiências em camadas (vento, chuva, grilos à noite, lagoa por proximidade, pássaros e galinhas esporádicos); música diurna/noturna com crossfade; três barramentos com volume persistido.
- **Save v3** (migra v1/v2): xp, flores, humor, ninho/pintinhos, pescas, amizades, nomes; tudo validado sem tocar o estado quando inválido.
- **Pendências de arte (nada gerado; lote A sem aceite do Yan):** arte do Teo e demais moradores, retratos de diálogo, ícones de itens/peixes/pratos, animações de pesca e de cozinha, boia/linha, segundo cultivo, galinha com animação, pintinho, arte sazonal definitiva, aparência editável do personagem.

## Atualização MM04 — progressão, ofícios e pesca com duelo (implementado e testado)
- **Missões e história:** 20 missões encadeadas (máx. 3 ativas, recompensa única, estatísticas por evento); introdução jogável de 4 páginas depois da criação do personagem; aba Diário e objetivo atual no HUD; saves antigos migram sem recompensas retroativas.
- **Melhorias de ferramenta:** regador (16→24→36 de água), enxada (menos energia ao lavrar), vara (mordida mais rápida, janela maior e zona do duelo maior); exigem perícia no último degrau; compradas no catálogo da estrada, entregues na manhã seguinte.
- **Fabricação:** ração caseira (nabo + flor → 5) e adubo (2 flores + ovo → 2); cozinha em abas; adubo faz a planta crescer 1 dia a mais na noite em que for regada.
- **Pesca:** espera → mordida → **duelo da linha** (segurar A sobe a zona; peixe por espécie). A lagoa tem **limite de 6 lançamentos por dia** (reposição ao dormir) para refletir população finita e manter a pesca equilibrada com a lavoura (medido em partida simulada de 3 anos).
- **Pente-fino de longo prazo:** `longrun_tests` na CI; achado aberto: ouro sem sumidouro após o primeiro ano.
- **Arte:** duelo, barra e ícones continuam provisórios; plano de lote B com custos em `PLANO_LOTE_B_PIXELLAB.md`.

## Atualização MM05 — reformas, morador com arte própria e piloto de arte (implementado e testado)
- **Reformas da casa e da cozinha:** casa (colchão/quarto/ampliada) melhora a energia de quem dorme tarde (50→100 %); cozinha (bancada/completa) aumenta a energia dos pratos (+10/+20 %) e a fabricação (+1). Compradas no catálogo, pedem perícia nos degraus altos, entregues na manhã seguinte; três metas novas. Serve de sumidouro de ouro, mas **o bot ativo ainda acumula ~100 mil** em 3 anos: faltam construções/animais/decoração (dependem de arte).
- **Teo** passa a ter sprite próprio (PixelLab) em 4 direções andando; os demais futuros moradores usarão `ARTE_PROPRIA` por id.
- **Galinheiro** com fachada frontal coerente com a casa e **floresta mista** (carvalho + pinheiro). Interface continua provisória (família de ícones interrompida: ver checkpoint).

## Atualização MM05 rodada 2 (correção) — escala dos personagens e pedidos do Teo
- **Régua universal de escala de personagens (permanente):** todo quadro PNG de personagem, NPC e animal é medido pela **altura útil dos pixels opacos** (não pelo tamanho do arquivo) contra a classe (`morador_adulto` 26–30 px; protagonista 28 px = 1,75 m), com tolerância própria para quadros de ação, variação máxima de altura (3 px) e dos pés (2 px) por animação, e mediana do repouso vs protagonista (≤ 3 px). Roda em `tools/check_escala.py` (CI). Nenhum personagem é aprovado sem comparação lado a lado **dentro do jogo** (`captura_escala.gd`) e, antes de gastar créditos, tenta-se corrigir com os ativos existentes (regra do Yan).
- **Pedidos do Teo (variedade de progressão):** depois de conhecer o Teo (100 pontos), toda segunda-feira ele pede uma quantidade de um item que o jogador já consegue produzir (filtros de estação e perícia; tomate só no verão/outono; pratos conforme culinária). Prazo de 6 dias, sem punição ao vencer. Recompensa = valor de venda × 1,4 + 40 de amizade; entregue pelo botão "Pedido/Entregar" do diálogo (só com o Teo presente). Estado no save (`pedido`, validado: item existente e vendável, quantidade 1–20, prazo ≥ dia). Missões "Favor de vizinho" (1 entrega) e "Fornecedor de confiança" (5).

## Atualização MM05 rodada 2 — culturas, vigor, lagoa e retrato
- **Tomate** (verão/outono, 6 dias, 85 de venda): segunda cultura; seleção de sementes tocando de novo no slot de sementes; receitas sopa de tomate e truta ao molho; geada no inverno.
- **Vigor** (energia máxima até 170) e **manejo da lagoa** (até 12 lançamentos/dia) como melhorias de longo prazo, junto de um 4º degrau de ferramentas; o conjunto de melhorias soma ≈ 103 mil moedas.
- **Teo** com identidade própria (cabelo castanho-escuro, gorro canelado, colete) e **retrato** em diálogos e cenas de amizade.
- Ícones de itens: apenas a carpa (amostra 32×32); o restante segue em texto até aval.

## Atualização pós-auditoria MM06 — feiras sazonais e método de geração travado
- **Feiras** (data-driven, `Defs.FEIRAS`): um dia por estação em que a caixa de remessa paga +25–30 % por categorias premiadas (primavera 13 culturas/flores, verão 14 peixes, outono 15 culturas/pratos, inverno 12 pratos/ovos). O Diário anuncia a próxima feira; o aviso da manhã e a remessa mostram o bônus; missões `feira1` e `feira4`. Sem arte nova; apresentação inferior ao festival do Stardew (pendência de arte/cena).
- **Método PixelLab**: publicação tudo-ou-nada com verificação por quadro calibrada na arte aprovada; ativos reprovados nunca são referência; galinheiro bloqueado até haver referência de construção aprovada pelo Yan. Ver `METODO_GERACAO_PIXELLAB.md`.

## Atualização MM06 — interface em grade, Roça do leste e método de geração
- **Interface:** slot de inventário único; Mochila 12×3 com barra de ferramentas e painel do item; HUD com tecla/quantidade/nome; Despensa em duas grades; Catálogo paginado (8/página); diálogo com digitação e presentes em grade. Ícones de item pendentes (sigla tipográfica até haver arte PixelLab).
- **Propriedade:** melhoria `roca` (Roça do leste): +10 canteiros por degrau (800 / 2400 moedas, agricultura 2 / 5), a leste da trilha da porteira; missões "Mais terra" e "Roça grande".
- **Produção de arte:** método PixelLab corrigido (contorno seletivo coerente, 32×32 por referência/estado, paleta forçada, dry-run por padrão, verificador de saída). Ver `METODO_GERACAO_PIXELLAB.md`.

## MM05-A (candidato) | Despensa doméstica
Interação no móvel caixa_pedra existente, sem gerar arte; substituir por móvel PixelLab próprio quando autorizado. Guarda/retira uma unidade ou pilha, com páginas, sem consumir energia nem gerar XP. Estoque separado de mochila e remessa: cozinha, presentes, plantio e venda usam apenas a mochila. Mantém itens entre dias e saves; schema v5 migra v1–v4 sem estoque anterior. Não introduz limite artificial de peso ou deterioração. Não fazer downgrade de saves v5 para a versão anterior. Validação por CI pendente até execução.

## Feiras como acontecimento (MM07) — fatia jogável, sem arte nova
- **Dados (`Defs.FEIRAS[].evento`):** horário (abre/fecha), praça, ambientação (cor das bandeirolas, música da estação — ganchos para arte/áudio futuros), barracas de moradores (dono, o que vende, fala) e **concurso** (tipos de item aceitos, 3 prêmios, rivais).
- **Moradores:** em dia de feira o Teo sai de casa meia hora antes de abrir, vai à barraca da praça por caminho real, fica até fechar e volta para casa (barraca coberta: vai mesmo com chuva). Na barraca a primeira fala é a da feira.
- **Concurso:** botão "Concurso" no diálogo do Teo (só com a feira aberta e ele na barraca). Uma inscrição por feira por ano (`feira_feitas` no save, migração de saves antigos). Pontos do jogador = valor-base do item/2 + 20; rivais com pontuação **determinista** por ano/feira. Prêmio em ouro por posição; pódio (1º/2º) rende amizade com o Teo; missão "Na praça". Eventos `feira_concurso`/`feira_podio`.
- **Próximos degraus (roadmap):** moradores adicionais com barracas e atividades próprias (cada um com rotina de feira), barracas/bandeirolas/palco como arte PixelLab (requer lote), música e luz de festival, minijogo por concurso (pesca cronometrada, cesta), vizinhança reagindo ao resultado, feira como cena (câmera/cutscene de abertura). Nada disso foi feito além dos dados e da regra.


## MM08-B | Direção de arquitetura (Yan + Jarbas, 09/12/2026)
Toda construção segue a linguagem da `casa_d` (fachada longitudinal, cumeeira/beiral horizontais, telhado-faixa, toras/tábuas, contorno escuro único, sombreado detalhado, luz no canto superior esquerdo), em tamanho relativo à casa. **Porta desenhada = célula-gatilho = acesso real** (o jogador atua sobre a porta que vê); pegada de colisão derivada dos pixels; sombra proporcional; terreiro dos animais começa na abertura desenhada. Teste `arquitetura_tests.gd`. Galinheiro: G8 candidato (ver `AUDITORIA_ARQUITETURA_MM08.md`). Celeiro, depósito e casa melhorada seguem a mesma ficha, uma amostra por vez.


## Direção global obrigatória (Yan, 08/12/2026, Brasília)
**Stardew Valley melhorado no jogo completo.** A [matriz global de qualidade](DIRETRIZ_GLOBAL_QUALIDADE.md) passa a reger design e entregas de todos os sistemas, além da diretriz artística já vigente. Ecologia, manejo não violento e identidade própria preservados. Exigir provas de qualidade, integração, profundidade, jogabilidade e validação no Android. Não inferir aceite do Yan nem equivalência pela CI. As lacunas da matriz são pendências, não recursos já implementados.


## MM08-C | Interface: slots nativos (candidato técnico, Jarbas)
- Grade principal de mochila, despensa, presentes/concursos e HUD usa slot 32×32 com passo 34 e área útil 28×28; 12×3 na mochila, 12×2 por seção da despensa, 10 colunas no diálogo. O painel da mochila passa a 440×260 dentro do viewport lógico 480×270. Catálogo conserva slot compacto 21×21 e 8 entradas por página, com fallback tipográfico explícito. PNGs permanecem originais, sem redimensionamento e sem arte nova; carpa 28×16 cabe, amostras até 28×28 cabem apenas se forem liberadas pelo gate de arte. Ícones maiores ou ausentes não são comprimidos: exibem sigla. Sem alteração de tiles, câmera, simulação ou save.
- Novos checks cobrem encaixe 1:1, margem de 2 px, rejeição de 29×29, fallback compacto, grade completa do diálogo e alvos da mochila. Execução Godot/CI e captura no S23 ainda pendentes no momento do commit. Não equivale a aprovação visual; comparação de acabamento da interface com Stardew e leitura no aparelho ainda exigidas. Nenhum crédito PixelLab gasto.

- Correção candidata de UI MM08-C: animação de entrada por opacidade, sem deslocar a caixa interativa; diálogo ancorado ao viewport ao expandir/contrair. Regressores verificam a âncora antes e após o fade.


## MM08-C2 | Planejamento agrícola e barreira de compilação (candidato)
- Nova aba Planejar: previsão determinística dos próximos sete dias, contagem de lavoura (plantadas, maduras, precisam de rega e canteiros livres), data mais cedo de colheita por cultura, sementes disponíveis e alerta de incompatibilidade sazonal; consulta sem mutar simulação ou save. A estimativa supõe rega diária e nenhum adubo, não garante colheita. Paginação para expansão do catálogo de culturas.
- Corrigido erro de compilação da rodada ce7de7b (uso de .round() num float; função global roundf), teste de UI fixa viewport lógico 480×270, diagnóstico de limites do diálogo reforçado. Importação da CI passa a falhar diante de erros de script/compilação. Testes novos: calendário cruzando estação, último plantio seguro, risco de perda, culturas inválidas, leitura sem mutação, abertura real da aba e layout.
- Estado: código candidato até CI, evidência em cena e Android. Sem mudanças de save, geração PixelLab ou aprovação artística. A previsão aproveita clima já simulado; não é sistema climático novo. Não representa paridade global com Stardew Valley.


## MM09 | Método de direção criativa e game design (Yan)
Stardew Game Director v1.0 rege todo desenvolvimento, baseado em entrevistas, estudo de sistemas, MDA, ciência e engenharia; referências, processo e ficha por feature em `.claude/skills/stardew-game-director/`. O objetivo é liberdade, pertencimento, progresso, natureza viva e longevidade. Aprofundar a experiência antes de multiplicar conteúdo; estudar incentivos e rotas alternativas, integração entre sistemas e testes humanos. Primeira auditoria detecta 7 de 8 receitas com lucro sobre insumos e ausência de estratégia culinária nos bots existentes; não alterar preços sem provar balanceamento. Ver `AUDITORIA_GAME_DESIGN_MM09.md` e `REGISTRO_APRENDIZADO_GAME_DESIGN.md`. MM08-C2 passou CI; planejamento agrícola integrado tecnicamente, sem aceite visual ou Android.


## MM09-A | Culinária com propósito (candidato)
Referência direta: entrevista de Eric Barone à Apple (https://apps.apple.com/us/story/id1440669118, consultada em 08/12/2026, Brasília): evitar incentivo para cozinhar todos os ingredientes apenas por dinheiro. Apoio: https://www.gamesradar.com/stardew-valley-how-one-of-the-best-indie-breakouts-in-years-came-from-one-fans-attempt-to-save-his-favourite-game/. Aplicação autoral: pratos para energia, amizade, XP, missões e concursos; lucro comercial eventual em feiras é decisão proposta, não cópia.
- Achado: cozinha pausa o jogo, e FarmSim.cozinhar não debita minutos nem energia; 7/8 receitas antes davam ganho imediato frente à venda direta. Ajuste candidato de preço base: omelete 50→22, ensopado 110→82, salada 70 mantida, truta ervas 130→56, caldo 95→60, bolinho 70→27, sopa 220→200, molho 210→115. Energia, ingredientes, XP, inventário, missões, taxas de feira e schema preservados. Sopa 200 mantém pontuação de concurso 120 (>119). Preços de pratos existentes passam à nova tabela; ouro já recebido não é alterado.
- Cotação pura em FarmSim e tela de cozinha com energia e comparação prato/insumos ao preço vigente. Pratos ainda vendidos, feira pode premiar preparo com margem moderada; teto de 25% testado para a cesta atual (não política de preço remoto). Processamento comercial com máquinas e capacidade permanece pendente.
- Teste CULINARIA_ECONOMIA: 8 receitas ×112 dias (896 contextos), 40 pares de venda real pela caixa ao dormir; confere consumo, XP, cotações, pagamento, duplicação, utilidade energética e margem. Compara cesta idêntica de insumos (fornecida ao teste) entre vender cru, cozinhar tudo e escolher maior cotação; não é bot que cultiva/pesca nem prova diversão/economia multianual. Atualizados testes de preço/feira e contrato de incentivo antigos, sem reduzir outras garantias. CI e captura em cena pendentes; branch novo-rpg/mm09a-economia-culinaria. Nenhum PixelLab gasto.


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
