# MM42 | Da primeira enxadada à manhã seguinte

13/12/2026 · YNOVIQ Studios · Documento de design e checkpoint de produção

A base deste trabalho é a MM41 em `aadfc46`. O primeiro checkpoint jogável da rodada é `1277862`. A MM40C e a branch principal ficam preservadas.

## Um dia de outono

Com a mão livre, o jogador pode tocar no cocho estando de frente para a fachada, no espaço logo abaixo do recipiente. A direção se ajusta ao soltar o dedo. A porta continua reservada para os ovos. O toque em uma laranjeira ao alcance usa a parte visível da árvore. Durante a colheita, a copa volta ao aspecto sem frutos e mantém o pé no lugar. A ação pelo botão A continua disponível.

As doze laranjeiras usam seis distribuições de fruta. A imagem é composta a partir dos dois estados PixelLab existentes, mantendo tronco, tamanho e silhueta. Uma nova arte de copa e o telhado definitivo do galinheiro continuam pendentes. As fotos de referência ficam fora do jogo.

O caminho do lago contorna o limite sul da ampliação. Com 70 ou 80 canteiros, a taboa sai do último espaço do lote. Ao abrir uma fazenda menor, ela reaparece. A cobertura das pedras respeita o limite de cada canteiro.

## Vida na vila

As mudanças na porteira, na pedra da lagoa, na roça, na irrigação e na cabana ganham comentários de Teo, Bento e Lúcia. As reações entram entre conversas comuns. Oito cartas de carreira distribuem pequenas histórias pelas quatro estações, com dicas de trabalho e cozinha. O fio narrativo da toalha azul vai da primavera ao inverno.

A truta ao molho de laranja exige pesca de nível 2. Leva truta e laranja, com milho, mandioca ou abóbora. A sopa cremosa exige culinária de nível 3. Leva tomate, leite e uma opção entre milho, mandioca e batata-doce. São técnicas para os produtos existentes. A confirmação mostra de onde sai cada ingrediente, com despensa opcional.

## Verificação repetível

1. Rodar o percurso de outono para cada protagonista. No dia 68, sair de casa, abrir a porteira, alimentar as duas galinhas, colher, lavrar, plantar um nabo e regar duas vezes. O segundo toque preserva a água.
2. Encher o regador, carregar o arquivo de teste, comparar inventário e checar o bando. Voltar a pé, entrar em casa, usar a cama e carregar o salvamento automático do dia 69. Conferir uma noite de crescimento e dois ovos.
3. Verificar cancelamentos, toques repetidos, trocas de ferramenta, acesso pela margem nos três tamanhos de lote e retorno ao lote inicial. Confirmar a mensagem de alimentação no instante da ação e a ração no cocho depois da mensagem.
4. Conferir leitura única das cartas, conversas condicionais, custo das receitas, produção em lote e continuidade dos saves.

## Antes de considerar uma versão comercial

A partida filmada usa um cenário preparado. O percurso automatizado não mede se uma pessoa nova entende o jogo sozinha. Acompanhar a criação, a primeira colheita, o primeiro pedido e os motivos para retornar na semana seguinte. Revisar arte ainda candidata, sons provisórios, procedência, custo de execução em celular, assinatura e atualização da versão de distribuição. Nenhuma projeção de vendas foi feita.

## Android e controle de qualidade

A MM42 usa o pacote de teste independente `com.ynoviq.fazenda.rotina42`. Não importa automaticamente partidas de pacotes anteriores. A exportação exclui 16 arquivos de arte que o manifesto marcava como rejeitados na MM40C. Os originais permanecem no repositório. A revisão de cinco imagens em avaliação e de 44 sons provisórios continua aberta.

Na integração `81779e4`, 37 suítes locais passaram no Godot 4.7.2, entre elas o teste de 336 dias de simulação. O percurso de cada personagem foi encerrado e aberto em outro processo do Godot. Ambos retomaram em casa no dia 69, com dois ovos, quatro porções de ração, duas laranjas e um nabo com uma noite de crescimento. Para validar o pacote Android, conferir a execução específica da versão exportada.
