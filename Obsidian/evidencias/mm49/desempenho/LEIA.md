# Custo da atualização de jogo

Amostra de desktop Godot 4.6.3 em máquina compartilhada. A revisão MM48 veio da cópia já importada de 9cc7cee e a MM49 da revisão 7846710. O arquivo origem.txt registra as verificações contra objetos Git dos scripts, cenas, imagens, dados do jogo, shaders, recursos, áudio e projeto, excluindo manifestos e respostas de geração.

O script custo.gd inicia o Main real, abre um save separado e posiciona o personagem no começo de cada zona para a medição local. Dia 31 com sol, dois ovos, alimentação servida, ampliação encomendada e ferramenta mão. As frutas da banca ainda não foram expostas. Em modo headless, cada chamada a Main._process recebe 1/60 de segundo. O movimento alterna na horizontal a cada 12 atualizações. O teste exige 720 passos em cada trecho medido. São quatro rodadas por revisão em ordem alternada ABBA ABBA, executando um processo por vez.

Amostras de tempo em microssegundos medem a chamada síncrona no relógio de parede. O percentil 95 usa a observação na posição superior de 95% da série ordenada. As contas de desenho vêm de outra execução OpenGL de câmera parada. A memória estática reportada pelo motor exclui medidas de memória total do sistema e do Android. As contagens de nós permaneceram estáveis após o aquecimento em cada trecho.

Para recalcular o relatório a partir das amostras já incluídas, execute `python3 -B relatorio.py` nesta pasta. Para repetir a medição, prepare cópias importadas da pasta godot de cada revisão em mm48 e mm49 junto ao script. Confira caminho do executável Godot e display no relatorio.sh. A sequência original foi

```sh
bash relatorio.sh mm48_r1 mm49_r1 mm49_r2 mm48_r2 mm48_r3 mm49_r3 mm49_r4 mm48_r4 mm49_rgl mm48_rgl
python3 -B relatorio.py
```
