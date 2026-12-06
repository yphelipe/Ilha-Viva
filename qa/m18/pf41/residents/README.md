# PF41: percurso dos moradores

## Resultado comprovado

O percurso dirigido passou no **Godot 4.6.3 oficial, revisão `7d41c59c4`**, com trabalho no interior, saída pela porta, curva de Clara, conversa, carga de jogo e chegada ao destino. A cena percorreu **1.611 minutos de simulação**, registrou **7 travessias de porta** e verificou **6.041 movimentos com uma sonda física de raio 2,5 px, sem colisão com os sólidos da cena**. O gate do grafo cobriu **59 arestas únicas** entre as três casas e os dez destinos declarados pelo teste.

Clara percorreu **2.178,456 px** e terminou a rota carregada em `casa_porta`, posição **(773, 380)**, no dia 101 às **09:15**. Nesse ponto, a posição apresentada coincidiu com a do modelo e ambas as filas de percurso estavam vazias. Helena percorreu 248,643 px e Tobias, 187,406 px.

Esta execução foi **headless**. Os relatórios locais têm `rendered=false` e não representam aprovação das imagens, da animação ou do Galaxy S23. O nó de apresentação dos moradores continua sendo `Node2D`: a sonda `CharacterBody2D` verifica os segmentos realizados pelos pés contra os colisores reais. Ela não transforma o NPC em um corpo físico nem simula bloqueio por outros personagens.

## Defeitos reproduzidos e correções

1. **Ruas atravessavam as construções.** A busca em grade era simplificada e suavizada sem revalidar os segmentos resultantes. Isso levava a rua da Clara e a circulação principal para dentro do consultório; outra rua cortava o mercado. O gerador agora utiliza a pegada canônica dos interiores, impede células sólidas na busca e só aceita a simplificação quando todos os segmentos preservam a margem. Se a suavização falhar, conserva a polilinha válida. A posição, a escala e as dimensões das construções foram preservadas.

2. **A apresentação cortava curvas e acelerava para alcançar o modelo.** O `lerp` direto ao destino foi substituído pelo consumo da polilinha efetivamente percorrida em cada tick, com orçamento de 26 px por minuto do mundo. Os pontos intermediários são mantidos. Saltos explícitos de tempo e carga reconciliam a apresentação uma vez, sem enfileirar horas de caminhada.

3. **A diagonal da porta até a cama raspava o batente.** A primeira cena dirigida detectou 14 contatos de Clara e Helena. Entrada e saída agora passam pelo ponto interno `wake` da porta, já definido no interior canônico, antes de virar para a estação. Os logs dessa falha foram mantidos em `scene-initial.log` e `scene-initial/`.

4. **Repouso oculto podia produzir uma fila fictícia a cada tick.** A posição de apresentação agora permanece na estação de casa enquanto o morador está recolhido. O estado `abrigar` também usa essa estação. A regressão percorre vários ticks noturnos nas salas reais dos três moradores, acordar, chegar em casa e sair na manhã seguinte.

5. **Conversa precisava pausar o interlocutor de forma coerente.** O contexto de runtime pausa somente esse morador no modelo e na apresentação, incluindo conversas independentes com vizinhos. O mundo continua. A cena abre o diálogo real e testa encerramento por Escape e avanço normal por E. O teste de movimento confirma que a fila retoma de onde estava e consome apenas tempo novo.

6. **Posições legadas podiam permanecer dentro dos obstáculos corrigidos.** `GRAPH_V=5` recalcula rotas antigas e recupera posições de rota dentro das construções, além da pegada do poço e do banco que a diagonal antiga atravessava. Posições externas válidas, posições internas legítimas de serviço, necessidades, memória e relações são preservadas. A regressão exige igualdade exata do serviço pago, incluindo custo e progresso. O novo ponto do poço liga-se à rua do Tobias por um segmento validado, pois a ligação direta à praça cortava a quina do mercado.

## Evidências e limites de cada teste

| Evidência | Resultado | O que sustenta |
| --- | --- | --- |
| `baseline-graph-physics.json` e `.log` | 35 contatos em 308 arestas: 33 corpos estáticos e 2 contatos com o herói | Diagnóstico inicial na cena real, base `58c9226f`; não são 35 defeitos estáticos |
| `after-atlas-graph-physics.json` e `.log` | Etapa intermediária preservada | Identificação do poço e do banco ainda obstruindo ligações após a primeira correção do atlas |
| `model-positive.json` e `.log` | 55 verificações, nenhuma falha | Curva, velocidade, multiplicadores 1×/10×/60×, pausa, noite em salas reais, carga, callback e migração |
| `model-negative.json` e `.log` | Saída 1, 14 falhas esperadas | Reintrodução do movimento por `lerp` no fixture: corte de curva de 22,958 px e pico de 407,294 px/min |
| `scene-initial/` e `scene-initial.log` | 109 verificações, falha física com 14 contatos | Reprodução da passagem diagonal pelo batente, antes do uso do `wake` |
| `scene/pf41_resident_routes_scene.json` e `scene.log` | 119 verificações, nenhuma falha; 59 arestas e 6.041 varreduras | Percurso dirigido com sólidos reais, conversa, botões reais de salvar/carregar e chegada de Clara |
| `final-graph-physics.json` e `.log` | 319 arestas, 17 contatos: 15 estáticos e 2 com o herói | Diagnóstico global restante, com classe do colisor e hash do grafo |

No teste positivo do movimento, o afastamento máximo da polilinha foi 0,0000019 px e o pico medido foi 26,000061 px/min. Na cena, a medição máxima foi 26,007262 px/min, dentro do limite de 26,05 px/min que acomoda a precisão de `Vector2` nas coordenadas do mundo. A detecção física usa os sólidos originais, sem ampliar essa tolerância nem desativar paredes.

As **15 arestas estáticas restantes não estão aprovadas**. Incluem `r6/oeste`, `r2b/galinheiro`, trechos de `estrada_sul`, `trilha_vau` e `trilha_ribeirao`; a lista completa está no JSON final. Estão fora do corpus de rotas exercitado aqui. Isso não prova que sejam inacessíveis a futuras rotinas, serviços ou mudanças de destino. O teste não percorre todos os pares de origem e destino, todas as estações ou todos os estados de clima. A aprovação do grafo global e esses percursos adicionais permanecem pendentes.

## Reprodução

Execute a partir da raiz do repositório. O binário local usado foi `/workspace/scratch/ab16ca583daf/runtime/Godot_v4.6.3-stable_linux.x86_64`; o executável de sistema desta sessão era outra versão e não foi usado para os resultados finais.

```bash
GODOT_PF41=/workspace/scratch/ab16ca583daf/runtime/Godot_v4.6.3-stable_linux.x86_64

"$GODOT_PF41" --headless --path godot \
  --script res://scripts/tests/resident_route_tests.gd -- \
  --report=../qa/m18/pf41/residents/model-positive.json

"$GODOT_PF41" --headless --path godot \
  --script res://scripts/tests/resident_route_tests.gd -- \
  --negative-lerp --report=../qa/m18/pf41/residents/model-negative.json
```

O segundo comando deve sair com código 1 e relatar as falhas do movimento injetado. Uma falha de sintaxe, importação ou inicialização não conta como negativo válido.

```bash
XDG_DATA_HOME=/tmp/pf41-residents-scene463 "$GODOT_PF41" \
  --headless --path godot -- --campaign --resident-routes --qa-no-images \
  --capture-dir="$PWD/qa/m18/pf41/residents/scene"

"$GODOT_PF41" --headless --path godot \
  --script "$PWD/qa/m18/pf41/residents/graph_physics_probe.gd" -- \
  --report="$PWD/qa/m18/pf41/residents/final-graph-physics.json"
```

A sonda global é um diagnóstico: escreve os contatos e sai normalmente, sem afirmar que todas as arestas passaram. Seu corpo, máscara e preparação da cena reproduzem o método da sondagem inicial. Para repetir o baseline, é necessário usar o código e os dados anteriores à PF41 em um checkout separado.

## Capturas e geração canônica

Antes de importar e capturar em CI, executar `python tools/atlas_m17.py --audit` e `python tools/regioes_m17.py`. O segundo recompõe os pisos regionais e o grafo a partir do mesmo atlas. As imagens não devem combinar o grafo corrigido com o desenho antigo das ruas. Na sessão local, o atlas foi gerado e grafo/planta foram recompostos; a captura renderizada e a recomposição completa dos pisos são responsabilidade dos jobs gráficos integrados pelo root.

Executar a cena sem `--qa-no-images`, nas larguras 640 e 780 com altura 360, produz seis PNGs declarados no JSON: trabalho no interior, saída pela porta, curva de Clara, rota carregada, rota retomada e chegada ao destino. As posições e rotas dos moradores não são impostas. O herói e a câmera são posicionados para a captura; a fauna fica pausada e o relógio é dirigido pelo teste.

Sem gasto de PixelLab, sem mudança de escala e sem arte nova. A inspeção das imagens renderizadas, a aprovação humana da animação e o teste físico no S23 continuam necessários.
