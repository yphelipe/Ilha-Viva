# Primeira pescaria e vida no galinheiro

Ramo independente de 0d03af1b. Acesso ao abrigo em (18,7), pela porteira do terreiro. A entrada de pessoas fica à esquerda e a portinhola das aves à direita. O cocho, o poleiro e o ninho leem o mesmo bando do lado de fora. A lagoa tem trapiche em (31,10). Com a mão, tente pescar e abra **Diário → Achar Teo**. O marcador segue a rotina dele. A vara vem de conversa a partir do segundo dia.

## Revisão da direção

Catálogo MM40B, régua visual e originais do ZIP das 17h12, mantidos fora do repositório. 03, 52 e 67 para largura do vão, escala do quintal e leitura do portão. 10, 62 e 70 para apoio das tábuas na água, vegetação da margem e intervalos livres. Comparação da base e desta versão com a mesma câmera, sol, 10h10 e HUD. As imagens fixas isolam enquadramento. O percurso de jogo é uma prova separada.

| Local | 0d03af1b a 1× | Revisão a 1× |
|---|---|---|
| Terreiro | ![](pesqueiro/antes/terreiro_1x.png) | ![](pesqueiro/depois/terreiro_1x.png) |
| Cocho | ![](pesqueiro/antes/cocho_1x.png) | ![](pesqueiro/depois/cocho_1x.png) |
| Água | ![](pesqueiro/antes/margem_1x.png) | ![](pesqueiro/depois/margem_1x.png) |
| Estacas | ![](pesqueiro/antes/cais_1x.png) | ![](pesqueiro/depois/cais_1x.png) |

[Antes em 2×](pesqueiro/antes) · [Depois em 2×](pesqueiro/depois)

| Vazio | Primeiro ovo | Ensaio de repouso |
|---|---|---|
| ![](pesqueiro/interior1_1x.png) | ![](pesqueiro/ninho_1x.png) | ![](pesqueiro/repouso_1x.png) |

![Custo da primeira ave](pesqueiro/masculino_orcamento.png)

## Produção e recibos

PixelLab síncrono, registro local H3_oficio_pesqueiro_ seguido da chave da peça. [Respostas originais](../ledger/oficios_exclusivos), [ledger](../ledger/pixellab_ledger.json), [hashes e destinos](../godot/art/MANIFEST.json). Cada PNG custou 1 crédito. Saldo inicial 479,6. Sem recarga.

| Lote | Em cena | Fora | Débito | Saldo |
|---|---|---|---:|---:|
| 1 | trapiche, papiro | poedeira sem portinhola, ninhada com aves fixas | 4 | 475,6 |
| 2 | parede, canico, nenufar | piso HTTP 500 sem débito, sem reenvio | 3 | 472,6 |
| 3 | capoeira, conves, poleiro, graos, veneziana | | 5 | 467,6 |
| 4 | palhada, cortica, truta, postura | | 4 | 463,6 |
| 5 | batente, respiro, bagre, carpa | feno em caixa diagonal | 5 | 458,6 |
| 6 | milheto, seixos | cama com silhueta de casa | 3 | 455,6 |

24 originais gerados, 20 incorporados, 4 descartados. Aves existentes animadas por apoio das patas e postura. A cumeeira diferencia a silhueta da oficina. A distância mínima passou de 0,077 para 0,094 no primeiro ajuste. O respiro final ocupa 18 × 17 px, com distância 0,088 na régua MM12, sem exceder a pegada no teste de opacidade. A avaliação em jogo é técnica e visual do executor.

## Percurso e controles

[Vídeo de 43,3 s com HUD](pesqueiro/primeira_volta.mp4) gravado no Godot desktop a 1170 × 540. São 433 quadros, com cortes entre os dias 2, 7 e 8 da mesma partida. [Ferramenta de gravação](../tools/filme_pesqueiro.gd). As capturas fixas do exterior usam coordenadas de câmera controladas. No percurso, os dois protagonistas atravessaram o portão, entraram e saíram por toque no dia 1 e pelo analógico nos dias 7 e 8.

![Teo no mapa](pesqueiro/masculino_procurar.png)
![Fisgada](pesqueiro/masculino_fisgada.png)

| Maré baixa | Maré alta | Abrigo ampliado |
|---|---|---|
| ![](pesqueiro/baixa_1x.png) | ![](pesqueiro/alta_1x.png) | ![](pesqueiro/ampliado_1x.png) |

[Noite](pesqueiro/noite_1x.png) · [Carpa](pesqueiro/carpa_1x.png) · [Truta](pesqueiro/truta_1x.png) · [Bagre](pesqueiro/bagre_1x.png). O ensaio de estados usa o bando de referência e configura a ampliação. Só a carpa foi capturada na prova econômica.

- Godot 4.6.3, carreira livre feminina e história masculina, ambas no modo clássico. Partidas criadas com o perfil real. A ferramenta roda a simulação, o planejador de caminhada, o analógico, os controles de tela e o duelo. Compras, remessa e confirmação de pedido usam as funções da economia no local, sem navegar por todos os botões dos menus.
- Com pesca, seis nabos plantados e regados, visita à casa de Teo na chuva, primeira carpa vendida por 28, segunda entregue por 39 e 40 de amizade, nabos vendidos por 240, compra de ave e ração por 324. Coleta do ovo por toque repetido e remessa de 12. Saldo final 395 no dia 9, com as recompensas existentes.
- Sem pesca, o pacote de ração primeiro deixa 226. Faltam 74 para a compra da ave de 300. Mesmo ciclo agrícola e primeiro ovo, saldo 298 no dia 9, sem vara. Nenhuma moeda, ave, isca ou semente injetada nas partidas.
- Testes de limite separados simulam pilha cheia de peixe e ovo, prioridade de Lúcia, reação única de Bento e colisões. Dois arquivos reais da rota anterior reabriram no dia 6 com 435 moedas, posição (808,302), inventário e progresso intactos. A regressão das mudas confere 32 posições antigas por carreira, duas marés, 5.425 células e 50 destinos.
- Revisão de encaixe. Vidro da fachada nova religa à noite, pássaros pousados ficam acima da travessa, a cortiça ganha água aberta e o atalho de Teo não cobre Aa. O selo de execução não substitui a apreciação artística da direção.

### Provas independentes da revisão 12f540ec

Os [25 identificadores, débitos, saldos e hashes](pesqueiro/recibos.md) conferem com as respostas originais. Nos dois ensaios gráficos de estados, o cache começou com nove texturas novas carregadas junto à lagoa, chegou a doze com as três espécies e a cortiça e a vinte após entrar no galinheiro. Isso mede carregamento no Godot. Os elementos condicionais só aparecem no estado correspondente.

| Ração, página 1 | Galinha, página 2 |
|---|---|
| ![](pesqueiro/masculino_racao.png) | ![](pesqueiro/feminino_galinha.png) |

![Diário após a compra antecipada de ração](pesqueiro/feminino_racao_primeiro.png)

Em [aves_sem_vara](../tools/aves_sem_vara.gd), o primeiro ensaio esperava encontrar a ave na primeira página da mercearia e parou ali. O ensaio corrigido usa **Próxima** até o item real. Nos dois avatares, comprou pelo botão da loja e terminou com 298 moedas. Em [pesca_sem_roca](../tools/pesca_sem_roca.gd), as 12 sementes permaneceram na mochila. O guia seguiu Teo às 9h50, 13h10, 16h10 e 19h20, em quatro posições distintas. Na [manhã chuvosa do dia 2](pesqueiro/feminino_teo.png), os protagonistas encontraram Teo dentro de casa. Ambos completaram o pedido no dia 3 com 337 moedas, sem ração nem aves.

[Resumo do terminal](pesqueiro/provas.txt). Os ensaios usam Godot 4.6.3 com importação feita, raiz do repositório e diretório de dados isolado. Para repetir, use um diretório novo por partida.

~~~bash
export ROTA_AVATAR=feminino   # repetir com masculino
for caso in rota_pesqueiro pesca_sem_roca aves_sem_vara estados_pesqueiro; do
  export COSTA_OUT="$(mktemp -d)" XDG_DATA_HOME="$(mktemp -d)"
  unset SEM_PESCA
  if [ "$caso" = aves_sem_vara ]; then export SEM_PESCA=1; fi
  xvfb-run -a godot --path godot --resolution 1170x540 --rendering-driver opengl3 --audio-driver Dummy --disable-vsync -s "$PWD/tools/$caso.gd"
done
godot --headless --path godot -s "$PWD/tools/limites_pesqueiro.gd"
~~~

O ensaio MM45 esperava só os dois juncos da margem na lista de visibilidade. Agora verifica os dois nos pontos antigos, duas luzes e cada uma das seis texturas adicionais uma única vez. Mantém cancelamento, energia, pesca e reabastecimento com sol, chuva, noite e gelo nos lotes 0, 1, 2 e novamente 0. O ajuste é restrito ao ensaio.

## Entrega e limites da prova

[CI completa de fdfbb8d5](https://github.com/yphelipe/Ilha-Viva/actions/runs/49547815794) aprovada, incluindo as duas rotas da costa, controles, partida em cena, desempenho, exportação e assinatura. [Android de 12f540ec](https://github.com/yphelipe/Ilha-Viva/actions/runs/49546639078) aprovado. Ambos têm a mesma árvore de jogo `c29c55c2c70560c23c16049afb899c48dab71f9e`. Os commits seguintes só trazem ensaios e documentação.

[Baixar APK ARM64 de teste validado](https://github.com/yphelipe/Ilha-Viva/actions/runs/49546639078/artifacts/16885423573) · [Provas Android](https://github.com/yphelipe/Ilha-Viva/actions/runs/49546639078/artifacts/16885428642) · [Capturas da CI](https://github.com/yphelipe/Ilha-Viva/actions/runs/49547815794/artifacts/16884462346) · [Percursos e retornos](https://github.com/yphelipe/Ilha-Viva/actions/runs/49547815794/artifacts/16884276140)

| Medida | Base da rota da Lúcia | Jogo 12f540ec | Diferença |
|---|---:|---:|---:|
| APK assinado em bytes físicos | 41.504.009 | 41.554.095 | +50.086 |
| Arte comprimida no ZIP | 687.863 | 696.679 | +8.816 |
| Áudio | 10.285.193 | 10.285.193 | 0 |
| Dados | 62.295 | 62.790 | +495 |
| Scripts | 1.161.226 | 1.174.907 | +13.681 |
| Destinos | 50 | 50 | 0 |

O aumento físico foi **+0,050086 MB (+0,1207%)**. Os 20 recursos do lote ocupam 8.816 bytes comprimidos. A diferença física inclui estrutura do pacote e não equivale a bytes úteis. Faltam 358.445.905 bytes físicos para 400 MB. Não se adicionou enchimento. O executor registrou o seguinte SHA-256 do APK.

`b860e1b01f9d3902ab120928d20f36a7bc7d3e01aa642c17c34038f6218d8e6c`

O APK foi aberto em paisagem no emulador Android API 35 x86_64 com suporte ARM64, modo avião e sem permissão de internet. PSS registrado no ensaio de boot de 623.313 KiB. A sequência de nove dias usa Godot desktop. No Android, o [ensaio do ninho](../tools/poleiro_android.py) começa com os saves do dia 8 obtidos na partida. Para cada avatar há dois toques em A, salvamento, interrupção do processo, reabertura, mais dois toques e nova leitura. A prova exige um ovo na mochila, zero no ninho e mesmo saldo. As primeiras execuções falharam no verificador de perfil porque o formato omite a chave do avatar feminino padrão. O teste agora respeita a convenção do jogo. A versão válida é a de 12f540ec.

O runner publicou os artefatos. O proxy negou o download local das provas. As imagens desta página foram revistas no Godot desktop. A validação Android é automatizada, sem revisão visual individual das capturas do emulador nem teste em telefone físico. Falta o parecer visual da direção sobre a composição.
