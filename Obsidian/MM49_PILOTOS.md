# MM49 | Ensaio dos originais

[Comparação jogável das três áreas na mesma câmera e vídeo](MM49_FAZENDA_POMAR_VILA.md#o-circuito-no-jogo) · [Escala e materiais](MM49_REGUA_E_ANGULOS.md)

[Situação final e custo acumulado](#continuação-após-as-24-avaliações) · [Usos aprovados e retiradas](#marco-de-24-e-revisão-de-jarbas)

As tabelas históricas preservam as decisões da data do ensaio. O estado atual por arquivo está no [registro reconciliado](../ledger/fazenda_mm49_resultados.json).

## Marco das seis candidatas

Em 13/12, 13h13 de Brasília, 13 de 24 peças novas avaliadas, sete recusadas, seis pendentes de direção, nenhuma nova integrada. Saldo real 811,6 → 798,6. Foram 13 débitos de 1,0 e uma rejeição técnica sem débito, sem pendências financeiras. Rendimento até aqui de 6/13 em avaliação e 0/13 com aceite em cena. A série de cada uma fica bloqueada. A prova de jogabilidade usa apenas o acervo da MM48.

| Área | Novas avaliadas | Recusadas | Em avaliação | Novas no jogo | Fontes ativas reutilizadas |
|---|---:|---:|---:|---:|---:|
| [Terreiro](evidencias/mm49/jogo/terreiro_1x.png) | 4 | 2 | 2 | 0 | 6 |
| [Pomar](evidencias/mm49/jogo/pomar_1x.png) | 4 | 2 | 2 | 0 | 4 |
| [Praça](evidencias/mm49/jogo/feira_1x.png) | 5 | 3 | 2 | 0 | 9 |

Acervo em uso, 15 fontes únicas nestas montagens, sem contar o piso e as estruturas de fundo. Nenhuma das 15 foi descartada ou promovida nesta rodada. Terreiro usa G8, celeiro, cesto, ovo, cerca e banco. Pomar usa oficina, banco, cesto e laranjeira. Praça usa cesto, laranjeira, fibra MM48, frente e interior da mercearia, mesa de Teo e três safras. A bancada de 36 × 28 com HTTP 422 não produziu imagem e não conta para o pomar.

As duas rotas passaram no Godot desktop. Ambas fazem trato, coleta, passagem pela portinhola, colheita, triagem, retirada, caminhada, exposição, compra com Bento, obra, sono, recarga na chuva, nova coleta e volta à praça. A personagem entrega as duas unidades a Lúcia. O personagem vende uma por vez. Os testes econômicos verificam os dois destinos em separado. [Cenas](evidencias/mm49/rota) e [filme](evidencias/mm49/rota/feira.mp4).

### Diagnóstico de orientação

Reconstituímos os corpos com as funções do commit 77cf3b4, a receita de cada pedido e a chamada de envio substituída por uma captura em memória. A prévia original é truncada, portanto a reconstrução não é um log de rede. A mesa de ripas e a bancada tinham **mobiliario_vila=True**. Ambas, o dossel e o ninho produzem view side, direction south, isometric false e no_background true. Não havia init_image. O nome sozinho era um risco no validador, mas o sinalizador estava presente. Os campos não impediram o giro dos pixels. A requisição de 1.008 px falhou antes da geração. A régua nova exige lados de 16 a 400 e área mínima 1.024. Para rígidos novos há controle por função, corpo final e gabarito autoral, sem reabrir as reprovações.

As vistas 03, 51 e 52 orientam saída e alimentação, 24 e 65 orientam intervalo entre copas e fruta legível com HUD, 26 dá a relação entre corpo, tampo e plano de atendimento. A câmera, os pés, o beiral e a largura são do jogo. Nenhuma referência comercial foi enviada.

| Piloto a 1× | Zoom | Situação | Leitura na cena |
|---|---|---|---|
| [dossel_feira](evidencias/mm49/pilotos/dossel_feira_mm49_1x.png) | [2×](evidencias/mm49/pilotos/dossel_feira_mm49_2x.png) | rejeitado | A face curta lateral e o telhado em diagonal conflitam com o eixo da banca. |
| [mesa_ripas](evidencias/mm49/pilotos/mesa_ripas_mm49_1x.png) | [2×](evidencias/mm49/pilotos/mesa_ripas_mm49_2x.png) | rejeitado | Pernas desalinhadas e tampo girado em relação ao jogador. |
| [ninho_parede](evidencias/mm49/pilotos/ninho_parede_mm49_1x.png) | [2×](evidencias/mm49/pilotos/ninho_parede_mm49_2x.png) | rejeitado | Caixa de esquina tapa a abertura da coleta. |
| [bebedouro_barro](evidencias/mm49/pilotos/bebedouro_barro_mm49_1x.png) | [2×](evidencias/mm49/pilotos/bebedouro_barro_mm49_2x.png) | candidato | Base redonda apoiada na cerca a leste, fora da faixa livre da composteira. |
| [jasmim_feira](evidencias/mm49/pilotos/jasmim_feira_mm49_1x.png) | [2×](evidencias/mm49/pilotos/jasmim_feira_mm49_2x.png) | rejeitado | Copa de palmeira esguia, sem a leitura de jasmim. |
| [respiga_seca](evidencias/mm49/pilotos/respiga_seca_mm49_1x.png) | [2×](evidencias/mm49/pilotos/respiga_seca_mm49_2x.png) | candidato | Material seco junto à composteira, sem ocupar o eixo da porta. |
| [balanca_praca](evidencias/mm49/pilotos/balanca_praca_mm49_1x.png) | [2×](evidencias/mm49/pilotos/balanca_praca_mm49_2x.png) | rejeitado | Mostrador claro mas tampa o vidro e conflita com o poço. |
| [lanternim_aves](evidencias/mm49/pilotos/lanternim_aves_mm49_1x.png) | [2×](evidencias/mm49/pilotos/lanternim_aves_mm49_2x.png) | rejeitado | Outra casa em miniatura com duas fachadas em vez de um respiro elevado. |
| [ramo_laranjas](evidencias/mm49/pilotos/ramo_laranjas_mm49_1x.png) | [2×](evidencias/mm49/pilotos/ramo_laranjas_mm49_2x.png) | rejeitado | Dois frutos próximos de 12 px contra 5 px na copa. Não cabem na cesta. |
| [capim_limao](evidencias/mm49/pilotos/capim_limao_mm49_1x.png) | [2×](evidencias/mm49/pilotos/capim_limao_mm49_2x.png) | candidato | Folhas largas na primeira touceira de foice, ao lado da mesa. |
| [milho_seco](evidencias/mm49/pilotos/milho_seco_mm49_1x.png) | [2×](evidencias/mm49/pilotos/milho_seco_mm49_2x.png) | candidato | Espigas suspensas para indicar a safra da mercearia, conferir o destaque sobre o caixote. |
| [estandarte_colheita](evidencias/mm49/pilotos/estandarte_colheita_mm49_1x.png) | [2×](evidencias/mm49/pilotos/estandarte_colheita_mm49_2x.png) | candidato | Símbolo de laranjas na placa a oeste da praça. Poste fino fora da banca. |
| [borda_beldroega](evidencias/mm49/pilotos/borda_beldroega_mm49_1x.png) | [2×](evidencias/mm49/pilotos/borda_beldroega_mm49_2x.png) | candidato | Borda baixa sob a copa lateral. A primeira posição cobria a triagem, deslocada sem reescala. |

## Marco de 24 e revisão de Jarbas

| Frente | Avaliadas | Reprovadas para o uso | Aguardam direção | Ativas | Fontes de acervo usadas |
|---|---:|---:|---:|---:|---:|
| Galinheiro e terreiro | 7 | 5 | 1 | 1 | 6 |
| Pomar e triagem | 8 | 4 | 3 | 1 | 4 |
| Vila e bancas | 9 | 7 | 1 | 1 | 9 |
| Total sem contar fontes repetidas | 24 | 16 | 5 | 3 | 15 |

**O que foi aceito em 7846710.** A direção de Jarbas vale para os usos abaixo. As fotos com o sufixo de zoom são do Godot. Os gestos com HUD foram verificados a 1170 × 540 no desktop.

* O [capim-limão](evidencias/mm49/aceites/feminino_nublado_touceira.png) usa a touceira capim_p1 em (23,6). [Após o golpe](evidencias/mm49/aceites/feminino_nublado_ceifada.png), a foice inicial entrega uma ração. Estoque cheio não corta. O segundo toque, a saída, a recarga e cinco noites não renovam o prêmio. Rebrota no sexto dia. [Também no protagonista](evidencias/mm49/aceites/masculino_nublado_ceifada.png). A opacidade cede atrás das folhas, sem impedir a travessia.
* O [estandarte](evidencias/mm49/rota/estandarte.png) tem eixo no mastro na posição do suporte em (41,19). Indica [duas](evidencias/mm49/aceites/vila_cheia_2x.png) ou [uma fruta](evidencias/mm49/aceites/vila_ultima_2x.png). A placa de estrada reaparece [ao esgotar](evidencias/mm49/aceites/vila_esgotada_2x.png). O ponto de leitura é o mesmo.
* A respiga de arroz usa o fundo da composteira. [Vazia](evidencias/mm49/aceites/01_vazia_1x.png), [processando](evidencias/mm49/aceites/02_ativa_1x.png), [pronta](evidencias/mm49/aceites/03_pronta_2x.png) e [após retirada](evidencias/mm49/aceites/04_retirada_2x.png). A interação mantém três camas, três resíduos, três noites e dois adubos, sem criar coleta adicional.

**Usos recusados.** O bebedouro lê como talha fechada apertada na margem. O milho seco encobre a vitrine e as espigas atingem a altura da pessoa. A borda de beldroega compete com a fruta e não explica uma ação. Esses três originais passaram a rejeitados. Os arquivos e hashes continuam no histórico. O quadro do marco anterior descreve o momento em que a avaliação estava aberta.

### Ensaios seguintes

| Piloto a 1× | Zoom | Situação | Leitura na cena |
|---|---|---|---|
| [mural_pedidos](evidencias/mm49/pilotos/mural_pedidos_mm49_1x.png) | [2×](evidencias/mm49/pilotos/mural_pedidos_mm49_2x.png) | rejeitado | Gabarito 167 alinhou as bases mas a madeira ficou sem contorno e o papel chapado. |
| [varal_lucia](evidencias/mm49/pilotos/varal_lucia_mm49_1x.png) | [2×](evidencias/mm49/pilotos/varal_lucia_mm49_2x.png) | rejeitado | Gabarito 48 preservou os postes mas não distinguiu o avental de Lúcia. O varal em uso já faz esse papel. |
| [bomba_gotejo](evidencias/mm49/pilotos/bomba_gotejo_mm49_1x.png) | [2×](evidencias/mm49/pilotos/bomba_gotejo_mm49_2x.png) | candidato | Bica ao fundo do tanque irrigado em (16–17,13), sem outro reservatório nem acionamento. |
| [garfo_cama](evidencias/mm49/pilotos/garfo_cama_mm49_1x.png) | [2×](evidencias/mm49/pilotos/garfo_cama_mm49_2x.png) | rejeitado | Oito pixels úteis de largura. A forquilha parece poste e briga com a silhueta da respiga ativa. |
| [cesto_alcas](evidencias/mm49/pilotos/cesto_alcas_mm49_1x.png) | [2×](evidencias/mm49/pilotos/cesto_alcas_mm49_2x.png) | candidato | Colheita de três no pé de árvore. Não representa a cesta de dois. Mede 34 × 26 e cobre parte da raiz, encaixe pendente. |
| [escada_poda](evidencias/mm49/pilotos/escada_poda_mm49_1x.png) | [2×](evidencias/mm49/pilotos/escada_poda_mm49_2x.png) | candidato | Prova de proporção ao lado do pomar. O lugar no toco cobriria a raiz, sem autorização de uso na pedra. |
| [peneira_frutos](evidencias/mm49/pilotos/peneira_frutos_mm49_1x.png) | [2×](evidencias/mm49/pilotos/peneira_frutos_mm49_2x.png) | rejeitado | Mede 30 × 18 em um nicho de 17 × 9. Invade o cesto de retirada. |
| [sino_venda](evidencias/mm49/pilotos/sino_venda_mm49_1x.png) | [2×](evidencias/mm49/pilotos/sino_venda_mm49_2x.png) | candidato | Possível indicador de horário da mercearia. Conferir apoio no frontão, hoje parece solto. |
| [pasto_amendoim](evidencias/mm49/pilotos/pasto_amendoim_mm49_1x.png) | [2×](evidencias/mm49/pilotos/pasto_amendoim_mm49_2x.png) | rejeitado | O resultado inclui terreno elevado em losango sem relação com o plano do pasto. |
| [nabos_atado](evidencias/mm49/pilotos/nabos_atado_mm49_1x.png) | [2×](evidencias/mm49/pilotos/nabos_atado_mm49_2x.png) | rejeitado | A raiz e as folhas ocultam parte da vitrine. Manter o nabo atual. |
| [citrus_florada](evidencias/mm49/pilotos/citrus_florada_mm49_1x.png) | [2×](evidencias/mm49/pilotos/citrus_florada_mm49_2x.png) | candidato | Possível leitura de primavera, sem frutos. Silhueta e altura menores que a árvore atual, avaliar a continuidade entre estações. |

### Custos medidos no marco de 24

[Receitas da fila cumulativa](../ledger/fazenda_mm49.json) · [ID, original, SHA-256, custo, saldo e estado individual](../ledger/fazenda_mm49_resultados.json). Fotos de ensaio fora de res://. Uma geração PixFlux por vez. A validação autenticada neste marco marcou **787,6**, sem pendências, após 24 créditos partindo de 811,6. Duas respostas 422 a zero, por área insuficiente e por lado ímpar (34 × 31 do expositor). O validador agora barra ambas. Não repetimos o expositor. A tentativa da árvore permaneceu local enquanto se conferia a branch paralela. Só houve envio depois da verificação do delta sem gastos ec07902.

| Categoria | H2 gasto MM49 | H2 restante da onda | H3 gasto MM49 | H3 restante da onda |
|---|---:|---:|---:|---:|
| Arquitetura | 4 | 29 | 0 | 40 |
| Objetos e interface | 7 | 2 | 4 | 8 |
| Colheitas | 4 | 14 | 0 | 20 |
| Vegetação e terreno | 4 | 17 | 1 | 17 |

Rendimento de **0,125 aceita por crédito**, três usos em 24. As margens de onda não ampliam o teto da missão. Restam seis créditos financeiros do teto de 30, ou quatro posições se cada 422 for contado como tentativa. A reserva de 300 está intacta. Não há licença para uma série pelos números. Nenhuma família rígida nova reuniu aceite e separação garantida no tamanho observado para justificar folha de múltiplas peças. As máscaras em tools/guias são guias de geometria para entrada, jamais sprites. Sem referência comercial, compra, série automática ou mudança de áudio.

## Continuação após as 24 avaliações

A bancada, o ninho, a obra e o serviço da manhã receberam uma prova cada. São ensaios externos, em câmera de jogo, sem promoção automática. A folha do café conta como um único original mesmo com duas indicações independentes.

| Amostra 1× | Jogo | Triagem | Observação |
|---|---|---|---|
| [cavalete_obra](evidencias/mm49/pilotos/cavalete_obra_mm49_1x.png) | [2×](evidencias/mm49/pilotos/cavalete_obra_mm49_2x.png) | rejeitado | O [início](evidencias/mm49/pilotos/cavalete_obra_mm49_antes_1x.png) e a [conclusão](evidencias/mm49/pilotos/cavalete_obra_mm49_depois_1x.png) preservam a passagem. As travessas em diagonal tiram a madeira de obra do eixo do cercado. |
| [servico_cafe](evidencias/mm49/pilotos/servico_cafe_mm49_1x.png) | [2×](evidencias/mm49/pilotos/servico_cafe_mm49_2x.png) | candidato | Dois recortes da mesma folha, com intervalo transparente. [Bilhete](evidencias/mm49/pilotos/servico_cafe_mm49_bilhete_2x.png) e pão somem ao [entregar ovos](evidencias/mm49/pilotos/servico_cafe_mm49_bilhete_servido_2x.png) ou [comer](evidencias/mm49/pilotos/servico_cafe_mm49_servido_2x.png). Aguardam direção. |
| [calibrador](evidencias/mm49/pilotos/calibrador_mm49_1x.png) | [2×](evidencias/mm49/pilotos/calibrador_mm49_2x.png) | candidato | Três furos distinguíveis acima do [cesto cheio](evidencias/mm49/pilotos/calibrador_mm49_cheio_1x.png) e [após a retirada](evidencias/mm49/pilotos/calibrador_mm49_retirado_2x.png). Conferir o apoio direito junto ao cesto. |
| [incubacao](evidencias/mm49/pilotos/incubacao_mm49_1x.png) | [2×](evidencias/mm49/pilotos/incubacao_mm49_2x.png) | candidato | [Antes](evidencias/mm49/pilotos/incubacao_mm49_antes_1x.png) e [após nascer](evidencias/mm49/pilotos/incubacao_mm49_nascimento_1x.png) o sinal fica oculto. Um ovo real aciona a placa. O aro luminoso compete com o telhado e a escala precisa de revisão. |

| Área | Novas ensaiadas | Reprovadas | Pendentes | Novas ativas | Fontes de acervo |
|---|---:|---:|---:|---:|---:|
| Galinheiro e terreiro | 9 | 6 | 2 | 1 | 6 |
| Pomar e triagem | 9 | 4 | 4 | 1 | 4 |
| Feira da vila | 10 | 7 | 2 | 1 | 9 |
| Total distinto | 28 | 17 | 8 | 3 | 15 |

**Saldo reconciliado de 811,6 → 783,6.** São 30 solicitações, 28 débitos de 1 e duas respostas 422 sem débito, zero pendências locais. Para o limite cumulativo com tentativas, a fila está encerrada. O custo dos originais foi de 28 créditos e o rendimento de 3/28 ≈ 0,107 uso aprovado por crédito. Sem débito da reserva. [Registro por pedido com hashes](../ledger/fazenda_mm49_resultados.json).

| Categoria | H2 gasto MM49 | H2 restante da onda | H3 gasto MM49 | H3 restante da onda |
|---|---:|---:|---:|---:|
| Arquitetura | 4 | 29 | 0 | 40 |
| Objetos e interface | 9 | 0 | 6 | 6 |
| Colheitas | 4 | 14 | 0 | 20 |
| Vegetação e terreno | 4 | 17 | 1 | 17 |
