# MM45 | Peso do Android e conteúdo jogável

Meta de Yan de 400.000.000 bytes no APK ARM64 offline. A referência informada para os três primeiros pacotes é de 34.536.279 bytes cada, com lacuna de 365.463.721. É uma referência recebida. Para conferir o ganho real, medir o arquivo assinado de cada execução.

## Identificação dos pacotes

| Revisão | Execução de abertura | ID do artefato do APK | ZIP de transporte em bytes | Destinos no mapa / guia |
|---|---|---|---:|---:|
| MM42 da57fb8 | [49110131859](https://github.com/yphelipe/Ilha-Viva/actions/runs/49110131859) | 16675051679 | 33.724.336 | 21 / 23 |
| MM43 16f897c | [49113516472](https://github.com/yphelipe/Ilha-Viva/actions/runs/49113516472) | 16675514500 | 33.725.208 | 21 / 23 |
| MM44 dc4c588 | [49114464725](https://github.com/yphelipe/Ilha-Viva/actions/runs/49114464725) | 16676403633 | 33.727.346 | 21 / 23 |
| MM44 revisão 5b47f45 | [49115014878](https://github.com/yphelipe/Ilha-Viva/actions/runs/49115014878) | 16676203706 | 33.727.412 | 21 / 23 |

Os quatro jobs de boot concluíram com sucesso no emulador API 35 x86_64 com suporte a ARM64. O banco de Teo e a banca de Soa são duas paradas adicionais do guia. A contagem usa os arquivos da revisão correspondente. O tamanho do ZIP vem de `size_in_bytes` da API de artefatos. O proxy local devolveu HTTP 403 ao seguir o link de download. O job Android mede o arquivo interno diretamente no executor GitHub. Conservar a distinção entre ambos mesmo quando os valores forem próximos.

## Medição reproduzível

Após a assinatura, rodar `python -B tools/medir_apk_mm45.py dist/Fazenda.apk --codigo HEAD --aviso`. Para os arquivos anteriores, usar `bash tools/historico_apk_mm45.sh boot_out` em uma sessão GitHub com permissão de leitura de Actions. O histórico é baixado em diretório temporário. A medição grava somente relatórios JSON em boot_out. Caso algum artefato tenha expirado, o aviso identifica a execução ausente.

A soma das categorias em `grupos.*.bytes` precisa coincidir com o tamanho físico do APK. Registrar separadamente os bytes de scripts, dados, arte, áudio, metadados, bibliotecas nativas e estrutura. Os hashes de mídia percorrem o caminho e o conteúdo de cada recurso. Conferir também o SHA-256 do pacote, a ABI e a ausência de permissão INTERNET pelo aapt do SDK Android. Sem SDK o valor de permissão é desconhecido. O ensaio de inicialização continua necessário.

A meta de tamanho é um limite inferior de produto. Atingir um peso por si só não comprova qualidade ou uso efetivo. Até o checkpoint e8ac077 não houve adição ou modificação de áudio ou imagem em godot/art e godot/audio desde da57fb8. Os pilotos ficam fora de res://. As melhorias de terreno usam o acervo local. A revisão de procedência e da chamada em cena continua necessária para cada mídia nova. Não ampliar o pacote com diagnósticos, testes, originais ociosos, referências ou arquivos redundantes.

## Prova Android MM45

O workflow android-boot.yml mede o mesmo APK assinado usado no boot. A permissão de leitura de Actions atende ao passo histórico. O processo de auditoria dos arquivos antigos não recebe GH_TOKEN. URLs temporárias não entram nas evidências. O roteiro liga o modo avião no emulador descartável e exige a confirmação em `modo-aviao.txt` antes do teste de abertura. A instalação continua via ADB local.

Validação prévia em 13/12/2026. Quatro testes do auditor MM38 passaram. A leitura dos JSON e das constantes do guia nas quatro revisões confirmou as dimensões de 128×56 e as contagens da tabela. A sintaxe do workflow e dos scripts passou. O teste com os quatro downloads bloqueados produziu avisos e retornou zero. O tamanho de cada arquivo na execução da CI consta no aviso `APK` e no relatório da respectiva revisão.

## Valores medidos pelo SDK na execução 49116308116

[Medidas, hashes dos pacotes e grupos de mídia](evidencias/mm45/apks_checkpoint.txt). Arquivos internos assinados dos quatro artefatos anteriores e do checkpoint da costa antes da cozinha. Todos arm64-v8a, sem permissão INTERNET.

| Boot | Bytes | Até 400.000.000 | Destinos |
|---|---:|---:|---:|
| MM42 | 34.536.279 | 365.463.721 | 21 |
| MM43 | 34.536.279 | 365.463.721 | 21 |
| MM44 | 34.536.279 | 365.463.721 | 21 |
| MM44 revisão | 34.540.375 | 365.459.625 | 21 |
| MM45 7d41f87 | 34.557.712 | 365.442.288 | 24 |

O checkpoint ganhou 21.433 bytes sobre MM42 e 17.337 sobre a revisão MM44, incluindo variações de compressão e estrutura. A única mídia nova dentro do jogo são as duas texturas de pomar1, derivadas de PixelLab para a comparação aprovada em teste, requisitadas via Art.tex ao montar a árvore. O vídeo, as capturas e os pilotos externos não entram no APK. Para o pacote com a cozinha integrada, consultar a anotação APK atual da execução Android do commit publicado. O valor diz respeito ao arquivo assinado inteiro.
