# PF39 | Laço normal completo em 60×

Execução local com Godot 4.6.3, `--headless --audio-driver Dummy --fixed-fps 60`, campanha nova e diretório XDG isolado. Produção correspondente a `5eb1aa10b9c754f100b9fd070be6a03b3e9f4467`. Os sete arquivos de produção registrados em `execution.json` têm hashes idênticos antes/depois da execução e também ao commit `5eb1aa1`; a fixture não alterou código de produção.

## Escopo observado

A cena real abriu o título, iniciou Novo Jogo, confirmou o criador e concluiu a chegada pelos callbacks existentes. Apenas na preparação, a cutscene foi acelerada em 40×, o horário foi dirigido para 18:59 e o acumulador dos moradores alinhado ao mesmo minuto. Depois a cutscene voltou a 1× e a velocidade do mundo foi definida como 60×. O restante do dia anterior ao horário dirigido não foi simulado.

Durante os 120 quadros observados, o `_process` normal avançou o relógio. A fixture apenas aguardou quadros e coletou dados, sem `sim.advance` manual, destinos impostos ou animais desativados. O herói ficou sem entrada e na mesma posição. Todos os 11 animais iniciais permaneceram com física habilitada, sem pausa e sem modo roteirizado: 6 coelhos, 2 esquilos, 2 cardeais e 1 raposa. Havia 3 moradores, nenhuma ave comprada e nenhum visitante. O recorte inclui a transição de atividade ao anoitecer; quatro animais estavam dormindo na amostra final, com processamento ainda ativo.

| Medida | Resultado |
|---|---:|
| Quadros observados / avanços da física | 120 / 120 |
| Horário inicial → final | 18:59 → 20:59, dia 100 |
| Minutos avançados pelo relógio normal | 120 |
| Minutos integrados por cada animal | 119,999999999994 |
| Maior número de subpassos por animal/quadro | 60 |
| Intervalo de host médio / p50 | 19,5653 / 17,232 ms |
| Intervalo de host p95 / máximo | 26,89 / 32,663 ms |
| Tempo total do trecho observado | 2347,881 ms |
| Maior resíduo C/N final absoluto | 8,9303 × 10⁻¹² |
| Estado válido antes/depois | Sim |
| Quadros de animação ausentes adicionais | 0 |
| Falhas / código de saída | 0 / 0 |

`--fixed-fps 60` fixa o delta da simulação; não demonstra 60 FPS alcançados. Os intervalos medidos incluem o laço headless, coleta da fixture e variação do host. Não isolam CPU por subsistema nem medem renderização, GPU, bateria ou desempenho no S23. `rendered=false` e `physical_device_tested=false`. Não há limiar de desempenho inventado, equivalência ecológica bit a bit, aprovação artística ou resultado de CI nesta prova.

## Arquivos e reprodução

- `probe.gd`: cópia exata da fixture executada; `report.json`: dados e amostras; `run.log`: stdout/stderr com `PF39_RUNTIME_PROBE_OK`.
- `execution.json`: comando, diretório, XDG isolado, saída, timeout e hashes das fontes. Os caminhos absolutos preservam a execução real. No repositório, esta fixture está em `qa/m18/pf39/runtime-probe/probe.gd`; o projeto é `godot/`. Para repetir em outro checkout, use Godot 4.6.3, os mesmos argumentos e uma cópia temporária da fixture com apenas a constante `OUTPUT` adaptada para um diretório existente.
- `manifest.json`: SHA-256 de todos os arquivos deste pacote, exceto o próprio manifesto, e confirmação de correspondência das fontes ao commit.
- `fixture-error.gd`, `fixture-error.log` e `fixture-error.json`: tentativa inicial interrompida com saída 130. A fixture acessava `visitors`, mas a propriedade real é `visit_nodes`; esse erro de instrumentação não gerou medição válida nem exigiu mudança em produção. A tentativa corrigida é a apresentada acima.

O pacote contém somente evidências; caches, saves e diretórios XDG não foram incluídos.
