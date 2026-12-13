# MM54 | A partida continua depois de fechar

13/12/2026. Revisão do jogo f60781d sobre a integração 317f72c. [Diário e guia](MM54_SETE_DIAS.md) • [Janela de Almir](MM53_JANELA.md) • [Resultado anterior](MM52_ENTREGA.md).

## O risco testado

Um arquivo da primeira semana pode guardar uma única troca, o editor de caminhos, a água do tanque, duas máquinas em uso e um desafio em andamento. A MM54 ainda precisa distinguir vasos novos de vasos antigos que nunca existiram e não creditar a colheita da janela na meta do campo. O retorno de uma atividade Android ainda viva não basta para verificar a leitura em outro processo.

## Reprodução local

Em Linux, com o projeto importado e Godot disponível, rodar na raiz do projeto atual. A primeira execução testa a própria revisão. A segunda aceita o caminho do projeto anterior já importado, que será usado só para gravar. Os dois projetos precisam usar o mesmo diretório de dados do jogo dentro do perfil de teste. Os ensaios usam uma pasta temporária isolada por execução e nenhum arquivo pessoal.

```bash
bash tools/test_uniao_vila.sh
bash tools/test_uniao_vila.sh /caminho/da/MM52/godot
```

O primeiro processo conclui a troca pelo quadro, liga o gotejo, inicia o trabalho na prensa e no secador e fecha o editor após colocar 13 pedras. A gravação pelo editor precisa acontecer uma única vez. O programa termina. Um segundo processo lê os arquivos das duas carreiras, abre o Diário sem consumir nada e continua jogando. Confere a retirada das duas receitas, a venda, o pagamento e a releitura na semana seguinte. O clique na cesta e a leitura do bilhete precisam ter áreas separadas. A cesta e o prêmio não podem ser obtidos outra vez.

## Resultado local

Godot 4.7.2 sem janela. Usados o projeto MM53 com os arquivos alterados até f60781d e os dados da MM51B com os scripts da MM52. Duas gravações por origem, quatro personagens de teste no total, 48 sequências de toque no quadro e oito recargas adicionais. A simulação usou posições, recursos e a melhoria de irrigação preparados. Os ensaios não alteraram a cena de produção, as artes, o áudio, o pacote, a assinatura nem os workflows.

| Origem da gravação | Leitura na MM54 | Resultado |
| --- | --- | --- |
| MM52 | Dois protagonistas, estoque do desafio ativo, ambos os vasos inexistentes no arquivo | Passou. Vasos abrem vazios. O tanque mantém 6 unidades, as pedras e a cura persistem. |
| MM54 | Tomate no primeiro vaso em uma partida e abóbora no segundo em outra | Passou. A segunda rega libera 3 sementes após uma noite. Repetir a ação falha sem conceder outra colheita. O vaso livre continua vazio e a meta da oficina não muda. |

Também passaram 53 de 53 regressões locais, 22 telas do Diário com 228 passos e 56 ações e 12 simulações da primeira semana com 18.774 passos e 120 recargas. Essas simulações pulam a introdução. Nenhum crédito de arte gasto.

Os testes de processos cobrem o formato da partida em Godot. Atualizar um APK sobre outro exige também compatibilidade de assinatura. Não usar esta prova para afirmar que houve reinstalação, encerramento forçado em Android ou validação de fluidez no S23. Os fluxos da revisão de jogo são [Android](https://github.com/yphelipe/Ilha-Viva/actions/runs/49144234672) e [verificações gerais](https://github.com/yphelipe/Ilha-Viva/actions/runs/49144235262). A MM52 tem medição separada. A meta de 20 MB úteis continua independente.

Fonte de implementação consultada em 13/12/2026, [persistência no Godot 4.6](https://docs.godotengine.org/en/4.6/tutorials/io/saving_games.html). A validação carrega o arquivo por meio do jogo em outra execução e verifica os resultados das ações posteriores.

Repetição na 0a4dfe1 com os recados da manhã corrigidos. Os quatro arquivos foram lidos em novos processos, os dois percursos de 42 passos e seis recargas da janela passaram e a interface passou em 546 verificações nas larguras 480, 540 e 585. O resultado local não substitui a prova Android da revisão que será distribuída.
