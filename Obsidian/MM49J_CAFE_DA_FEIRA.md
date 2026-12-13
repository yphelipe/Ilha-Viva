# MM49J | Café da feira

**13/12/2026 · Jarbas · base 7846710 · candidata de jogabilidade.** Apêndice ao [GDD](GDD_FAZENDA.md) e ao [circuito de colheita](MM49_FAZENDA_POMAR_VILA.md). A versão anterior mostrava um pote e uma fala. Agora quem volta à banca pode agir de acordo com o destino das duas laranjas. Nenhuma faixa nova, compra, textura adicional, alteração de mapa ou geração PixelLab.

## Como jogar

Antes de expor a próxima cesta, volte à praça entre 6h e 11h59 do dia seguinte ao fechamento da venda. Olhe para cima com a mão livre diante da ponta direita da banca. A ponta esquerda dá a pista quando a banca está vazia. O centro continua atendendo a cozinha e a feira.

| Escolha de ontem | O que fazer hoje | Consequência |
|---|---|---|
| Entregar as duas frutas a Lúcia | Trabalhe um pouco e prove a geleia com pão | Recupera até 18 de energia. Se a energia estiver cheia, a porção continua disponível. O pote some quando servido. |
| Vender as duas frutas separadamente | Leia o bilhete de Bento e confirme a entrega de dois ovos da mochila | Receba a cotação atual dos ovos mais 8 de ouro. Pode ler, voltar ao galinheiro e retornar à banca. |

O serviço é opcional. Ao meio-dia ou ao expor outra cesta a banca volta ao uso normal. Separar e transportar frutas ainda permite tomar café. A conversa no povoado depende da visita, sem apagar os diálogos prioritários. O benefício só pode ser utilizado uma vez por fechamento, inclusive entre recargas.

## Economia e persistência

No exemplo clássico sem pressão de mercado, a cesta rende 72 no varejo ou 64 e duas rações com Lúcia. A venda adicional de ovos rende 32 nesse cenário, dos quais 24 são o valor de dois ovos já pertencentes ao jogador. A vantagem extra é de 8 em troca da viagem e da entrega. A visita a Lúcia poupa energia. O equilíbrio ainda depende de teste humano.

Datas opcionais em progresso.stats guardam leitura e consumo. Um salvamento anterior sem essas datas permanece válido. Só o fechamento do próximo lote limpa os dois registros. A confirmação usa o contexto atual, a data, o saldo e o estoque. O lançamento dos ovos usa receita animal e demanda de ovos, sem contabilizar a fruta novamente.

## Evidência de desenvolvimento

Godot 4.7.2 local em modo headless, simulação e 23 arquivos de dados da revisão 7846710. Posições dirigidas e estoque controlado. A reprodução abaixo usa a raiz do repositório com recursos importados.

| Script em tools | Resultado |
|---|---|
| estado_frutos_mm49.gd | Regressão original com 37 recusas, 18 recargas e 8 migrações |
| cafe_feira_mm49.gd | 14 preparações de partida, 13 serviços concluídos, 208 recusas esperadas incluindo tentativas repetidas e 35 recargas. Dois avatares, três dificuldades, limite do meio-dia e virada de estação |
| cafe_ano_mm49.gd | 112 dias em cada uma das modalidades História, Vida livre e partida legada, 24 recargas no total. Estoque fornecido pelo ensaio. Não mede produção agrícola natural |
| cafe_vitrine_mm49.gd | Nó de geleia em montagem isolada da banca com os recursos já disponíveis na MM48. Exibição, horário, consumo, recarga e varejo verificados |

Rode na raiz para cada um dos quatro nomes acima, por exemplo `godot --headless --path godot -s "$PWD/tools/cafe_feira_mm49.gd"`. Verifique a marca final e a ausência de erros. O teste de interação foi adicionado a [qa_mm45.sh](../tools/qa_mm45.sh). Os testes anuais e da vitrine ficam independentes para diagnóstico.

## Pendências registradas na origem ec07902

Repetir a [rota com toque](../tools/rota_feira_mm49.gd) em Godot 4.6.3, conferir o texto do HUD e o acesso à ponta direita durante os novos estados de arte, fechar a CI, medir o APK ARM64 contra 40.660.407 bytes e testar a abertura Android. O teste isolado da vitrine não comprova a cena completa. Sem APK próprio desta revisão nem teste físico no S23.

**Critério de projeto.** A visita precisa mudar o que se pode fazer na manhã seguinte, mesmo com o mesmo mapa. O [estudo de eventos condicionais](../referencias/stardew_valley/biblioteca_mm17/15_LABORATORIO_ENGENHARIA_REVERSA.md) orientou a separação de gatilho, janela temporal e recompensa. Nenhum dado de jogo externo foi incorporado. Consulta técnica em 13/12/2026 ao [guia de persistência do Godot 4.6](https://docs.godotengine.org/en/4.6/tutorials/io/saving_games.html). O teste reabre o arquivo do próprio jogo.

## Integração da MM49 no Godot 4.6.3

Merge 5ab75c7 sobre a revisão com as três artes aceitas. A vitrine preservou o suporte oeste e o estoque. A verificação de horário inclui 05h59, 06h00, 11h59 e 12h00. A prova anterior de noite agora exige o vidro recolhido. No HUD, a indicação de confirmação do bilhete mantém quantidade, preço e horário depois da recarga. O benefício de Lúcia mostra a energia que ainda cabe.

* [Lúcia](evidencias/mm49/cafe/feminino_lucia_02_energia_cheia.png) guarda a porção quando a energia está cheia. Após cinco golpes de enxada, [80 de energia](evidencias/mm49/cafe/feminino_lucia_04_pao_disponivel.png) e [98 após servir](evidencias/mm49/cafe/feminino_lucia_05_geleia.png). Ouro conservado.
* [Bento](evidencias/mm49/cafe/masculino_bento_03_bilhete.png) pede dois ovos. [Confirmação após recarga](evidencias/mm49/cafe/masculino_bento_04_confirmar_apos_recarga.png), [pagamento de 32](evidencias/mm49/cafe/masculino_bento_05_ovos.png) e [reabertura sem repetir](evidencias/mm49/cafe/masculino_bento_06_servido_apos_recarga.png). Saldo de 692 para 724, dois ovos para zero nessa partida sem compra da obra.
* [24 capturas e quatro percursos com HUD](evidencias/mm49/cafe), dois destinos por protagonista na chuva. O filme do circuito da obra foi gravado antes de incorporar o café. Testes distintos preservados na CI. Na suíte de dados, 14 rotas, 208 recusas e 35 recargas. Ciclos de 112 dias em história, vida livre e legado, com mais 24 recargas.

[Vídeo de 24,20 s com os dois desfechos](evidencias/mm49/cafe/cafe.mp4) em b9ccc4c. A [ficha da tomada](evidencias/mm49/cafe/LEIA.md) identifica os capítulos e distingue a recarga do teste Android. A folha original de pão e pedido é candidata externa, ausente das duas filmagens e da versão de jogo.
