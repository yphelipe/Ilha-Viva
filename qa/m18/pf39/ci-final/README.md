# PF39: fechamento do CI nativo

O [run nativo 47613971682](https://github.com/yphelipe/Ilha-Viva/actions/runs/47613971682), job `145969765010`, terminou com **success** para a fonte imutável `5eb1aa10b9c754f100b9fd070be6a03b3e9f4467`. A API registrou início em `2026-12-06T05:37:27Z` e última atualização em `2026-12-06T06:00:46Z`, respectivamente 02h37min27s e 03h00min46s de Brasília, em 06/12/2026. As etapas de importação, testes, capturas, vídeos, pacote editável, exportação Android e publicação concluíram com sucesso; a etapa reservada ao diagnóstico de falhas foi corretamente ignorada.

Este fechamento verifica o pacote produzido com **Godot 4.6.3 oficial em Linux**, com Xvfb nas capturas. Ele não constitui instalação, desempenho ou validação física em S23, nem aprovação artística humana. Nenhum código de produção, teste ou workflow foi alterado durante esta auditoria. Não houve gasto PixelLab.

## Binários publicados e identidade da fonte

[Release godot-m05-5eb1aa10](https://github.com/yphelipe/Ilha-Viva/releases/tag/godot-m05-5eb1aa10), ID `470942648`, apontando para a mesma fonte do run.

| Arquivo interno publicado | Bytes | SHA-256 |
|---|---:|---|
| `Ilha_Viva_M05.apk` | 76.086.494 | `cea1db8dfe788d89296f51717044e30b6a9c4faa65606d7cb9e8c5b5bd7fbbd5` |
| `Ilha_Viva_Godot_M05.zip` | 24.175.774 | `1b54e768074f7bfd0ab7fc63a056a84d02ca851925360cfb9fb6247a5f65642f` |
| `Ilha_Viva_M05_demo.mp4` | 6.110.427 | `ae2bd46752661b4ec0fa71e2ccbc6b8901a323a05ad26a82aae5d58f5597ccd1` |

Os tamanhos e hashes dos bytes baixados coincidem com a API da release. Os dois ZIPs externos de Actions também coincidem com seus próprios metadados: projeto ID `15973670914`, 57.122.020 bytes; APK ID `15973312062`, 70.170.239 bytes. Os CRCs dos dois arquivos externos, do ZIP editável interno e do APK foram conferidos sem erro. [Metadados remotos](github_metadata.json) e [verificação dos arquivos](archive_verification.json).

Foram comparados **438 arquivos rastreados** de fonte/configuração/cena/dados do ZIP editável com os blobs Git de `5eb1aa10`, sem ausência ou divergência. As extensões cobertas são `.gd`, `.gdshader`, `.tscn`, `.tres`, `.json`, `.godot` e `.cfg` sob `godot/`. A comparação usa a fonte imutável do CI; commits posteriores que arquivam apenas QA/documentação não mudam sua referência. Arte e dados gerados não rastreados não fazem parte dessa comparação textual. [Resumo](source-verification.json) e [lista integral, JSON gzip](source-files.json.gz).

## Resultados temporais e integridade da cena

| Ensaio arquivado | Asserções | Falhas |
|---|---:|---:|
| Animais: relógio, distância, fase, pausa, troca de ritmo e colisão | 47 | 0 |
| Moradores e visitantes | 43 | 0 |
| Cena temporal real, 640×360 | 33 | 0 |
| Cena temporal real, 780×360 | 33 | 0 |

Marcadores `PF39_WORLD_TIME_OK`, `PF39_NPC_TIME_OK` e `PF39_WORLD_TIME_SCENE_OK` presentes nos respectivos logs. Cada largura registra três casos, três imagens, renderização verdadeira e `failures: []`. O workflow concluído exige saída válida, marcador e ausência dos padrões de erro/vazamento para estes gates. [Resultados dos testes](pf39-test-results.json) e [cenas](scene-results.json).

Nas duas larguras, a mesma galinha percorre **44,0510342121124 px** e consome **0,00197666666667962 kg C** em dezesseis minutos de jogo, em 1×, 10× e 60×. Todos os casos terminam no mesmo ponto e estado de comer, com zero quadros ausentes e sem tempo corporal pendente. A reserva C difere aproximadamente `2,74e-8 kg`, dentro da tolerância `1e-7 kg`; isso não é igualdade binária de toda a fisiologia.

Os quadros físicos por caso são 960, 96 e 16, com máximo de 1, 10 e 60 subpassos respectivamente. A fixture usa clones do mesmo save, herói/câmera dirigidos e outras espécies pausadas. A posição e o alvo da ave não são forçados; não há concessão artificial de recursos. Os tempos de parede registrados incluem o ambiente gráfico do CI e não medem FPS do Android ou custo de um mundo completo.

## Capturas e observações visuais

O [catálogo](captures.json) confere **56 PNG**, incluindo as seis capturas temporais em 640×360 e 780×360. Todas foram decodificadas, com dimensões e hashes registrados. Nesta auditoria foram abertos dois quadros nativos prioritários, preservados aqui sem alteração: [640×360 em 1×](capturas/pf39-640x360/pf39_tempo_1x.png) e [780×360 em 60×](capturas/pf39-780x360/pf39_tempo_60x.png). Os dois JSONs originais também estão preservados. O catálogo integral não equivale a inspeção artística de todos os 56 quadros.

As limitações **PF39.V1/V2**, já registradas no diagnóstico, continuam visíveis: o botão apresenta `1×` no quadro de 60×, porque a fixture muda `speed_index` sem atualizar seu texto; o relógio apresenta `06:15` no quadro 1× e `06:16` no quadro 60×, ao truncar o minuto `375,999999999985`. Os JSONs e contagens de quadros/subpassos confirmam o ritmo e a duração exercitados. Esses problemas de apresentação não foram ocultados por edição de imagem ou mudança do critério. Não foi confirmada perda de glifos nos quadros inspecionados. [Registro visual](visual-inspection.json).

## Manifesto Android

O `AndroidManifest.xml` extraído do APK PF39 é **idêntico byte a byte aos manifestos PF36 e PF38**: 7.728 bytes, SHA-256 `7d945be8eb8161246231d0c62e7e038cb9a2680f0e066e91c3ed72ea38f0f64c`. A orientação preservada é `userLandscape`, valor 11. O APK contém apenas ABI `arm64-v8a`, vinte JSONs de dados válidos e os oito bytecodes principais conferidos, incluindo `sim/world_time.gdc`.

A comparação usa o manifesto PF36 previamente interpretado e reconfere os bytes do atributo no deslocamento registrado. Não foi executado outro parser AXML nem `apksigner` local nesta auditoria. A etapa CI que executa `aapt2` e `apksigner` está confirmada como bem-sucedida. A presença e o hash dos `.gdc` não são apresentados como igualdade com fontes textuais `.gd`. Compatibilidade de atualização da assinatura de depuração em aparelho não foi testada. [Verificação detalhada](apk_manifest_verification.json).

## Logs, escopo e pendências

Os **37 logs distribuídos**, sendo 31 na raiz do artifact e seis de vídeo, foram conferidos recursivamente e preservados em [logs/](logs/). Arquivos maiores usam gzip sem perda. O hash dos bytes descompactados foi reconferido contra o original. A busca de erros de script, parse, recursos e vazamentos encontrou zero ocorrências nos padrões registrados; os quinze avisos são todos de VSync não suportado pelo driver gráfico. [Detalhes](logs.json).

O log integral do job GitHub não foi baixado. A conclusão sobre os 37 arquivos distribuídos não abrange logs omitidos do artifact, como `oclusao_t.log`. O teste de marcha mantém sua exceção histórica explícita para `pixellab/cardinal/walk`, com deslizamento 2,58 px contra tolerância 0,87 px; seu sucesso não é aprovação visual definitiva dessa marcha.

Continuam abertas a paridade coletiva em fronteiras de dia/atividade, predação observada versus LOD, custo do jogo completo em 60× e em S23, percurso completo de moradores, oclusão relatada e revisão artística humana. A cena dirigida comprova o contrato temporal no cenário coberto, sem alegar equivalência integral de toda interação do mundo. O [manifesto de fechamento](manifesto.json) reúne os valores principais e o [inventário de evidências](evidence-files.json) registra hashes do conjunto. Os binários APK/ZIP completos não são duplicados nesta pasta.
