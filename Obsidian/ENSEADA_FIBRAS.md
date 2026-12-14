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
