# PF40: contrato do QA de oclusão arquitetônica

## Resultado local

Godot `4.6.3.stable.official.7d41c59c4`, execução headless do fluxo real de
`qa_oclusao.run()` com aquisição de imagens sintéticas explícita. A rodada final
passou **16 cenários e 124 verificações**, exit `0`, marcador
`PF40_OCCLUSION_GATE_OK`. Os logs completos e relatórios por caso estão em
`final/`. Comandos executados, hashes e limites estão em `execution.json`.

Isso prova o contrato do QA, incluindo medição, decisão, escrita e restauração.
A cena completa renderizada e a composição de várias copas não foram testadas
nesta execução. A captura gráfica do CI continua necessária.

## Falha reproduzida antes da correção

O fixture histórico `baseline/empty_scan.gd` foi executado contra a fonte do
commit `e02a72f8ca214b8e29f44cdf82debae0d1521849`, antes da alteração do QA.
Com a lista de construções vazia, a função retornou `true`, escreveu um relatório
com **zero pontos** e imprimiu `M18_OCLUSAO_TOTAL defeitos=0`.

Também deixou o minuto em `660.0`, apesar de começar em `223.5`; ativou a física
do herói inicialmente desativada; e deixou um animal pausado, apesar de começar
despausado. O fixture terminou com exit `1` e duas asserções falhas:
aceitação indevida e estado diferente. Nenhuma imagem foi adquirida nessa
reprodução. Os três arquivos de resultado em `baseline/` preservam essa execução sem edição.

O fixture é histórico e referencia a fonte por `res://`. Para reproduzir o
resultado anterior é necessário usar o commit anterior à correção, não a fonte
atual. O caminho de saída nele é o caminho efetivamente usado na execução.

### Precisão sobre o CI existente

Antes deste trabalho, o workflow nativo **já exigia** a linha
`M18_OCLUSAO_TOTAL defeitos=0`. Portanto, um total de defeitos maior que zero já
reprovava esse gate externo. O problema não era a ausência desse filtro.

A função tinha retorno incondicional `true`, que não propagava a reprovação ao
chamador de capturas, e aceitava uma seleção sem pontos como sucesso. Este
último caso também emitia a linha de zero defeitos esperada pelo CI. A alteração
preserva o gate externo, corrige o retorno e impede sucesso sem evidência válida
ou sem persistência da evidência.

## Correção

- Retorno `false` quando há defeitos medidos.
- Seleção vazia, sala inexistente, polígono inválido, pontos todos bloqueados,
  imagens ausentes/incompatíveis e máscara vazia do herói invalidam a execução.
- Falhas de criação do diretório, escrita de JSON ou escrita de recortes PNG
  invalidam a execução.
- A seleção da construção, grade de amostragem, exclusão por colisão, diferença
  mínima de pixel `0.06` e limiar de visibilidade `0.5` foram preservados.
- O relatório declara `architectural_facades_only`, a ocultação dos demais
  atores e a origem das imagens. Imagens injetadas são sempre `rendered=false`.
  O modo de viewport também fica `rendered=false` se não produzir ponto válido.
- O retorno restaura minuto, posição/visibilidade/Z/física do herói, zoom,
  pausas individuais da fauna e visibilidade/cores/metadados de fade dos
  CanvasItems registrados. Quando presentes, também restaura `active_room`,
  `door_events` e `_door_sfx_t` após os efeitos de atualização da sala.

A restauração cobre esses campos de preparação do QA. Não é um rollback de toda
a simulação, da posição de qualquer outro ator ou do histórico de animações e
tweens. O chamador de produção executa esse QA no modo de captura e encerra o
processo depois do resultado.

## Matriz de regressão

| Cenário | Expectativa verificada |
| --- | --- |
| Herói visível | Aceita 23 pontos válidos sem defeito |
| Visibilidade exatamente `0.5` | Aceita, preservando o limiar anterior |
| Herói inicialmente oculto | Prepara a medição e restaura a ocultação original |
| Herói inicialmente dentro da sala | Exercita saída e retorno; restaura sala e efeitos de portas |
| Oclusão conhecida | Detecta 23 defeitos e retorna `false` |
| Máscara vazia | Rejeita falta de evidência do herói |
| Referência ausente | Rejeita imagem inexistente |
| Dimensões incompatíveis | Rejeita comparação inválida |
| Construções vazias | Rejeita zero pontos |
| Identificador desconhecido | Rejeita seleção vazia |
| Sala ausente | Rejeita configuração incompleta |
| Polígono inválido | Rejeita geometria insuficiente |
| Todos os pontos bloqueados | Usa corpo físico real e rejeita falta de pontos acessíveis |
| Falha de escrita do JSON | Retorna `false` sem marcador de sucesso |
| Falha de escrita do PNG | Registra o erro e retorna `false` |
| Saída aponta para um arquivo | Rejeita o destino antes de preparar a cena |

Cada cenário compara os campos de estado registrados antes e depois da chamada.
Os casos negativos usam o fluxo de `run()` e a mesma função de medição do QA,
com imagens conhecidas fornecidas por uma dependência explícita da fixture.
Não adicionam uma opção ao jogo nem substituem imagens do caminho de produção.

## Integração

Na raiz do repositório, com o executável oficial 4.6.3:

```bash
godot --headless --audio-driver Dummy --path godot \
  -s res://scripts/tests/occlusion_gate_tests.gd -- \
  --output-dir=/caminho/novo/pf40-occlusion-gate
```

O teste termina com exit `0` e `PF40_OCCLUSION_GATE_OK` quando todas as
expectativas passam. O caminho de saída deve ser exclusivo da execução. Os
logs dos casos negativos incluem totais não nulos e marcadores de invalidação
esperados, por isso o gate da captura gráfica não deve ser aplicado ao log da
matriz sintética. A captura real continua usando `--campaign --oclusao` e o
seu filtro existente de zero defeitos.

Nenhuma alteração de mapa, arte, gameplay de oclusão ou limiar foi feita neste
escopo. Nenhuma chamada paga foi realizada. A reclamação visual histórica do
personagem sob várias copas continua sem reprodução específica nesta evidência.
