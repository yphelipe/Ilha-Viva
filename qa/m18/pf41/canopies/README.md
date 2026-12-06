# PF41 | Composição de copas sobrepostas

## Defeito reproduzido e causa

O diagnóstico `discovery.gd` carregou a cena `Vale` com a campanha e os ativos
atuais. Encontrou **356 árvores** e examinou **2.688 posições livres** com
duas ou mais caixas de copa sobrepostas e uma aproximação física livre de
24 px. O teste inclui `recovery_as_collision=true`, rejeitando também
penetração inicial leve na forma física. A comparação usa os pixels alpha das texturas importadas realmente carregadas e a
forma física do protagonista. **Não é uma captura renderizada.**

Três pontos separados da mata da região sudeste foram preservados no ensaio:

| Pés do protagonista | Camadas opacas máximas | Transmissão média antiga | Transmissão média corrigida |
|---|---:|---:|---:|
| (2353, 1220) | 4 | 0,14045 | 0,67137 |
| (1968, 1173) | 4 | 0,17770 | 0,70045 |
| (2818, 1278) | 4 | 0,18218 | 0,65117 |

Em cada posição, os **515 pixels do corpo** usados na amostra vêm da textura
real do herói. O percurso de aproximação passa na varredura física. Os
troncos das árvores envolvidas continuam bloqueados. As copas estão adiante
do protagonista na ordenação Y porque os seus pés estão mais ao sul. A
reprodução não encontrou uma razão física para alterar troncos, escala ou
ordenação nesses pontos.

O defeito era cumulativo: a fonte PF40 `c8a4e2fa` aplicava alpha 0,42 a cada
oclusor. A contribuição do protagonista através de quatro camadas opacas
era `(1 - 0,42)^4 = 0,11316496`. O antigo teste arquitetônico ocultava as
árvores e não exercitava esse caso. Isso não prova que toda queixa histórica
de desaparecimento tinha a mesma causa.

## Correção

`sim/oclusao_fade.gd` passa a compor a opacidade das camadas que se sobrepõem
dentro da caixa do protagonista. Para um candidato que cruza `n` caixas
contando a sua própria, aplica `1 - (1 - 0,42)^(1/n)`. Num pixel coberto por
`d` camadas, cada uma tem pelo menos `d` candidatas na sua contagem. Assim, a
transmissão conjunta no equilíbrio fica em pelo menos 0,58, antes de considerar
os buracos transparentes dos PNGs e o fade de porta, que a aumentam.

Uma copa isolada continua com alpha 0,42. Fatias de fachada lado a lado não
compartilham área e mantêm o comportamento anterior. A contagem conservadora
usa retângulos já recortados à caixa do herói; não lê texturas na CPU durante
o jogo. Seu custo adicional é quadrático apenas na quantidade pequena de
oclusores junto ao corpo. A geometria, a ordem de desenho, os arquivos de
arte e o produto independente `occ_a * room_fade` permanecem os mesmos.
O tempo de transição de alpha também permanece o anterior. Os antigos
limiares fixos 0,004 e 0,001 foram trocados pela comparação aproximada de
ponto flutuante: em pilhas densas, a diferença pequena entre dois alvos não
podia ser simplesmente ignorada. Os controles 11 para 12 e 30 para 31 camadas
exercitam esse limite. A prova no mundo mede
o estado estabilizado, não todos os quadros durante a entrada ou saída de
qualquer copa.

## Evidências locais canônicas

Engine: **4.6.3.stable.official.7d41c59c4**, Linux headless. O executável
genérico deste ambiente apontava para 4.7.2; os ensaios iniciais nessa versão
foram apenas exploração e não são os logs preservados aqui. As texturas locais
usam o cache de importação já recuperado do APK na continuidade PF40; o teste
consulta `Texture2D.get_image()`. O gate de CI continua necessário para
confirmar também a importação limpa e a renderização da nova fonte.

| Ensaio | Resultado | Escopo |
|---|---|---|
| Composição isolada | 33 verificações, zero falhas, saída 0 | Uma, várias, aninhadas e adjacentes; nós Sprite2D reais, transição em 60/120 Hz, duplicação, saída e fade de porta. |
| Cena positiva | 32 verificações, zero falhas, saída 0 | Mundo carregado, arte alpha real, aproximação física e troncos sólidos nas três posições. |
| Cena negativa | 32 verificações, três falhas, saída 23 | Restaura apenas a opacidade antiga nos mesmos nós; os três pontos reprovam. |
| Regressão de oclusão M18 | Zero falhas, saída 0 | Contratos anteriores de transformação, fatias e fade de porta preservados. |

Os novos ensaios positivos e a regressão final não contêm erros de limpeza.
`legacy-test-cleanup-before.log` preserva o aviso anterior: seis Sprite2D de
fixture criados fora da SceneTree não eram liberados. O teste agora libera
esses nós explicitamente. Não houve mudança em objetos de produção para
eliminar esse aviso.

`local-verification.json` registra hashes dos scripts e das evidências.
`discovery-initial.json` preserva a primeira exploração canônica com 353
árvores e 2.665 pontos, anterior à regeneração local do atlas e à verificação
mais estrita de recuperação de colisão. `discovery.json` contém a descoberta
final com 356 árvores e 2.688 pontos, `scene-positive.json` e
`scene-negative.json` contêm as três comparações. Os JSONs headless marcam
`rendered=false` e `images=[]`.

## Execução gráfica preparada para CI

```bash
godot --headless --path godot --script res://scripts/tests/canopy_overlap_tests.gd
godot --headless --path godot --script res://scripts/tests/canopy_scene_tests.gd -- --campaign --capture-dir=/tmp/pf41-canopies
godot --headless --path godot --script res://scripts/tests/canopy_scene_tests.gd -- --campaign --canopy-legacy --capture-dir=/tmp/pf41-canopies-negative
```

Para renderizar, retirar `--headless` e usar Xvfb/display compatível com
`--resolution 640x360` ou `--resolution 780x360`. O runner mantém a cena
completa, os demais atores visíveis, e o filtro nearest da cena principal.
Pausa a atualização e fixa a velocidade do vento e das partículas em zero para comparar
exatamente a mesma composição. Não remove árvores, prédios ou decoração.

Cada posição produz o antes e o depois, ambos com quadro normal, referência
com o herói elevado temporariamente e quadro sem herói. São **18 PNGs por
largura**. O quadro normal mantém a ordenação de produção. O herói volta ao
Z original depois da referência, e a imagem normal nunca usa esse Z elevado.
A métrica de imagem reaproveita `_measure` de `qa_oclusao.gd`, com o mesmo
limiar 0,5. O baseline precisa falhar; a composição corrigida precisa passar.

Contrato: `pf41_canopy_scene.json`, marcador `PF41_CANOPY_SCENE_OK` apenas
quando todas as provas exigidas nessa execução passam. O controle
`--canopy-legacy` precisa sair com 23, sem marcador OK. Falha de arquivo ou
imagem vazia reprova o ensaio. O JSON contém `rendered`, `checks`, `failures`,
`images`, `cases` e o escopo explícito.

### Recuperação dos pisos originais para o diagnóstico

O APK PF39 contém as texturas importadas dos quatro `ground_orig_sN.png`,
mas nenhum PNG bruto em `assets/data/`. O diagnóstico precisa recuperar
essas quatro imagens antes de executar os compositores Python.
`tools/restore_cached_ground.gd` usa `ResourceLoader` e `Texture2D.get_image()`
na engine 4.6.3. Exige 1536×784 e igualdade dos hashes RGBA antes e depois de
salvar o PNG. Arquivos existentes nunca são substituídos: se iguais, são
mantidos; se diferentes, a etapa falha com saída 23.

Os testes em diretórios temporários recuperaram as quatro imagens, repetiram
a operação sem alterar nenhum arquivo e rejeitaram um PNG válido de outra
estação no destino, preservando todos os bytes existentes. Evidências e hash
do helper estão em `ground-cache/verification.json`. O diretório de dados
usado pelos outros agentes não foi alterado por esses testes.

O ensaio `ground-cache/import-only-verification.json` reproduz o ponto crítico
do diagnóstico: projeto mínimo com quatro `.import` e quatro `.ctex`
extraídos diretamente do APK, **zero PNG bruto**, sem executar editor/import.
Na engine 4.6.3, o helper recuperou os quatro PNGs em outro diretório,
com hashes RGBA iguais e saída 0. O projeto de entrada permaneceu sem PNGs
e seus arquivos originais continuaram idênticos.

## Limites e IV-21

As capturas de CI e a sua inspeção ainda estavam pendentes ao escrever este
registro local. Os valores alpha não substituem a percepção de contraste na
cena renderizada. O jogador foi posicionado para uma prova repetível; isso
não constitui um playtest humano, não cobre todas as regiões e não mede
desempenho no S23. Aprovação artística, experiência IV-21 e teste físico
continuam **não verificados**. Nenhuma arte nova nem chamada PixelLab foi usada.

Referência técnica primária: [CanvasItem, Godot 4.6](https://docs.godotengine.org/en/4.6/classes/class_canvasitem.html),
propriedades `modulate`, `y_sort_enabled` e `z_index`. A documentação explica
a ordem por Y e a herança de modulação; os números da tabela vêm dos ensaios
deste repositório, não da documentação.
