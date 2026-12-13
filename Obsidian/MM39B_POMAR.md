# MM39B | Como a laranjeira encontra o chão

A laranjeira de Ilha Viva tem uma silhueta mais baixa em relação à largura. A diferença mais útil para revisar o pomar aparece nos últimos 10% da altura. Ali a base da laranjeira ocupa cerca de 64% da largura, mesmo descartando os pixels de baixa opacidade. Na amostra de referência, a mediana cai de 67% para 29% com esse descarte.

## Proporções medidas

Cada coluna traz a mediana por desenho, com alfa de pelo menos 128 em uma escala de 0 a 255, salvo na última linha. Em Ilha Viva, os dois estados de colheita deram os mesmos resultados.

| Medida | Referência, 24 variantes em 8 grupos | Ilha Viva, 2 estados |
|---|---:|---:|
| Altura dividida pela largura | 1,646 | 1,286 |
| Área preenchida dentro do retângulo ocupado | 60,0% | 57,1% |
| Largura preenchida entre 75% e 90% da altura | 25,0% | 23,8% |
| Largura preenchida nos 10% finais | 29,1% | 64,3% |
| Largura preenchida nos 10% finais, incluindo qualquer alfa positivo | 67,2% | 64,3% |

A faixa imediatamente acima da base tem proporções próximas. Nos 10% finais, a ocupação com alfa de pelo menos 128 varia entre 14,6% e 46,9% na referência. O resultado local fica acima de toda essa faixa. A máscara inclui tudo o que foi desenhado no arquivo. Só com esses dados não dá para separar raízes, sombra e capim, nem deduzir a área de colisão.

## Variação de forma e cor

Nos 24 pares possíveis entre as primeiras três variantes de cada grupo, a sobreposição das silhuetas teve mediana de 100% e mínimo de 93,1%. A mediana de pixels com algum canal RGB diferente na área comum foi de 78,5%. Na passagem da primeira para a quarta variante, a área preenchida caiu nos oito grupos, com queda mediana de 38,6% e sobreposição mediana de 56,4%.

Na nossa laranjeira, a colheita preserva 100% da silhueta e altera o RGB de 16,6% dos pixels compartilhados. A comparação local mede uma ação do jogador. A série de referência mede variantes gráficas sem confirmar quando aparecem no jogo. A contagem RGB registra até diferenças de uma unidade e não quantifica contraste percebido.

## Decisão para a próxima revisão de arte

Preservar a posição do pé e a continuidade da silhueta na colheita. Antes de alterar a altura da árvore, comparar a versão atual com uma proposta original do PixelLab que distinga melhor o apoio do tronco e a sombra no solo. Usar a mesma câmera, luz e escala do Android. Verificar se é fácil apontar o pé da árvore, prever por onde se pode passar e perceber a retirada das frutas sem deslocamento da copa. Os números descrevem os arquivos de origem e não estabelecem uma escala ideal para a cena.

## Método e reprodução

O pacote Android 1.6.15.3 fornecido tem SHA-256 `36339b68b29f150bb1381ebddc2de3aecd0c60691265ef87af5521307673ef4a`. O script confere esse identificador, o tamanho e o SHA-256 do pacote de conteúdo no manifesto e a estrutura da textura `fruitTrees.xnb`. A leitura ocorre em memória e a saída contém somente estatísticas e o identificador do pacote.

Na região útil, o ensaio considera uma grade de nove linhas e nove colunas de 48 × 80 pixels. As colunas 5 a 8, contadas a partir de 1, formam quatro variantes por linha. Oito grupos têm conteúdo. A quarta variante é analisada à parte. Essa divisão é uma hipótese de amostragem para a versão examinada, sem atribuir espécies ou estações. Os arquivos locais são `godot/art/sprites/arvore_fruta_f1.png` e `arvore_fruta_f2.png`.

Para cada corte de alfa, o cálculo refaz o menor retângulo que contém os pixels selecionados. Em cada faixa vertical, conta os pixels selecionados por linha, toma a mediana e divide pela largura do retângulo. As proporções da tabela são medianas desses resultados individuais. A sobreposição é a área da interseção das máscaras dividida pela área da união, mantendo o registro dos quadros. A saída inclui mínimo, mediana e máximo para os cortes 128, 1 e 255.

Com Python 3.11 ou superior, NumPy, Pillow e liblz4 disponíveis, executar na raiz do projeto usando o pacote local autorizado.

```sh
python3 tools/pomar_mm39b.py "/caminho/pacote.apks" --jogo .
```
