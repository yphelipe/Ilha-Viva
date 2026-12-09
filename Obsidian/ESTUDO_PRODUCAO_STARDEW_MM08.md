# Estudo aplicado | Como Stardew Valley foi produzido e como superar a referência
Data: 08/12/2026 BRT. Base inspecionada: `ffd4904f114659f62c69dca6385831dee36fc207`. Estudo de produção, não aprovação de arte. Direção do Yan: **Stardew Valley melhorado é requisito obrigatório do jogo inteiro**, sem mistura de famílias, ativos originais exclusivamente PixelLab, sem combate. Não copiar personagens, mapas, UI literal, texturas, narrativas, música ou identidade comercial. A pesquisa usa fontes públicas para estudo. Não trocar engine Godot por XNA, nem recomeçar o projeto.

## Processo histórico: fatos e aplicação
Eric Barone relata na retrospectiva de fevereiro de 2017 que a estrutura inicial já existia em 2012, mas o desenvolvimento até 2016 exigiu refazer arte, música, mapas e personagens. O estudo de abril de 2013 mostra uma revisão de casa e escala dos moradores; em maio, uma etapa extensa de revisão de exteriores e interiores, adaptando também os volumes à nova altura. A produção de 2014 integrou eventos, relações e objetivos ao mundo. Isso é evidência de iteração por **conjunto**, não receita para imitar pixels nem justificativa para gerar indefinidamente.

| Fonte | O que aprendemos | Aplicação obrigatória na nossa produção |
|---|---|---|
| Mini Dev #3 e #4 | Escala, arquitetura e interiores foram revisados em conjunto | Família de cena como unidade de aprovação; não aprovar personagem nem galinheiro isoladamente |
| Dev #10 | Pesca, água, equipamento e feedback visual/sonoro evoluíram juntos | Toda interação precisa pose, efeito, som, leitura e recompensa |
| Dev #14 | Eventos receberam diálogo, escolhas, animações e objetos | Cenas com começo/meio/fim, atores posicionados, sem telas de texto fingindo cutscene |
| Dev #17/#18 | Eventos sazonais são lugares de convivência e atividade | Feiras atuais precisam de praça, barracas, decoração e moradores, além do bônus |
| Dev #19/#20 | Povoado ganha espaço, metas afetam o ambiente | Expansões que transformam lugares, não apenas cobrança de moeda |
| Retrospectiva/entrevistas | Repetir qualidade consciente, descartar o que não funciona | Revisar pelo resultado de jogo real; parar método que falha, conservar sistemas bons |
| Wiki de mapas | Separação de tiles, camadas e propriedades | Dados espaciais, colisão e renderização não devem depender da mesma caixa de sprite |
| Godot | Viewport/escala inteira e Y-sort permitem controle de pixels | Testar nitidez e ordenação com evidência; não alterar configuração apenas por hipótese |

Fontes completas e datas no [catálogo](referencias/stardew_catalogo_mm08.json). Diários originais descrevem etapas de desenvolvimento, não todos os detalhes do jogo final.

## Arquitetura: diagnóstico e solução
Referência interna preferencial de linguagem visual: casa_d (observação expressa de Yan e auditoria Jarbas). Preservar a boa leitura de telhas, madeira, janela e contraste. Não aprovar a casa inteira automaticamente, nem contornar a política de referências pagas. F6 segue reprovado na auditoria independente: composição estreita/alta, leitura lateral da empena, textura e contornos destoantes, porta humana dominante, possível interação desalinhada. Consultar [auditoria anterior](https://github.com/yphelipe/Ilha-Viva/blob/a15259c160c52d7d616eba08b2e3f73d5377d244/Obsidian/AUDITORIA_ARQUITETURA_MM08.md).

A linguagem comum **não exige todos os telhados com a mesma orientação**. Um galinheiro pode ter geometria própria; o que não pode variar sem motivo é projeção, escala relativa, estrutura de materiais, luz, volume e densidade de pixels. Evitar forçar todos os materiais à mesma paleta da roupa. A wiki informa pegadas de 6×3 para coop, 7×4 para barn e 9×5 para farmhouse. São dimensões de referência, não obrigação de copiar a pegada no nosso mapa. Distinguir área de colisão, área opaca e área projetada do telhado; a altura da imagem não determina o tamanho da construção no chão.

### Ficha arquitetônica obrigatória antes de gerar
- Definir função rural, largura/profundidade física da planta, projeção da fachada, linha de cumeeira, beirais, base, porta humana, acesso das aves, janela, materiais e luz.
- Definir coordenadas de contato/porta em pixels nativos e tiles da nossa planta. Verificar que o gatilho fica na porta desenhada, não apenas em algum tile alcançável.
- Gabarito geométrico autoral, sem arte final, não misturar perspectivas. Ajustar prompt a partir do gabarito e exemplos de arquitetura, não repetir descrição genérica.
- Uma amostra PixelLab por família, comparação frente à casa e ao press kit em zoom equivalente. Validar transparência, contorno, textura, sombra, ocupação do chão e identidade de função.
- Somente integrar quando melhora em relação à anterior; validar oclusão e entrada com caminhada real. A construção defeituosa fica bloqueada, mesmo com testes verdes.

## Matriz obrigatória de produção visual
| Família | Padrão verificável | Critério de melhoria sobre Stardew |
|---|---|---|
| Personagens, NPCs | 16px/tile; régua vigente 26–30px úteis adultos; pivô do pé; silhueta, direção e ritmo coerentes; retrato corresponde ao corpo | Mais expressividade e ações, sem mudar a linguagem chibi |
| Construções | Projeção comum; planta/porta/colisão/oclusão; materiais consistentes | Mais detalhes funcionais e evolução visual de reformas |
| Vegetação, biomas | Silhuetas reconhecíveis, agrupamentos orgânicos, variações de tamanho e estações; sombra e base | Diversidade de espécies e transições naturais com legibilidade |
| Solo e caminhos | Tiles compatíveis, margens orgânicas, textura controlada, caminhos levam a destinos | Geografia mais rica sem ruído nem obstáculos invisíveis |
| Água | Borda, margem, profundidade perceptível, animação e interação | Variação de corrente, ondulação e luz; sem ciano chapado |
| Animais | Escala por espécie/idade, piso, ação e colisão | Comportamento, reprodução, alimentação e animações coerentes |
| Interiores | Piso, parede, móvel e porta com escalas compatíveis; circulação e oclusão; direção de continuidade vigente | Mobiliário interativo e reformas; não mudar regra de interiores sem Yan |
| Culturas | Cada estágio visual corresponde à idade real, sem fruto maduro antecipado; ícones distintos | Mais variedade e resposta ao clima |
| HUD e UI | Ícones reconhecíveis no slot final, tipografia, contraste, estados de toque, molduras, alinhamento | Melhor uso de tela Android, acessibilidade, feedback e atalhos |
| Festas/povoado | Lugar real, decoração, grupos de moradores, rotas e atividade | Vida própria do mundo e mudanças ao longo do calendário |
| Luz, clima e efeitos | Paleta sazonal consistente, chuva/neve legíveis, sombras e luz local coerentes | Efeitos sutis e naturais, sem substituir arte definitiva |

Não aumentar quantidade por aumentar. Polimento é clareza, forma, função, personalidade e movimento; mais cores/detalhes podem piorar pixel art. Não declarar superioridade de cena sem comparação.

## Engenharia: mapa, câmera e pixels
A documentação da Godot distingue renderização canvas_items (escala da cena até a resolução de saída, pode causar pixels de largura desigual) e viewport (renderização base e ampliação). A base atual usa 480×270, canvas_items/expand, filtro 0 e snapping de transformações/vértices. Em 1170×540 de QA a escala vertical é 2×, mas a área horizontal expandida precisa de inspeção. Proposta de teste: comparar configuração atual contra viewport/escala inteira, em 16:9, proporções largas e resolução real S23, com alinhamento de pixel, texto e hitboxes. Não alterar automaticamente a configuração nem introduzir barras pretas indesejadas. Medir FPS/frame time, boot e memória antes/depois.

Princípio de mapa: separar terreno base, transições, objetos de chão, bases sólidas, copas/telhados em primeiro plano, efeitos e HUD. Manter ordem pelo ponto de contato; identificar elementos que exigem oclusão parcial em vez de colisão por retângulo de imagem. Preservar o sistema existente otimizado de composição de grama até prova de necessidade de migração. Godot TileMapLayer é opção para expansão, não ordem de reescrita. A direção sem combate e mundo vivo offline permanece.

## Definição de pronto e auditoria comparativa
Para cada família, registrar 3 referências concretas (priorizar jogo original/press kit; material de terceiros com versão incerta serve como inspiração espacial, não medida), ficha de medidas, amostra, custo, captura no jogo no mesmo plano/câmera, antes/depois e veredito fundamentado. Pranchas com recortes protegidos só localmente, fora do Git/APK e fora de entradas da API. Medir bbox alpha, âncora do pé/porta, largura/altura útil, consistência dos quadros, contorno, alinhamento da grade e leitura mobile. Usar testes para rejeitar violações objetivas, mas não para aprovar estilo.

Aprovação técnica: testes verdes, sem regressões. Aprovação de família: parecer visual comparável/superior com justificativa. Aprovação do produto: revisão de Yan e experiência completa. Uma cena com arte eliminatória é bloqueada para **aprovação visual final**, sem impedir engenharia em paralelo. Não declarar tudo pronto por ter APK. Nenhum gasto novo autorizado por este estudo; respeitar o lote D e travas existentes.

## Ordem de produção recomendada
1. Fechar a unidade de qualidade da fazenda: casa/galinheiro, solo, árvores, água, NPC, galinhas e HUD em uma mesma cena.
2. Ampliar famílias de arquitetura e vegetação por variantes aprovadas, com interiores e pegadas funcionais.
3. Finalizar ícones, personalização e expressões de personagens.
4. Expandir povoado e feiras com identidade, rotas e atividades; preservar toda a lógica rural.
5. Validar estações, áudio, interações, desempenho e aparelho; revisão final de todo o conjunto.

A meta é qualidade comparável e melhorada em toda a experiência, não uma lista crescente de sistemas com aparência provisória. Esta ordem é recomendação de Jarbas e não altera o escopo ou autorização do usuário.
