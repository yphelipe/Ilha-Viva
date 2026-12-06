# PF38: fechamento nativo da fonte 23f6ac57

O [CI nativo 47610398565](https://github.com/yphelipe/Ilha-Viva/actions/runs/47610398565), job `145958509349`, terminou com **success em 06/12/2026 às 02h16min13s, America/Sao_Paulo**. A fonte é `23f6ac57ce21e0bf226f593da559d982e5050186`, árvore `ed1d4dd67cacbb42f1a81d9e0f31b204626db744`. A [release](https://github.com/yphelipe/Ilha-Viva/releases/tag/godot-m05-23f6ac57) aponta para esse commit. Os nomes legados M05 dos arquivos foram preservados.

## Pacotes conferidos

| Arquivo | Bytes | SHA-256 |
|---|---:|---|
| APK ARM64 `Ilha_Viva_M05.apk` | 76.057.144 | `2395141f421031c1b0d776facc53659b817afadd0394110c8652b82b9af1640b` |
| Projeto editável `Ilha_Viva_Godot_M05.zip` | 24.163.779 | `85fba7f228608a8c59f0d02531ceefb83152fedc7988caf39e91e0ad3d6efa9d` |
| ZIP Actions APK, artefato `15971383830` | 70.144.304 | `f57f351f2bd417773eb21ec749789c5aad93c9169a16b8560f521712f13f0f6e` |
| ZIP Actions projeto/capturas, artefato `15971153091` | 53.604.718 | `2766aa36b8463c0b357fe82960661924c0d0c02c7a915222ba490433db1ac688` |

Os quatro arquivos foram lidos localmente, comparados com tamanho/hash da API e passaram no CRC do ZIP. O [manifesto](manifesto.json) registra os resultados. Os binários não foram duplicados nesta pasta. A [comparação de fonte](source-verification.json) encontrou os **434 arquivos textuais versionados de Godot examinados** no pacote editável, todos idênticos aos blobs Git do commit final. Essa verificação não usa a árvore de trabalho mutável e não afirma validação artística dos recursos gerados.

## APK e orientação

O [registro Android](apk_manifest_verification.json) extrai o manifesto diretamente do APK PF38. Seus 7.728 bytes são idênticos ao manifesto PF36 previamente analisado e ao hash registrado na PF37. Também foram reconferidos os 20 bytes do atributo no offset 5432: `screenOrientation=11`, `userLandscape`. Não foi executado novo parser AXML, aapt ou apksigner local. A etapa de exportação do CI, que executa aapt2 e apksigner, passou; esse resultado é distinto da comparação binária local. O APK contém somente a ABI `arm64-v8a`; os 20 JSONs de `assets/data` foram lidos sem erro, e os scripts exportados centrais do manejo estão presentes.

## Resultados finais distribuídos

| Evidência | Resultado |
|---|---|
| Matriz M04 | `M04_TESTS_OK`, zero falhas, 183.164 ms, 11 cenários somando 49 anos |
| Fixture de bem-estar | `M06_PROGRESS_OK`, zero falhas, refeição pareada de 300 minutos, débito real de 0,030567804 kg C e 0,001940813 kg N |
| Manejo | 133 verificações, zero falhas |
| Rota física | 97 verificações, zero falhas |
| HUD | 314 verificações, zero falhas |
| Primeiro dia / modal / sono | 87/0, 90/0 e 5/0 |
| Manejo renderizado 640×360 | 37/0, seis PNGs, quatro fases e sete rotas LOD |
| Manejo renderizado 780×360 | 37/0, seis PNGs, quatro fases e sete rotas LOD |

Os [33 logs distribuídos](logs.json) foram arquivados integralmente, comprimidos com gzip quando maiores que 32 KiB, com hashes do original e do armazenamento. Eles contêm **13 avisos de V-Sync indisponível** no driver gráfico de software, sem erros de script/parse, `ERROR:` ou linhas de vazamento nesses arquivos. Isso não é uma afirmação sobre todos os logs do job: o download do log integral pelo conector falhou com `Transport closed`, e o log final de oclusão não faz parte do artefato. As ressalvas locais históricas de RIDs/ObjectDB permanecem preservadas.

## Capturas e limites

As **50 imagens** do artefato foram decodificadas e catalogadas com hashes em [captures.json](captures.json). As **12 capturas finais de manejo** foram abertas individualmente. Quatro PNGs prioritários foram preservados aqui, junto aos JSONs das duas larguras; os demais ficam no artefato Actions identificado. A linha rural permanece separada dos alertas, e os rótulos Abrir/Fechar correspondem ao estado mostrado. No abrigo, a proximidade entre ave e protagonista limita a identificação visual isolada da ave.

A comparação dos pixels claros do cabeçalho e da notificação entre entrada e recarga encontrou zero diferenças em ambas as larguras. Esse recorte confirma a leitura dos glifos examinados, sem transformar uma imagem estática em prova completa do save. Movimento, ingestão, balanços e persistência dependem das asserções dos JSONs e logs, não da imagem isolada.

Herói/câmera dirigidos, nenhum destino/posição imposto à ave, nenhum recurso concedido e relógio sem reposicionamento são registrados no roteiro. Não houve instalação no S23, playtest humano livre ou aprovação artística humana. **PF-38.L1 continua aberta** para o contrato de relógio, corpos e animações entre 1× e 10×/60×; predação observada/LOD, oclusão relatada, marcha do cardeal e demais limites anteriores não foram encerrados.
