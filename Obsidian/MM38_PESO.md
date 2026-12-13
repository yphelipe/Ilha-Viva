# Ilha Viva | Candidato do CI do Godot, aguardando teste no Android

Fazenda.apk ocupa **34.526.765 bytes**. SHA-256 `64f73d105bd869313d789a3c91088dd7230302eb9be76977e3b2085f38abc005`.

| Componente | Bytes no APK | Bytes dos arquivos descompactados | Variação em bytes no APK |
| --- | ---: | ---: | ---: |
| Bibliotecas nativas, incluindo Godot | 25.192.038 | 76.720.264 | 0 |
| Código Android (DEX) | 2.207.734 | 6.277.060 | 0 |
| Scripts do jogo | 751.003 | 754.458 | 33.628 |
| Texturas e imagens do jogo | 545.379 | 545.461 | 0 |
| Música, ambientes e efeitos | 4.257.089 | 4.635.168 | 3.531.653 |
| Dados e roteiros em assets/data | 42.652 | 295.729 | 10 |
| Respostas da produção de arte | 0 | 0 | -1.588.177 |
| Manifestos de mídia e metadados de importação | 381.482 | 1.443.387 | 1.621 |
| Demais entradas, incluindo recursos Android | 633.554 | 1.171.887 | -70.030 |
| Cabeçalhos, diretório ZIP, assinatura em bloco e preenchimento | 515.834 | n/a | -77.289 |

Comparação com Ilha_Viva_MM36.apk (32.695.349 bytes). Variação total de 1.831.416 bytes. SHA-256 anterior `a49ea6d7268deaae0a21e7be2fcd509be57bfb7ba2a3c585d009555c3534c8c0`.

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

O código de `94d9929f1361e4412f235b9e79886911bf74e40b` define 2 avatares, 23 destinos no guia e 4 feiras. São 6 culturas (Abóbora, Batata-doce, Mandioca, Milho, Nabo, Tomate).

Os arquivos de terreno, animações, correio e agendas coincidem com a revisão indicada. O vínculo do código compilado com o commit depende do registro de geração do APK.

## Por que o tamanho sozinho não mede a variedade

A medição arquivada de Stardew Valley 1.6.15.3 registrou 419.940.074 bytes para o conjunto APKS e 361.158.047 bytes para o APK de conteúdo. Só o banco de música contém 258.574.094 bytes antes da compressão ZIP. A diferença de formatos e níveis de compressão impede deduzir uma porcentagem de conteúdo a partir desses pesos.

Fonte local de agregados `referencias/stardew_valley/biblioteca_mm17/metricas_apks_completo.json`. A auditoria apenas lê essa medição anterior.
