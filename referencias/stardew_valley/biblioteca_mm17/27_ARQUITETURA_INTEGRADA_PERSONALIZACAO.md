# MM18 | Aprofundamento da arquitetura integrada e personalização

Data: 11/12/2026. Pesquisa de Jarbas antes da última missão do Claude (limite semanal informado pelo Yan: 10%). Não é nova entrega de código ou arte. Preservar a linha de produção, PixelLab exclusivo, interior_casa_d como régua de acabamento, trava de interiores, top-down frontal 3/4, Android offline paisagem e ausência de combate.

## 1. Evidência binária reaberta nesta sessão

Fonte: Stardew Valley_1.6.15.3_245.apks, 419.940.074 bytes, SHA-256 36339b68b29f150bb1381ebddc2de3aecd0c60691265ef87af5521307673ef4a. ZIP aberto; manifesto e split_content.apk inspecionados diretamente. XNB LZ4 descomprimidos e tabelas de leitores interpretadas. Não foi executado o aplicativo original nem verificada a assinatura/proveniência. Não copiar nenhum texto, pixel, sprite, mapa, código ou dado comercial para o Ilha Viva.

| Catálogo | Bytes após descompressão | Leitores | Registros na raiz |
|---|---:|---:|---:|
| Buildings | 23047 | 41 | 25 |
| Machines | 30790 | 39 | 39 |
| Characters | 27971 | 43 | 48 |
| Locations | 65891 | 36 | 91 |
| SpecialOrders | 16603 | 15 | 33 |
| TriggerActions | 5482 | 6 | lista (31 em auditoria anterior) |
| HomeRenovations | 6049 | 12 | 18 |
| FarmAnimals | 12009 | 24 | 14 |
| Weddings | 4792 | 6 | objeto refletivo |
| Objects | 167952 | 23 | 807 |

São contagens estruturais; corpos dos modelos refletivos não foram integralmente decodificados. A tabela de leitores confirma separação de BuildingMaterial, BuildingPlacementTile, BuildingChest, BuildingActionTile, BuildingTileProperty, BuildingDrawLayer, IndoorItemMove/Add; MachineOutputRule, MachineOutputTriggerRule, MachineItemOutput, MachineItemAdditionalConsumedItems, MachineEffects, MachineSoundData, MachineLight e StatIncrement; CharacterHomeData, CharacterAppearanceData, CharacterSpouseRoomData, CharacterSpousePatioData e CharacterShadowData; LocationData, CreateLocationData, SpawnFishData, FishAreaData, SpawnForageData e LocationMusicData; SpecialOrderObjectiveData e SpecialOrderRewardData. Não afirmar nomes de campos de objetos somente por leitura de leitores.

### Diálogos e agendas
Decodificados integralmente 14 dicionários neutros MarriageDialogue (998 pares, mínimo 44 e máximo 211 por arquivo). 168 XNB com MarriageDialogue incluindo traduções, e dois mapas específicos de áreas conjugais. Classificador heurístico de chaves, categorias mutuamente exclusivas: 243 sazonais, 179 chuva, 253 interior/exterior, 78 filhos/família, 245 outros. Não interpretar números como quantidade de eventos distintos.
33 arquivos neutros de agendas: 421 entradas, todas decodificadas sem sobras; padrões não exclusivos nas chaves: 141 sazonais, 127 dias da semana, 65 chuva, 39 casamento. Valores: 71 referências GOTO e 12 ocorrências MAIL. Não copiar chaves, textos ou coordenadas originais. A documentação de agenda confirma seleção por precedência, e a documentação NPC confirma residência e aparência condicionais. Não reduzir casamento a pontos de amizade: tratar estado social explícito, elegibilidade, reciprocidade, residência, rotina, eventos e persistência.

### Personalização: metadados dos 17 XNB de Characters/Farmer
Leitura direta Texture2DReader, formato 0, um mip; os 17 payloads satisfazem tamanho de RGBA = largura física × altura física × 4, sem sobras. Em várias texturas os inteiros de dimensão contêm dois words de 16 bits. O word inferior é dimensão armazenada, confirmada pelo tamanho do payload; o superior coincide com a extensão útil em várias texturas (interpretação de dimensão lógica sustentada pelos limites alfa, não provada no código do renderer).
| Família | Dimensão armazenada | Extensão superior codificada |
|---|---|---|
| Bases masc/fem | 512×1024 | 288×672 |
| Cabelos | 128×1024 | 128×672 |
| Chapéus | 256×1024 | 240×880 |
| Calças | 2048×2048 | 1920×1376 |
| Camisas | 256×1024 | 256×608 |
| Paleta de pele | 4×32 | 3×24 |
| Paleta de sapatos | 4×32 | 4×19 |
| Acessórios | 128×128 | 0×0 (sem word superior) |

Alfa das bases masc/fem tem extensão exata 288×672. Não foi exportada nenhuma imagem. A documentação Farmer sprite descreve composição em camadas (corpo, calça, camisa, acessórios, cabelo, chapéu, braços), com deslocamento por animação. Aprendizado: separar corpo, aparência e pose sem multiplicar desnecessariamente as artes. Não reproduzir a grade, escala ou paleta proprietária. Para o Ilha Viva manter régua atual, completar rig integral existente primeiro; camadas autorais só depois de provar âncoras, máscaras, ordem de desenho e coerência em todas as poses. Não reescrever renderer ou sistema de roupas durante a janela curta do Claude.

## 2. Confronto com código atual (base verde 4a99741)
- avatares.gd exige 4 direções de repouso e caminhada, mais hoe, water, harvest, chop, mine e scythe, pelo menos 4 frames por clip; família characters, sem espelhamento lateral. catalogo_animacoes.json: fazendeira_b tem 8 repousos, sete clips de 9 frames em cada direção cardinal (28 clips); fazendeiro_b ausente. Portanto personagem masculino é bloqueio funcional, não uma questão de texto do menu. Antes de gerar, inventariar assets PixelLab já existentes fora do catálogo e no ambiente do Claude, reconciliar ledger, reutilizar somente os próprios aprováveis. Evitar gerar de novo imagens já existentes.
- layout.gd já possui portal_sala, sala_bloqueada, sala_saida, gatilhos e revisões; ampliar estes contratos em vez de criar segundo motor. A fauna tem repouso/pastagem exterior, mas galinheiro sem sala animal e zebus ainda na campina distante dos três lotes do celeiro. Precisam de portas/pegadas distintas, rota real, posse/lotação e transição consistente. Não declarar abrigo funcional por animal desaparecer.
- projetos_propriedade.json: 3 obras persistentes, 2 vagas de beneficiamento, 4 receitas processadas, estufa 6 vasos, silo 60. ben_planejar e ben_validar_catalogo já existem; máquinas futuras devem reutilizar esses conceitos. Retirar duplicação de estoque, separar produto pronto de coleta, não alterar preços sem simular.
- moradores.gd: três moradores, agendas úteis/fim de semana/abrigo, residência interior e amizade. A expansão precisa de uma política de precedência de condições, estado social persistente e arcos próprios, sem copiar personagens. Antes de família, exigir planta residencial apropriada e adulto elegível. Não impor casamento.
- A trava tools/bloqueio_interiores.json está ativa para kit_, moveis_, interior_; não fazer nova geração paga ou promoção da família bloqueada. A referência visual autorizada permanece interior_casa_d; não alterar o PNG original nem ampliar autorização de inputs de referência.

## 3. Diretrizes arquiteturais e testes a aplicar
Contrato de edifício: ID estável, lote/footprint, âncora visual, porta humana/animal e capacidade, vínculo com local interno, ações permitidas, estado de reforma, ocupantes e migração. Separar o que existe no save do acesso atual; não excluir regiões para bloqueá-las. Validar conexões, larguras por pegada, saída e retorno, espaço de espera, lotação, estado aberto/fechado e recuperação do save. Não atravessar paredes, teletransportar para simular circulação nem ficar preso.
Contrato de personagem: rig, âncora de pé, ponto de contato ferramenta, direção, modo de reprodução do clip e associação de retrato. Identidade visual constante por animação, sombras e oclusão ancoradas. Testar os dois avatares no mesmo cenário e escala, 4 direções × 7 clips, troca de ferramenta, criação, carregar save e Android. A CI é gate técnico, não aceite artístico.
Contrato social: identidade, idade elegível, residência, agenda condicionada por clima/calendário/estado social, relações, diálogo, eventos únicos. Reutilizar condições, correspondência, amizade e cenas; não criar família com aparência provisória ou crianças sem rotina. Um arco coerente primeiro.
Contrato de produção: máquina/ofício, entrada, requisitos, duração, saída, capacidade, estado e efeito visual/sonoro. Testes de transação, fila, reinício, falha e sustentabilidade. Reusar motor de condições e beneficiamento. Contratos comunitários podem exigir produção efetiva, entrega e prazo; não contar retirar/guardar como produção nova.
Com 10% de Claude: P0 integração fast-forward da base verde (se head permitir e sem trabalho local perdido), terminar avatar masc com assets reais e validar movimento/Android. P1 apenas se houver saldo: uma fatia física demonstrável de abrigo/porta e acesso, sem fabricar arte de interiores bloqueada. P2 demais sistemas por Jarbas e próxima sessão do Claude; evitar solicitar implementação integral de casamento, máquinas e expansão de mapa na mesma janela. Reconciliar integração após CI das profissões.

## 4. Fontes públicas consultadas em 11/12/2026
- https://stardewvalleywiki.com/Modding:Buildings
- https://stardewvalleywiki.com/Modding:Location_data
- https://stardewvalleywiki.com/Modding:NPC_data
- https://stardewvalleywiki.com/Modding:Schedule_data
- https://stardewvalleywiki.com/Modding:Machines
- https://stardewvalleywiki.com/Modding:Special_orders
- https://stardewvalleywiki.com/Modding:Farmer_sprite

Documentação comunitária sustenta a interpretação dos contratos, não a reprodução literal do código. Nenhum crédito PixelLab consumido. Nenhuma mudança de jogo, save, mapa ou renderer nesta branch documental. Teste no S23 pendente.