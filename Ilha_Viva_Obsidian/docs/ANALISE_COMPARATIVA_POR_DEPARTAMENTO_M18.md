# Análise comparativa por departamento | Stardew Valley × Ilha Viva (M18, 03/12/2026)

Base: `referencias/stardew_valley/` (466 itens, 14 categorias, `manifesto.json` com URL, SHA-256 e `serve_para`; fora de `godot/`, não entra no APK). Régua: **igual no princípio, melhor no resultado**; nada é copiado. O que é **medido** (script/log) está separado do que é **leitura visual** das capturas, e só o medido sustenta "corrigido".

Convenções: herói da Ilha Viva = 36 px (1,75 m, 20,6 px/m); tile do SDV = 16 px, personagem 16×32 (2 tiles). Imagens do wiki às vezes vêm ampliadas 3x; medidas em tiles têm incerteza declarada (±15%).

## 1. Personagem e customização
| | |
|---|---|
| **O que o SDV faz bem** | Retratos de diálogo grandes (128 px nas referências) com **olho = esclera + íris de 2 tons + brilho de 1 px + sobrancelha separada**, nariz por sombra (não por contorno), boca com 2 tons de lábio; cabelo em **mechas com 3 tons** e o contorno do cabelo na cor mais escura **do próprio cabelo** (não preto). No sprite do mundo, rosto pequeno mas **silhueta e cor do cabelo/roupa identificam o personagem a distância**. Chapéus/roupas são peças pequenas (≈18 px no catálogo), legíveis só pela silhueta e por 2–3 cores. |
| **O que a Ilha Viva faz pior** | (leitura visual das capturas e do relato do usuário) rosto do protagonista é o ponto mais fraco: sem brilho no olho nem separação sobrancelha/olho; cabelo com 2 tons e pouca mecha; 4 dos 6 presets não têm corpo próprio (PF-09). **Medido**: contorno escuro mascarado era alterado pelo recolor (PF-02, corrigido e testado). |
| **Replicar no princípio** | olho em 4 pixels funcionais (esclera, íris, brilho, pálpebra); cabelo 3 tons com contorno do tom mais escuro do cabelo; identidade por silhueta+cor antes do detalhe. |
| **Superar** | 6 presets × 4 conjuntos × 2 corpos × todos os quadros sem alterar contorno (matriz de 7104 recolores, testada); preview 144 px no menu; save/reload do perfil. |
| **Erro evidente por comparação** | o rosto não passa no "teste de silhueta/identidade a 1 m de distância" e não tem retrato de diálogo. |
| **Estado** | contorno e disponibilidade de preset: testado. **Rosto/cabelo: aberto** (precisa de arte nova, piloto PixelLab no gate 1, 60 de 80 créditos disponíveis; nada gasto nesta rodada). |

## 2. Construções e fachadas
| | |
|---|---|
| **SDV faz bem** | cada edifício tem **uma silhueta própria** (celeiro de telhado alto, galinheiro baixo, cabana com chaminé), **3 estágios** visualmente progressivos (casa 1→3), porta sempre com **soleira e degrau** e sombra de contato; telhado com 2–3 tons e beiral escuro; materiais por função (madeira/pedra/palha). |
| **Ilha Viva pior** | (visual) volume físico e visual ainda incoerentes em parte dos prédios (L3-D aberto); porta sem animação/som (PF-04); reformas por estado já existem mas a diferença entre estados depende de recolor. **Medido**: colisão do perímetro dos 8 interiores 0 raios livres (PF-01, testado), fachadas das 4 salas do povoado têm 0 colunas auditadas (aberto). |
| **Replicar** | silhueta única por função; degrau/soleira; sombra de contato. |
| **Superar** | estado de construção que muda **o volume** (não só a cor); oclusão/corte de parede com herói visível (PF-03). |
| **Estado** | colisão: testado. Estética: aberto, sem aprovação humana. |

## 3. Interiores e móveis
| | |
|---|---|
| **SDV faz bem** | corte de sala com parede de fundo + piso visto de cima; **móveis encostados nas paredes, centro livre**; mesa+cadeiras como conjunto; piso plano de tábuas longas, **baixo contraste, tom médio**, de modo que o objeto se destaca; salas ≥ ≈2,5 alturas de personagem de profundidade (casa inicial ≈ 11×5 tiles de piso). |
| **Ilha Viva pior (medido)** | (a) salas do povoado tinham **1,9 alturas de herói** de profundidade, abaixo da casa inicial do SDV (≈2,5) e da casa da própria Ilha (2,9); (b) **piso das salas do povoado**: 27% dos pixels eram blocos escuros (venda/consultório) e 12% (oficina/mercado), contraste local 11/6,7; luminância média 35 nas salas de material do celeiro (mobília escura sumia no piso); (c) banco de ordenha flutuando a 40 px de qualquer parede/baia no celeiro e no mercado. |
| **Aplicado nesta rodada** | profundidade 5,4→8,0 m (1,9→2,9 alturas); fileira de fundo encostada na nova parede, 6 peças aprovadas adicionadas para manter 15–40% de cobertura; piso reconstruído como tábuas longas a partir da cor mediana do mesmo material (80% de contraste a menos), com luminância mínima 85 (oficina/mercado: 35→92) e matiz ancorado na madeira da casa depois de um erro de matiz arroxeado visto em cena; banco de ordenha ancorado. Critérios no CI: `tools/qa_interior_criterios.py` (autoteste 1+/4−) e `tools/qa_piso_ruido.py` (autoteste 1+/2−). |
| **Superar** | interação real por peça (dormir, vender, forjar, consultar); corredor porta→estação livre testado. |
| **Estado** | testado (medidas) + evidência `qa/m18/povoado_pisos_antes_2x2.png` / `_depois_2x2.png`; qualidade artística sem aprovação humana. Móveis/paredes ainda são os mesmos sprites (PF-12: piloto de sala PixelLab não integrado por escala 1,6–1,9x e perspectiva). |

## 4. Vegetação e ambiente
| | |
|---|---|
| **SDV faz bem** | copa em **aglomerados de folhas** de 3–4 tons com **deslocamento de matiz** (luz amarelo-esverdeada → sombra azul-petróleo), contorno em marrom/petróleo, **nunca preto**; copa ≈ 2x a largura do tronco; estágios de crescimento (5 estágios de árvore, 4 de planta) com troca de silhueta, não de escala; tocos por estação; flores como pontos de cor saturada sobre verde dessaturado. |
| **Ilha Viva pior** | (visual) vegetação do lote 2/3 está melhor que o resto, mas há árvore destoante (M17-D aberto) e poucas variações de flor/arbusto (L3-C). Não medido nesta rodada. |
| **Replicar** | sombra com matiz deslocado, não só mais escura; contorno colorido; estágios por silhueta. |
| **Superar** | clima/estação sobre a mesma folhagem (chuva, vento já ativos). |
| **Estado** | aberto; vira critério de revisão (ver checklist). |

## 5. UI e legibilidade
| | |
|---|---|
| **SDV faz bem** | moldura de **2 tons de dourado** com miolo de papel quente opaco; ícones **grandes e simples**, número com contorno escuro (legível sobre qualquer fundo); inventário em grade regular, o item selecionado destacado por moldura; calendário e relógio sempre no mesmo canto. |
| **Ilha Viva pior** | (visual) HUD superior esquerdo em painel verde-escuro translúcido com 3 linhas de texto pequeno + botão duplicado de dica; controles Android existem e foram simplificados (L3-B). **Medido** (`tools/qa_hud_contraste.py`, captura real): contraste do texto = **12,5:1** (mínimo 4,5:1), então a legibilidade por contraste NÃO é o defeito; sobram tamanho do texto (3 linhas pequenas) e moldura sem a identidade quente do SDV (leitura visual). |
| **Replicar** | contorno escuro no texto, moldura quente de 2 tons. |
| **Superar** | modo paisagem com joystick e botão contextual (já existe). |
| **Estado** | contraste testado (passa); tamanho do texto e moldura: aberto, não mexido nesta rodada. |

## 6. Animais e animação
| | |
|---|---|
| **SDV faz bem** | animais **muito simples e legíveis**: silhueta forte, 2–3 tons, contorno 1 px marrom-escuro; gatos/cães com **4 variações de cor** do mesmo molde; vaca com manchas de cor contrastante; galinha com crista/bico em cor saturada. O cuidado vai na **marcha** (poucos quadros bem escolhidos), não no detalhe. |
| **Ilha Viva pior** | (visual) fauna PixelLab com mais detalhe e menos silhueta; **medido**: animal atravessava casa/celeiro (32 de 124 animais entraram nos 8 prédios, PF-07, corrigido e testado); córrego não bloqueia animais (PF-08, aberto, decisão de design pendente). |
| **Replicar** | molde único com variações de cor; silhueta antes do detalhe. |
| **Superar** | ecologia (biomassa, reprodução) e biomecânica sem deslizamento (M05). |
| **Estado** | física testada; **refino de animação aberto**. |

## 7. Composição e organização espacial
| | |
|---|---|
| **SDV faz bem** | objetos em **clusters funcionais** (horta+cerca+poço+caminho), trilhas ligando entradas, densidade alta mas organizada em zonas, personagem pequeno frente ao prédio; contraste de valor entre solo, objeto e prédio. |
| **Ilha Viva pior** | sobreposição entre construções foi o defeito (P0c, corrigido); corredores de acesso/entulho em andamento (M18-B). |
| **Estado** | colisão e sobreposição testadas; composição geral sem aprovação humana. |

## Erros evidentes por comparação (lista curta, ordem de impacto)
1. Rosto do protagonista (silhueta/identidade, olho). 2. Piso ruidoso e salas rasas do povoado (**corrigido nesta rodada**). 3. 4 de 6 presets sem corpo próprio. 4. Fauna sem leitura de silhueta. 5. HUD com texto pequeno e painel translúcido. 6. Árvore destoante e pouca variação de flor/arbusto. 7. Portas sem animação/som.
