# M10 · Casco contra terreno

## O que a revisão de 2dd63507 mostrou

Reprodução da carreira feminina e do ensaio com três zebus no Godot 4.6.3. Decodificação integral dos dois MP4 a 20 quadros por segundo e conferência com as capturas originais da mesma tomada. Numeração começa em zero. As distâncias usam o pixel lógico do jogo. Nenhuma medição se baseia na largura do arquivo comprimido.

- [Poleiros e pasto](https://github.com/yphelipe/Ilha-Viva/blob/2dd63507/Obsidian/producao/m10/poleiros_e_pasto.mp4) · [360 quadros](poleiros_e_pasto.csv). Terreiro f0–99, campina e pasto f100–299, poleiros f300–359. No trecho da campina, os 600 recortes de 31 × 25 px nos pés dos três animais coincidem entre as capturas originais dos dois avatares. A câmera muda 64 px em f200. A zebu comprada fica olhando até a transição de câmera, depois retoma a caminhada em f257 na pose 5, ainda sem deslocamento. Os dois zebus do ambiente trocam de lado de um quadro para o seguinte em f101 e f265. A folhagem encobre alguns cascos.
- [Recolhimento](https://github.com/yphelipe/Ilha-Viva/blob/2dd63507/Obsidian/producao/m10/recolhimento.mp4) · [280 quadros](recolhimento.csv). Gravação ampliada em 2× a partir de 585 × 270. Em f0–79 o enquadramento corta parte da zebu, inclusive a primeira curva em f45. Usamos as 200 imagens completas a partir de f80. Virada para o oeste em f183, pausa em f229. O corpo permanece em (184, 520) de f228 a f229, mas a altura visível do sprite salta de 23 para 27 px. A sequência para oeste move os dois cascos mais próximos quase juntos.

As tabelas indicam o estado e a pose na reprodução, com a posição verificada contra o vídeo. A fração visível mede só o recorte do enquadramento, antes das copas. A coluna de correlação compara luminância dentro da silhueta da textura. Há valores menores nas copas e nenhuma inferência de contato a partir de sombras ou pixels ocultos.

## Medição da sola

![Quatro intervalos com a placa no mesmo lugar e o casco marcado em amarelo](apoios_antes_1x.png)

Recortes de 114 × 111 px, a 1×. Cada linha acompanha um casco. O sinal amarelo é uma anotação de inspeção, fora do jogo. A coordenada de baixo é a diferença em pixels para a base de madeira da placa do lote B, em (264, 102) na tela. A referência permanece fixa durante todas as janelas medidas. Para cada quadro subtraímos o ponto do terreno da posição visível do centro da sola. Contamos a maior distância euclidiana até essa posição inicial enquanto dura o apoio. Esse cálculo desconta a câmera, inclusive se ela se deslocar.

Os clipes antigos não registram apoios. Marquei o centro da borda opaca de cada casco durante o trecho mais baixo da passada. O eixo x pode ficar a meio pixel para contornos de largura par. No sul, D1 e D2 são as dianteiras da esquerda e direita da imagem. T1 e T2 são as traseiras correspondentes. Para oeste, 1 indica o lado próximo e 2 o distante. Há incerteza de cerca de um pixel em contornos fundidos, sobretudo atrás. As medidas são estimativas visuais do arrasto aparente. A linha de apoio comum em y=44 só informa a posição do pixel mais baixo do conjunto.

| Trecho | D1 | D2 | T1 | T2 |
|---|---:|---:|---:|---:|
| Sul, quatro apoios por casco | 8,54 | 7,28 | 8,06 | 6,71 |
| Oeste, dois apoios por casco próximo e um por distante | 1,50 | 4,50 | 2,50 | 9,00 |

[22 intervalos completos](apoios_antigos.csv) com mediana 7,28 px e máximo 9 px. No exemplo dianteiro f83–94 o casco passa de (−56, −75) para (−53, −67) em relação à placa. O mesmo erro se repete nos intervalos f106–117, f129–140 e f152–163. Essas quatro passadas são a evidência mais clara de que a zebu era arrastada na descida, mesmo percorrendo o caminho certo.
