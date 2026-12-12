# MM30 · A horta e a margem

Base 18ee2b3, produção 361fd6c, jogo 0f67996. YNOVIQ Studios. A avaliação de MM29 disponível está em [Cartas de campo](MM29_CAMPO.md) e nas orientações da missão. Não encontrei outro parecer MM29 na branch.

## Uma rota para jogar

1. Crie uma carreira. Abra Diário → Hoje. Veja o que cabe na estação, quantos canteiros precisam de água e o próximo encontro na praça.
2. Em Amigos, passe da vila para Ria. Escreva e, se quiser, confirme a flor em dois toques. O aniversário é 8 de outono. Os limites diários e semanais são compartilhados com o diálogo presencial em avaliação.
3. Escolha a trilha. Com a mão livre junto ao destino, registre os indícios de alimentação e abrigo. Também pode registrar em Amigos. Procure lêmures na clareira das 7 às 11 e camaleões no pomar das 13 às 17 em tempo seco. Na nascente, procure alevinos das 6 às 18 em qualquer clima. O fim do intervalo é exclusivo. A observação é textual. Os animais candidatos não aparecem no mapa.
4. Cada habitat rende 15 de amizade por estação. Enviar os três juntos rende mais 55. A primeira entrega ensina rotação permanente. Colher outra espécie no mesmo lote preserva a saúde. Repetir custa 8, iniciar custa 4. Confira em Planejar. Na feira aberta, apresente pelo menos uma nota junto à praça para mais 30 por estação e uma carta de Bento. A exposição tem prioridade no botão durante o evento.
5. Com 300 de amizade e o primeiro relatório, combine uma manhã em Visitas e cartas. Cancele até dormir. A visita acontece fora de cena depois da irrigação e atende até seis mudas secas. Feira ocupa a agenda. Sem trabalho não há espera. Depois de uma rega efetiva, intervalo de sete dias. A primeira visita guarda a lembrança da folha e envia duas sementes de mandioca por carta.
6. Alimente e cuide das aves adultas antes de iniciar uma ninhada. Vínculo 12 e bem-estar 50 permitem três noites em vez de quatro. O pintinho continua precisando comer para crescer.

| Orientação | Campo | Lembrança |
|---|---|---|
| ![](evidencias/mm30/hoje.png) | ![](evidencias/mm30/ria.png) | ![](evidencias/mm30/folha.png) |

## Comparação no Godot 4.6.3

Mesmo roteiro e resolução. As mudanças ativas usam as texturas que já estavam no jogo, material sazonal, sombra de copa e orientação determinística apenas no interior uniforme da terra.

| Local | Base | Jogo MM30 |
|---|---|---|
| Primavera | ![](evidencias/mm30/antes/campo_degelo.png) | ![](evidencias/mm30/depois/campo_degelo.png) |
| Verão | ![](evidencias/mm30/antes/campo_verao.png) | ![](evidencias/mm30/depois/campo_verao.png) |
| Outono | ![](evidencias/mm30/antes/campo_outono.png) | ![](evidencias/mm30/depois/campo_outono.png) |
| Inverno | ![](evidencias/mm30/antes/campo_inverno.png) | ![](evidencias/mm30/depois/campo_inverno.png) |
| Lago | ![](evidencias/mm30/antes/lago_inverno.png) | ![](evidencias/mm30/depois/lago_inverno.png) |
| Pomar | ![](evidencias/mm30/antes/pomar_verao.png) | ![](evidencias/mm30/depois/pomar_verao.png) |

No lago 1170×540, recorte fixo x=[755,812), y=[165,214), média RGB de 133/216/255 para 197/206/233. Desvio do vermelho caiu de 4,35 para 1,84. Menos ciano e menos relevo. A [versão externa com cristal](evidencias/mm30/terreno/lago_inverno_ensaio.png) chega a 215/229/237 e desvio 5,98, com contornos ainda marcados. Manter em avaliação. [Caminho externo](evidencias/mm30/terreno/campo_outono_ensaio.png) reutiliza barro MM29.

## Fila de Yan

Saldo remoto 889,6 → 884,6. Reserva 300. Cinco créditos em cinco operações. H2 recebeu o conjunto de 16 tiles e o pacote de nabo. H3 recebeu árvore e dois animais. Manifesto e ledger conciliados. O job 2a573d9f-d8d5-4270-989d-20f0152541dc retornou completed na consulta individual.

| Jogo | Projeto temporário |
|---|---|
| ![](evidencias/mm30/arvore/base/baoba.png) | ![](evidencias/mm30/arvore/ensaio/baoba.png) |
| ![](evidencias/mm30/arvore/base/mochila.png) | ![](evidencias/mm30/arvore/ensaio/mochila.png) |

Baobá de 68×89 úteis. A copa cresceu e a repetição no conjunto evidencia que o tronco ainda precisa de volume. O ensaio de mochila também carrega o queijo da MM28. [Nabo](../art_candidatos/mm30/semente_nabo_mm30.png), [camaleão](../art_candidatos/mm30/camaleao_folhagem_mm30.png) e [lêmure](../art_candidatos/mm30/lemure_catta_mm30.png) aguardam avaliação. Mudança para Pixflux com paleta de objeto e quadro horizontal no lêmure para separar a cauda anelada. Uma pose não valida locomoção. Sem novas folhas de móveis, retratos ou expressões. Nenhuma promoção.

## Engenharia aplicada

- A biblioteca autorizada MM17, metricas_eventos_progresso.json, separa condições e comandos. A estrutura extraída não prova alcançabilidade. Testamos em vez disso combinações de dia, hora, posição, clima, envio, repetição e virada no motor. Em metricas_mobiliario.json, classes de decoração e assento têm funções distintas. Separamos estação, lado público e célula de espera. Nenhum ativo ou script comercial usado. Nesta instância só havia o acervo derivado no repositório.
- Godot 4.6.3, Animation.TYPE_METHOD e TileMapLayer.set_cells_terrain_connect. Revisão do contato temporizado de MM29 com as suítes de animação e toque. A conectividade depende dos vizinhos. Mantivemos os cantos da grade dupla e variamos somente o centro com quatro vizinhos de terra. JSON.stringify usa full_precision desativado por padrão. Testar a ida e volta com precisão completa e tolerância de 1e-10 apenas para o saldo fracionário de peixes.
- A carreira clássica de semente 3030 rodou 28 dias por estratégia, recarga a cada sete. Aves, misto, coleta e oficina terminaram com 566, 1754, 4473 e 858 de caixa. Mínimos 68, 48, 250 e 110. Dias sem ação 0, 0, 3 e 7. O painel Hoje oferece destinos alternativos. As políticas não usam o painel e o teste não mede retenção humana. Revisar a vantagem da coleta antes de alterar preços.
- Método de rebrota. Rodar python tools/arte_mm23.py --tomate godot/art/sprites/cultura_tomate_2.png. Zero pixels vermelhos, 13×18, base deslocada 2 px, IoU 0,477. Não atende ao porte adulto. Exigir base e silhueta compatíveis, inspeção de frutos e validação em cena antes de liberar. O HUD agora indica noites e rega. A diversidade explorada usa as culturas existentes.
- Acordos de convivência guardam convite, cancelamento, primeira e última ajuda. Vínculo nunca cria consentimento para morar junto. Casamento e filhos permanecem sem implementação. Para evoluir, separar escolhas mútuas, residência com rota livre, capacidade e agenda de cuidado antes de qualquer dependente. Próximos projetos são uma viveirista residente junto ao pomar que recupera espécies após seca e um barqueiro residente na enseada que atende rotas de maré. Sem novos moradores físicos nesta versão.

## Ensaios em projetos separados

| Ria | Oficina | Cozinha |
|---|---|---|
| ![](evidencias/mm30/ria_conversa.png) | ![](evidencias/mm30/salas/oficina_780.png) | ![](evidencias/mm30/salas/cozinha_comunitaria_960.png) |

Ria sai do acampamento. Percursos útil, fim de semana, chuva e feira de 3919, 3250, 155 e 2070 px. A ficha existe no jogo, com RIA_EM_CENA desativado. Falta aprovar identidade e família de expressões, bem como uma residência definitiva.

Bento percorreu 12 postos em 2356 px e Lúcia 14 em 1879 px. Testamos impedir a passagem no destino ocupado, acesso de serviço, venda de madeira, preparo único de omelete, abertura, fechamento e remapeamento de uma posição de revisão 1 para o lado público. A cozinha usa a mesma transação da barraca. Ainda há móveis substitutos. A migração é um ensaio de região funcional. Não existe save de produção nessa cozinha.

Repetir com tools/ambientes_mm29.py redirecionado para um JSON temporário e tools/turnos_mm28.gd recebendo o arquivo depois de -- e a pasta em MM28_OUT. Para arte, AMOSTRAS=mm30 em tools/cena_mm29.gd e tools/amostras_mm28.sh. Para Ria, MM29_OUT em tools/ria_mm29.py. O teste mm30_tests.gd usa MM30_OUT para as fotos. Resultado local de 1102 verificações sem tela e 1109 com imagens, zero falhas.

### Regressão de abertura

A CI de 7ee5a41 apontou a troca do rótulo Crescendo. O contexto conserva esse contrato e envia o detalhe de rega e noites ao HUD. sim_tests, mm04_tests e mm30_tests passaram na repetição local. abertura_mm23.gd agora liga criação, caminhada, primeiro plantio, rega e recarga em cena à política mista, na mesma carreira. Quatro gravações e recargas semanais em disco até o verão, dia 29, com 1754 de caixa. A caminhada até o primeiro canteiro é real. A política posiciona a personagem junto às tarefas no restante da estação.

### Adendo obrigatório
A análise de homogeneidade e a nova prova de identidade estão em [MM30_IDENTIDADE](MM30_IDENTIDADE.md). As capturas anteriores de interiores nesta página são a base histórica rejeitada por Yan.
