# PF38: gates restantes após progress_tests

A execução local cobriu o trecho de `pesca_tests` até o smoke de campanha da etapa `Importar projeto e smoke test headless`. Foram usados Godot 4.6.3, Bash com `-e -o pipefail`, comandos, marcadores, rejeições e timeouts literais do workflow, com cópia do projeto e diretórios XDG isolados.

## Resultado

Dos 48 grupos previstos, 44 foram executados: 42 passaram segundo seus gates, e duas saídas não zero foram preservadas. Outros quatro grupos ficaram bloqueados antes de executar. Os 42 passes correspondem a 35 grupos Godot, cinco Python e dois Node.

Cinco gates de imagem permanecem sem validação local. `escala_tests` retornou 1 com 43 asserções após falhar ao abrir 129 PNGs fonte ausentes. `qa_piso_ruido --check`, `qa_corpo_consistencia --check`, `escala_ativos_tests` e `interiores_povoado_tests` foram bloqueados por essa dependência, sem contar loops vazios ou ramos omitidos como aprovação. Os imports locais não substituem PNGs lidos diretamente pelo teste.

O smoke retornou 52 após 103,853 segundos, com `PF30: vaus do atlas não carregados`. O arquivo `design/vau_m18.json` estava ausente. O APK PF37 validado contém esse recurso, mas seu atlas `12b9b7f295c10da9` difere do atlas local `8d7f282f7241e1da`. A comparação foi feita antes da escrita: nenhum recurso foi extraído, nenhum atlas foi misturado e o smoke não foi repetido.

## Ressalvas dos gates aprovados

`oclusao_tests` retornou 0 e imprimiu `M18_OCLUSAO_TESTS_OK`, mas também relatou seis RIDs CanvasItem, instâncias ObjectDB e duas alocações DummyTexture retidas ao sair. Seu guard atual rejeita apenas `SCRIPT ERROR` e `Parse Error`. O resultado está registrado como aprovação por esse gate com ressalva, sem alegação de saída limpa ou de causa estabelecida.

A auditoria de escala aprovou `--strict` com avisos de redução de canvas em `alface_1` (0,29x), `feijao_1` (0,27x) e `cenoura_1` (0,26x). Não houve regeneração de arte ou mudança de limiar.

## Fonte e rastreabilidade

A referência efetivamente executada é `a6fc4406f2856d78cb9eb97ffdff1819c673788c`, em cópia isolada. A comparação Git confirma produção idêntica a `23f6ac57ce21e0bf226f593da559d982e5050186`; o novo `progress_tests.gd` de 23f6 não foi executado aqui. O trecho restante de comandos é idêntico nos dois workflows. Nenhuma fonte, teste, workflow, recurso ou limiar de produção foi alterado por esta validação.

`summary.json` reúne os resultados, durações, marcadores, limites e logs de cada grupo. `source-provenance.json` registra a comparação entre fontes. `execution.json.gz` preserva a primeira execução interrompida em escala; `continuation.json.gz` registra a continuação autorizada e o bloqueio do smoke. `fixture-block.json` lista os PNGs ausentes. `smoke-with-vau/preflight.json` registra o APK, o recurso candidato e a incompatibilidade que impediu sua reutilização.

Os scripts `.sh` preservam os comandos e gates; os três scripts Python são a orquestração local. Os manifestos de arquivos de fonte e de recursos importados estão comprimidos. Logs acima de 32 KiB também usam gzip determinístico. `manifest.json` mapeia cada caminho original para o caminho armazenado, com tamanho e SHA256 de ambos; os hashes foram conferidos por descompressão.

Os caminhos absolutos dentro dos registros são a proveniência histórica do ambiente de execução. Para consultar os arquivos arquivados, use os caminhos relativos e o mapeamento do manifesto. A cópia integral do projeto e os diretórios XDG não fazem parte deste arquivo de evidências.

A matriz nativa completa, com recursos regenerados, continua obrigatória. Esta evidência local não representa sucesso do CI que falhou em progress_tests nem validação dos seis grupos ainda bloqueados.
