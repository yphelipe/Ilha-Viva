# M12 · Casa e cozinha

[PR 42](https://github.com/yphelipe/Ilha-Viva/pull/42) · [Jogo bea1bd0d](https://github.com/yphelipe/Ilha-Viva/commit/bea1bd0d) · [Testes 7ba31e65](https://github.com/yphelipe/Ilha-Viva/commit/7ba31e65) · [Vídeo do Godot](producao/m12/casa-cozinha.mp4) · [Registros](producao/m12/qa)

## Onde jogar

Com a mão livre, use a mesa à esquerda dentro da casa. Confira quanto falta e marque a oficina de Bento. Quando a família já usa a mesa, ela mantém a prioridade e as reformas continuam acessíveis pelo menu. No balcão, abra o orçamento. Confira a data, o ganho, o saldo depois da compra e a perícia. Cancele ou pague. A confirmação grava a encomenda e a entrega ocorre quando o personagem acorda. Volte ao fogão e compare a energia do prato com a de antes da obra.

| Ordem testada | Moedas | Requisito | Efeito após receber | Sinal na sala / na fachada |
|---|---:|---|---|---|
| Colchão novo | 700 | livre | repouso tardio de 50% para 70% | travesseiro / linho |
| Bancada de pedra | 900 | culinária 2 | bônus de 10% nos pratos | prateleira / ervas |
| Quarto reformado | 1.800 | agricultura 3 | repouso tardio de 70% para 85% | luz junto à cama / lamparina na varanda |
| Cozinha completa | 5.000 | culinária 5 | bônus de 20% nos pratos e uma unidade extra por lote de fabricação | pote / muda |
| Casa ampliada | 9.000 | agricultura 6 | repouso tardio de 85% para 100% | segunda janela / água-furtada |

Casa e cozinha evoluem separadamente. O repouso melhorado vale para quem desmaia às 2h. A primeira noite ainda usa a cama anterior. A ampliação mantém a planta, os móveis sólidos e o espaço de circulação. Não foi criado um novo andar. Os níveis existentes continuam em `progresso.melhorias`, com pedidos em `entregas`. O jogo reconstitui a cena de saves antigos sem cobrar ou entregar de novo.

![Consulta em casa](producao/m12/carreira/mesa0.png)
![Orçamento](producao/m12/carreira/previa0.png)
![Recibo](producao/m12/carreira/recibo0.png)
![Fogão após as obras](producao/m12/carreira/fogao4.png)

## Revisão visual a 1× com HUD

A cena de comparação fixa posição, primavera, sol e relógio. Cada par mostra o mesmo nível no c3da2176 e na M12. No anterior, a fachada e os móveis não acompanhavam as compras. Abra os diretórios [antes](producao/m12/antes) e [depois](producao/m12/depois) para os 24 pares, do nível inicial (0) ao quinto recebimento (5). São composições controladas por `tools/vistas_lar_m12.gd`. A [partida](producao/m12/carreira) é uma prova separada.

| Local e hora | c3da2176 | M12 |
|---|---|---|
| Varanda 10h30 | ![Antes](producao/m12/antes/fazenda_630_5.png) | ![Depois](producao/m12/depois/fazenda_630_5.png) |
| Sala 10h30 | ![Antes](producao/m12/antes/casa_630_5.png) | ![Depois](producao/m12/depois/casa_630_5.png) |
| Varanda 21h | ![Antes](producao/m12/antes/fazenda_1260_5.png) | ![Depois](producao/m12/depois/fazenda_1260_5.png) |
| Sala 21h | ![Antes](producao/m12/antes/casa_1260_5.png) | ![Depois](producao/m12/depois/casa_1260_5.png) |

Conferidos o catálogo MM40B, a régua e os originais do ZIP. As vistas 26 e 41 orientaram a altura dos acessórios e a passagem entre mesa e fogão. A 38 orientou o contraste noturno sem mudar a luz da casa inteira. As 48 e 51 guiaram o apoio das aves e a leitura do bando perto dos pés do jogador. Referência local de contorno e escala em `casa_d` e `interior_casa_d`. A consulta à Wiki de casa e cozinha encontrou HTTP 403. Nenhuma imagem externa foi incorporada.

O inventário de usos está em [reformas_lar.gd](../godot/scripts/world/reformas_lar.gd). Só acervo PixelLab já ativo em escala nativa. Nenhuma criação, requisição, compra ou recarga. Último saldo registrado de 1,6 crédito preservado, sem nova consulta. Trava mantida sem religamento por data. Mantida a [M11 parcial com os 12 ajustes](M11_VISITAS.md). Aceite visual pendente.

## O que foi testado

- Godot 4.6.3, História com protagonista feminina e Vida livre com protagonista masculino. Em cada caso, uma cópia de `ovo.json` da M11, dia 82, passou pela simulação econômica acelerada de `tools/safras_m12.gd`. Colheitas e remessas do pomar, compras, cultivo, ração, ovos e 44 omeletes produziram `madura.json`. A preparação usa ações da simulação, sem atribuir dinheiro, ingredientes ou experiência. Não é uma partida humana de 613 dias.
- A partir desses saves, `tools/lar_m12.gd` percorreu a cena com eventos de analógico e toque. Cinco orçamentos cancelados, cinco pagamentos com toque repetido, 15 recargas por carreira, cama, porta, enxada, fogão e consumo. Dia 613 ao 619, 3.414 passos do teste e 596 ou 587 toques. Foram preservados os 50 destinos. Os trechos filmados no desktop são do colchão, da cozinha completa e da última ampliação em História. 935 quadros a 20 fps, 46,75 s, imagem de 585×270 com uma coluna de preenchimento do codificador.
- Em cada partida, 20.640 moedas menos 17.400 em obras, mais 60 e 400 das metas já existentes, resultaram em 3.700. Os ovos foram de 19 para 9. Cinco pratos preparados e comidos, estoque final de 44 omeletes. Potencial de 44, 47 e 51 pontos nos três níveis de cozinha. Depois da enxada a energia real foi de 98 a 100, respeitando o máximo. O teste isolado também mediu 0 a 51.
- [83 verificações](../tools/limites_m12.gd) cobriram saldo, perícia, distância, falha de gravação com reversão, duas obras na mesma noite, ficha vencida, nível máximo, pilha cheia e apoio. Receitas em lotes 273, flexíveis 4.037, economia 221. Composição dos interiores 83 no OpenGL. A tentativa sem renderizador expirou aguardando o desenho. O teste foi repetido com Xvfb e Mesa como na CI.
- A ave volta a apoiar os dois pés quando a rota para e perde a fase da caminhada ao pousar. A pata em contato compensa até um pixel na horizontal. O poleiro já fornece o apoio, sem sombra solta no chão. Conferidos os oito quadros da zebu existente. A mecânica dos cascos foi preservada. Nenhuma espécie nova nesta rodada.
- Nas duas carreiras passaram os oito postos do aviário com duas reaberturas, a coleta única de quatro ovos, o berçário e quatro recargas na venda. Nove ovos pagaram 108 e 24 leites pagaram 1.420, uma vez cada. As provas de venda partem de cópias independentes dos dias 82 e 91.

## Correção durante a CI

A [primeira execução](https://github.com/yphelipe/Ilha-Viva/actions/runs/50354248710) detectou regressão no ensaio MM43. Reproduzida em `quintal_mm43.gd:146`. Ao trocar a textura adulta no mesmo dia, o cache mantinha a copa anterior e a colheita mudava pixels além das frutas. Restaurei a consulta por árvore em cada atualização. Sem mudanças nas asserções. [MM43](producao/m12/qa/quintal43.txt) e [MM44](producao/m12/qa/quintal44.txt) passaram novamente com seis distribuições, 120 pixels de frutos em cada comparação, troca de idade e pé fixo. Os pilotos desses testes continuam fora do jogo.

A [prévia da Lúcia no emulador](https://github.com/yphelipe/Ilha-Viva/actions/runs/50354248719/job/155346204169) expôs uma segunda falha. Faltava o nó de apoio da galinha no mostruário. Em uma volta completa de oito segundos no Godot, reproduzi 38 erros nos 38 quadros em que uma das patas estava em apoio. O mostruário agora passa à animação a própria âncora dos pés. O teste permanente roda 160 quadros incluindo ida, inversão e volta. São 19 quadros de apoio por sentido e zero erros após a correção. Os APKs anteriores a esta correção são intermediários.
