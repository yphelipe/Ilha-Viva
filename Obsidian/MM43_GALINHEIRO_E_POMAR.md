# MM43 | Galinheiro e pomar
Base exata da57fb8736f697b8db16e895c699c74dfc53981f. [Vista nativa](evidencias/mm43/base_patio_1x.png) e [zoom 2×](evidencias/mm43/base_patio_2x.png) antes de qualquer pedido. Godot 4.6.3, dia 68 às 11h15, sol, câmera (288,162), área lógica 576×324. Dois animais em circulação.

Régua executável conferida. Grade 16, protagonista 26–30 px de altura, casa 106×87, G8 90×69. Fachada de 72–100 × 64–100 px apoiada em y=128 na faixa x=272..367. Manter ovo em (18,7), ração em (19,7) e (20,7), aves em (21,7), saída (21,8). A porta humana fica livre. A árvore adulta mede hoje 42×54 e a faixa é 36–56 × 52–80. O pé de pomar1 é (440,64), colisão na célula (27,3). Toque só na parte opaca ao alcance.

H2 antes da rodada, arquitetura 6/45 e vegetação 7/30. Saldo autenticado 828,6 e reserva 300. Sem entrada reservada ou submetida entre os 471 registros. Três IDs históricos de terreno da MM33 já liquidados retornaram 404 na consulta individual. Não há listagem global de jobs no contrato usado. Dois ensaios sem gasto validados para Pixflux a um crédito por chamada. Gabarito estrutural v2 de 96 px e paletas autorais autorizadas por família, sem envio da casa ou das recusadas.

## Primeiro piloto · arquitetura
H2_abrigo_aves_mm43:sync · 1 crédito · 828,6 → 827,6. [Original sem reescala](../art_candidatos/mm43/abrigo_aves_mm43.png) 94×75, SHA-256 `25308ff48276f0fa275bb107ccbdc052e223baaaec0074334422789864e6c014`. A resposta integral permanece no arquivo H2_abrigo_aves_mm43.json. A fachada passou no tamanho e na projeção frontal. Na primeira inspeção em cena, porta e janela estão alinhadas. Telhas grandes e mais saturadas que as da casa, leitura fraca do recipiente vazio e abertura baixa que ainda precisa do detalhe de rampa do acervo. Usar apenas na avaliação, com o cocho desenhado no piloto, sem sobrepor o G8 inteiro. Nenhum aceite artístico.

## Segundo piloto · vegetação
H2_copa_citrus_mm43:sync · 1 crédito · 827,6 → 826,6. [Original sem reescala](../art_candidatos/mm43/copa_citrus_mm43.png) 46×55, SHA-256 `7cd542dd15ab4a3b8633fdb9e0b03b841e15ef07f3e8e20c6b2aab137232a6e5`. Resposta integral em H2_copa_citrus_mm43.json. A copa é assimétrica e a raiz ocupa as últimas sete linhas. Há uma ponta lateral longa e contraste forte entre sombra e folhas altas. O colo está perto de x=20, deslocado do centro da imagem. Avaliar só em pomar1 com o colo no centro do tronco físico e sombra independente. Sem promoção.

Duas chamadas síncronas, dois créditos. Arquitetura 7/45, vegetação 8/30. Saldo final conferido de 826,6, sem nova pendência no ledger. Etapa financeira encerrada.

## Checkpoint de jogo

[Percurso ativo](evidencias/mm43/rota.mp4) · [Comparações em dois tamanhos](evidencias/mm43/). Na partida automatizada de outono, o galinheiro começa com um ovo e duas aves por alimentar. A gravação da fazendeira cobre os 843 quadros de simulação, 42,15 s a 20 Hz, da saída de casa até dormir. Há leitura do slot em uma segunda simulação para conferir estoque e manhã seguinte. O teste masculino repete o percurso. Sem sessão humana. O APK conserva G8 e a árvore original. O toque na porta pega ovos sem executar a próxima ação do botão A. A rampa informa quantas aves estão dentro. As duas células de alimentação continuam separadas da porta.

A cena externa tools/quintal_mm43.gd confere os hashes e a régua. Execute com MM43_RAIZ na raiz do projeto e MM43_OUT em pasta existente. Os pares base e piloto mostram o pátio, passagem atrás do tronco, colheita, cocho servido, ampliação, chuva e noite. Os estados de teste são preparados. Só pomar1 muda. A composição usa apenas diferenças opacas entre as texturas de fruta. Ignorar pixels transparentes evita abrir furos na copa. Seis grupos diferentes, 120 pixels removidos na colheita do piloto contra 129 no ativo, sombra e pé imóveis. O respiro e a rampa são peças do acervo no ensaio. O novo vidro tem recorte próprio.

Ensaios locais com os dois avatares e recarga no dia 69, dois ovos. Lotes inicial, 70 e 80, retorno ao inicial. Teste de 48 lados com 47 livres, oeste de pomar0 bloqueado pelo galinheiro e 12 atenuações por trás. Cancelamento, repetição, uma ou nenhuma porção, crias, colisões, chuva, ovo após a entrega, semana rural e simulação prolongada passaram. O duplo toque no botão A é escopo da integração posterior de Jarbas. O acabamento dos pilotos depende da leitura de Yan.
