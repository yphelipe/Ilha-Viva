# Ilha Viva | Conteúdo entregue no Android

IlhaViva-MM40.apk ocupa **34.547.754 bytes**. SHA-256 `d3e6d515c66f5073e5579e7c63b87de97ccae33e1bf269124e60a615f8eb7ebb`.

| Componente | Bytes no APK | Bytes dos arquivos descompactados |
| --- | ---: | ---: |
| Bibliotecas nativas, incluindo Godot | 25.192.038 | 76.720.264 |
| Código Android (DEX) | 2.207.734 | 6.277.060 |
| Scripts do jogo | 769.798 | 773.334 |
| Texturas e imagens do jogo | 545.379 | 545.461 |
| Música, ambientes e efeitos | 4.257.089 | 4.635.168 |
| Dados e roteiros em assets/data | 42.657 | 295.727 |
| Respostas da produção de arte | 0 | 0 |
| Manifestos de mídia e metadados de importação | 381.645 | 1.443.544 |
| Demais entradas, incluindo recursos Android | 634.645 | 1.174.113 |
| Cabeçalhos, diretório ZIP, assinatura em bloco e preenchimento | 516.769 | n/a |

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

O código de `b1e44d6883527aa74b5d6358fca03c58cec2a538` define 2 avatares, 23 destinos no guia e 4 feiras. São 6 culturas (Abóbora, Batata-doce, Mandioca, Milho, Nabo, Tomate).

Os arquivos de terreno, animações, correio e agendas coincidem com a revisão indicada. O vínculo do código compilado com o commit depende do registro de geração do APK.

## Por que o tamanho sozinho não mede a variedade

A medição arquivada de Stardew Valley 1.6.15.3 registrou 419.940.074 bytes para o conjunto APKS e 361.158.047 bytes para o APK de conteúdo. Só o banco de música contém 258.574.094 bytes antes da compressão ZIP. A diferença de formatos e níveis de compressão impede deduzir uma porcentagem de conteúdo a partir desses pesos.

Fonte local de agregados `referencias/stardew_valley/biblioteca_mm17/metricas_apks_completo.json`. A auditoria apenas lê essa medição anterior.
