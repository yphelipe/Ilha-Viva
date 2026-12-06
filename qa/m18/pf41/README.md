# PF41 | Rotas dos moradores e copas sobrepostas

**Verificação local concluída nas frentes abaixo; CI e APK PF41 pendentes.**
Fonte publicada `cac4bfb8`, sobre a base `7f68745f`, branch `claude/chatgpt-m18-continuidade`, Godot 4.6.3.
O [snapshot PF41](../../../Ilha_Viva_Obsidian/docs/checkpoints/CP-2026-12-06-PF41.md)
concentra a continuidade. O último APK tecnicamente conferido é o
[PF40, fonte c8a4e2fa](https://github.com/yphelipe/Ilha-Viva/releases/tag/godot-m05-c8a4e2fa).
Ele não contém as alterações PF41.

| Frente | Evidência e estado |
|---|---|
| Moradores e circulação | [residents/README.md](residents/README.md): modelo 55/0; negativo 55/14, saída 1; cena headless 119/0, 59 arestas utilizadas e 6.041 varreduras sem colisão. |
| Regressões anteriores | [regression/summary.json](regression/summary.json): oito suites com saída 0, marcador e logs limpos, incluindo serviços e reimplantação. Falha inicial de tipagem preservada. |
| Copas sobrepostas | [canopies/README.md](canopies/README.md): composição 33/0, cena headless 32/0, negativo 32/3 com saída 23; regressão M18 sem falhas e sem vazamentos. |
| Recuperação de pisos | [canopies/ground-cache/verification.json](canopies/ground-cache/verification.json): quatro imagens originais com RGBA idêntico, inclusive em projeto com somente .import e .ctex; repetição sem alterações; negativo preserva arquivos e retorna 23. |
| Capturas PF41 | Preparadas em 640×360 e 780×360; inspeção pendente. Por largura: seis PNGs de moradores e 18 de copas, baseline e correção na mesma câmera. |
| CI, projeto e APK | Em execução para a fonte PF41 `cac4bfb8`. Não atribuir resultados PF40 à nova fonte. |

## O que o código muda

O gerador da circulação respeita as pegadas canônicas das construções e
rejeita suavização que atravesse paredes. A apresentação dos moradores recebe
os segmentos percorridos pelo modelo, incluindo portas e estações internas,
com retomada de conversa e save exercitada pelo fluxo real. A migração do grafo é seletiva
e mantém os contratos de economia, memória, relações e serviços pagos.

As copas passam a compartilhar a opacidade quando se sobrepõem sobre o
protagonista. Uma copa isolada e fatias adjacentes conservam o alfa anterior;
profundidade, colisores, escala e artes permanecem preservados. O limite de
transmissão vale após convergência do fade; as transições também são testadas.

## Leitura correta das provas

Os JSONs headless declaram `rendered=false` e não contêm capturas inventadas.
Os valores de transparência vêm de texturas importadas reais, e a física é
consultada no mundo carregado. A conferência gráfica exige viewport real,
arquivos decodificáveis, dimensões corretas, logs limpos e inspeção dos PNGs.
Nenhuma contagem de asserções representa uma nota de qualidade ou bugs somados.
A cena dos moradores dirige relógio, herói e câmera e pausa a fauna;
posições/rotas dos moradores permanecem autônomas. As 59 arestas verificadas
não representam a aprovação de todo o grafo global. A sonda global registra
15 contatos com sólidos fora desse conjunto e dois com o herói; os 15 contatos
permanecem como pendência cumulativa em `residents/final-graph-physics.json`.
A sonda CharacterBody2D de raio 2,5 px percorre a posição visual dos NPCs;
essa prova não transforma os NPCs em corpos físicos nem cobre colisão dinâmica total.

Permanecem abertos: PF40.A1, assinatura e atualização preservando saves;
PF39.L1/L2, paridade coletiva e desempenho ampliado; marcha do cardeal;
aprovação artística e IV-21; teste físico S23. Zero chamadas pagas e zero
gasto PixelLab. Campo 20, histórico, saves e a branch original do Claude
continuam preservados.
