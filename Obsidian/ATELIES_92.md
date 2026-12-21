# Ilha Viva • Ateliês e vida nas margens • v92

[Vídeo em movimento](atelies92/visita.mp4) · [Folha de desenhos próprios em tamanho nativo](atelies92/desenhos.png) · [Inventário por função e dimensões](COBERTURA_92.md) · [PNG, quadros e hashes](../ledger/Cobertura_Atelies.csv)

## Primeira entrega em cena

À esquerda, jogo da v91 em 9c1dd173. À direita, v92. Godot 4.6.3 com HUD, 585 × 270 em cada metade. Abrir a imagem em tamanho original. A câmera, o pé da protagonista, o dia, a hora, o clima, a maré, a luz e o zoom coincidem nos [32 pares](atelies92/r92.csv). Cada linha registra nome, avatar, dia, hora, clima, maré, célula X/Y, direção, câmera X/Y, zoom, cor da luz e resolução. Poses controladas para comparação. As caminhadas e reaberturas têm provas próprias.

![Enseada de dia](atelies92/secagem610.png)
![Aula e nicho de Bako](atelies92/sala_trancado610.png)
![Cabo ao escurecer](atelies92/tinturaria1250.png)

| Vista | 10h10 | 20h50 | Ensaio intermediário → acabamento |
|---|---|---|---|
| Régua da casa | [Dia](atelies92/casa610.png) | [Noite](atelies92/casa1250.png) | [Casa e interior na primeira linha](atelies92/desenhos.png) |
| Trançado | [Dia](atelies92/trancado610.png) | [Noite](atelies92/trancado1250.png) | [Revisão](atelies92/ajuste_trancado610.png) |
| Aula e nicho | [Dia](atelies92/sala_trancado610.png) | [Noite](atelies92/sala_trancado1250.png) | [Revisão](atelies92/ajuste_sala_trancado610.png) |
| Secagem | [Dia](atelies92/secagem610.png) | [Noite](atelies92/secagem1250.png) | [Revisão](atelies92/ajuste_secagem610.png) |
| Reserva e varal | [Dia](atelies92/sala_secagem610.png) | [Noite](atelies92/sala_secagem1250.png) | [Revisão](atelies92/ajuste_sala_secagem610.png) |
| Tinturaria | [Dia](atelies92/tinturaria610.png) | [Noite](atelies92/tinturaria1250.png) | [Revisão](atelies92/ajuste_tinturaria610.png) |
| Salão de Kanto | [Dia](atelies92/sala_tinturaria610.png) | [Noite](atelies92/sala_tinturaria1250.png) | [Revisão](atelies92/ajuste_sala_tinturaria610.png) |
| Beneficiamento | [Dia](atelies92/beneficio610.png) | [Noite](atelies92/beneficio1250.png) | [Revisão](atelies92/ajuste_beneficio610.png) |

- **Trançado**. Cobertura de latânia atada, varanda, cestos apoiados e porta centralizada no vão de x40 da imagem. Contraste frio entre tear e lambril. A passagem à bancada do nicho continua livre.
- **Secagem**. A empena antiga deixava um buraco escuro. Agora o lanternim descarrega nos dois panos do teto, as venezianas têm ferragens, travessa e folhas separadas. A exposição muda com o junco. Porta x56. O varal interno usa ganchos acima dos feixes e deixa o corredor transversal livre.
- **Tinturaria**. Porta x37, amostras na vitrine, sombra do bastidor e quina iluminada da empena. A sala ganhou piso lavável, cuba, canteiro com pá, tear e potes. A produção e a passagem lateral a Kanto continuam nas posições anteriores.
- **Beneficiamento**. Reforma da cabana da estrada, porta x38, reboco de cal, chaminé, balcão de compotas e caixas sob a bancada. O teste flagrou a prévia antiga com os dois avatares. Corrigida a chave da obra em projetos_propriedade.json. [Prévia e entrega](atelies92/projeto.png) · [Serviço aberto por A](atelies92/balcao.png). A frente ocupa as duas células 45 e 46 da linha 9. O balcão continua disponível. Após a reforma também se pode entrar.

## Da cabana à Casa de Beneficiamento

[Percurso em movimento](atelies92/conservas/percurso.mp4) · [Veneziana fechada e junco exposto](atelies92/conservas/veneziana.png)

![Sala de Beneficiamento](atelies92/conservas/feminino_sala_dia.png)
![Produto pronto](atelies92/conservas/masculino_pronto.png)

| Rota | Balcão externo | Sala | Em produção | Noite | Retirada |
|---|---|---|---|---|---|
| [História](atelies92/conservas/feminino.csv) | [A](atelies92/conservas/feminino_balcao.png) | [Entrar](atelies92/conservas/feminino_sala_dia.png) | [Tacho](atelies92/conservas/feminino_preparo.png) | [Luz](atelies92/conservas/feminino_sala_noite.png) | [Fubá](atelies92/conservas/feminino_pronto.png) |
| [Vida livre](atelies92/conservas/masculino.csv) | Testado | [Entrar](atelies92/conservas/masculino_sala_dia.png) | [Tacho](atelies92/conservas/masculino_preparo.png) | [Luz](atelies92/conservas/masculino_sala_noite.png) | [Fubá](atelies92/conservas/masculino_pronto.png) |

Na v91 e em e0085fdf só existia o serviço ao ar livre. Não havia um interior anterior para fotografar. A nova planta de 16 × 11 células tem duas bancadas, um vão contínuo para o anexo de retirada e uma saída dupla. A faixa escura que cortava o piso durante o ensaio saiu. O botão de processamento agora aguarda o fim do toque para reconstruir a lista. A veneziana da Secagem libera a vista das fibras. A iluminação da Secagem e da Tinturaria usa as novas dimensões. Os 32 pares foram recompostos com as mesmas câmeras.

No teste, as duas carreiras começam com obra pronta e recebem três milhos para isolar o serviço. Toque na parte alta da porta, nas duas bancadas e no posto lateral. Um toque distante aproxima e o próximo abre. Duas reaberturas pelo título, antes e depois de recolher os dois fubás, preservam a fila e o estoque. Dia e hora controlados. O vídeo tem 326 quadros a 20 Hz de simulação, com cortes de menu e avanço controlado do relógio. A prova do salão em tools/qa_atelies.gd cobre os quatro produtos, as duas posições de cada lote e a recusa de saves sem obra ou fora do piso.

O primeiro vídeo abaixo documenta e0085fdf, antes da correção de luz e da veneziana.

[Filme](atelies92/visita.mp4) de 30,65 s, 613 quadros do Godot a 20 Hz. Uma coluna preta à direita completa a largura par do vídeo sem ampliar pixels. São seis tomadas com início controlado. Libélula na Nascente, nectarínia na Mata, mariposa na Vila à noite e andorinha no Litoral ocupam 84 quadros cada. Aos 16,8 s a protagonista caminha do Trançado até Kanto pela ponte. Aos 25,75 s retorna à Secagem à noite. [Limites das tomadas de caminhada](atelies92/trechos.csv). O guia caminha na célula diante da porta, um passo ao sul da soleira. Usar a própria soleira como destino automático falhou na primeira gravação porque ela requer interação explícita.

## Trabalho e retomada

Os dois percursos duram quatro dias simulados cada. A mesa de Bako, o tendal e a tinturaria usam as regras existentes. Na auditoria da Enseada, cada avatar encontrou 30 recursos distintos em cena, 17 deste lote e 13 preservados.

| Avatar | Chegada | Tendal | Trançado | Tinturaria |
|---|---|---|---|---|
| feminino | [Ponte](atelies92/feminino_bifurcacao_1x.png) | [Vazio](atelies92/feminino_vazio_1x.png) [Úmido](atelies92/feminino_umido_1x.png) [Pronto](atelies92/feminino_pronto_1x.png) | [Faixa](atelies92/feminino_faixa_1x.png) | [Porta](atelies92/feminino_fachada_1x.png) [Pétalas](atelies92/feminino_fase2_1x.png) [Tecido](atelies92/feminino_fase5_1x.png) |
| masculino | [Ponte](atelies92/masculino_bifurcacao_1x.png) | [Vazio](atelies92/masculino_vazio_1x.png) [Úmido](atelies92/masculino_umido_1x.png) [Pronto](atelies92/masculino_pronto_1x.png) | [Faixa](atelies92/masculino_faixa_1x.png) | [Porta](atelies92/masculino_fachada_1x.png) [Pétalas](atelies92/masculino_fase2_1x.png) [Tecido](atelies92/masculino_fase5_1x.png) |

## Oito locais nas quatro estações

Uma espécie ou conjunto de plantas por ponto de observação. Os 32 pares sazonais comparam o estado intermediário com as fachadas já alteradas e a revisão com plantas, visitantes e barra de ferramentas. [Posições e luz](atelies92/r92est.csv). Ao revisar os primeiros enquadramentos, afastamos os apoios da copa da Mata, árvore da Serra, cerca do Vale e palmeira do Manguezal. Sem colisões novas na forração.

| Região | Dia e noite desde v91 | Primavera | Verão | Outono | Inverno |
|---|---|---|---|---|---|
| Fazenda | [Dia](atelies92/pomar610.png) [Noite](atelies92/pomar1250.png) | [Dia 11](atelies92/pomar_11.png) | [Dia 39](atelies92/pomar_39.png) | [Dia 67](atelies92/pomar_67.png) | [Dia 95](atelies92/pomar_95.png) |
| Vila | [Dia](atelies92/vila610.png) [Noite](atelies92/vila1250.png) | [Dia 11](atelies92/vila_11.png) | [Dia 39](atelies92/vila_39.png) | [Dia 67](atelies92/vila_67.png) | [Dia 95](atelies92/vila_95.png) |
| Nascente | [Dia](atelies92/moinho610.png) [Noite](atelies92/moinho1250.png) | [Dia 11](atelies92/moinho_11.png) | [Dia 39](atelies92/moinho_39.png) | [Dia 67](atelies92/moinho_67.png) | [Dia 95](atelies92/moinho_95.png) |
| Mata | [Dia](atelies92/mata610.png) [Noite](atelies92/mata1250.png) | [Dia 11](atelies92/mata_11.png) | [Dia 39](atelies92/mata_39.png) | [Dia 67](atelies92/mata_67.png) | [Dia 95](atelies92/mata_95.png) |
| Serra | [Dia](atelies92/serra610.png) [Noite](atelies92/serra1250.png) | [Dia 11](atelies92/serra_11.png) | [Dia 39](atelies92/serra_39.png) | [Dia 67](atelies92/serra_67.png) | [Dia 95](atelies92/serra_95.png) |
| Vale | [Dia](atelies92/vale610.png) [Noite](atelies92/vale1250.png) | [Dia 11](atelies92/vale_11.png) | [Dia 39](atelies92/vale_39.png) | [Dia 67](atelies92/vale_67.png) | [Dia 95](atelies92/vale_95.png) |
| Manguezal | [Dia](atelies92/mangue610.png) [Noite](atelies92/mangue1250.png) | [Dia 11](atelies92/mangue_11.png) | [Dia 39](atelies92/mangue_39.png) | [Dia 67](atelies92/mangue_67.png) | [Dia 95](atelies92/mangue_95.png) |
| Litoral | [Dia](atelies92/litoral610.png) [Noite](atelies92/litoral1250.png) | [Dia 11](atelies92/litoral_11.png) | [Dia 39](atelies92/litoral_39.png) | [Dia 67](atelies92/litoral_67.png) | [Dia 95](atelies92/litoral_95.png) |

## Interface

Comparação imediatamente antes e depois das alterações de interface no dia 61. O painel de teste monta dois animais de cada espécie e alterna o estado da conversa. Os textos continuam visíveis e as moedas permanecem iguais ao fechar as abas.

| Estado | Dia | Noite |
|---|---|---|
| Controle | [Dia](atelies92/controle610.png) | [Noite](atelies92/controle1250.png) |
| Mochila | [Dia](atelies92/mochila610.png) | [Noite](atelies92/mochila1250.png) |
| Amigos | [Dia](atelies92/amigos610.png) | [Noite](atelies92/amigos1250.png) |
| Aves | [Dia](atelies92/aves610.png) | [Noite](atelies92/aves1250.png) |
| Gado | [Dia](atelies92/gado610.png) | [Noite](atelies92/gado1250.png) |

## Consulta visual privada e decisões

Reencontrar os anexos na conversa **Configurar Ilha-Viva**, nas mensagens de Yan com os três ZIPs e com as dez partes. Os detalhes de remontagem constam no [checkpoint](00_CHECKPOINT.md). A conferência de volume exclui diretórios e preserva nomes e multiplicidades. Os 3.702 caminhos e o CRC dos três arquivos conferem com o inventário. Os 24 PNGs de engenharia foram abertos, em 14 dimensões. São elementos de lançamento, incluindo ícones em resoluções distintas. Configuração contém 78 bibliotecas entre 83 arquivos e não tem arte de cenário. Nenhum conteúdo desses pacotes foi executado.

Foram lidas como dados as 1.019 Texture2D Android XNB com LZ4. As dimensões físicas da superfície RGBA coincidem com o CSV nos 44 tamanhos. As seis entradas visuais marcadas repetem exatamente os bytes das respectivas origens. Os outros 27 registros marcados são dados, dicionários e uma fonte. Decodificar e medir a superfície não equivale a revisar todos os desenhos.

**Folhas efetivamente abertas lado a lado, em privado, sem escala.**

| Fonte | Leitura | Decisão aplicada |
|---|---|---|
| Buildings/Mill e recortes de Maps/townInterior, Maps/walls_and_floors e TileSheets/furniture_2 | Espessura de balcões, recuo do piso e leitura lateral de utensílios. | Na sala nova, potes, pratos de cobre e balança têm espaços próprios. O estoque em andamento e os quatro produtos ocupam camadas separadas do piso. |
| Buildings/Beach Cabin, Plank Cabin, Stone Cabin, Shed, Coop, Barn, Well e trecho de houses | Nas cabanas, 256 × 128 contêm três frentes de 80 × 112. Há margens transparentes e partes separadas para acesso nos abrigos. Telhas com quinas e sombras internas mais suaves que a silhueta. | Comparar a porta e o volume útil com casa_d. Preservar quatro arquivos com pivôs próprios, dar apoio ao lanternim, juntas coloridas às telhas, sombra sob o balcão e sob a palha da varanda. |
| Maps/farmhouse_tiles e trecho de TileSheets/furniture | Parede, quina de piso e objetos têm módulos distintos. O objeto tem frente, tampo e sombra de apoio. | Pisos de tamarindo, ripas drenantes e lajota separam as salas. Bancada de semear com utensílio, corda na parede e objetos distintos no nicho. Estados sobrepostos ao equipamento, sem mudar os obstáculos. |
| Maps/spring, summer, fall e winter_outdoorsTileSheet, recortes de 400 px da área útil | Bordas fragmentadas e transformação do volume e da folhagem com o clima. | Oito posições com porte, folhas, sementes e cobertura distintos. Troca de textura ao mudar a estação, sem multiplicar o número de instâncias. |
| TileSheets/critters e trecho de tools | Várias tiras com espaçamentos diferentes e ícones agrupados por uso. | Quatro folhas horizontais de 88 × 20. Uma linha de quatro poses de 22 × 20, da esquerda para a direita, retorno de 3 a 0. O centro fica no corpo em voo. Asa da nectarínia dobra na recuperação. A cauda bifurcada distingue a andorinha. O voo desvia do chapéu. Sete ferramentas independentes de 20 × 20. |
| Characters e Portraits de Willy, Pierre e Clint | Quatro colunas de poses em células de 16 × 32 no início das folhas de corpo. Retratos em duas colunas de 64 × 64, inclusive vazios. | Manter o elenco e a marcha já existentes. Criar seis bustos locais 30 × 31 para o espaço de Amigos, com luz no ombro e expressão associada à conversa daquele dia. |
| Animals/Brown Cow e White Chicken | Nas primeiras quatro fileiras de quatro poses a base alfa toca a última linha de cada célula, 32 × 32 e 16 × 16. A ordem de reprodução não se deduz de uma imagem estática. | Quatro ícones de manejo 22 × 22, com apoio dos pés da ave e sinal de alimentação. A marcha das criações não foi redesenhada. |

Também foram vistas as 83 referências de cena em prancha. Em tamanho original foram abertas 01, 04, 07, 37, 41, 51, 75, 78 e 83 para esquadrias, entrada, expressões, setores, circulação e volumes. A referência de traço local é casa_d e interior_casa_d. Houve correção de sufixo duplicado no leitor temporário de comparação e nova montagem das quatro pranchas privadas. Sem importar as imagens de referência no projeto.

**Alcance do inventário.** A tabela associa os 261 PNGs locais a 35 referências por função, incluindo associações históricas feitas nesta revisão. Restam 1.002 entradas visuais únicas sem associação. O catálogo inclui folhas de dados, objetos e elementos sem equivalente obrigatório na ilha. Os demais registros e trechos sem inspeção visual servem só como índice de cobertura. O conjunto de 261 arquivos preserva integralmente os 176 anteriores. Não há certificação de uso individual de todos os 176. Faltam pelo menos 2.739 desenhos para a meta de 3.000 aplicados. Os 16 quadros das quatro animações contam como quatro arquivos.

## Provas e limites

- Godot desktop 4.6.3 com vídeo em janela virtual e lógica em execução sem janela. Dez rotas, dois sentidos, dois protagonistas e dois controles deram 80 travessias com 32 recargas. Sul com 50 destinos. Soleiras de 19 salas, 156 trocas e seis recusas esperadas. Teste de propriedade com 20 alvos e 24 trocas. Nove interiores de dia e à noite por protagonista.
- Limites da Enseada com 14 casos válidos, 114 recusas e oito retomadas. Prova de ponte, Bako e Kanto nos dois avatares. São percursos instrumentados, não uma sessão livre com uma pessoa.
- 110 verificações de estado animal, 47 idades de horta, 37 ícones da feira, 45 copas em 295 posições. Quatro portas, 32 floradas e quatro visitantes verificados por tools/qa_atelies.gd. Procedência, escala, contorno, inventário e fila passaram localmente.
- Para reproduzir, importar godot no Godot 4.6.3. Usar pastas de save isoladas em XDG_DATA_HOME. As provas tools/vistas_atelies.gd, vistas_beneficio_92.gd, vistas_estacoes_92.gd e filme_atelies.gd recebem OITO_OUT. painel_atelies.gd recebe M10_OUT. Resolução 585 × 270, ROTA_AVATAR=feminino, ROTA_CONTROLE=analogico e --fixed-fps 20. Rotas de jogo em tools/qa_rotas_oito.sh, qa_fibras.sh e rota_tinturaria.gd.
- Origem das peças desta versão em tools/desenho_atelies.py e ledger/arte_local.json. Custo zero. Nenhuma chamada ao PixelLab. Saldo histórico de 1,6 crédito sem consulta ao vivo. O APK, a CI e a validação Android desta revisão terão resultados no [PR 42](https://github.com/yphelipe/Ilha-Viva/pull/42). Sem teste físico ou aceite artístico atribuído a Yan.

## Pacote e revisão de apoio

O [APK ARM64 de a05664d4](https://github.com/yphelipe/Ilha-Viva/actions/runs/50893212693/artifacts/17479341305) passou pela abertura e pelo percurso inicial no emulador API 35 com tradução ARM64. [Evidência da execução](https://github.com/yphelipe/Ilha-Viva/actions/runs/50893212693/job/157094487008). O pacote sem permissão de internet foi de 42.228.269 para 42.369.940 bytes (+0,141671 MB, +0,3355%). Aumento comprimido de 43.974 bytes de arte, 2.510 de dados e 4.872 de scripts. Áudio sem alteração. A verificação de 260 texturas locais e a do celeiro em separado cobrem os 261 registros. SHA-256 do APK `973ea5a91e6738511d8d841cf70c344ed37c58b0e92c732eea9f3c837c1b379a`.

Na etapa MM34-H, reproduzimos três falhas na prova antiga da Tinturaria. A v92 substituiu o recorte inferior de 122 × 40 por uma textura única de 122 × 87. A regressão agora exige a textura certa sem recorte, o contato opaco na linha final, a origem local (1587, −87), a sombra em (1648, 0) e a soleira no pixel de mundo (1624, 656). Passaram 3.590 verificações de apoio e 3.925 de composição localmente. A revisão dessa prova está em scripts/tests, excluído da exportação. O executável testado continua sendo o de a05664d4.
