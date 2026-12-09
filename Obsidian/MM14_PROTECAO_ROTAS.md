# MM14-Q | Proteção de rotas e da expansão agrícola
Base 07a075f (Claude). CI 48317140123 falhou no MM11, Teo não alcança a lagoa da fazenda. Reprodução independente em dados: rota [60,12] -> [30,17] existente em 25f57bc, inexistente em 07a075f. Remover isoladamente coco_a0 (33,17) restaura a conexão. Outra regressão: bambu_a1 (26,15) sobre a primeira expansão de roça. O método aplicar_expansoes ignora células ocupadas, reduzindo 20 canteiros adicionais para 19. Não alterar regra, rotina, tamanho de mapa ou save.

Correção candidata: coco_a0 -> (34,11), margem norte da lagoa; bambu_a1 -> (26,11), agrupado com bambu_a0. Ambas posições são grama, desocupadas e fora da reserva agrícola. Manter IDs, arte e 282 objetos. Em análise estática equivalente ao BFS (incluindo entradas de casa não atravessáveis, condição rede ligada/desligada), os destinos do Teo voltam a estar conectados e nenhum sólido ocupa expansão. Verificação visual dessas posições ainda pendente, especialmente sobreposição projetada das copas.

Gate Python: rejeitar ocupação das áreas reservadas em qualquer lote; controle negativo injetado. Gate Godot MM14: usar a tabela real dos moradores e o BFS real em todos os destinos, retorno à casa e níveis de roça/rede, comparar capacidade prevista com aplicada. Preservar MM11 de caminhada real sem relaxar critérios. Candidato isolado da branch ativa, CI ainda pendente; nenhum crédito gasto, nenhuma arte aprovada. A fauna não estava publicada no head consultado. Não integrar antes de conciliar alterações concorrentes do Claude.


## MM14-Q2 | Fonte única de layout
CI 48318760194 falhou antes do Godot: make_layout.py regenerava as coordenadas antigas. A correção anterior alterou o JSON mas omitiu o gerador. Sincronizados os dois candidatos no gerador (coco_a0 34,11 e bambu_a1 26,11), mantendo os demais IDs e o gate de regeneração byte a byte. Sem flexibilizar testes. CI nova ainda pendente; a revisão visual e S23 continuam pendentes. Nenhum gasto. MM14-A agrícola, run 48317484478, concluído com sucesso.


## MM14-Q3 | Regeneração exata
Run 48320566662: após sincronizar as duas árvores no gerador, a única diferença foi o retorno da flor não sólida flor200_0 em (33,17), anteriormente removida pelo coqueiro. Adotado o JSON efetivamente produzido na CI, verificando igualdade do anterior e alteração exclusiva dessa flor. Total 283 objetos, a flor não bloqueia circulação nem expansão. CI nova pendente; não relaxar gate. Sem gasto nem revisão visual/S23.
