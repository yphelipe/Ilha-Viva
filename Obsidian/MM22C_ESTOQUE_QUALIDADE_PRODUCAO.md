# MM22-C | Do cuidado com o solo ao pagamento

12/12/2026 · Base 6111d4489ba8945073c3f6b83ec202ae903762bf · novo-rpg/mm22c-codex. Objetivo do jogador é decidir o destino da colheita com confiança, fechar o dia sem perder encomendas e entender o retorno do manejo. As regras numéricas, de UX e migração abaixo são propostas técnicas desta rodada. Não representam aceite do Yan.

## P0 · Matriz de conservação

Auditoria de scripts de jogo, simulação, UI, dados e testes. Em gameplay a operação de pilhas passa por EstoqueTx. O plano usa os saldos anteriores, confirma na mesma chamada e retém os dicionários da simulação. Máximo por ID e compartimento de 2³¹−1, independente da quantidade de slots exibidos. Sem custo PixelLab, alteração de mapa, manifesto, ledger ou slots originais. Testes na tabela são nomes de scripts em godot/scripts/tests, sem o sufixo _tests.gd.

| Chamada | Entrada → saída | Efeitos após validação | Condição | Prova |
|---|---|---|---|---|
| nova_carreira, aplicar_inicio, de_dict | perfil ou save → contagens | inicialização ou substituição | catálogo e validação antes de restaurar | sim, sala_save, profissoes, conservacao |
| usar, plantar e adubar | semente ou adubo → canteiro | energia, XP e registro | alvo, estação, saldo | manejo_solo, flow_touch |
| usar, colher | planta → produto | resíduo, manejo, XP | madura e pilha comporta tudo | conservacao, qualidade |
| usar, ovos e chocar | ninho → ovos ou ovo → incubação | liberação do ninho ou vaga | capacidade e ração conforme contexto | conservacao, mm03, crias |
| usar, alimentar e silo | ração → aves ou silo | adultos antes de crias, depois zebus no silo | porções inteiras, capacidade da obra | crias, obras_prop |
| _usar_zebu | ração → alimentação ou produção → leite | limpa leite e extra, XP | rendimento integral antes da ordenha | gado, gado_bem_estar, conservacao |
| usar, flor, fruta, recurso | alvo → pilha com bônus | disponibilidade, energia e XP | ferramenta, época e quantidade total | conservacao, ferramentas_recurso |
| usar e recolher_composto | composto pronto → adubo | esvazia pilha | lote inteiro e proximidade | compostagem, conservacao |
| pescar_resolver | lagoa → peixe | retira espécie e dá XP | captura válida e espaço | lagoa_estoque, conservacao |
| comer, presentear | item → energia ou vínculo | saciedade, limite diário e história | normal primeiro, aceite do morador | mm03, qualidade, conservacao |
| entregar_pedido, concurso_inscrever | itens → ouro e afinidade | encerra pedido ou grava inscrição | contrato, local, disponibilidade e crédito | agenda_povoado, feira_evento, conservacao |
| comprar, comprar_servico | ouro → item ou encomenda | cota diária, gasto | saldo e capacidade antes da cobrança | estoques_lojas, conservacao |
| dormir, entregas | fila → item, animal ou melhoria | aviso e resumo do que chegou | reserva de vagas e validação de IDs | gado, obras_prop, conservacao |
| Correio.ler | anexo → itens | data da leitura | anexos inteiros ou carta não lida | correio, conservacao |
| Progresso.avaliar e _eventos_amizade | marco → pacote ou direito | narrativa e conquista únicas | ouro e itens juntos | conservacao, profissoes |
| transferir_despensa | mochila ↔ casa | sem XP | alcance e destino válido | storage, qualidade |
| cozinhar e fabricação | ingredientes → produto | XP e descoberta | fontes autorizadas e saída inteira | receitas_lotes, qualidade |
| ObrasProp.encomendar | materiais e ouro → obra | prazo e implantação | lote e recursos | obras_prop |
| est_plantar, est_colher | sementes → vasos → culturas | XP, libera vasos | prazo e todas as saídas | obras_prop |
| ben_iniciar, ben_recolher | insumos → fila → processados | libera vagas e registra coleção | capacidade, prazo e todas as saídas | obras_prop, pedidos_dados |
| configurar_remessa, dormir | mochila ↔ caixa → ouro | venda, estatísticas e demanda | mesmo plano para prévia e liquidação | economy, qualidade, conservacao |

Interface edita rascunhos. Zeros da mochila são preservados, zeros tocados de estoques esparsos são removidos. A limpeza noturna da caixa e do grau só ocorre depois da venda. Lançamento da linha já cobrou energia e tentativa. Captura bloqueada conserva a espécie e não dá XP de captura.

### Direitos e persistência

* Entregas já pagas ficam no dicionário por ID, na ordem de inserção. Cada ID cabe por inteiro ou volta no próximo amanhecer. Itens iguais somam, com recusa de excesso antes de cobrar. Demais entregas prosseguem. Anexo bloqueado permanece disponível para nova leitura no Diário.
* v18 guarda IDs únicos de missões cumpridas ou cenas de amizade disparadas. A narrativa segue mesmo com prêmio bloqueado. Após entregas, tenta cada pacote em ordem de conquista, sem bloquear os seguintes. Uma vez pago, sai da fila. Tamanho limitado pelo catálogo. Avisos explicam a espera e o recebimento. Alterar recompensas de IDs antigos exigirá migração.
* Ouro até 2⁵³−1 para roundtrip JSON. O limite de item aplicado ao dinheiro invalidaria vendas legítimas. Remessa sem espaço monetário permanece na caixa, sujeita à cotação do novo dia. Mercado conserva até 2³¹−1 após decaimento de 50%. Contadores monetários aceitam vendas grandes.
* v1–v17 sem metadados mantêm graus normais. Campos de versão condicional coexistem, vale o maior necessário. Validação rejeita frações, booleanos, textos numéricos, valores não finitos, negativos, excesso e IDs desconhecidos sem editar o slot. Chaves StringName nativas equivalem a String conhecidas. A fixture de sala usava a categoria peixe como produto inexistente. Testamos a recusa e preservamos a varredura integral com carpa.

## P1 · Escolha entre venda e consumo

v19 registra apenas a quantidade de nabo selecionado por compartimento. O restante é normal por diferença. No campo, saúde do solo ≥80 antes da colheita usa o limiar de retenção existente. O contexto antecipa o grau. Transferências, comida, concurso, presente e pedido retiram normais primeiro. Cozinha prioriza mochila, depois despensa autorizada, com normais primeiro em cada fonte. Ingredientes perdem a identidade na transformação. Máquinas, estufa, compras, cartas e prêmios geram grau normal. Sem bônus de amizade, concurso, pedido ou energia.

Remessa ordena normais primeiro, depois selecionados na mesma curva de saturação por ID. Acréscimo de 10% sobre o subtotal marginal selecionado, truncado uma vez. Exemplo da captura de feira com saturação prévia 5, 18 nabos vendidos incluindo 5 selecionados, total 704. O adicional não conta como receita extra de feira. Retirar e recolocar produtos não recria demanda. Revisar legibilidade em tela física e comparar a atratividade de vender versus cozinhar.

## P2 · Trabalho e oportunidade

A Casa de Beneficiamento mantém seu ponto físico e catálogo. O seletor permite reservar uma ou duas bancadas com um toque. Cada lote ocupa uma vaga até a coleta e carrega receita, vencimento e quantidade de saída. v20 grava a quantidade, exigindo compatibilidade com o rendimento atual. Uma alteração futura do catálogo exigirá versionar o rendimento. Filas antigas derivam a saída da receita. Pedidos contam o que já está na fila. Se uma saída não couber, tudo permanece pronto.

Experimento reproduzível em balanco_rural_tests.gd, carreira clássica livre, 12 canteiros, semente aleatória 2203 e acerto de pesca de 65%. Cada célula mostra vendas menos gastos registrados (inclui investimentos, exclui prêmios) e minutos estimados acumulados de trabalho do bot. Não avalia patrimônio ou diversão. A reserva de 300 do bot e a compra automática de melhorias influenciam o resultado.

| Estratégia | 28 dias | 112 dias | 336 dias |
|---|---:|---:|---:|
| Só aves, sem capital inicial suficiente | −24 / 1551 | −24 / 6205 | −24 / 18614 |
| Lavoura e manejo | −551 / 10517 | −300 / 36365 | 744 / 111886 |
| Lavoura diversificada e pesca | 12 / 24743 | 1189 / 105801 | 31317 / 355409 |
| Pesca e manejo | 364 / 15699 | 3477 / 76290 | 46004 / 280716 |

Aves não saíram do zero no perfil sem plantio ou pesca. A estratégia não consegue comprar a primeira galinha com a reserva escolhida. Não prova bloqueio do jogador. Testar renda de entrada e decisões de investimento antes de mexer em preços. Pesca superou a estratégia mista em caixa e usou menos tempo neste cenário.

Sem ativar rebrota. O tomateiro disponível no estágio 2 é uma planta jovem menor, e o 3 ainda tem frutos. Falta estado adulto pós-colheita compatível. O laboratório mede segundo corte único após quatro noites úmidas, atraso por seca e perda na virada para inverno. Margem simples por noite sem saturação, feira ou adubo passa de 7,83 para 13,20, acima de batata-doce 13,00, abóbora 11,88, mandioca 9,17, milho 7,00 e nabo 5,50. Antes de ativar, validar arte em cena, persistir cortes restantes no canteiro, mostrar prazo e custo de manter o espaço ocupado e contar apenas cortes viáveis nos pedidos. Nenhuma geração autorizada nesta missão.

## Evidência e continuidade

Godot 4.6.3, dados de teste isolados. Conservação 98, qualidade 124, obras 149, profissões 306, sala 211, UI 330, economia 221, receitas 273, partida longa 94, sem falhas após correções. Implantação e plantas funcionais passaram. Xvfb local confirmou as duas telas. CI exige qualidade.png e bancadas.png em qa-capturas. Falhas de desenvolvimento incluíram texto do nabo fora da caixa, chaves nativas, fixture de peixe e rota da foice no terreiro ocupado por uma ave. O QA passou a escolher apoio caminhável fora da circulação das aves, mantendo joystick, colisão, alcance e animação. Confirmar resultado da repetição e CI no SHA publicado antes de promover. S23, playtest humano e aceite artístico continuam pendentes.

Referências consultadas em 12/12/2026 no repositório, biblioteca_mm17 31, 33, 34, 37 e 39, MM22-A/B e missão C. Aplicação dos contratos de identidade, transação, capacidade e coleta. Sem nova extração comercial.
