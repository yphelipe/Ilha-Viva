# MM31-J4 | Consolidação do mundo, vida social e progressão

Base Codex: d06ceb21f9ab65f94bf40dd0a25936dcc7cb9e4a. Base Jarbas: ebe1bb7f7acb7639cdc304edf4f165f86181df25. Ancestral comum: 07cdf04. A candidata combina os trabalhos sem editar o HEAD do Codex. Foram preservados os arquivos novos da MM31, o desvio do rebanho no guia, os encontros de Teo, a troca de Soa, a criação de bezerras, os materiais e o ledger. Do lado Jarbas, incorpora calendário, caderno de gostos, memórias dos lugares e cooperativa. Dois conflitos contextuais resolvidos explicitamente: a validação de saves conserva Encontros e acrescenta as três validações da memória/cooperativa; a navegação conserva a aba encontros e acrescenta calendário e memórias. CI mantém todas as suítes.

A CI 49014621580 da cooperativa falhou na importação (tipo de y não inferível em quadro_povoado.gd:124). Correção publicada em ebe1bb7 com tipo int explícito. Não considerar aprovada até o resultado. A base de calendário/gostos decaf67 e a de memórias 30b1ed4 já tinham CI verde.

## Engenharia reversa complementar

Nesta sessão, leitura do split_content.apk de 361.158.047 bytes, com 3.561 membros e 3.550 XNB. Verificados cabeçalhos, tamanho e CRC das entradas consultadas, descompressão LZ4 quando indicada, type readers e contagens de coleções. Não houve deserialização integral dos catálogos refletivos seguintes. Dados originais não incorporados ao jogo.

| Catálogo | Contagem declarada | Leitores de tipos |
|---|---:|---:|
| FarmAnimals | 14 | 24 |
| Machines | 39 | 39 |
| Crops | 50 | 18 |
| Characters | 48 | 43 |
| Buildings | 25 | 41 |
| Pets | 3 | 31 |
| HomeRenovations | 18 | 12 |
| Objects | 807 | 23 |
| FruitTrees | 8 | 25 |
| WildTrees | 11 | 35 |
| TriggerActions | 31 | 6 |
| Buffs | 29 | 9 |

Weddings possui raiz refletiva WeddingData e seis leitores, entre eles WeddingAttendeeData; não se pode interpretar seus primeiros quatro bytes como contagem de casamentos. A arquitetura separa aparência, residência e áreas do cônjuge (CharacterAppearanceData, CharacterHomeData, CharacterSpouseRoomData e CharacterSpousePatioData); dados de animais distinguem produção, sexo, forma de coleta e aparência; máquinas distinguem condições, gatilhos e saídas; construções distinguem materiais, implantação, camadas de desenho e objetos internos. Esses contratos orientam as próximas implementações, mas não provam lógica completa, coabitação, gestação humana ou sistema de decoração implementados nesta rodada.

## Gate da integração

Confirmar CI combinada, APK e boot Android do mesmo SHA. A aprovação isolada não substitui a combinada. Sem consumo PixelLab, sem novos ativos e sem promoção artística. Antes de incorporar ao ramo de desenvolvimento, conferir o HEAD mais recente do Codex e reconciliar commits concorrentes.