# Enseada das Fibras · integração experimental

Base da #32 em f3e5b7b. Sem merge. O mapa e o guia conservam os 34 destinos e ganham quatro marcações. A partir da Tinturaria siga a oeste pela ponte, com seis colunas de canal e apoio nas duas margens. A passagem tem dois tiles úteis de largura. A frente do tabuleiro e o corrimão são recortes no tamanho original do mesmo PNG. Colisão lateral pela água. O primeiro marco abre a terra e a ponte. As salas ainda não estão neste marco.

![Ponte em 1×](enseada_fibras/ponte_1x.png)
[2×](enseada_fibras/ponte_2x.png) · [Segundo protagonista](enseada_fibras/volta.png) · [Mapa](enseada_fibras/feminino_mapa_ponte_fibras.png)

Godot 4.6.3 desktop, partida nova, rota a pé de 215 passos indicados no mapa. Os dois avatares usaram o analógico nos dois sentidos, pressionaram contra os limites norte e sul, salvaram sobre as tábuas e continuaram após recarregar. O teste de mapa passou em 444 configurações, incluindo prova negativa de corte da ponte. MM40B 62/64 para continuidade da margem, 46/50 para silhuetas e 83 para volume. Sem referência comercial enviada.

Lote próprio PixelLab. A ponte de 126 × 56 e o tendal de 68 × 42 custaram um crédito cada. IDs H3_ponte_enseada_fibras:sync e H3_tendal_enseada_fibras:sync. Nove pedidos liquidados, 747,6 → 738,6. Apenas a ponte está ativa nesta primeira prova. As demais peças aguardam composição. A validação da arte é independente da CI.

## Escala e circulação · segunda prova

![Bako ao lado da protagonista](enseada_fibras/bako_2x.png)

[Escala nativa de Bako](enseada_fibras/bako_1x.png) · [Rosto](../godot/art/sprites/rosto_enseada_fibras.png) · [Bifurcação](enseada_fibras/bifurcacao_1x.png) · [Varanda](enseada_fibras/varanda_2x.png) · [Galpão](enseada_fibras/galpao_2x.png)

A cena apresenta o candidato de 22 × 30 com chapéu de palha e camisa verde. Aguarda direção antes de ampliar a marcha. Ainda falta acabamento nos telhados e cadastro da encomenda. A ativação do retrato e das fases do tendal será comprovada na próxima prova. 14 pedidos, 14 créditos, saldo 733,6. O percurso no Godot abriu as duas salas em sequência. Acesso livre em 48/48 células de cada uma. Foram 7.464 verificações de acesso em 444 configurações. A geração determinística do mapa passou a incluir a extensão no fim da compilação.

## Encomenda de Kanto · terceiro marco

Os dois protagonistas fizeram a rota no Godot 4.6.3 com o toque e o analógico. O galpão ganhou cobertura ventilada e venezianas. A casa recebeu um alpendre e uma cobertura de palha. A bifurcação e o interior abaixo substituem a apresentação preliminar como referência do ensaio.

![À esquerda a casa e à direita o galpão](enseada_fibras/bifurcacao_1x.png)
[2×](enseada_fibras/bifurcacao_2x.png) · [Varanda na chuva](enseada_fibras/varanda_2x.png) · [Pedido](enseada_fibras/kanto_0_2x.png) · [Diário após a recarga](enseada_fibras/feminino_diario.png)

|Colheita|Rebrota|
|---|---|
|![Junco nativo](enseada_fibras/junco_1x.png)|![Corte](enseada_fibras/broto_1x.png)|

### Galpão de secagem
![Sem carga](enseada_fibras/vazio_1x.png)
![Úmido](enseada_fibras/umido_1x.png)
![Pronto](enseada_fibras/pronto_1x.png)

### Casa de trançado
![Aula](enseada_fibras/bako_5_1x.png)
![Faixa](enseada_fibras/faixa_1x.png)
![Recompensa](enseada_fibras/kanto_8_1x.png)

[Segundo protagonista na entrega](enseada_fibras/masculino_entrega.png) · [Recibos, hashes e vistas](../ledger/enseada_fibras.json)

### Limites da prova

- #32 em f3e5b7b, APK assinado de 40.997.941 bytes. Preservados os 34 destinos anteriores. Mais quatro destinos e as duas paradas de leitura perfazem 40 alvos no guia. Foram convertidas 339 células de mar. A busca desde o início passou de 5.068 para 5.320 células externas alcançáveis no perfil inicial, +252, sem perda de nenhuma anterior. Mais 96 células livres dentro das salas. O teste desmonta a expansão e compara o SHA-256 do mapa da #32 antes de reconstruir o histórico.
- Uma encomenda recorrente, sete interações em três dias. No quarto dia a proposta retorna. Dois salvamentos intermediários nas salas, recarga na ponte e após pagamento. Repetição do botão A e da confirmação, inventário sem espaço para a troca e sequência de datas incompleta foram testados. A rota preserva a bandeja do cais e as ações de tintura. O lote de junco permanece na encomenda até a troca e não cria itens vendáveis avulsos.
- 18 originais de 18 pedidos síncronos de um crédito, 747,6 → 729,6. As duas rotas registraram as 18 texturas em nós visíveis no enquadramento. A verificação não equivale a aprovação visual. Bako percorre a sala com pausas entre os cestos e o posto de ensino. A pose piloto ainda se desloca sem ciclo de pernas enquanto aguarda autorização para a animação.
- CI anterior detectou reconstrução incompleta e o prefixo do retrato. A rota foi incorporada ao gerador de mapa e o arquivo do retrato passou a seguir o catálogo sem alterar os pixels. As asserções originais continuam ativas. Para reprodução local com Godot importado, execute `bash tools/qa_fibras.sh feminino masculino` e `python3 -B tools/auditar_fibras.py qa_out/fibras feminino`.

## Bako em movimento e partida da integração

Jarbas, na direção delegada, aprovou o corpo de 9d80d14 para direções e caminhada após revisão em 1× e 2×. Aceite restrito a esse uso. A revisão final do bairro e do movimento continua em aberto.

|Partida salva em f3e5b7b|Mesma partida após abrir a Enseada|
|---|---|
|![Antes](enseada_fibras/antes_1x.png)|![Depois](enseada_fibras/depois_1x.png)|
|[Antes 2×](enseada_fibras/antes_2x.png)|[Depois 2×](enseada_fibras/depois_2x.png)|

[Travessia de ida e volta, 177 quadros](enseada_fibras/ponte.mp4). O save de 100/42 vem de uma caminhada na #32. SHA-256 do save `1e8610b4948ba4875c416271df7c01fe7b3c6b240d4813b478b8017ccfb9d8c9`. O teste em tools/prova_ponte_legado.gd reabre a mesma partida no jogo expandido, atravessa até 85/42 e volta até 101/42.

![Bako a caminho dos cestos](enseada_fibras/p_bako_west_04_1x.png)
[2×](enseada_fibras/p_bako_west_04_2x.png) · [Rosto](enseada_fibras/p_bako_2x.png) · [Cestos](enseada_fibras/p_bako_north_2x.png) · [Movimento em tempo de simulação, 250 quadros](enseada_fibras/bako.mp4). Ambos os vídeos são de Godot desktop com HUD.

O olhar acompanha quem se aproxima. Nos intervalos, Bako se volta para os cestos, para a entrada e para o próximo posto. O rosto fica mais escuro de perfil sob a aba. O movimento usa a distância efetiva e a ida reutiliza o ciclo oeste espelhado. A mão aparente muda de lado. A sombra acompanha o pé. O teste observa as nove poses, mede a linha de apoio de cada quadro no alfa, exige os cinco quadros em cada sentido e confere a posição do personagem a 1× e 2×.

|Pedido PixelLab|Resultado|Custo|Saldo|
|---|---|---:|---:|
|18 primeiros pedidos|18 fontes vistas nos percursos|18|729,6|
|c044dd9a-1f1f-4f4a-8b6f-a4b880525c0f|8 direções. Norte, leste e oeste em jogo. Frente original preservada. Quatro diagonais e uma frente fora do pacote|1|728,6|
|915fe4a3-1bb2-49fe-84f3-8f586894fe42|8 quadros leste descartados. A fibra no chão confundia o apoio|1|727,6|
|93a52514-7724-4b10-b569-4447ea7c4e9b|9 quadros oeste. 00, 01, 04, 05 e 06 têm 30 px úteis. Os outros quatro chegaram a 31 e ficaram fora|1|726,6|

43 PNGs recebidos em 21 pedidos. 26 fontes no jogo, 12 descartes e 5 reservas externas. O gabarito de Bako tem apenas margem transparente e não entra na contagem. Os dois percursos do Godot localizaram todas as 26 fontes em tela. A verificação separada de estados conferiu 14 sequências válidas, 114 lacunas inválidas, oito tentativas de carregar dados inconsistentes e 1.200 passos simulados com bloqueio humano.

### Regressões encontradas

O mapa compacto agora dá prioridade ao Secador e abrevia os nomes da Enseada apenas na visão geral. O roteiro de rótulos passou em 16.854 verificações. A prova da costa retira os 27 objetos e recupera os pisos da #32 antes de reconstruir as versões anteriores. O guia sem os obstáculos iniciais passou de 5.208 para 5.466 células externas, sem perda dos caminhos da #32. A diferença para a busca de 5.320 é o tratamento dos obstáculos. O percurso do Cabo mede agora a malha expandida.

O [Android intermediário de 9d80d14](https://github.com/yphelipe/Ilha-Viva/actions/runs/49335558813) reabriu o galpão e retirou o feixe por toque em modo avião. APK 40.997.941 → 41.051.569 bytes, +0,053628 MB físicos e +28.552 bytes úteis. 18 CTEX em 17.286 bytes ZIP. Esse pacote antecede o ciclo de Bako.
