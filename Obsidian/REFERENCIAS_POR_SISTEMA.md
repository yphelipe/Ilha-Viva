# Referências para todo o Ilha Viva

Direção de Yan, 21/12/2026. Consultar por sistema em cada lote do acervo existente. A M18 continua em espera. As pastas orientam perguntas e critérios de revisão. Preservar a autoria do jogo, sem importar código, imagens, sons, falas, preços ou mapas externos. Manter os ZIPs fora do repositório e do APK.

## Índice dos quatro pacotes

Os quatro arquivos passaram pela leitura de integridade. As contagens incluem variações e idiomas. Arquivos não equivalem a sistemas estudados ou concluídos.

- imagens stardew.zip, 83 imagens. Usar os IDs do [catálogo](MM40B_83_REFERENCIAS.md) para comparar leitura de cena, profundidade, circulação e interface.
- assets stardew.zip, 3.561 arquivos. Caminhos abaixo relativos a assets/Content. Priorizar versão neutra e conferir legibilidade em português.
- config stardew.zip, 83 arquivos. A pasta lib/arm64-v8a informa a arquitetura de distribuição. Validar o nosso próprio APK no S23 sem incorporar bibliotecas externas.
- engenharia reversa stardew.zip, 58 arquivos. Consultar res/drawable e res/mipmap para comparar enquadramento da abertura e leitura de ícones em densidades diferentes. Os 24 PNGs são de apresentação do aplicativo.

## Aplicação por sistema

| Área | Onde consultar | Verificação no conteúdo existente |
|---|---|---|
| Rotas, relevo e cercas | Maps/Town, Farm, Forest, Beach, Mountain e Data/Fences, FloorsAndPaths | Percorrer ida e volta a pé, conferir sombra, limite sólido, entrada e retorno. Uma cerca fixa mantém a forma ao aproximar jogador ou morador. |
| Casas e interiores | Buildings, Maps/Greenhouse, Coop, Coop2, Coop3 e Data/HomeRenovations, Furniture | Por estágio comparar porta, volume, móveis, espaço de manobra e reaparecimento após salvar. |
| Solo e estações | TerrainFeatures e Data/Crops, FruitTrees, WildTrees | Comparar a mesma célula seca, arada, regada e plantada. Distinguir estado de solo e vegetação sazonal. |
| Animais e pesca | Animals e Data/FarmAnimals, Fish, FishPondData | Conferir apoio das patas, acesso ao cocho, abrigo, captura e retorno do item ao inventário. |
| Personagens | Characters, Portraits e Data/animationDescriptions | Testar animação em quatro direções e coerência entre retrato, expressão e corpo. |
| Vida social | Characters/schedules e Dialogue, Data/NPCGiftTastes, Weddings | Conferir encontro, presente, reação e persistência no dia seguinte onde já houver suporte. |
| História e festas | Data/Events, Festivals, Quests, SpecialOrders e mail | Conferir gatilho, horário, saída e recarga sem repetir recompensa. |
| Economia e produção | Data/Shops, Objects, Machines, CraftingRecipes, CookingRecipes e Tools | Rastrear compra, transformação e venda com dinheiro, tempo, estoque e mochila cheia. |
| Interface e orientação | LooseSprites, TileSheets, Strings, Data/WorldMap | Ler destinos, custos e ações no celular com texto longo, toque e analógico. |
| Som e clima | XACT e Data/AudioChanges, LocationContexts | Verificar transições de música e sons de passos entre ambientes, chuva e retorno do aplicativo. |
| Android e persistência | Pacotes Android, testes próprios do Godot | Medir abertura, caminhada, pausa, retorno e recarga no emulador e no aparelho separadamente. |

## Primeiro cruzamento

Na leitura de nove mapas, os cinco exteriores acima contêm os nomes internos Back, Buildings, Front, AlwaysFront, Paths e Warp. Greenhouse e os três Coop contêm Back, Buildings, Front e Warp. Entre esses quatro interiores, Paths aparece só em Coop3. São indícios de organização, insuficientes para deduzir colisão ou comportamento. No Ilha Viva, verificar separadamente solo, obstáculos, oclusão, passagem e destino.

Na vila, executar após importar o projeto `godot --headless --path godot --script ../tools/qa_vaos_quintais.gd`. Essa prova cobre a planta dos cinco acessos. Completar em partida com aproximação de NPC, ida e volta e recarga. Comparar com as imagens 10, 30, 49, 54 e 55 apenas onde houver correspondência de ambiente. Registrar resultado por cena e entregar comparações em PDF e PNG. Lacunas de mecânicas novas ficam anotadas para depois do redesenho.
