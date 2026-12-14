# MM61 | Diagnóstico visual de composição para elevar Ilha Viva ao padrão de acabamento desejado

**Base conferida:** `novo-rpg/mm60-missao-costa-viva` no commit `c6c5d9224a225baae9b17290f97d21ab56c58b58`. **Ramo deste QA:** `novo-rpg/qa-composicao-visual-ilha`. Diagnóstico **independente, não integrado e sem gasto de PixelLab**. Estado: proposta de correção e dados estáticos conferidos, não aprovação de arte.

## Norte artístico obrigatório

O visual precisa ter a mesma **coesão, leitura, capricho e familiaridade do RPG rural pixel art de Stardew Valley**, com a identidade própria de Madagascar: telhados e fachadas proporcionais, árvores assentadas, caminho com finalidade, água com margens naturais, vegetação por ambiente, cores equilibradas e interiores acolhedores. Não copiar sprites, composição exata de mapas, personagens nem gráficos protegidos da referência. Respeitar `interior_casa_d` como referência interna de acabamento, `stardew-visual`, régua de 16 px/tile, protagonista 26 a 30 px úteis e PixelLab para **qualquer novo ativo final**.

**Referência de função/composição:** [mídia oficial Stardew Valley](https://www.stardewvalley.net/media/) e catálogo `Obsidian/MM40B_83_REFERENCIAS.md`. Comparar telas completas de gameplay 1x/2x, não o melhor PNG isolado. Nunca chamar "nível Stardew atingido" sem inspeção do jogador e da direção.

## A revisão das imagens reais revelou

### P0 | Restinga e Ponta da Costa

**Captura:** [restinga_1x.png](../Obsidian/evidencias/mm60/revisao/restinga_1x.png), [aberta_1x.png](../Obsidian/evidencias/mm60/revisao/aberta_1x.png).

**Achado visual:** há uma grande mancha de relva verde relativamente uniforme no centro da ponta, cortada por um caminho rosado em curvas muito planas; a faixa de areia e as moitas formam um perímetro claro, mas a distribuição das plantas parece um catálogo de objetos. Placas rosa repetidas dominam mais a atenção que o marco natural. A obra da Vigia possui estados distinguíveis, porém sem promessa de aceitá-los como acabamento final.

**Correção concreta recomendada:** primeiro estudar o `godot/scripts/world/costa_viva_view.gd` e a composição do piso da ponta no `world_view.gd` (o `g` do layout pode ganhar material de renderização). Criar faixas ambientais com gradientes de solo coerentes: mata abrigo → vegetação baixa de restinga → areia/rocha → borda de água. Agrupar espécies visualmente por habitat, variar massa/densidade e conter sinalização. Manter rotas e maré jogáveis. Não gerar novo sprite antes de mostrar piloto usando os já aprovados.

**Gate da cena:** mesma posição, horário e zoom para antes/depois, personagem em escala, caminho acessível, Vigia visível nos três estados e transições não geométricas aprovadas em imagem real do Godot.

### P0 | Vila, quintais e fachadas

**Capturas:** [vila_1x.png](../Obsidian/evidencias/mm60/revisao/vila_1x.png) e [vizinhos_1x.png](../Obsidian/evidencias/mm60/revisao/vizinhos_1x.png).

**Achado:** construções têm bastante detalhe individual, porém o conjunto ainda parece disperso: caminho com trechos e encontros excessivamente retangulares, muitos arbustos isolados, acesso ao serviço pouco destacado, propriedade e rua misturadas. Isso prejudica a sensação de bairro bem projetado, mesmo com portão funcional em teste scriptado.

**Correção:** ordenar solo público, caminhos primários/serviço, recuos das fachadas, fechamento de quintais, jardins de cada morador e áreas livres de circulação. Produzir uma prancha `casa A + casa B + oficina` com escala de protagonista, âncoras, perspectiva e valores de sombra. Não usar recoloração como substituto de personalidade arquitetônica. Testar caminhada real do jogador, Bento, Teo e animais, sem teleporte e sem portão sobrepondo decoração.

**Gate:** duas casas realmente diferentes, com entradas/circulação legíveis, oficina acessível, fachadas coerentes e vídeo de percurso completo, não apenas prova estática.

### P1 | Mata e água doce

**Capturas:** [mata_1x.png](../Obsidian/evidencias/mm60/revisao/mata_1x.png) e [lago_1x.png](../Obsidian/evidencias/mm60/revisao/lago_1x.png).

**Achado:** pontos de mata já têm mais densidade, mas o chão alterna manchas de verde-escuro de contorno geométrico; arbustos e copas têm silhuetas heterogêneas e algumas plantações soltas sem papel espacial claro. A trilha se destaca, mas ainda parece pavimento lançado sobre a mata.

**Correção:** compor pequenos conjuntos de sub-bosque com árvores-mãe, sombra de copa, clareiras e pontos de pesca. Ajustar as transições de chão sem alterar as rotas/células de colisão. Reforçar diversidade por **ecologia**, não por sortear um sprite diferente em cada célula.

### P0 | Interiores (investigar, não afirmar reproduzido)

**Código e dados:** `godot/scripts/world/world_view.gd` cria fundo escuro fora da sala. `godot/data/farm_layout.json` registra oficina 15×10 tiles (**240×160 px**) em viewport base **480×270**. Na hipótese de visualização sem escala/zoom/pan, cerca de **70,4% da área da tela** fica fora do retângulo da planta. Esta é uma área geométrica calculada, **não prova de margens visíveis no Android**.

**Ação:** capturar em Android o interior de Bento e uma residência, medir viewport real, Camera2D, enquadramento, entrada e saída, paredes, mobiliário, colisões e zoom inteiro. Corrigir enquadramento **ou melhorar a planta de modo funcional**. Não esconder espaços/cortar móveis ou esticar sprites para ocupar a tela.

## Baseline estática automatizada

A ferramenta nova `tools/auditar_composicao_visual.mjs` foi executada sobre o JSON atual; exemplos de resultados:

| Setor | Terra | Grama base | Objetos de flora | Tipos de flora | Dominante |
| --- | ---: | ---: | ---: | ---: | --- |
| Costa (C) | 1470 | 1293 | 156 | 20 | capim_alto: 22 (14,1%) |
| Vila (V) | 765 | 594 | 82 | 21 | capim_alto: 16 (19,5%) |
| Mata (M) | 600 | 481 | 127 | 22 | flor: 19 (15,0%) |
| Fazenda (F) | 869 | 650 | 129 | 26 | flor: 24 (18,6%) |

**Interpretação:** números do `layout`, não pixels capturados; os 1293 tiles costeiros marcados `g` podem ser renderizados com outro material. Contagens de espécies não medem beleza, repetição espacial ou paleta. A ferramenta serve para comparar revisões e localizar onde olhar. Suas bandeiras de vegetação úmida perto de água salgada são apenas candidatos a inspeção; nesta base não houve candidato pelo critério conservador usado.

**Comandos de QA:**

```bash
node tools/test_auditoria_composicao_visual.mjs
node tools/auditar_composicao_visual.mjs
node tools/auditar_composicao_visual.mjs --json
```

Verificar os resultados novamente no HEAD de cada integração. Nunca travar CI por pontuação artística sem fundamentos; travar apenas inconsistências estruturais verificáveis. Testes de função novos não substituem o checklist visual.

## Próxima entrega que gera avanço visível

1. **Piloto A, costa:** corrigir a grande mancha uniforme e os limites visuais restinga/areia com a arte PixelLab **já existente**, preservando transições, cenas de maré, Vigia e saves. Mostrar duas capturas mesmo enquadramento.
2. **Piloto B, vila:** arrumar uma quadra, duas casas e oficina com calçadas, quintais e espaço de circulação. Não expandir o povoado antes de aprovação da composição.
3. **Piloto C, interiores:** deixar a oficina de Bento e uma residência com enquadramento, paredes, móveis e entrada/saída impecáveis. Usar sala separada e sem estiramento.
4. Aplicar o mesmo padrão às cinco cenas canônicas da #13 e só depois ampliar volume de conteúdo.

**Critério global:** o jogador enxerga um mundo limpo, variado e vivo; a cena inteira tem coerência; personagem e objetos possuem escala, apoio, volume e resposta; funciona num APK real. CI verde continua obrigatória, mas **não aprova arte automaticamente**.

**Integração:** não sobrescrever a branch da MM60. Esta auditoria está isolada e documenta o que deve ser implementado por Codex em checkpoint posterior. Vincular [#12](https://github.com/yphelipe/Ilha-Viva/issues/12), [#13](https://github.com/yphelipe/Ilha-Viva/issues/13), [#14](https://github.com/yphelipe/Ilha-Viva/issues/14), [#15](https://github.com/yphelipe/Ilha-Viva/issues/15) e [PR documental #16](https://github.com/yphelipe/Ilha-Viva/pull/16). Nenhuma arte foi criada ou paga nesta etapa.
