# Três primeiras partidas · observação de #14 na integração #36

**Decisão de demonstração**. A colheita, a carta de Lúcia e a volta à fazenda já rendem uma sequência demonstrável. A orientação para o sul ainda exige experimentação. Antes de prometer uma experiência independente, observar pessoas tentando entrar, sair e reencontrar uma ponte sem instrução.

## Condições

Usei Godot gráfico 4.6.3 em Linux, 1170 × 540, janelas X11 isoladas, limite de 30 fps, captura de tela a 8 fps e áudio Dummy. Três pastas de usuário vazias. Mouse real da janela via XTest, coordenadas na tela, arrastos no analógico e cliques nos controles. Nenhuma dessas três carreiras usa comandos de simulação, save prévio, teleporte ou estoque fornecido. Horários em segundos de gravação, com pausas enquanto outras provas rodavam. O tempo de tela não mede engajamento. As perspectivas são minhas. Já conhecia o projeto e trabalhei na expansão em paralelo, portanto não foi teste humano cego.

Snapshot antes da expansão. Conferi por hash 2.396 arquivos de jogo de `3485c07e`. A única diferença no diretório de Godot era o catálogo MANIFEST com seis registros a mais de candidatas ausentes da versão ativa. Os 2.205 registros comuns eram iguais. O roteiro separado de [seis dias](ROTA_DAS_MUDAS.md) e o emulador avaliam a expansão. As três sessões abaixo são desktop.

[Imagens, gravações e entradas](rota36/jogador). Nos arquivos txt a primeira coluna indica segundos desde a abertura. Pares são cliques. Cinco números indicam origem, destino e duração do arrasto em ms. Um número isolado após o tempo é uma espera. Os logs do Godot estão ao lado. São recortes dos vídeos, com as entradas completas.

### A · Primeira experiência

História, feminino, clássico. 30 min 50 s. [Primeiros gestos](rota36/jogador/abertura.mp4) · [entradas](rota36/jogador/novato.txt).

|Segundo|Tentativa e observação|Leitura de UX|
|---|---|---|
|17–56|[Carta aos 20 s](rota36/jogador/n20.png), [chegada de Teo](rota36/jogador/n39.png), cliques para continuar e pular. [Controle liberado](rota36/jogador/n56.png).|P1. O segundo trecho ainda exige atenção depois de pular o primeiro.|
|57–67|A fora da terra, arrasto para baixo, enxada, sementes e regador. [Regado](rota36/jogador/n67.png), 11 sementes, energia 93.|P0. Primeira sequência produtiva em cerca de 1 min. A posição do pé muda o alvo.|
|72–120|Clique na direção da casa, depois caminhada e entrada. [Desenho e 270 moedas](rota36/jogador/n86.png), ganho de 20. [Diário](rota36/jogador/n120.png).|P1. A história dá uma recompensa imediata. O objetivo agrícola continua em 1/3.|
|333–368|Tentei a cama por toque. Precisei andar e mirar de perto para avançar. [Dia 2 salvo e chuva](rota36/jogador/n368.png).|P0. Ambiguidade entre selecionar o chão e usar o objeto.|
|442–717|[Guia](rota36/jogador/n442.png), [cerca junto à lagoa](rota36/jogador/n527.png), depois [retorno na casa](rota36/jogador/n717.png).|P0. Não concluí a rota da loja nem identifiquei uma volta a pé. A passagem de dia não conta como regresso manual.|
|900–1800|[Calendário](rota36/jogador/n900.png), [opções](rota36/jogador/n1397.png), menu principal e [retomada](rota36/jogador/n1433.png), [mapa](rota36/jogador/n1800.png).|P1. Persistiu o dia 6. A densidade de nomes pede zoom.|

O encontro inicial ocorreu, sem prova de conversa voluntária com um morador na rua nesta partida. A missão da costa não foi resolvida. Duas tentativas de uso sem a transição esperada são visíveis na aproximação à casa e à cama. Sem instrumentação para atribuir cada clique à interface ou ao ponto de mira, não classifico isso como perda técnica de toque.

### B · Leitura de veterano

Vida livre, masculino, tranquilo. 30 min 50 s, com intervalos longos e três descansos em sequência. [Entradas](rota36/jogador/veterano.txt) · [venda e amanhecer](rota36/jogador/venda.mp4) · [abertura da carta](rota36/jogador/carta.mp4).

- 19–63 s. Escolhi o personagem e pulei o prólogo. A visita de [Teo](rota36/jogador/v39.png) antecedeu o controle. [Sulco](rota36/jogador/v53.png) e [nabo úmido](rota36/jogador/v63.png). Ver o estado de umidade evitou outra rega inútil.
- 79–267 s. [Terreiro](rota36/jogador/v79.png), [animais](rota36/jogador/v123.png) ainda sem aves, [margem](rota36/jogador/v142.png) e [coleta de flor](rota36/jogador/v267.png). Sem construção concluída.
- 539–574 s. [Sem vara, fale com Teo](rota36/jogador/v539.png). A indicação identifica a pessoa, sem resolver como encontrá-la. [Cerca à noite](rota36/jogador/v574.png). Não pesquei. O ciclo de chuva ficou visível. A mudança de maré não foi isolada nesta sessão.
- 992–1292 s. [Dia 4](rota36/jogador/v992.png), avanços pelo sono, [nabo no sétimo dia](rota36/jogador/v1225.png), [caixa com 44 pelo nabo e 19 pela flor](rota36/jogador/v1246.png). A história da casa levou o saldo a 370 e o [dia 8](rota36/jogador/v1292.png) a 433, diferença exata de 63.
- 1352–1423 s. [Lúcia responde à colheita](rota36/jogador/v1352.png) com um adubo. [Continuar](rota36/jogador/v1406.png) restituiu [o adubo, as 11 sementes e as 433 moedas](rota36/jogador/v1423.png). Essa reação da base é distinta do vaso da expansão.

### C · Apresentação

História, feminino, clássico, roupa amarela. [Entradas](rota36/jogador/comprador.txt). Observei os primeiros 300 s de uma captura de 318 s. A promessa que aparece na tela é cuidar de uma fazenda e seguir a pista de um rio da infância.

|Motivo para experimentar|Motivo para adiar|
|---|---|
|[Abertura da vila](rota36/jogador/c31.png) junta barco, casa e moinho.|[Criação](rota36/jogador/c20.png) apresenta muitas decisões antes da primeira ação.|
|[Teo vem ao encontro](rota36/jogador/c73.png) com retrato próprio.|[Cinco quadros de texto](rota36/jogador/c52.png) precedem outra cena.|
|[O desenho](rota36/jogador/c141.png) dá objetivo e recompensa na casa.|Na mesma imagem, a pista da cheia ainda depende da leitura.|
|[Mapa com rotas](rota36/jogador/c155.png) comunica extensão da ilha.|Escolhi uma marcação de mais de 200 casas. [A prévia](rota36/jogador/c278.png) mostra a volta longa.|
|[A ponte e os mangues](rota36/jogador/c293.png) são reconhecíveis em jogo.|Na [margem](rota36/jogador/c240.png) o aviso trata da vara de pesca quando eu buscava a travessia.|

Não observei transformação duradoura do bairro nos primeiros cinco minutos. O trecho que eu mostraria é a revelação do desenho seguida da chegada ao canal. Não medi som, percepção de preço ou intenção real de compra.

## Avaliação e limites

Escala de 0 a 5, julgamento do executor. Clareza 3 pela indicação de ferramenta e incerteza nas portas. Arte em conjunto 4 pelo contraste entre vila e canal. Movimento 3 pelas correções frequentes na margem. Acolhimento 4 pela visita e carta. Curiosidade 4 pelo rio. Ritmo 3 pela dupla abertura. Relações 3 pela reação à colheita e dificuldade de reencontro. Profundidade observada 3 pela venda e correio, com criação e pesca incompletas. Continuaria a explorar 3, hipótese pessoal a verificar. Não houve intervenção no estado das partidas nem travamento irrecuperável observado. Não medi FPS ou memória nessas sessões. Os passos ociosos e toques durante diálogo impedem estimar uma taxa global de comandos perdidos.

|Prioridade|Atrito e reprodução|Impacto|Esforço estimado|
|---|---|---|---|
|P0|Mirar a cama de longe após a chegada|Atraso no primeiro sono|Médio|
|P0|Tentar entrar pela lateral da escada|Correções na soleira|Médio|
|P0|Alinhar o pé na ponte pelo sul|Desvio na margem|Médio|
|P0|Seguir rumo leste junto à cerca|Dificuldade em achar a abertura|Médio|
|P1|Pular a carta e tentar cultivar imediatamente|A cena ainda captura gestos|Baixo|
|P1|Escolher um destino remoto no zoom geral|Viagem sem noção de tempo|Baixo|
|P1|Tentar pescar antes da vara|Falta um atalho para encontrar Teo|Médio|
|P1|Abrir animais no dia 1|Sem manejo acessível na tentativa|Médio|
|P1|Ler o rodapé do diário a 1×|Texto denso sobre melhorias|Médio|
|P2|Trocar para masculino mantendo o nome padrão|Nome sugerido não acompanha a escolha|Baixo|

Cinco propostas para testar com pessoas futuras. Mostrar a área de uso ao tocar na cama. Antecipar o vão na cerca pela trilha. Oferecer uma primeira caminhada guiada até Teo. Aproximar o enquadramento da primeira colheita sem travar o controle. Ligar a carta de agradecimento ao local do vaso. São hipóteses de melhoria. O [vídeo do balcão](rota36/balcao.mp4) e o [vaso após dormir](ROTA_DAS_MUDAS.md#o-que-chegou-à-vila) demonstram uma transformação jogável em outra revisão. Ainda faltam testes humanos consentidos com novatos e fãs em celular, sem instruções nos primeiros minutos.

## Reteste dos quatro P0 no PR #37

As sessões acima continuam sendo o registro das carreiras anteriores à expansão. No mapa de cad1124f, um toque na colcha não tirava a personagem da entrada. Com o pé deslocado 7 px em relação ao eixo da célula, encontrei travamentos nas duas bordas da escada e nas duas margens da ponte do Pomar. A passagem leste existia. A pedra acabava antes da cerca e, também ali, o pé descentralizado batia no último mourão.

Em 1e1c19a0, [o percurso com controles de tela](rota36/acessos/percurso.txt) inclui Vida livre e História. A dupla seleção da cama não avançou o dia. O caminho de volta terminou com descanso confirmado por A, gravação e reabertura no dia 2. [Câmeras e descrição do reteste](ROTA_DAS_MUDAS.md#passagens-e-pátio). É uma regressão de controle no Godot. A facilidade de localizar a abertura para um jogador que nunca viu a cerca ainda pede observação humana.
