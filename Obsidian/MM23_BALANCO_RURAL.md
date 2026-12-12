# MM23 · Abertura e retorno rural

## Decisão

Manter os preços e testar com jogadores o tempo necessário para coletar. Com investimento financiado por flores, a primeira ave chega no dia 2 em Tranquilo, 3 em Clássico e 4 em Desafio. O laboratório anterior continua disponível para reproduzir a política que guardava 300 moedas sem levantar capital.

- **Aves, Clássico.** No dia 28, 47 ovos rendem 564 contra 816 de gastos com aves e ração. As flores acrescentam 568 e levam o saldo operacional a +316. A criação por si só ainda perde 252. No dia 112 a criação já soma +1098, descontadas as compras.
- **Manejo, Clássico.** Na seed 2301, a adubação com rotação leva a colheita de 110 a 124 unidades em 336 dias. Foram 80 adubos aplicados, 338 regas contra 420, 695 moedas adicionais em sementes e mais 507 minutos virtuais. O ganho líquido de 1171 inclui 668 de prêmio e 503 de diferença líquida nas vendas a preço normal. Das 124 unidades, 77 são selecionadas (62,1%), com as seis culturas representadas. Na seed 2302 são 73 de 120 (60,8%), ganho de 973 e prêmio de 639. No dia 28 desta segunda trajetória o manejo ainda perde 36 para o controle. Manter os 10% como hipótese de teste, sem presumir que o prêmio compensa todo investimento em qualquer prazo.
- **Oficina, Clássico 2301.** Os 46 fubás rendem 6900. Descontando 4830 pela venda alternativa de 69 milhos e 864 da reforma e compras de materiais, o beneficiamento adiciona 1206. O restante vem de coleta e lavoura. A cotação alternativa vale no instante da moagem e não simula mudanças futuras de demanda.
- **Tempo, Clássico 2301.** A coleta rende mais no total, mas consome 137692 minutos estimados. Por hora virtual, a coleta rende 34,1 moedas, a oficina 42,1 e o manejo 27,4. Distâncias simplificadas, frequência de coleta e três canteiros fixos limitam a comparação. Medir trajetos e esforço de interação em sessão humana antes de rebalancear.

## Reprodução

Na raiz, com Godot 4.6.3 e o projeto importado, executar

```sh
godot --headless --path godot -s res://scripts/tests/economia_mm23_tests.gd
```

Para distribuir a carga, acrescentar `-- --dificuldade=classico`, `-- --dificuldade=tranquilo` ou `-- --dificuldade=desafio`. Os três processos paralelos concluíram em 23,9 / 23,6 / 23,6 s com `ECONOMIA_MM23_OK`, sem falhas. São 48 trajetórias contínuas, 16128 dias e 144 linhas JSON com prefixo `MM23_DADOS`. A cada corte, o teste valida o save e concilia gastos e cotações com o diário e a liquidação. No dia 112, retoma o save via JSON e compara os campos, com tolerância numérica para populações fracionárias da lagoa. Os geradores da política continuam no laboratório.

O JSON inclui decisões, compras adiadas, receitas, despesas, retorno por categoria, inventário, entregas pendentes, aves, obras, fila, composto, consumo, produção, energia, XP, seleção por cultura e prêmio. O líquido é venda realizada menos desembolsos, sem reavaliar ativos ou remunerar o tempo. A lavoura recebe o valor alternativo do milho e a oficina o desconta uma única vez.

## Políticas

Vida livre usa 250, 350 ou 150 moedas conforme a dificuldade Clássico, Tranquilo ou Desafio. A reserva de 24 limita investimentos e pode ser usada para ração, o que explica o mínimo de 20 em Desafio. O pedido de ave protege também a compra da primeira ração. O plantel recebe atenção diária. Para outras tarefas, a partir do segundo dia há 10% de chance de folga, com o mesmo sorteio diário entre políticas da mesma seed. A pesca usa outra sequência com chance de acerto de 65%. As seeds variam comportamento, mantendo o calendário do jogo.

- **aves** coleta até oito flores por dia disponível enquanto há menos de duas galinhas. Compra até duas e repõe ração.
- **plantel**, **lavoura** e **manejo** recebem o mesmo capital experimental de 648. Compram duas galinhas por 600 e ração por 24 na abertura. O primeiro só cria aves. Os dois últimos também alternam nabo/milho, mandioca/tomate e batata-doce/abóbora nas três estações de plantio, com previsão segura. Somente manejo transforma cama e resíduos em adubo.
- **oficina** financia a cabana com flores e cultivos. Prioriza milho nas duas primeiras estações e, após a reforma, reserva milho para moer.
- **coleta** combina flores, laranjas e folhas de aloé da mata. **pesca** procura Teo a partir do segundo dia e tenta até cinco capturas na lagoa por dia disponível. **misto** combina a política de manejo com até três tentativas e usa o capital normal da carreira.

As ações passam pela simulação. O bot coloca o personagem em apoio conectado ao ponto inicial pela grade estática e verifica a pegada atual. Estima 1,2 minuto por célula Manhattan, cinco por ação, 60 extras por tentativa de pesca e 120 pela visita a Teo. O teto é de 1100 minutos virtuais diários. Conversa, catálogo e sono usam chamadas diretas, sem contabilizar todo o percurso, menus ou tutorial. A prova de movimentação em cena é separada.

## Cortes

Cada célula mostra 2301/2302 ou um valor quando ambas coincidem. D28, D112 e D336 mostram líquido acumulado. Caixa, minutos arredondados, dias sem ação, mínimo de caixa antes da liquidação e dia de chegada da primeira ave (0 se ausente) cobrem os 336 dias.

| Dificuldade | Política | D28 | D112 | D336 | Caixa | Minutos | Sem ação | Mínimo | Ave |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|
| classico | aves | 316 | 1666 | 5254 | 5504 | 20068 | 0 | 68 | 3 |
| classico | plantel | -216 | 1134 | 4746 | 5394 | 19206 | 0 | 24 | 2 |
| classico | lavoura | 164/298 | 2319/2513 | 9896/10080 | 10544/10728 | 23719/23799 | 0 | 24 | 2 |
| classico | manejo | 244/262 | 2828/2846 | 11067/11053 | 11715/11701 | 24226/24058 | 0 | 24 | 2 |
| classico | oficina | 614/561 | 2219/2166 | 7249/6946 | 7499/7196 | 10322/10364 | 159/155 | 110 | 0 |
| classico | coleta | 4147/4360 | 24248/24734 | 78336/78503 | 78586/78753 | 137692/139355 | 101/99 | 250 | 0 |
| classico | pesca | 2297/2804 | 10312/10833 | 31971/32409 | 32221/32659 | 116209/117899 | 38/34 | 250 | 0 |
| classico | misto | 1479/1791 | 9086/9392 | 31007/31573 | 31257/31823 | 92930/93733 | 0 | 37/63 | 6/5 |
| tranquilo | aves | 309 | 1827 | 5863 | 6213 | 19904 | 0 | 26 | 2 |
| tranquilo | plantel | -164 | 1354 | 5414 | 6062 | 19206 | 0 | 24 | 2 |
| tranquilo | lavoura | 282/427 | 2830/3041 | 11465/11659 | 12113/12307 | 23719/23799 | 0 | 24 | 2 |
| tranquilo | manejo | 370/389 | 3384/3403 | 12802/12746 | 13450/13394 | 24226/24058 | 0 | 24 | 2 |
| tranquilo | oficina | 550/586 | 2416/2452 | 8163/7909 | 8513/8259 | 9861/10189 | 159/155 | 24/210 | 0 |
| tranquilo | coleta | 4335/4542 | 25434/25922 | 81829/82007 | 82179/82357 | 137692/139355 | 101/99 | 350 | 0 |
| tranquilo | pesca | 2472/3023 | 11134/11689 | 34520/34970 | 34870/35320 | 116209/117899 | 38/34 | 350 | 0 |
| tranquilo | misto | 1759/2056 | 10204/11002 | 34422/35544 | 34772/35894 | 93137/94102 | 0 | 26 | 2 |
| desafio | aves | 188/280 | 1202/1294 | 3894/3986 | 4044/4136 | 20205/20339 | 0 | 50 | 4 |
| desafio | plantel | -320 | 694 | 3410 | 4058 | 19206 | 0 | 20 | 2 |
| desafio | lavoura | -132 | 1330 | 7112/7016 | 7760/7664 | 23757/23709 | 0 | 20 | 2 |
| desafio | manejo | -132/-64 | 1627/1756 | 8278/8010 | 8926/8658 | 24085/24161 | 0 | 20 | 2 |
| desafio | oficina | 618/492 | 1568/1696 | 5639/5437 | 5789/5587 | 11091/11065 | 164/158 | 129 | 0 |
| desafio | coleta | 3388/3544 | 19643/20017 | 63200/63332 | 63350/63482 | 137692/139355 | 101/99 | 150 | 0 |
| desafio | pesca | 1916/2338 | 8624/9047 | 26732/27060 | 26882/27210 | 116209/117899 | 38/34 | 150 | 0 |
| desafio | misto | 946/1153 | 6975/7536 | 24903/25445 | 25053/25595 | 92890/93783 | 0 | 30/41 | 8 |
