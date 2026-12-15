# Rota das Mudas · #36

Integração experimental de #33 e #35 sobre acf02925, sem alterar as origens. A Casa das Mudas fica na Foz (30,59). O Entreposto da Mata fica na subida (82,16). Ambos abrem das 6h às 22h. Abra o viveiro na Travessia. Corte salicórnia na baixa, plante no tabuleiro, regue na cisterna e retire após dormir. Pese o vaso no entreposto e traga um nabo ao despacho para receber 165 moedas. O pedido fica reservado entre dias. Novo despacho no dia seguinte.

O ZIP das 17h12 foi conferido localmente, com o catálogo MM40B e a régua de 83 referências. 03, 07 e 83 orientaram o volume frontal. 26 e 33 orientaram a separação de balcões e vitrines. 24, 46, 50, 77 e as margens 62, 64 e 70 orientaram o caminho e a vegetação. Nenhum pixel externo foi incluído no jogo nem enviado como guia.

Primeiro ensaio da integração em Godot 4.6.3 com ambos os avatares. Em cada ramo independente da mesma colheita a mão e o toque lançaram um pagamento único de 165 moedas. As três colunas ao sul do balcão são válidas. O ensaio Android tem sua própria matriz, com saves gerados pela caminhada. Resultado ao final desta página.

PixelLab de 505,6 para 479,6. 26 PNGs, 21 usados, cinco descartes e dois retornos transparentes sem débito. Originais e respostas em ledger/oficios_exclusivos. Aprovação em cena significa triagem técnica pelo executor sob delegação. Não atribui aprovação pessoal a Yan.

## Como reconhecer o pedido

|Leitura|Primeiro ensaio a 1×|Revisão a 1×|
|---|---|---|
|Terra úmida e bandeja, falta uma noite|![Rega inicial](rota36/teste1/irrigada_1x.png)|![Rega](rota36/feminino/irrigada_1x.png)|
|Vaso alto, à esquerda do chapéu, pronto para levar|![Vaso inicial](rota36/teste1/muda_1x.png)|![Vaso destacado](rota36/feminino/muda_1x.png)|
|Pesagem e pedido reservado|![Só na balança](rota36/teste1/pesada_1x.png)|![Também no despacho](rota36/feminino/pesada_1x.png)|

A primeira pedra tinha juntas quase pretas e luzes azuis tão claras quanto os pratos da balança. O segundo e o terceiro ensaios de material voltaram sem pixels. A revisão reduz o contraste só da textura nova do entreposto ao montar o piso. O recibo e o PNG ficam intactos. A muda aparece no canto do despacho como indicação de reserva, sem criar uma segunda unidade no inventário. Depois da entrega, o vaso desaparece dos dois pontos e fica uma caixa lacrada até amanhã.

|Carreira|Balcão com pedido|Balcão depois de entregar|
|---|---|---|
|Vida livre|![Pedido](rota36/feminino/aguarda_1x.png)|![Entregue](rota36/feminino/remessa_1x.png)|
|História|![Pedido](rota36/masculino/aguarda_1x.png)|![Entregue](rota36/masculino/remessa_1x.png)|

As imagens com HUD são do Godot desktop. A sequência mostra o produto acima da aba, o pé à frente do painel e o corredor inferior desimpedido. A máquina fica translúcida quando o pé passa por trás. A verificação visual é do executor, sem estudo de reconhecimento com jogadores. [Imagens em dois tamanhos, incluindo o mapa](rota36/feminino) e [segunda carreira](rota36/masculino).

## A mesma câmera na integração e na revisão

As vistas fixas de tools/vistas_rota36.gd usam a base integrada 3485c07e e o mapa revisado, com HUD às 10h10, sol e chuva na subida. São poses de comparação e ficam separadas da caminhada.

|Local|Antes|Depois|Escala dupla|
|---|---|---|---|
|Praça|![Antes](rota36/antes/vila_1x.png)|![Depois](rota36/depois/vila_1x.png)|[antes](rota36/antes/vila_2x.png) · [depois](rota36/depois/vila_2x.png)|
|Foz|![Antes](rota36/antes/foz_1x.png)|![Depois](rota36/depois/foz_1x.png)|[antes](rota36/antes/foz_2x.png) · [depois](rota36/depois/foz_2x.png)|
|Margem|![Antes](rota36/antes/margem_1x.png)|![Depois](rota36/depois/margem_1x.png)|[antes](rota36/antes/margem_2x.png) · [depois](rota36/depois/margem_2x.png)|
|Curva da serra|![Antes](rota36/antes/entreposto_1x.png)|![Depois](rota36/depois/entreposto_1x.png)|[antes](rota36/antes/entreposto_2x.png) · [depois](rota36/depois/entreposto_2x.png)|
|Encosta|![Antes](rota36/antes/alto_1x.png)|![Depois](rota36/depois/alto_1x.png)|[antes](rota36/antes/alto_2x.png) · [depois](rota36/depois/alto_2x.png)|

- Flores baixas nos quintais, juncos na água, samambaias e copa bifurcada na subida. As quatro árvores deslocadas conservam seus IDs e a camada de vegetação baixa não acrescenta bloqueios. A faixa ao norte da Casa das Mudas permanece água de estuário nas duas marés.
- [Vila em uso](rota36/vila). A planta de #33 convive com o leme, o leito e a candeia de Teo, a bancada de encaixes e o estoque variado de Lúcia. [Caminhada pelos moradores](rota36/vilarev.txt). A [prova de sete dias](rota36/van2.txt) preserva milho, mel, vagens, cura e venda da broa perfumada de #35.
- [Recibos, IDs, custos e hashes](rota36/recibos.md). A caixa de perspectiva diagonal, a estufa plana e a conífera não foram usadas. A quarta rejeição parecia uma embalagem no chão e a quinta, uma floreira diagonal.
- [Vídeo contínuo da segunda manhã](rota36/percurso.mp4). A partir da ponte do Pomar, coleta do vaso enraizado, passagem pelo Rancho e pela praça, pesagem, consulta e retorno à oficina. Godot 4.6.3, 1170 × 540, 10 quadros por segundo simulado, controles programados e caminho físico, sem áudio. A quitação ocorre no quinto dia, após colher o nabo, e está nas provas de saldo.

## Regressões de integração

1. A planta histórica precisa retirar as camadas em ordem inversa. tools/planta_88.py volta a reproduzir o SHA-256 67e21e9154d48e3ee5e1aac2145c7aee5be89c33ad9344f5ab72873e442d1364. O teste não troca o hash de referência.
2. O primeiro recorte criava seis células de grama isoladas ao norte do viveiro. Duas faixas laterais as ligam à costa. A [malha exterior](rota36/novaleg.txt) tem 5.425 células alcançáveis contra 5.424 na Encosta e 50 destinos contra 48. As cinco ilhas históricas fora da rota continuam no ensaio. Salas novas acrescentam 83 e 91 células livres. O teste de legado cobre as 32 bases das duas construções e das quatro árvores, guarda inventário, ouro e progresso e repete a leitura. São posições de regressão, incluindo células anteriormente submersas, sem afirmar que eram 32 saves de jogadores.
3. O rótulo do entreposto tirava o moinho da visão geral. A visão compacta usa “Posto” e distribui os três nomes na faixa da serra sem reduzir a área de toque. [38.250 verificações](rota36/lbl5.txt). A lista e o zoom ainda apresentam o nome completo.
4. Em alcance lateral, o primeiro teste só andou até o centro. A seleção agora usa a frente de cada posto. A distância, o caminho não armazena operação de estoque. Um novo gesto após chegar é necessário. [Vida livre](rota36/r10.txt) e [História](rota36/r9.txt) partem do título, plantam e regam, aguardam a chuva e a colheita, saem e voltam, reabrem os dados e dormem até o dia 6. Seis ramificações por avatar, um despacho em cada uma. A injeção de pilha cheia é restrita à tentativa de retirada recusada e desfeita antes da colheita. O fluxo produtivo não injeta insumos.

## O que chegou à vila

O diário mantém a reserva depois de dormir e recarregar. Fora do salão mostra Entreposto da Mata, 6h–22h, 1 nabo, 165 moedas. Na sala indica o lado direito. O marcador da primeira entrega independe da data da última. Um save da primeira versão sem esse marcador usa a remessa conhecida. O vaso não cria sólido nem multiplica a recompensa. No teste inicial o caixote ocultava o vaso. Ele agora repousa na prateleira à direita da porta, junto da venda.

|Percurso com HUD|Dia 5 após pagar, sem vaso|Dia 6 após dormir e carregar|Conversa pessoal|
|---|---|---|---|
|Vida livre|![Antes](rota36/feminino/vaso_dia5_1x.png)|![Depois](rota36/feminino/vaso_dia6_1x.png)|[Lúcia](rota36/feminino/feminino_lucia.png)|
|História|![Antes](rota36/masculino/vaso_dia5_1x.png)|![Depois](rota36/masculino/vaso_dia6_1x.png)|[Lúcia](rota36/masculino/masculino_lucia.png)|

Mesmo ponto e chuva em ambos os dias, às 11h20 e 8h. A fala sobre a salicórnia entra na próxima conversa presencial comum. O registro impede a repetição mesmo após carregar. As duas rotas em Godot 4.6.3 deram 2.283 passos de simulação exterior cada, saldo 435. O jogo usa o vaso do lote, sem nova geração.

Primeira exportação de dc50cbbb, 41.504.009 bytes. A prova 49502876160 confirmou cultivo, padaria e Foz. Falhou antes de confirmar o envase. A nova prova mantém as asserções e guarda os resultados de cada região mesmo se outra falhar. O teste de retorno ao limiar recebe do Godot a posição do centro do piso, antes estimada uma linha acima.

### Diário no aparelho em paisagem simulada

A reserva do dia 2 continua no slot do dia 5. [Dentro do salão](rota36/diario/sala.png) e fora, em [16:9](rota36/diario/fora_960.png) e [19,5:9](rota36/diario/fora_1170.png). [História](rota36/diario/historia.png) e [Vida livre](rota36/diario/fora_576.png). O teste [diario_rota36.gd](../tools/diario_rota36.gd) abre os arquivos de SLOTS36 gerados no percurso. [Rótulo inteiro](rota36/diario/teste.txt), 287 px em 416 de largura lógica. Godot desktop, renderização real.

![Reserva depois de sair](rota36/diario/fora_576.png)

A regressão histórica da MM35 ainda deduzia os destinos só até a Encosta. Agora exige primeiro Casa das Mudas e Entreposto nas coordenadas corretas, confere os 48 anteriores e todas as contagens históricas. [Resultado local](rota36/mapa.txt) com 6.506 verificações do mapa, 205 da circulação, 153 de história e teste da enxada.

### Controle da segunda remessa

[Entreposto em movimento](rota36/balcao.mp4) · [registro de cliques e arrastos](rota36/balcao.txt). Captura de janela a 1170 × 540 e 12 fps. O vídeo começa no segundo 86 do registro. Carreguei no Godot desktop o mesmo slot distante fornecido ao ensaio Android. Clique no balcão, interrupção no analógico, volta à porta, rua, nova aproximação, dois cliques no balcão e A. Saldo final 435. A gravação não foi feita no emulador.

Uma prova adicional percorre oito dias desde o plantio de duas sementes, com colheitas nos dias 5 e 7. O [segundo ciclo](../tools/segunda_muda.gd) exige duas mudas produzidas em dias diferentes, dois nabos e duas entregas. O primeiro ensaio automatizado terminou uma coluna à direita da saída. O retorno agora usa o piso tocável antes de descer pelo analógico, sem alterar a porta. No dia 8, após carregar o save, o saldo é 600 (270 + 165 + 165) e resta um único vaso. Primeira remessa no dia 5, fala no dia 6, última remessa no dia 7. O aviso que ainda aparece na captura acelerada é a confirmação do segundo pagamento, cujo tempo de exibição corre em segundos reais.

|Vida livre · [registro](rota36/feminino/segunda.txt)|História · [registro](rota36/masculino/segunda.txt)|
|---|---|
|![Após duas remessas](rota36/feminino/segunda_1x.png)|![Após duas remessas](rota36/masculino/segunda_1x.png)|

[Controles, legado e economia locais](rota36/regressoes.txt). [Avaliação de primeira experiência e primeira semana da base, incluindo os limites do exercício](QA_JOGADOR_NOVATO_VETERANO.md).

### Acesso pela Mata

O teste MM21 de ida e volta passou a considerar as portas como transições para outra sala, como já faz o guia. No primeiro ensaio o algoritmo escolhia cruzar os gatilhos da Casa das Mudas e do Entreposto para encurtar a volta. O teste exige caminhar todo o trecho exterior sem entrar em salas, inclusive na chuva e na neve. A prova de portas intencional permanece na rota de cada carreira.

A mangueira 118 ficou na célula (80,17) da Mata. Em (79,15) invadia a região vizinha e em (80,15) escondia a janela da balança. [Fachada a 1×](rota36/depois/entreposto_1x.png). O ensaio histórico confere as 31 células convertidas de água em terra no viveiro, oito ao norte da divisão da MM45, o canal de 12 células bloqueadas e os quatro totais históricos. [706 verificações, migração e marés](rota36/mata.txt). [444 estados do mapa](rota36/mundo.txt).

### Inventário e confirmação em cena

A lista de regressão da mochila ainda tinha 43 entradas. O item muda_salina já tinha textura e descrição no jogo. O teste agora cobra também a 44ª entrada, quantidade, tamanho nativo 16 × 26, sigla na grade compacta e dica individual. [458 verificações locais](rota36/mochila.txt), com um aviso de âncoras no controle de teste. [Mais 20 suítes locais](rota36/adicional.txt) incluindo as estações, a cooperativa e a agenda. Repeti os dois percursos da reserva em bc65d76d. Os registros foram idênticos aos de r9 e r10. Regravei o vídeo de 619 quadros com a mangueira na posição final.

## Passagens e pátio

Revisão jogável [1e1c19a0](https://github.com/yphelipe/Ilha-Viva/commit/1e1c19a0) sobre cad1124f. A faixa junto aos barris é o acabamento de serviço da marcenaria, com 22 células no mapa. O piso de carga perde cobertura nas extremidades e acompanha uma curva de largura variável. O desgaste usa a textura PixelLab do piso sobre a própria terra da rua, calculado na montagem do mapa. Nenhuma nova colisão, mudança de terreno lógico ou geração paga. Mesmos pontos de câmera e HUD, sol às 10h10.

|Cena|Antes 1×|Depois 1×|2×|
|---|---|---|---|
|Curva e barris|![Antes](rota36/depois/entreposto_1x.png)|![Depois](rota36/acessos/entreposto_1x.png)|[Antes](rota36/depois/entreposto_2x.png) · [Depois](rota36/acessos/entreposto_2x.png)|
|Vila|![Antes](rota36/depois/vila_1x.png)|![Depois](rota36/acessos/vila_1x.png)|[Antes](rota36/depois/vila_2x.png) · [Depois](rota36/acessos/vila_2x.png)|

|Acesso|Antes|Depois|
|---|---|---|
|Trilha leste, sol às 6h|![Cerca](rota36/acessos/cerca_antes.png)|![Pedra atravessa a cerca](rota36/acessos/cerca_depois.png)|
|Toque na colcha|![Partida da entrada](rota36/acessos/cama_antes.png)|![Chegada sem dormir](rota36/acessos/cama_depois.png)|

A linha da cama mostra partida e chegada, em momentos distintos. [História](rota36/acessos/cama_historia.png) também alcança a cama. A comanda o descanso. O caminho comum mantém as portas fora da busca. Para atravessar, o toque explícito na escada ou soleira inclui o último passo da rota. O teste de janela continua separado.

### Como reproduzir

* [Diagnóstico de bordas](../tools/diagnostico_acesso36.gd) usa posições fixas. Com 7 px de erro na aproximação por baixo, o pé antes parava em y=917 na ponte e y=133 na escada. O passo agora pode deslizar para dentro do vão se o centro do pé já estiver alinhado à abertura. Cada subpasso mantém a verificação da pegada. [Medições](rota36/acessos/percurso.txt).
* [Percurso real](../tools/acessos36.gd) sai do início da carreira. Em ambas as partidas percorre a casa, a cerca e o tabuleiro do Pomar com eventos de toque e arrasto. Nos trechos de ligação usa o planejador normal do jogo. Não escreve na posição. Testa o retorno, a confirmação do sono e a retomada.
* [Teste de contato](../tools/contorno36.gd) usa posições controladas a 10, 30 e 60 Hz. Por perfil, cinco acessos, dois lados e oito desvios de 0 a 7 px totalizam 240 entradas. Outros 18 casos tentam atravessar paredes, água e cerca. Um gesto manual cancela o toque antes de chegar à escada. [Resultados dos dois perfis, migração, canal e cadência](rota36/acessos/limites.txt).
* [Filme da revisão](rota36/percurso.mp4) com 619 quadros, 1170 × 540, 10 quadros/s. É a captura no Godot desktop de uma rota contínua da segunda manhã. A prova Android usa o APK instalado no emulador e os slots gerados ao jogar.

## Validação da revisão a22e37b4

[CI completa](https://github.com/yphelipe/Ilha-Viva/actions/runs/49515983591) e [Android em modo avião](https://github.com/yphelipe/Ilha-Viva/actions/runs/49515983574) passaram. Código de jogo de 1e1c19a0, verificações e evidências em a22e37b4. O PR #37 segue em rascunho. As versões de origem foram preservadas.

* [APK ARM64 de teste, 0.1.72-debug](https://github.com/yphelipe/Ilha-Viva/actions/runs/49515983574/artifacts/16869151458) e [evidências do Android](https://github.com/yphelipe/Ilha-Viva/actions/runs/49515983574/artifacts/16869306149). APK assinado instalado no emulador API 35, perfil Pixel 5 x86_64 com suporte a ARM64, 1170 × 540, sem permissão de internet. PSS registrado de 624.186 KiB. Sem ensaio em aparelho físico. Os links são do GitHub Actions. O armazenamento recusou o download local com HTTP 403. A medição e o hash abaixo vêm do executor.
* A primeira tentativa de 1e1c19a0 abriu o jogo, mas não confirmou o toque em Vida livre. No emulador, a seleção do perfil agora usa um único contato de 120 ms sem movimento e verifica o quadro confirmado pelo Godot. Continuam obrigatórias as três seleções. A prova anterior também apontou duas falhas de teste. O perfil feminino é o valor padrão quando faltava a chave no save. O ensaio de uma região concluída continuava indevidamente para a prova do quadro da praça.
* O [ensaio Android do balcão](../tools/mudas_android.py) usa os saves da rota do Godot desktop em quatro posições por perfil. Nas duas carreiras o emulador aprova a aproximação sem consumir, cancelamento pelo analógico, saída e reentrada, retomadas antes e depois da entrega, centro e duas laterais com A e toque, inclusive toque duplo. Doze ramificações independentes. Cada entrega reduz 1 nabo a 0 e leva 270 moedas a 435 uma vez. A prova dos quatro atritos P0 foi executada no Godot desktop e na CI. Não há gravação de um jogador físico percorrendo esses quatro pontos no celular.
* A jogada local em paralelo a outras cenas falhou no critério de mais de 60 quadros de Teo com 33 observações e máximo de 4,01 px. O [teste de frequência](rota36/acessos/limites.txt) deu 112 px em 3,3 s em todas as taxas. Com o mesmo limite, [30 Hz simulados](rota36/acessos/qa30.txt) deram 96 quadros e máximo 1,13 px. Em [cadência livre isolada](rota36/acessos/qasolo.txt), 77 e 2,80 px. Ambas as jogadas locais passaram em 288 verificações, sem arte faltando. [A CI](https://github.com/yphelipe/Ilha-Viva/actions/runs/49515983591/job/152442639235) registrou 92 quadros, máximo 1,42 px e QA_FIM falhas=0, incluindo desempenho e verificação de nós em etapa separada.
* A montagem de interiores legados usa a estrutura modular quando não há alas. A prova MM34 voltou a registrar praça, visitas e porte no jogo. Foram 630 verificações locais sem erro.

### Tamanho assinado

|Base comparável|Antes em bytes|Depois em bytes|Δ MB decimal|Δ %|Destinos|
|---|---:|---:|---:|---:|---:|
|acf02925|41.373.014|41.504.009|+0,130995|+0,3166%|45 → 50|
|#35 · 1081a760|41.441.453|41.504.009|+0,062556|+0,1510%|48 → 50|
|MM48 · bafea32|40.660.407|41.504.009|+0,843602|+2,0748%|28 → 50|

SHA-256 do APK segundo o executor `95af1e9db49e945fdd34b22928f1a97139d2d16459a1d949d53b0e7466a591ca`. A auditoria identificou 21 texturas da rota em 15.488 bytes compactados, incluídas nas 182 de ofícios. O áudio permanece com 10.285.193 bytes. A diferença física inclui o empacotamento. Crescimento útil estimado de 479.876 bytes sobre MM48, faltando pelo menos 19.520.124 para o marco útil e 358.495.991 bytes físicos até 400 MB. Expansão parcial nessa métrica. Nenhum arquivo de prova foi adicionado como recurso para aumentar o peso.

Consulta final gratuita de saldo em 15/12, 479,6 créditos, ledger conciliado e nenhuma pendência local. [Recibos, originais, tamanhos e descartes](rota36/recibos.md). Sem novo débito para o pátio, acessos ou regressões.
