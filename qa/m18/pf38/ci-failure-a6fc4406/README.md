# PF38: falha do CI nativo da fonte a6fc4406

O run [47608720099](https://github.com/yphelipe/Ilha-Viva/actions/runs/47608720099), job `145953218932`, terminou com **failure** para a fonte `a6fc4406f2856d78cb9eb97ffdff1819c673788c`. O passo 6, **Importar projeto e smoke test headless**, encerrou em 6 de dezembro de 2026 às 04:45:17 UTC.

A falha registrada é a asserção de `progress_tests.gd:188`: **“alimentar melhora a fração alimentada (0.16 -> 0.12)”**. O resumo `M06_PROGRESS` informa uma falha e `welfare=[0.5,0.47]`. Veja o [trecho exato](progress-failure-excerpt.log) e o [manifesto](manifesto.json). Este arquivamento não determina se a causa está na premissa da fixture ou na produção.

Antes da interrupção, houve 15 marcadores `_OK` de saída real do processo. Comandos ecoados e linhas de `grep` foram excluídos da contagem. `M04_TESTS` terminou com zero falhas, `ms=261951` e `M04_TESTS_OK` às 04:43:51 UTC. A campanha e os gates específicos de HUD, rota e manejo também emitiram seus marcadores. `M06_PROGRESS` é o 16º teste com resumo, mas não emitiu `_OK`.

## Evidência preservada

O [ZIP original de falha](native-a6fc4406-failure.zip), artefato `15970104457`, contém 11 logs. Tamanho de **67.510 bytes**, SHA-256 `0133f6d3001bf18ce685eabc8f189ac41776c795aa56044058d7a4e093f70799`, CRC e caminhos de extração foram verificados.

O ZIP não incluiu `progress.log`. Por isso, o [log integral do job](job.log.gz) foi obtido com `GitHub.fetch_workflow_job_logs`, preservado por inteiro em UTF-8 e comprimido sem perda. O original tem 2.939.058 bytes e SHA-256 `d360351da3434e59992a98fc67f503f291cd7c5bc71bc4ed31fe819c08ef425a`. O manifesto registra também hashes/tamanhos dos comprimidos e comprovação de descompressão idêntica.

Os [metadados do GitHub](github_metadata.json) registram run, job, passos e artefato. Os logs individuais extraídos permanecem em `logs/`; somente o grande log de importação foi comprimido.

## Limites

Este run não chegou aos gates headless seguintes, às capturas nativas, ao vídeo, ao pacote editável ou ao export Android. Não há projeto nem APK aprovado desta execução. O diagnóstico renderizado separado não substitui esses gates. Nenhum teste local, rerun, mudança de workflow ou alteração de produção foi executado nesta frente.
