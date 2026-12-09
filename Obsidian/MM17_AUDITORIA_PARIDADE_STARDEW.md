# MM17 | Auditoria de paridade: Ilha Viva e Stardew Valley

> Atualização 09/12/2026, 17h18 BRT: a regressão de colisão foi corrigida em cc3a639. A CI dessa revisão foi cancelada devido ao QA de catálogo paginado; 3e984ca corrigiu a navegação e passou CI completa 48394698052 (testes e APK). Documentação Claude 144309a, CI 48396016454 ainda em execução na primeira consulta. O texto abaixo preserva a auditoria original e as prioridades. Ver também 00_RETOMADA_PROJETO.md e MM17_H1_PROXIMA_MISSAO.md.

Data: 09/12/2026. Base examinada: cc3a639 (Q5). CI 48387742985 ainda em execução na consulta; último APK confirmado bd4302b, CI 48385324502 verde. 371f7e0 falhou em deslocamento diagonal; cc3a639 afirma correção por realocação de cafeeiros, a confirmar pela CI. Este é um levantamento independente, não aceite visual. Não atribuir percentual de conclusão do jogo sem uma definição e evidência objetiva.

## Evidência do estado atual

- Mapa publicado: farm_layout.json 80×26 células (1280×416 px de terreno a 16 px/tile), 324 entradas de objetos. Inclui cercas, decorações, flores e plantas repetidas; não equivalem a 324 assets únicos ou atividades. Um exterior conectado, quatro salas separadas: casa 16×12, mercearia 16×12, oficina 15×10, Teo 11×9. Construções externas: casa, galinheiro, mercearia, oficina, casa do Teo e ruína.
- Cinco culturas reais: nabo, tomate, milho, mandioca, abóbora. Laranjeiras coletáveis e vegetação ornamental não são culturas plantáveis. Três peixes em Defs (carpa, truta, bagre); galinhas como pecuária, zebus ambientais. Não contar candidatas (celeiro/estufa/casa ou animais rejeitados) como conteúdo jogável.
- Três moradores definidos (Teo, Bento, Lúcia); amizade, presentes, aniversários e falas; Teo tem rotina exterior, Bento rotina interna; caminhada própria da Lúcia pendente. Quatro feiras/ano. 8 receitas culinárias e 2 receitas de insumos. Quatro perícias. Nove famílias de melhorias em dados, algumas alteram atributos sem transformar visualmente a propriedade.
- Nova carreira: História/Vida Livre e 3 dificuldades, save v11, mercado v2 e vara entregue pelo Teo a partir do dia 2; legado preservado. 12 cenas narrativas textuais vinculadas a objetivos; sem direção animada de atores/câmera. Sem modo Criativo funcional ainda.
- Capturas Q5 inspecionadas: vegetacao_q5_sul_oeste e povoado_quintal; mais espécies, mas ainda grandes faixas de solo repetitivo, praça retangular de ladrilho, coníferas agrupadas em bordas, discos sob plantas, vegetação com pouco estrato inferior, oficina plana e vias sem hierarquia suficiente. Não há aceite artístico.
- Ledger: saldo registrado 1029,4; H1 42/170 (arquitetura 9, personagens 0, fauna 6, vegetação 12, culturas 12, objetos/UI 3, cutscenes 0), restam 128 H1, 638 H total. Reserva 300. Arte final continua exclusivamente PixelLab, com procedência. Esta auditoria não consome créditos nem realoca orçamento.

## Matriz de lacunas

Estados: F = base funcional; P = parcial; N = não demonstrado no código/dados examinados; X = exclusão deliberada. F não implica aprovação nem paridade.

| Frente | Ilha Viva | Referência / lacuna | Entrega verificável |
| --- | --- | --- | --- |
| Nova carreira | F: 2 modos, 3 dificuldades, intro e save | Stardew oferece mapas e configuração; nosso Criativo depende de construção | criar, selecionar, jogar semana, salvar/reabrir, voltar a menu |
| Personagem | P: base e roupa, animações de ferramentas | ampla personalização, cabelo, corpo, roupas, retratos, estados | bases masc/fem autorais, opções integradas, prévia e todas as ações sem troca de escala |
| Fazenda | P: campo fixo, galinheiro e melhorias numéricas | limpeza, expansão, liberdade de implantação, cultivo em diferentes terrenos | machado/foice/picareta sem combate, recursos removíveis, build mode, projeto persistente |
| Construção/decoração | P: modelos fixos e catálogo de melhorias | erguer, mover, reformar, personalizar construções e móveis | custo em moeda/materiais, posição escolhida, validade, prazo, estados, colisão, save |
| Povoado | P: 3 moradores, poucos lotes e serviços | bairro com comércio, serviços, residências, espaços sociais | crescer por bairros conectados e funções, não só fachadas |
| Interiores | P: 4 plantas | ambientes próprios mobiliados, upgrades, vida social, decoração | plantas funcionais, portas físicas, transição, Y-sort, móveis e moradores próprios |
| Mundo | P: exterior 80×26 | regiões conectadas, segredos, atalhos e desbloqueios | mapa inicial orgânico e denso; floresta, planalto, região seca, costa e áreas especiais em etapas |
| Agricultura | P: 5 culturas, rega, sazonalidade, solo/adubo | 46 culturas distintas no índice da wiki (inclui especiais, não árvores frutíferas e sementes mistas), qualidade, rebrota, variedades, estufa | 12–15 culturas completas no primeiro ciclo expandido; 20–30 na meta MM17; depois ampliar conforme qualidade |
| Ferramentas | P: enxada, regador, pesca e melhorias | machado, picareta, foice, ferramentas de coleta, diferentes melhorias | colher recursos, cortar mato/madeira, extrair pedras sem combate, custo/ação/animação |
| Pecuária | P: galinhas, ovos, alimentação, carinho e reprodução; zebus ambientais | criação variada, produtos, abrigos, manejo e crescimento | galinhas refinadas, zebu leiteiro, pato, cabra; abrigo, alimentação, água, idade, produção e venda |
| Fauna/ecologia | P: zebus circulam, bando e limite de pesca | nossa oportunidade autoral: população, habitats, cadeia alimentar e comportamento ambiental | população real de lagoa, recuperação/estoque, bando por habitat, alimento, ciclo de vida, níveis de detalhe |
| Pesca | P: 3 espécies, minigame, vara/loja/viveiro como melhoria | espécies por local/clima/estação, equipamentos, isca, armadilhas e coleção | 6–10 espécies inicialmente, estoque ecológico, lago/rio/costa, equipamento e enciclopédia |
| Processamento | N/P: cozinha, 2 insumos, compostagem e irrigação | máquinas com duração, capacidade, insumo/produto (queijo, conserva, óleo, mel etc.) | máquina comum configurável, 3 cadeias primeiro, tempo e persistência, economia calibrada |
| Comércio | P: Lúcia, Bento, Teo e catálogo da estrada | mais comerciantes, unidades, estoque, venda direta, serviços e especializações | comércio físico, categorias, preços claros, previsão, novos ofícios e remoção gradual do fallback |
| Economia | P: mercado v2, demanda, receitas/despesas simuladas | escolhas competitivas e sumidouros a longo prazo | simulações por estratégia/acerto, patrimônio separado de caixa; não reduzir pesca arbitrariamente |
| NPCs | P: 3, relações e rotinas | 30+ personagens, eventos, agendas e funções | 6–8 moradores completos primeiro, meta acumulada 12–18, aprofundar cada um |
| Família | N | romance, casamento, cônjuge, filhos e pets | vínculos opcionais, eventos próprios, dinâmica doméstica e animais de estimação |
| História | P: carta, diário e 12 cenas de texto | cutscenes dirigidas, escolhas, evolução comunitária | cenas com câmera/atores/animação, pular sem duplicação, histórias próprias e projeto de restauração comunitária |
| Festivais | P: quatro feiras | eventos, minijogos, encontros sociais e decoração específica | quatro eventos ricos primeiro, depois ampliar calendário, rotinas e cenários |
| Coleções/exploração | N | museu, achados, coleções, descoberta regional | centro de natureza/museu autoral, herbário, peixes, rochas, fósseis e pesquisas |
| Progressão | P: missões, quatro perícias, melhorias | especializações e maestria, objetivos de anos, novos lugares | árvores de especialização sem combate, automação, desbloqueio por comunidade e projeto final |
| UI/áudio | P: controles, menu, diário, catálogo, sons sintéticos | interface mobile refinada, mapa, coleções, personalização, música original | revisão do HUD, organização do inventário, mapa, calendário, avisos, opções de toque/áudio e trilha por lugar |
| Clima | P: quatro estações, chuva/neve, previsão, paleta | cenários sazonais distintos e eventos ambientais | variar vegetação, luz, águas, vento e rotinas; pesquisar clima por bioma Madagascar, não aplicar neve uniforme sem justificativa |
| Android | P: APK e testes Linux | sessões humanas no aparelho, fluidez, segurança do save e UX | S23 em paisagem, toque e retorno, frame time, memória, carregamento, sessões longas e slots |
| Combate/co-op | X | Stardew tem ambos | não copiar combate nem ampliar multiplayer offline; profundidade substituta em exploração, manejo, ofícios e ecologia |

## Produção: construções prioritárias e porquê

**Fazenda (H1/H2):** casa inicial deteriorada mas habitável + pelo menos dois estados visuais de reforma; galinheiro com interior e terreiro, depois ampliação; celeiro funcional, estufa com cultivo próprio, silo/depósito de ração, armazém/oficina rural de máquinas, poço/reservatório, cercas/portões, caminhos e decoração; lagoa/viveiro com população real. Pet/estábulo, moinho e apiário como expansão após material/produção. Não vender construção se não há gameplay correspondente. Casa/celeiro/estufa candidatas ainda exigem integração física, função e cena.

**Povoado (H1/H2):** revisar residência Teo, mercearia, oficina e ruína; integrar moradias com rotinas; criar estabelecimento de animais, carpintaria/oficina ampliada e ferramentas, mercado/feira e café/restaurante; posto de saúde ou casa de serviços, centro comunitário e centro de natureza/coleções como propostas autorais. Cada lote tem frente, entrada, quintal, proprietário, uso, interior, caminho e horários. Não construir fachada só para contagem.

**Regiões (H2/H3):** floresta úmida e riacho, região seca/espinhosa, planalto e costa/manguezal/lagoa; geografia, habitats e clima pesquisados; áreas com atividade, recursos, descoberta e caminhos. Pontes reais, margens, solo, diferentes estratos de vegetação, paredes de vegetação e clareiras orgânicas. Sem copiar o mapa de Stardew nem transformar o cenário em grade artificial.

## Ordem de execução (prioridade da auditoria, dentro do plano H existente)

P0: conferir CI e regressão de colisão; qualidade de tela inicial, save e primeira semana; atualizar método de animais pequenos sem contornar paleta/régua. Não abandonar produção de outras famílias por um bloqueio.

P1 (H1 restante): 1) geografia/composição e tiles da fazenda/povoado, não só árvores: reduzir repetição de solo, praça, bordas e caminhos; 2) construção persistente e limpeza/coleta de materiais, primeira reforma física, colocar/mover objetos e validar células; 3) interiores próprios e 3 candidatos de edifício integrados só com mecânica; 4) personagem e Lúcia, ícones e animais pequenos; 5) culturas completas e máquinas iniciais; 6) estoque de peixe e economia por atividade, primeira cutscene animada. Em paralelo produzir assets das famílias já tecnicamente estabelecidas, serializar chamadas pagas.

P2 (H2): expansão de propriedade e povoado, 6–8 moradores completos, comerciante animal, leite/ovos/cadeias de produção, 12–15 culturas completas, decoração e novas regiões acessíveis. Exigir prova de uma estação inteira e reforma/compra reais.

P3 (H3/H4): aprofundar habitats, fauna e ecologia, regiões/descobertas, romance/família, história comunitária, festivais, coleções, especializações, progressão longa, acabamento, áudio e Android. Não postergar todo trabalho narrativo/ambiental até a última onda: sistemas são incrementais.

Em cada entrega: comparar capturas no mesmo enquadramento e escala; demonstrar loop real, medir colisão, oclusão, saída, save e desempenho; atualizar manifesto, ledger, GDD e checkpoint. A CI e a contagem de assets não aprovam arte. Nenhum gasto novo autorizado por este levantamento. As metas de volume são alvos de produção, não promessas de conclusão ou alterações definitivas do design.

## Fontes públicas consultadas
- https://www.stardewvalley.net/about/ e https://www.stardewvalley.net/press/ : sistemas, 30+ NPCs, 12 candidatos a casamento, ofícios, receitas, experiência mobile.
- https://stardewvalleywiki.com/Crops : lista de culturas por estação e especiais; contagem manual dos nomes distintos, excluindo árvore frutífera e pacotes de sementes aleatórias.
- https://stardewvalleywiki.com/Carpenter%27s_Shop : construção, custo, prazo, posicionamento, reformas, pintura, mudança.
- https://stardewvalleywiki.com/Animals : pecuária, produtos, abrigos e pets.
- https://stardewvalleywiki.com/Equipment e https://pt.stardewvalleywiki.com/Mercadorias_Artesanais : equipamentos e processamento.
- https://stardewvalleywiki.com/Pelican_Town e https://stardewvalleywiki.com/Main_Page : topologia e serviços.
- https://www.stardewvalley.net/stardew-valley-1-5-update-full-changelog/ e https://www.stardewvalley.net/stardew-valley-1-6-update-full-changelog/ : expansão, eventos, móveis e sistemas tardios.

Referências servem para análise de design e escala de conteúdo, não reprodução de ativos ou código. A prioridade foi definida por Jarbas para discussão com Yan, sem alterar orçamento, implementação ou direção permanente.
