# M10 · Da mercearia ao primeiro pasto

**Revisão posterior a 2dd63507.** Ver o [novo celeiro e a marcha da zebu](M10_CELEIRO_E_PASSADA.md). O celeiro, as poses e o saldo descritos abaixo são históricos.

[PR 42, CI, APK e medições finais](https://github.com/yphelipe/Ilha-Viva/pull/42) · [Implementação 131d8c8f](https://github.com/yphelipe/Ilha-Viva/commit/131d8c8fe0011378e621d6e19f4a00b2b6fdce37) sobre e15759b7 e [retorno ao celeiro e987a48f](https://github.com/yphelipe/Ilha-Viva/commit/e987a48f9f9f698700314773f0d5aac364865623).

## Como jogar

Na mercearia, chegue ao balcão da Lúcia de manhã. Use a mão e avance até os animais. Toque no ícone ou na linha para consultar. A ficha traz movimento, nome, preço, saldo, diferença ou troco, data de chegada, ração diária, abrigo, reservas e lugares livres. Mesmo sem dinheiro ou celeiro, dá para abrir a ficha e descobrir o que falta. A ampliação e o celeiro continuam com Bento.

**Cancelar** volta à loja sem alterar a partida. **Pagar** reserva o lugar e salva a compra. O recibo só tem uma saída, afastada do botão de pagamento. Durma e confira os avisos ao amanhecer. Procure a ave no terreiro e a zebu no pasto da campina leste. A loja continua vendendo ração à parte. O catálogo da estrada usa a mesma proteção.

[Filme da compra até o pasto](producao/m10/compra_ate_pasto.mp4) · [Dois avatares, animações e poleiros](producao/m10/poleiros_e_pasto.mp4) · [Percursos em PNG](producao/m10/carreira/). Godot 4.6.3 no desktop a 20 passos/s, sem trilha adicionada. O primeiro filme reproduz a partir do próprio save ao balcão, com ampliação inteira de 2× para o vídeo. PNGs na resolução lógica, sem ampliar. O segundo filme é o ensaio dirigido de lotação.

## Mesmo balcão, mesmo toque, mesma manhã

A M09 descontava 300 já no primeiro toque. Outro toque podia contratar uma segunda ave. Na M10, a cotação é conferida novamente antes de pagar. O teste de falha de gravação exige restituição de saldo, estoque, fila e progresso. A quantidade livre desconta pintinhos, ovos em incubação, gestação e encomendas. O jogador pode comprar mais de um animal voltando à ficha e confirmando uma nova cotação.

| M09 | M10 |
| --- | --- |
| ![Antes de escolher](producao/m10/antes/lista.png) | ![Lista com os dois animais](producao/m10/depois/lista.png) |
| ![Após o toque, 1352](producao/m10/antes/galinha.png) | ![Após o toque, 1652](producao/m10/depois/galinha.png) |

| Primeiro pedido pago | Próxima escolha |
| --- | --- |
| ![Galinha paga](producao/m10/carreira/feminino_recibo_galinha.png) | ![Prévia da zebu](producao/m10/carreira/feminino_previa_zebu.png) |
| ![Dois destinos no amanhecer](producao/m10/carreira/masculino_amanhecer.png) | ![Mimosa ao alcance](producao/m10/carreira/masculino_pasto.png) |

## Dinheiro e passagem de dia

Em História com a protagonista e em Vida Livre com o protagonista, dificuldade clássica, cada partida começa no menu com 250 moedas. A primeira volta rende 20. Dez remessas de 133 laranjas no total rendem 3.506 moedas. Das 3.776, saem 600 da ampliação, 288 de madeira, 336 de pedra e 900 do celeiro no lote sul A. Durante as vendas, corrigimos também a troca do botão da caixa no meio do toque. Agora a linha mantém o foco ao mudar quantidades.

| Momento | Moedas | Galinha | Zebu |
| --- | ---: | --- | --- |
| Dia 71, antes e após cancelar | 1.652 | 6 vagas | 2 baias |
| Toque duplo ao confirmar a galinha | 1.352 | 1 reserva | 2 baias |
| Toque duplo ao confirmar a zebu | 252 | 1 reserva | 1 reserva |
| Reabrir antes de dormir | 252 | nenhuma entregue | nenhuma entregue |
| Dia 72, amanhecer e segunda reabertura | 252 | 1 ave, saída (21,8) | 1 dona de baia, Mimosa no pasto |

Foram 6.652 passos em cada carreira, com 988 toques em História e 986 em Vida Livre. Os controles são automatizados por eventos de toque e analógico na cena. Nada de criar saldo, animais, obras ou itens neste percurso. Os arquivos da véspera e de depois da entrega da M09 também foram relidos em um ensaio separado com quatro saves de limite, dois por perfil.

## Limites em cópias separadas

[Sete fichas](producao/m10/limites/) em 480×270 e 585×270. Para tornar reproduzíveis os extremos de saldo e lotação, a prova de interface altera exclusivamente a cópia de ensaio. Ela mede texto e botões, compara o save antes e depois de cancelar e tenta pagar duas vezes pelas últimas vagas. O ensaio de estado cobre 110 verificações, inclusive oferta vencida e falha de gravação.

| Sem moedas | Última baia |
| --- | --- |
| ![Faltam cinquenta](producao/m10/limites/480_galinha_saldo.png) | ![Última vaga](producao/m10/limites/585_zebu_ultima.png) |

## Apoios e visibilidade

O galinheiro ampliado abrigava as aves 5 a 8 na parede. A trave de baixo mantém as primeiras quatro e as duas laterais recebem os outros pares. As patas ficam no apoio ao andar, respirar e bicar. A copa que cobre um animal de manejo cede apenas de perto, inclusive no cocho. Os troncos mantêm colisão.

| M09 | M10 |
| --- | --- |
| ![Aves fora da trave](producao/m10/antes/feminino_poleiro_8.png) | ![Três traves ocupadas](producao/m10/depois/feminino_poleiro_8.png) |
| ![Animal atrás da bananeira](producao/m10/antes/masculino_campina_065.png) | ![A copa cede](producao/m10/depois/masculino_campina_065.png) |

Na revisão abrimos os originais do ZIP de 83 vistas. 03, 48, 51, 52 e 67 orientaram escala, abrigo e pátio. 11, 29, 41, 58 e 61 ajudaram a comparar densidade e leitura com a [casa do jogador](producao/m05/depois/varanda610.png). A Wiki devolveu HTTP 403. A referência de jornada foi [Obras](REFERENCIA_JORNADA.md#obras). A prévia apresenta os sprites já usados pela fazenda com pixels inteiros. O zebu no slot usa a região visível de 27×26 da pose frontal. Galinha 11×12 e cascos da zebu na linha 44 das 36 poses. [Procedência e medições de 38 arquivos](producao/m10/medidas.json). O manifesto mantém os estados históricos, inclusive os registros de candidato da ave e da zebu já em jogo. A revisão técnica não altera esse aceite. PixelLab ao iniciar 152,6 créditos, nenhum pedido ou débito nesta missão. Sem arquivos novos de arte ou áudio.

## O caminho à baia depois da entrega

[Vídeo da última curva até a baia](producao/m10/recolhimento.mp4) · [Caminhada em ambas as carreiras](../tools/recolher_m10.gd) · [Desvios e lotes](../tools/corredor_m10.gd)

Depois da primeira prova prolongamos o dia 72 até 1h59. Em 7d5aeb80, Mimosa constava corretamente no save e podia ser escovada de manhã. Mesmo assim, à noite não saiu da campina. Para começar a andar, a busca tentava alinhar os cascos ao centro da célula, sobre outra zebu. Havia ainda um problema de tempo. Das 20h30 até o fim do dia cabiam 924 px de caminhada. O trajeto real ultrapassa essa distância.

A saída agora depende da distância até o lote. As passadas continuam a 14 px/s. Quando o centro está ocupado, o percurso começa nos cascos. Um desvio diagonal só é permitido no pasto, com verificação da pegada ao longo do segmento. O pátio permite contornar a outra baia ocupada. O menu de manejo distingue campina, caminho e celeiro.

| 7d5aeb80, às 21h10 | Correção, às 21h10 |
| --- | --- |
| ![Sem retorno](producao/m10/antes/feminino_baia.png) | ![Ao lado do portão](producao/m10/depois/feminino_baia.png) |
| ![Antes, Vida Livre](producao/m10/antes/masculino_baia.png) | ![Depois, Vida Livre](producao/m10/depois/masculino_baia.png) |

Mesma câmera, personagem em (8,34), outono nublado, relógio do jogo. Com ambos os avatares, uma única entrada na baia (11,32), 984,3 px do limite da campina ao repouso em 70,75 s, 4.017 atualizações de 50 ms, avanço máximo de 0,701 px e zero colisões. Ave abrigada e zebu em repouso em [História](producao/m10/depois/feminino_fim_da_noite.png) e [Vida Livre](producao/m10/depois/masculino_fim_da_noite.png). A prova dirigida percorreu três lotes, com uma e duas zebus, e cinco saídas obstruídas. O teste no emulador acompanha a manhã até a campina. A observação até a madrugada é do Godot para desktop.

## Desempenho e validação

A avaliação de obras deixou de consultar todos os elementos fixos a cada quadro. O quintal desenha 32.351 das 121.856 posições da textura, em 33 faixas. Em quatro estações e dois níveis de zoom, oito quadros de controle idênticos byte a byte. A medida dessa etapa isolada não determina o tempo do quadro completo.

- Projeto importado, Godot 4.6.3. Rode `GODOT=/caminho/godot xvfb-run -a bash tools/qa_animais_m10.sh`. A prova de lotação e o perfil de marcha são independentes da compra em carreira.
- Desktop com OpenGL por software. Comparar `tools/perfil_quadro_m09.gd` em pares sobre a mesma partida de três nabos, com 120 quadros de título e seis caminhadas de 35 quadros por processo.
- O trabalho `animais_m10` no GitHub usa o APK exportado pelo boot em modo avião e copia uma vez por avatar o save obtido pelo Godot na loja. O teste usa toques ADB dali em diante. O perfil Android compara ao APK e15759b7 de 41.794.049 bytes no mesmo emulador em três pares. Cabe ao [PR](https://github.com/yphelipe/Ilha-Viva/pull/42) identificar o resultado e o arquivo assinado de cada execução.
- Sem medição em S23 físico. Teste opcional conforme Yan. Aceite visual separado das provas técnicas. Preservadas as pendências anteriores.
