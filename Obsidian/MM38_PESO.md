# MM38 | Conteúdo do APK testado no Android

[Ilha_Viva_MM38.apk](https://github.com/yphelipe/Ilha-Viva/actions/runs/49051519844/artifacts/16649861413) ocupa **34.526.765 bytes**. O arquivo aparece como `Fazenda.apk` dentro do ZIP. A assinatura de depuração foi verificada nos esquemas v2 e v3.

**SHA-256** `117d9091264d2562102bdc794509a0fdec480faffc5ee839a1eb5d0108efbc11`

O valor coincide com `apk-sha256.txt` nas [evidências da execução Android](https://github.com/yphelipe/Ilha-Viva/actions/runs/49051519844/artifacts/16650030659). O [candidato de 94d9929](https://github.com/yphelipe/Ilha-Viva/actions/runs/49050424610) tinha o mesmo tamanho e SHA-256 `64f73d105bd869313d789a3c91088dd7230302eb9be76977e3b2085f38abc005`. A tabela usa o arquivo da execução Android.

| Componente | Bytes no APK | Bytes dos arquivos descompactados | Diferença em bytes frente à MM36 |
| --- | ---: | ---: | ---: |
| Bibliotecas nativas, incluindo Godot | 25.192.038 | 76.720.264 | 0 |
| Código Android (DEX) | 2.207.734 | 6.277.060 | 0 |
| Scripts do jogo | 751.003 | 754.458 | 33.628 |
| Texturas e imagens do jogo | 545.379 | 545.461 | 0 |
| Música, ambientes e efeitos | 4.257.089 | 4.635.168 | 3.531.653 |
| Dados e roteiros em assets/data | 42.652 | 295.729 | 10 |
| Respostas da produção de arte | 0 | 0 | -1.588.177 |
| Manifestos de mídia e metadados de importação | 381.482 | 1.443.387 | 1.621 |
| Demais entradas, incluindo recursos Android | 633.559 | 1.171.889 | -70.025 |
| Cabeçalhos, diretório ZIP, assinatura em bloco e preenchimento | 515.829 | n/a | -77.294 |

Comparação com [Ilha_Viva_MM36.apk](MM38_PESO_MM36.md) (32.695.349 bytes). Variação total de 1.831.416 bytes. SHA-256 anterior `a49ea6d7268deaae0a21e7be2fcd509be57bfb7ba2a3c585d009555c3534c8c0`.

Os arquivos de imagens mantiveram nomes e conteúdo idênticos por SHA-256. Alterações na montagem, na iluminação e nas regras podem vir dos scripts e dos dados.

Os bytes físicos incluem a estrutura do ZIP e fecham com o tamanho do APK. Os bytes descompactados medem os arquivos internos antes da compressão do ZIP. O tamanho instalado, o uso de memória e as horas de jogo exigem medições próprias.

## O que os dados da versão mostram

- Exterior de 128 × 56 células, incluindo 2.324 de água. Há 60 espaços de plantio iniciais e 20 previstos nas expansões.
- 21 destinos no arquivo de terreno e 6 interiores definidos, incluindo obras.
- 3 personagens têm animação e agenda alternativa (Bento, Lúcia, Teo). Há retratos configurados para 2 personagens.
- 2 roteiros em data/cenas com 7 falas. Outros diálogos e eventos ficam nos scripts.
- 31 cartas, 36 pedidos comunitários e 8 especializações.
- 1.042 texturas importadas, incluindo quadros de animação e variações.
- Os catálogos de áudio registram 50 arquivos. As 8 faixas de música ocupam 3.914.242 bytes no APK e somam 411,099 segundos pela duração declarada, antes das repetições.

As contagens descrevem os catálogos do jogo. O acesso a cada atividade depende da carreira e do progresso.

## Dados complementares da revisão indicada

O código de [`13227a62c73c6917a6b1ed05f866c1e2b0afefc0`](https://github.com/yphelipe/Ilha-Viva/commit/13227a62c73c6917a6b1ed05f866c1e2b0afefc0) define 2 avatares, 23 destinos no guia e 4 feiras. São 6 culturas (Abóbora, Batata-doce, Mandioca, Milho, Nabo, Tomate).

Os arquivos de terreno, animações, correio e agendas coincidem com a revisão indicada. A [execução Android](https://github.com/yphelipe/Ilha-Viva/actions/runs/49051519844) gerou, instalou e publicou o pacote deste relatório. A [CI geral](https://github.com/yphelipe/Ilha-Viva/actions/runs/49051519845) passou no mesmo commit e gerou um APK separado.

## Por que o tamanho sozinho não mede a variedade

A medição arquivada de Stardew Valley 1.6.15.3 registrou 419.940.074 bytes para o conjunto APKS e 361.158.047 bytes para o APK de conteúdo. Só o banco de música contém 258.574.094 bytes antes da compressão ZIP. A diferença de formatos e níveis de compressão impede deduzir uma porcentagem de conteúdo a partir desses pesos.

Fonte local de agregados `referencias/stardew_valley/biblioteca_mm17/metricas_apks_completo.json`. A auditoria apenas lê essa medição anterior.
