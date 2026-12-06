# PF38: fixtures legadas de manejo

Positivos finais em Godot 4.6.3: [choca e frio](chocar-final.log), [400 dias](longa-final.log) e [campanha](campaign-challenge.log), todos com exit 0 e nenhuma falha. Os modelos e as três fixtures testadas foram comparados byte a byte com a fonte publicada `a6fc4406f2856d78cb9eb97ffdff1819c673788c`.

O [manifesto consolidado](resultado_fixtures.json) registra comandos, XDG isolado, duração, SHA-256, modelos congelados e limites. Os manifestos originais também foram preservados.

| Etapa | Modelo | Falhas choca | Falhas longa | Falhas campanha |
| --- | --- | ---: | ---: | ---: |
| `before` | PF38 inicial com fixtures legadas de cd21 | 1 | 1 | 2 |
| `after` | Mesmo modelo inicial, posições/rotina corrigidas | 0 | 1 | 1 |
| `final` | Modelo de ingestão cronometrada, contraste alimentado | 0 | 0 | 1 |
| `challenge` | Mesmo modelo final, desafio causal pareado | positivo anterior | positivo anterior | 0 |

As etapas `before` e `after` congelam o mesmo modelo e diferem só nas três fixtures. A base inteira cd21 não foi executada nessa comparação. O arquivo `campaign-final.log` é intermediário; a campanha conclusiva está em `campaign-challenge.log`.

## O que mudou

As fixtures usam abrigo e cocho canônicos, abrem a porta para o manejo e aguardam a entrada por LOD antes de fechar. Foi removido o reposicionamento diário legado. O frio compara aves na mesma posição canônica, com e sem abrigo reformado. Os objetivos de C/N, reprodução, determinismo, save/load e CPU permaneceram.

Choca terminou com três pintinhos e reserva abrigada/exposta de 0,020/0,015. A suíte longa produziu 399 ovos; 71,9 ms por dia simulado ficou abaixo do limite de 200. Essa melhora também depende da correção de ingestão do modelo final, não só da fixture.

## Predação: oportunidade e consequência

O [probe sem ração](predation-trace.log) confirmou morte por fome das duas aves nos seis braços. O preparo agora compra duas aves e 100 kg de ração igualmente: 276 moedas de despesas, dentro das 500 iniciais. Compra, retirada da caixa e abastecimento usam as operações reais. Ao fim, o saldo de 284 corresponde a 500 + 60 de recompensas - 276. Não houve concessão de ração.

Nos 260 dias, as sementes 4801, 17 e 903 produziram 6, 3 e 2 tentativas espontâneas contra galinhas. Os [11 sorteios](fox-opportunities.log) ficaram acima da chance de captura e todas escaparam. A porta fechada gerou 129 avisos e zero perdas; o aberto também teve zero perdas naturais.

O desafio adicional clonou o mesmo estado espacial, alterando somente a porta. Foram nove solicitações de `attempt_kill` real por braço. O fechado manteve todo o estado idêntico, com zero tentativas efetivas e zero perdas. O aberto registrou nove tentativas efetivas e uma perda, transferindo integralmente C/N à carcaça; inventário e cocho ficaram intactos. Esse resultado comprova a consequência de uma tentativa provocada, não sua frequência espontânea nem o percurso físico da raposa.

Os [probes externos](probes/) e o patch de instrumentação não integram o runtime. Não foram copiados caches, XDG, arte ou projetos completos. Esta pasta preserva testes locais headless; não aprova renderização, Android físico ou o CI ainda em andamento.
