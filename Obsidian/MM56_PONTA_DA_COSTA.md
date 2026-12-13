# MM56 | Ponta da Costa, expansão candidata

Base estável: MM55-A `d8bcb766`. Branch isolada: `novo-rpg/mm56-ponta-da-costa`. Não integrar Serões ou MM55-B antes de validar seus próprios testes.

## Produção entregue na candidata
- Área nova contínua a sudeste da Casa das Redes, conectada ao continente existente por (93,60) e (94,60).
- **322 células físicas** convertidas de água para terreno, sem deslocar o mapa 128×72 ou modificar os 943 objetos preexistentes.
- Três destinos orientáveis no mapa: Ponta da Costa (102,60), Mirante (110,56), Bosque da Ponta (110,65).
- **18 objetos novos:** 3 placas interativas, 9 recursos coletáveis reutilizando os mecanismos de coleta, e 6 peças de vegetação existente.
- Três memórias persistentes para o Diário: total cresce de 12 para 15. Testes de save MM54 (8 memórias) e MM55 (12) incluídos.
- Tela de Rotas com páginas de até 28 destinos e botões Anterior/Próxima. Novo território usa objetos artísticos já aprovados, sem gastar PixelLab.

## Critérios de aceitação pendentes
1. `tools/check_mundo_mm24.py` deve garantir igualdade dos hashes do mundo anterior e acessibilidade dos 32 destinos com as combinações de obras e recursos.
2. `godot/scripts/tests/mapa_ilha_tests.gd`: destinos desenhados, caminhos corretos, rotas paginadas sem sobreposição.
3. `godot/scripts/tests/memorias_lugar_tests.gd`: leitura física e persistência, recarga de saves MM54/MM55/MM56.
4. CI geral e boot Android ARM64 precisam passar sobre a versão consolidada. Verificar screenshots diurnos, noturnos, colisões e caminho de volta.
5. Medir peso do APK gerado, diferenças físicas e inventário de ativos úteis. Não inflar APK artificialmente.

## Continuação
A MM56 ainda não inclui moradores adicionais com agenda nem novos interiores. O próximo bloco tem de transformar a região em um circuito real de trabalho comunitário e eventos, com cenários e pixel art autoral compatíveis com a régua visual do jogo. A meta física de +20 MB úteis continua pendente. Nenhuma geração PixelLab foi feita nesta MM56, e o saldo não foi consultado.
