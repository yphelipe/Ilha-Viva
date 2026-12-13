# Custo da atualização de jogo

O ensaio compara duas cópias importadas no Godot 4.6.3 de desktop. A MM48 corresponde a `9cc7cee`. A MM49 corresponde a `b9ccc4c`, inclui o café, as três peças aceitas e incorpora as correções das sombras em `scripts/world/feira_vila_view.gd` e `scripts/world/world_view.gd`. O arquivo `origem.txt` registra os identificadores dos dois objetos Git e o resumo dos arquivos conferidos.

A medição repetiu o mesmo `custo.gd` da série anterior. O script abre um save isolado no Main do jogo e posiciona o personagem no começo de cada zona. O dia 31 começa ao sol às 10 h com dois ovos, alimentação servida, ampliação em obra e a mão livre. A banca está vazia e ainda não houve venda anterior. O serviço do café está instalado, mas o pote e o estandarte ficam inativos nessa amostra.

Em modo headless, cada chamada a `Main._process` recebe 1/60 de segundo. O movimento alterna na horizontal a cada 12 atualizações. O relatório exige 720 passos em cada trecho medido, depois de 180 atualizações de aquecimento. São quatro rodadas por revisão na ordem ABBA ABBA, executando um processo por vez. Cada percentil usa 2.880 amostras por área e revisão. O p95 corresponde à observação na posição superior de 95% da série ordenada.

O relógio mede em microssegundos a chamada síncrona sem rasterização. Os arquivos de resumo apresentam as medianas por rodada para indicar a dispersão na máquina compartilhada. Os contadores de desenho vêm de uma execução OpenGL por revisão com a câmera parada, em 1170 × 540, usando Mesa llvmpipe. O valor publicado é a mediana de 12 quadros após 10 de aquecimento. A memória estática é a informada pelo motor ao final do trecho. O ensaio não mede FPS, memória total do processo nem desempenho no Android.

## Interpretação

A MM49 adicionou 78 nós, 11 recursos, cerca de 0,63 MB de memória estática e 15, 15 e 7 chamadas de desenho nas três vistas, respectivamente. O tempo mediano de atualização mudou +0,3% no terreiro, −4,8% no pomar e −11,2% na feira. A variação entre rodadas foi expressiva. Por exemplo, na feira da MM48 as medianas individuais variaram de 0,909 a 1,721 ms. Os tempos menores de algumas amostras não demonstram uma aceleração sustentada.

## Reprodução

Para conferir o material publicado e recalcular o relatório a partir dos registros, execute nesta pasta

```sh
sha256sum -c SHA256SUMS
python3 -B relatorio.py
```

Para repetir a medição, use uma cópia separada da pasta de evidências. Prepare as pastas do projeto Godot de cada revisão em `mm48` e `mm49` ao lado do script, com recursos importados. Ajuste `GODOT` e `DISPLAY` para o ambiente local. A execução original usou

```sh
export GODOT=/tmp/mm28/godot DISPLAY=:93
bash relatorio.sh mm48_r1 mm49_r1 mm49_r2 mm48_r2 mm48_r3 mm49_r3 mm49_r4 mm48_r4 mm49_rgl mm48_rgl
python3 -B relatorio.py
```

Para confrontar as cópias com `origem.txt`, a verificação abaixo usa os arquivos do jogo e exclui o cache de importação, o manifesto e os recibos de geração.

```python
from pathlib import Path
from hashlib import sha1, sha256

for raiz in (Path("mm48"), Path("mm49")):
    itens = []
    for p in raiz.rglob("*"):
        if not p.is_file() or p.suffix not in {".gd", ".json", ".gdshader", ".tscn", ".tres", ".godot", ".png", ".ogg"}:
            continue
        if ".godot" in p.parts or "_respostas" in p.parts or "MANIFEST" in p.name:
            continue
        dados = p.read_bytes()
        objeto = sha1(("blob %s\0" % len(dados)).encode() + dados).hexdigest()
        itens.append((p.relative_to(raiz).as_posix(), objeto))
    lista = "".join(f"{nome} {objeto}\n" for nome, objeto in sorted(itens))
    print(raiz, len(itens), sha256(lista.encode()).hexdigest())
```
