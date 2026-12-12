# MM31 | Da praça ao acampamento

Partida em carreira, base integrada `07cdf04`. [Regras de jogo](GDD_FAZENDA.md#mm31--a-praça-a-mata-e-o-celeiro). As imagens desta página são capturas do Godot 4.6.3, com estados preparados para repetir cada situação. As cenas de avaliação usam arquivos externos ao jogo.

## No jogo

| Diário → Hoje → Vila | Banco e decisão | Mudança de relação |
|---|---|---|
| ![](evidencias/mm31/vila.png) | ![](evidencias/mm31/banco.png) | ![](evidencias/mm31/votos.png) |
| [Lembrança](evidencias/mm31/memoria.png) | [Troca no caixote](evidencias/mm31/troca.png) | [Mudas](evidencias/mm31/mudas.png) |
| [Observação](evidencias/mm31/canto.png) | [Gestação](evidencias/mm31/gestacao.png) | [Teste de integração](../godot/scripts/tests/mm31_tests.gd) |

A guia indica os passos, a chegada e a direção da mão. A escolha só é executada na confirmação. O jogador pode recusar, interromper a conversa ou seguir como amigo. A escovação combinada liga a relação ao manejo da fazenda. Soa participa por cartas e troca de sementes. O canto usa o áudio de ave já disponível, sem identificação bioacústica. O menu do rebanho mostra o alimento da mãe, a mamada ou a passagem ao pasto. Cinco cartas ligam essas atividades.

## Pesquisa aplicada

Li [o estudo de Jarbas da branch do calendário](https://github.com/yphelipe/Ilha-Viva/blob/e38c585/Obsidian/MM31_CALENDARIO_E_ESTUDO.md) e examinei a combinação de comandos de apresentação, espera, ramificação e câmera nos [dados agregados de eventos autorizados](../referencias/stardew_valley/biblioteca_mm17/metricas_eventos_progresso.json). O arquivo agregado não estabelece a ordem exata de uma cena. O estudo da programação de TV e das missões motivou informações úteis no momento certo. Não houve nova extração de APKS, reprodução de roteiro ou importação de conteúdo comercial. Calendário e caderno de gostos continuam na frente de Jarbas.

- **Janela e presença.** Na chegada ao poço, a distância sozinha também permite iniciar a cena quando Teo já sai. Cruzamos o destino vigente na agenda com a posição alcançada. Testes de saída, feira e chuva. A fala contextual anterior continua funcionando no morador.
- **Cena interrompível.** Câmera com interpolação arredondada, som no resultado e tempo pausado. Fechar durante o movimento restaura o ponto de vista. A troca grava antes de sair. O teste começa no título, usa a mão, confere o relógio e recarrega o arquivo em disco.
- **Dica condicional.** O Diário informa se Teo chegou, quanto resta para a próxima troca e quando ouvir o fody. Quatro viradas simuladas em cópia conferem oferta, repetição e recusa de uma cultura de outra estação. O estoque só muda na transação válida.
- **Espaço reservado.** A baia da cria permanece indisponível na loja mesmo entre sessões. Os testes pausam a gestação por fome, repetem a mamada e rejeitam estados sem início ou com datas futuras.

## Quatro estações em câmera fixa

Ruído espacial determinístico na máscara de ambiente, aplicado sem mover as bordas. A umidade muda a terra, o gelo e a neve em áreas contínuas. O outono recebe menos saturação. A lagoa ainda mostra a estrutura repetida da textura de origem. Não houve promoção de gelo ou baobá.

| Local | Antes | Depois |
|---|---|---|
| campo degelo | ![](evidencias/mm31/antes/campo_degelo.png) | ![](evidencias/mm31/depois/campo_degelo.png) |
| campo verao | ![](evidencias/mm31/antes/campo_verao.png) | ![](evidencias/mm31/depois/campo_verao.png) |
| campo outono | ![](evidencias/mm31/antes/campo_outono.png) | ![](evidencias/mm31/depois/campo_outono.png) |
| campo inverno | ![](evidencias/mm31/antes/campo_inverno.png) | ![](evidencias/mm31/depois/campo_inverno.png) |
| fonte verao | ![](evidencias/mm31/antes/fonte_verao.png) | ![](evidencias/mm31/depois/fonte_verao.png) |
| pomar outono | ![](evidencias/mm31/antes/pomar_outono.png) | ![](evidencias/mm31/depois/pomar_outono.png) |
| lago inverno | ![](evidencias/mm31/antes/lago_inverno.png) | ![](evidencias/mm31/depois/lago_inverno.png) |

## Avaliação externa de arquitetura e elenco

| Família | Ponto de serviço atual | Tentativa sobre o serviço | Terreno alternativo | Proposta |
|---|---|---|---|---|
| Cozinha | ![](evidencias/mm31/praca_atual.png) | ![](evidencias/mm31/cozinha_estudo.png) | ![](evidencias/mm31/cozinha_lote.png) | ![](evidencias/mm31/cozinha_proposta.png) |
| Viveiro | ![](evidencias/mm31/campo_atual.png) | ![](evidencias/mm31/viveiro_estudo.png) | ![](evidencias/mm31/viveiro_lote.png) | ![](evidencias/mm31/viveiro_proposta.png) |

- Cozinha de terracota. O telhado, os potes e a chaminé ajudam, mas falta reconhecer a entrega de refeições pela janela. O ponto central sufoca o poço. Na margem (67,27), 18 passos desde o banco, revisar a distância da água, a copa atrás da chaminé e a ligação ao serviço existente.
- Viveiro. O primeiro herbário saiu em diagonal. A alternativa de telha clara e paredes de cal manteve a vista frontal, mas precisa de bancada de mudas e instrumentos botânicos legíveis. Sobre o acampamento cobre a trilha. Na clareira (110,19), 15 passos desde o caixote, mantém o acesso à estrada.
- O ensaio exclui um retângulo 9×4 por lote e verifica a pegada humana no caminho até a soleira. Posições propostas apenas. Antes de construir é preciso resolver paisagismo, horários, rotas de todos os moradores, portas, interiores e migração de saves. Preservados contratos da oficina e da cozinha por zona. Sem compra de novos kits, troca automática de materiais ou promoção de candidatas.
- [Ria em percurso](evidencias/mm31/ria_trilha.png) e [em conversa](evidencias/mm31/ria_conversa.png). Em cópia descartável, todos os pontos das quatro rotinas foram alcançados sem salto ou colisão. Um presente por dia. O APK mantém a trava física.
- [Soa, retrato e escala](evidencias/mm31/soa_estudo.png). Conferir rosto e proporção do chapéu com Yan. [Bezerra ao lado do protagonista](evidencias/mm31/cria_estudo.png). Rever a silhueta de zebu. Conferir a plumagem alaranjada do fody antes de usá-lo como representação da espécie.

### Repetir a avaliação

Com o projeto importado e uma tela gráfica, a partir da raiz, executar os comandos abaixo. As pastas de saída são externas ao APK.

```bash
export MM31_RAIZ="$PWD" MM31_OUT="$PWD/qa_out/mm31"
mkdir -p "$MM31_OUT"
godot --path godot --resolution 960x540 --rendering-driver opengl3 --audio-driver Dummy -s res://scripts/tests/mm31_tests.gd
godot --path godot --resolution 960x540 --rendering-driver opengl3 --audio-driver Dummy -s "$PWD/tools/ensaio_mm31.gd"
MM29_OUT="$MM31_OUT" python tools/ria_mm29.py
```

## Produção e QA local

Ledger conciliado de 884,6 para 864,6. Reserva 300. Seis imagens síncronas, personagem e quatro direções de caminhada. Todos os cinco UUIDs consultados individualmente com resposta 200 completed. Consumo acumulado H2 arquitetura 3/45 e personagens 34,2/40. H3 fauna 5/30 e personagens 29/40. Das 46 imagens, 45 seguem em avaliação e uma foi rejeitada tecnicamente. Nenhuma foi promovida.

| Soa no circuito de 32 quadros | | | |
|---|---|---|---|
| [Leste](evidencias/mm31/soa_east.png) | [Sul](evidencias/mm31/soa_south.png) | [Oeste](evidencias/mm31/soa_west.png) | [Norte](evidencias/mm31/soa_north.png) |

A suíte gráfica MM31 terminou com 106 verificações sem falhas. A partida automatizada registrou 288 PASS, 74 capturas e zero arte faltante. Interiores exigem tela gráfica e passaram com 63 verificações em OpenGL. Também passaram colisões, animações, ferramentas, economia, animais, carga de salas, correio, tópicos da vila, menus, estações e MM30. Em Mesa llvmpipe, início em 2.115 ms e p95 de 26,68 ms andando e 36,43 ms parado. O ensaio mede o ambiente de nuvem. Aferição no celular ainda necessária.

### Caminhada e desvio

Na primeira volta do acampamento um zebu bloqueou a célula (66,22). O guia agora verifica o segmento de movimento contra os corpos e sugere um contorno curto. Se o trecho ficar fechado, orienta esperar. A prova de caminho mínimo do mutirão usa apenas o mapa fixo. A MM31 percorre com movimento e atores ativos, desde o ponto inicial até o banco, o caixote e de volta, terminando no caixote. Foram 61, 74, 78 e 74 passos. O desvio na volta acrescentou quatro passos. O teste também confirma interação com a mão em cada parada.

Na simulação de 28 dias com recargas semanais, os perfis aves e misto registraram atividade todos os dias. Coleta teve três dias sem ação e oficina, sete. São estratégias automáticas que ainda não visitam os novos pontos. O efeito sobre o ritmo de jogo humano precisa de playtest.
