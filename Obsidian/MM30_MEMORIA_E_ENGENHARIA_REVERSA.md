# MM30-J | Reestudo integral do corpus e memória social aplicada

12/12/2026. Base 968dce14fa28efde5bd933e4d46237f9549d70a8. Candidata em branch isolada novo-rpg/mm30-dialogos-contextuais; código e teste em 76eae76a1715005909935054f4ef7c13e0a54d7a. Não substituir a branch de produção do Codex. Sem geração artística, sem gasto, sem alteração de mapa, ledger ou assets.

## Nova leitura do original, não reuso de relatório

Recuperada da Library a cópia Stardew Valley_1.6.15.3_245(1).apks, 419.940.074 bytes. SHA-256 calculado: 36339b68b29f150bb1381ebddc2de3aecd0c60691265ef87af5521307673ef4a. ZIP completo com base.apk, split_config.arm64_v8a.apk, split_content.apk e manifest.json. Leitura por zipfile, descompressão XNB LZ4, cabeçalho e type readers com inteiros de 7 bits. Dos 3550 XNB, 3533 cabeçalhos raiz lidos; 17 LZX não decodificados. O original não foi executado nem modificado e nenhum ativo, código ou diálogo comercial foi publicado no Git. A análise é estrutural, não demonstra todos os algoritmos nem equivale a engenharia reversa concluída de todo o jogo.

- 2213 raízes DictionaryReader, 1019 Texture2DReader, 259 TideReader; demais são listas e leitores especializados. 2154 dicionários estritamente string/string foram integralmente lidos com verificação de reader, quantidade de chaves e fim do payload, somando 161946 entradas. Essa contagem inclui variantes localizadas; não equivale a número de linhas de diálogo únicas. Dicionários de outras formas e os 17 LZX não foram analisados integralmente.
- Texturas: 43 de Animals, 47 Buildings, 215 Characters, 101 Portraits, 304 Maps, 38 TerrainFeatures, 41 TileSheets, 156 LooseSprites, 20 Fonts, 53 Minigames e 1 VolcanoLayouts. Ler cabeçalhos/dimensões não é compreender animações, composições e regras completas.
- 33 dicionários de agenda, 421 entradas (3 a 23 por arquivo), 1592 segmentos que começam com horário no scanner; 65 chaves incluem rain, 39 marriage, 140 começam por estação. Heurística léxica, não execução de cada caminho. NPCs precisam de variação contextual, identidade, agenda, destino, ação e fala separáveis.
- Fontes públicas complementares efetivamente consultadas: https://stardewvalleywiki.com/Modding:Maps , https://stardewvalleywiki.com/Modding:Dialogue , https://stardewvalleywiki.com/Modding:Schedule_data , https://stardewvalleywiki.com/Modding:Event_data , https://stardewvalleywiki.com/Modding:NPC_data . Em diálogos, a documentação descreve tópicos temporários ativados por acontecimentos, com prioridades e validade. Não copiar textos, código, chaves ou conteúdo comercial.

## Mapas: aplicação direta à identidade de ambientes

259 mapas tBIN10 integralmente percorridos, 1196 camadas, 791109 tiles estáticos, 14478 animados (128520 quadros), 3102257 posições vazias. O leitor percorreu cabeçalho, propriedades, atlas, camadas e linhas com marcadores de tiles, runs vazios e frames, verificou índices dentro do atlas, quantidade de células por linha e consumo completo do payload. Zero falhas de parsing final. Resultados agregados reproduzem as contagens MM20. A análise nova compara, por ambiente, o conjunto de pares (fonte de atlas, índice do tile) usados em todas as camadas, incluindo frames. A semelhança Jaccard é interseção/união de tiles distintos, não área de pixels, identidade estética ou proporção de ocupação. Nenhum índice, textura ou posição é distribuído.

| Comparação | Atlas em comum | Sobreposição dos tiles distintos |
|---|---:|---:|
| Ferraria / Saloon | 3 | 19,20% |
| Carpintaria / Saloon | 3 | 14,22% |
| Mercearia / Clínica | 3 | 2,80% |
| Carpintaria / Mercearia | 3 | 20,73% |
| Duas residências (JoshHouse / HaleyHouse) | 3 | 23,45% |
| Loja de pesca / residência litorânea (ElliottHouse) | 0 | 0,00% |
| Casa inicial / primeira reforma | 3 | 28,21% |
| Primeira / segunda reforma | 3 | 53,57% |

A casa inicial tem 1 área distinta de piso e 1 de parede marcadas, a primeira reforma 4 e 3, a segunda reforma 7 e 7 identificadas por propriedades de tile. Mapas públicos de comércio frequentemente não têm essas propriedades de customização; isso NÃO significa uniformidade do piso. Não usar os números como quotas para Ilha Viva. O ensinamento concreto é que um atlas compartilhado não obriga a reaproveitar o mesmo conjunto de materiais, funções e decoração; evolução residencial precisa preservar parte da identidade e acrescentar novas funções. As famílias MM30 do Codex devem seguir a diretriz de identidade e não converter pisos/cores em um indicador automático de qualidade.

## Implementação autoral já feita

godot/scripts/sim/topicos_vila.gd: oito acontecimentos do dispatcher real (primeira colheita, primeira pesca, nascimento de pintinho, ordenha, pedido, serviço retirado, obra pronta e primeira receita), textos autorais por morador, validade de quatro dias de jogo, prioridade ao mais recente, consumo uma vez por morador. Datas opcionais e limitadas por catálogo no progresso.stats, sem histórico ilimitado ou novo schema. O contador do evento deve confirmar a primeira ocorrência; não criar retrospectivamente datas para saves antigos.

Integração em farm_sim.gd: registrar após prog.contar, escolher somente a primeira conversa presencial normal do dia, sem sobrescrever feira, falas especiais de Teo, Mesa ou Voltas, nem a introdução da pesca. Não alterar pontos de amizade, estoque, prêmios ou missões. Validar datas, leitura dentro do prazo, morador e evento conhecidos; marcadores adulterados falham. Mantido o sistema de diálogo existente como fallback. Não adiciona morador físico, romance ou família.

godot/scripts/tests/topicos_vila_tests.gd e CI: testes de janelas, priorização, duplicação, normalização por espécie/receita, adulteração, JSON, dispatcher FarmSim e presença no balcão. Run 49007931242 no SHA 76eae76: etapa Caderno de família e receitas presenciais (inclui a nova suíte) concluída com sucesso na consulta; QA de cena completa ainda em execução. Conferir conclusão final antes de cherry-pick. Nenhum Godot local disponível nesta sessão; não declarar APK ou S23 validados para a candidata.

## Handoff: integrar sem conflitos

O Codex publicou independentemente 68b010ca (materiais por zona, contratos e ensaios). Manter seu trabalho. Integrar somente as alterações desta candidata que passaram a CI, sem restaurar farm_sim.gd antigo por completo. Importar módulo, suíte, alterações pontuais de FarmSim e gate, preservar GDD, skills, ledger, assets e plantas mais recentes. Registrar este documento e o resultado no checkpoint/GDD atualizados. Manter revisão artística de Yan e a trava de interiores. A análise do corpus abrange várias famílias, mas não significa que todos os comportamentos do jogo original foram descompilados ou recriados.

Próximos resultados de produção derivados do estudo: ambientes com identidade por zona e fachada funcional; agendas com ação e fala próprias no destino, tempo de chegada e espera; expressões coerentes com falas; eventos sociais condicionados ao local/hora/vínculo; customização persistente por área de piso/parede na casa; fauna/produção/colheitas integradas a rotinas e economia. Essas frentes estão propostas, não implementadas por este commit. Cada frente deve entregar código, integração, teste e evidência perceptível; não repetir a mesma estatística em relatórios como se fosse uma nova execução.
