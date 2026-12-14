# Ilha Viva | Direção criativa e arquitetura de produto

**Decisão de direção:** 13/12/2026, hora de Brasília. **Estado:** diretriz estratégica e especificação de execução, não código novo, arte aprovada nem playtest humano. **Direção:** Jarbas/ChatGPT coordena diagnóstico, prioridade e QA; Codex executa missões versionadas; Yan mantém o aceite artístico/final. Usuário autorizou condução de ponta a ponta com interrupção somente quando indispensável. Autonomia operacional não dispensa as regras existentes de gasto PixelLab, identidade visual e aceites.

**Ponto de referência verificável:** `novo-rpg/mm60-missao-costa-viva`, `c6c5d9224a225baae9b17290f97d21ab56c58b58`; CI MM60 `49186141109`, Android boot `49186141183`, CI geral `49186141142` verdes nesse SHA. APK de teste exportado. **Sem aceite visual da MM60 ou playtest humano completo.** Não substituir a branch ativa do Codex; este documento nasce em branch isolada.

**Links de execução:** [#12 avaliação MM60](https://github.com/yphelipe/Ilha-Viva/issues/12), [#13 régua global / cinco cenas](https://github.com/yphelipe/Ilha-Viva/issues/13), [#14 playtest novato, veterano e comprador](https://github.com/yphelipe/Ilha-Viva/issues/14), [#15 roteiro mestre por gates](https://github.com/yphelipe/Ilha-Viva/issues/15).

## 1. Visão de venda e princípios

**Promessa autoral proposta:** "Sua fazenda ajuda a transformar uma ilha viva, e a ilha lembra o que você fez." O jogo deve oferecer a familiaridade acolhedora e densidade de um grande RPG rural, com arquitetura, biomas, personagens e história próprios de uma ilha inspirada em Madagascar. **Não copiar** sprites, mapas, músicas, interface literal, personagens, diálogos ou código de Stardew Valley / Harvest Moon. Sem combate do jogador, com resolução não violenta de conflitos ecológicos.

A experiência desejada é um lugar onde a pessoa queira passar mais um dia por 5 motivos: (a) fazer algo gostoso e legível agora, (b) ver uma mudança concreta, (c) conviver com alguém interessante, (d) descobrir algo que não estava esperando, (e) poder escolher a própria rotina sem ansiedade ou trabalho repetitivo.

Três pilares diferenciadores, com entrega por fatia completa:
1. **Transformação visível e persistente:** reforma, restauração, cultivo, manejo e projetos comunitários produzem um antes/depois real na mesma cena e influenciam usos, rotinas ou recursos. O efeito precisa sobreviver ao save e ser percebido por quem não leu o GDD.
2. **Ecologia compreensível:** ambiente, solo, maré, água, vento, clima, fauna e flora formam relações causais que podem mudar atividades, riscos e recompensas, sem microgerenciamento invisível e sem afirmações genéricas de "IA aprende".
3. **Vizinhança com memória:** moradores têm casa, função, desejos, conflitos, rotina e arcos. Relações evoluem por encontros e ações; masculino e feminino têm variações narrativas significativas sem virar versões funcionais desiguais.

**Rejeições de estratégia:** vender "Stardew melhorado" como qualidade alcançada, inflar APK para simular conteúdo, abrir dez biomas vazios, criar 40 NPCs sem arcos, gastar arte antes de harmonizar cena, antecipar multiplayer/serviços online ou declarar qualidade por CI.

## 2. O que o estado atual ensina

Na revisão estática do `farm_layout.json` MM60: mundo **128 x 72 tiles** (`T = 16` pixels de origem); **961 objetos declarados**; **10 perfis de região** (F/P/V/N/M/R/A/C/D/B); **6 interiores cadastrados**, parte condicional e sem prova de qualidade homogênea. Não confundir objetos declarados com conteúdo interessante ou validado em Android. O cadastro principal de personagens conhecido inclui Ria, Teo, Bento e Lúcia, com conteúdo narrativo adicional fora do cadastro. Há simulações agrícolas e sociais, mas falta aceitação de conjunto.

**Diagnóstico de produto:** a maior ameaça não é ausência de scripts; é a impressão de componentes encaixados sem geografia, textura, escala e usos coerentes. A estética de Stardew atrai pela organização legível: terreno com função, casas com recuo, caminhos que levam a algum lugar, áreas de transição, silhuetas identificáveis, interiores ricos e ações que respondem bem. Aqui devemos auditar e corrigir os elementos, em vez de adicionar ativos ao acaso.

## 3. Gramática espacial obrigatória antes da expansão

**Etapa topológica:** desenhar uma planta autoral por setor em dados/diagrama: entradas e saídas, destinos úteis, rotas primárias e de serviço, água/declives, propriedade pública/privada, áreas cultiváveis, acessos e pontos de encontro. Gerar evidência do Godot na câmera real. Medir distância em passos, redundância de rota, colisões e desvio excessivo, inclusive com NPCs e animais.

**Hierarquia:** cada caminho tem uma origem/destino ou função ambiental; ruas principais e trilhas secundárias têm leitura distinta. Todo prédio tem frente, porta tocável, solo de apoio, circulação de aproximação, laterais com folga e ociosidade/serviço reconhecíveis. Pátios não são manchas de piso. Cercas e portões não podem bloquear acessos nem conduzir o personagem a um canto morto. Recuos/larguras são aprovados por caminhada no mapa real, não por número arbitrário de pixels.

**Terreno e habitats:** diferenciar fazenda (solo trabalhado, plantas cultivadas), vila (rua/praça/quintal), mata (copas sobrepostas, sub-bosque, clareiras), água doce (margens úmidas e pontos de pesca), costa (restinga, rocha, areia, vegetação adaptada à salinidade), pasto e áreas de transição. Não misturar taboas de água doce no litoral sem justificativa. Distribuir plantas em *massas e gradientes*, com bordas irregulares que respeitem função geográfica, em vez de fileiras, clones e ilhas geométricas. Evitar vegetação repetitiva por habitat.

**Perspectiva / escala:** preservar `16 px = 1 tile`, protagonista **26 a 30 px de altura útil**, arte frontal 3/4 ortogonal, sombra e pé como âncora, volume de parede/telhado, oclusão coerente e sprites PixelLab originais, seguindo `REGUA_ESCALA_E_CHECKLIST_PERMANENTE.md` e `stardew-visual`. Não consertar escala ruim esticando PNGs. Fotografia do renderer do Godot (1x e zoom de jogo) vale mais que prancha isolada.

**Interiores:** cada casa/negócio tem uma ficha ligando silhueta de fachada, porta, planta, cômodos, material, mobiliário, personalidade e atividade; áreas fechadas em sala separada, com transição curta. Garantir paredes e divisórias para diferentes funções, circulação, retorno à mesma saída e coerência com a fachada. Para Bento, avaliar causa das grandes margens escuras: arte da oficina **15 x 10 tiles = 240 x 160 px** dentro do viewport base **480 x 270**, com fundo ColorRect escuro; isso é hipótese técnica para teste, não correção executada. Evitar zoom artificial que esconda a planta.

## 4. Arquitetura do dia a dia e do encanto

**Primeiros 3 minutos (meta de UX a testar):** apresentação curta, controle claro, personagem movendo sem tropeço, algo visivelmente útil para fazer; personalização e dificuldade sem bloquear a descoberta. O jogador deve entender a fantasia sem precisar abrir manual ou diário longo.

**Primeiros 15 minutos:** um ciclo completo de ação, por exemplo preparar um canteiro, regar e perceber a consequência; um encontro que cria curiosidade sobre um morador; retorno seguro para casa. O feedback visual/sonoro precisa explicar o resultado de cada ferramenta, erro e recompensa.

**Primeiros 7 dias (fatia ouro):** uma partida limpa com agricultura, galinheiro, comércio, interior, um encontro social memorável, exploração de um habitat, uma transformação persistente e save/reload. Sem debug, teleporte, recursos injetados ou rota de QA visível ao jogador. Repetir masculino/feminino. O Codex fará teste dirigido por controles como perspectiva simulada, depois **humanos novos no gênero e veteranos** sem dicas.

**Primeira estação:** variedade de decisões cotidianas, evento social com consequências e oportunidades decorrentes do clima, novos produtos/ofícios usados de fato, acesso útil a reformas e ocupação social da vila. O "dia seguinte" deve oferecer possibilidades, não tarefas compulsórias.

**Um ano:** cada estação muda vegetação, som, oportunidades, rotinas, cultura agrícola, pesca e calendário; a economia e o conjunto de construções acompanham o amadurecimento da propriedade e relações. O jogador pode seguir rotas rurais diferentes. Sem promessas de sistemas inteiros não testados.

**Longo prazo:** família e relações, especializações, terra recuperada, propriedades remodeladas, projetos comunitários e espaços habitados, com progresso persistente e múltiplas estratégias, sem combate.

## 5. Ordem de execução e gates

**G0 MM60**: concluir inspeção de costa, habitats, lotes, Vigia e jornada Android, sem sobrescrever o Codex. CI verde já comprovada, **arte/playtest ainda não aceitos**. Ver #12.

**G1 Gramática visual + 5 cenas:** fazenda, vila, mata/água doce, costa e interiores, com mesmo zoom/hora e before/after. Pilotar **uma residência e um estabelecimento** com entrada/saída, uso, móveis, paredes, colisão e proporção. Somente depois propagar famílias. Ver #13.

**G2 Experiência da primeira semana:** gameplay natural com começo/atividade/feedback/recompensa/descanso, duas histórias, sistema social perceptível, save e interação que altera mundo. Testar com controles reais e publicar fracassos, não só capturas bonitas. Ver #14.

**G3 Expansão coerente:** arquitetura, moradores com rotina, ecologia por habitat, agricultura, animais, produção e serviço. Cada conteúdo novo entra apenas se houver propósito no dia do jogador, e visual/funcionalidade/QA completos.

**G4 Estações e ano completo:** eventos, variações de fauna e clima, trajetórias sociais, economia, escolhas, reformas e progressão que não vira trabalho repetitivo. Simular 1 a 3 anos e também observar humanos reais.

**G5 Comercialização consciente:** demo honesta, estabilidade Android, preparação PC e material promocional de gameplay real. Testar interesse, onboarding e preço com participantes. Priorizar corrigir atritos P0/P1 antes de marketing de volume. Sem data de lançamento fixa até qualidade defensável.

**Gate transversal de aceite por entrega:** (a) valor para quem joga; (b) código e dados testados; (c) imagem real coerente e animação; (d) controles/câmera/áudio acessíveis; (e) save e regressão; (f) Android CI/aparelho conforme escopo; (g) opinião visual humana. `inexistente`, `protótipo`, `integrado`, `testado tecnicamente`, `candidato visual`, `aprovado por Yan` são estados distintos. **P0 e P1 impeditivo bloqueiam promoção; P2 documentado não congela produção indefinidamente.**

## 6. Processo de equipe para evitar projeto circular

- **Uma branch de implementação ativa**, com pesquisas e documentos em branches independentes. Preparar piloto antes de multiplicar. A cada rodada: gargalo do jogador → ficha de feature → dado/código → quadro real → teste com input → ajuste → CI/APK → revisão. Nunca repetir trabalho já no HEAD.
- **Uma unidade mensurável de valor:** um uso completo no jogo, não "mais um sprite", "mais um script", "mais 30 MB".
- **Registros obrigatórios:** atualizar `Obsidian/00_CHECKPOINT.md`, GDD e issues relevantes com base/HEAD, changelog, CI/Android, aprovação, orçamento, pendências, próximo ponto único. Priorizar links permanentes.
- **Checkpoint de conversa:** novo chat abre `AGENTS.md`, `Obsidian/00_CHECKPOINT.md`, o presente documento e último relato da #15, depois confere HEAD/CI. Não confiar em descrição oral de um commit como estado atual.
- **Ideias futuras:** registrar na #15 com hipótese, jogador-alvo, efeito observável, custo, risco e fase; não implantar todas de uma vez.

## 7. Referências e fundamentação

- Stardew Valley, recursos anunciados e filosofia de um RPG rural: https://www.stardewvalley.net/about/ (referência de função, não copiar conteúdos).
- Entrevista de Eric Barone à NPR (2025), estética natural e ritmo tranquilo que evita exaustão: https://www.northcountrypublicradio.org/news/npr/g-s1-44510/plus.npr.org/plus.npr.org/throughline
- GQ, perfil de Barone (2018), revisão reiterada de arte, integração e personagens: https://www.gq.com/story/stardew-valley-eric-barone-profile
- Corpus visual já catalogado em `Obsidian/MM40B_83_REFERENCIAS.md`; documentos de arte/procedência vigentes no repositório. Pesquisa ajuda a decidir, mas não valida qualquer asset novo.
