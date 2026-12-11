# MM17 | Bem-estar individual e produção leiteira

## Base verificada
CI 48693774708, commit 89e576e: CRIAS 31/0, QA_FIM 0, PERF_TESTES_OK, jobs testes e apk success. Artefato debug ARM64 16479815080, evidências de boot do pacote 16479505003, capturas 16477149386. Não é validação física no S23.

## Referência e método
A evidência binária anterior está registrada em 21_ANIMAIS_NUTRICAO_CRIAS.md: Data/FarmAnimals.xnb, 14 registros no dicionário raiz e 24 leitores. O ambiente local desta rodada retornou erro de acesso; nenhuma nova extração do APKS foi concluída. Consultas públicas desta rodada: https://stardewvalleywiki.com/Modding:Animal_data e https://stardewvalleywiki.com/Animals. A documentação descreve condições de produção, amizade, humor e escolha de produto no momento da produção. Não usar a fórmula, valores, sprites ou código comercial como implementação nossa.

## Problema anterior
O lote regular era armazenado como leite; o bônus de afeto era calculado na retirada. Assim, escovar depois de produzir poderia aumentar retrospectivamente a quantidade, e a ficha duplicava a regra. Não havia bem-estar bovino independente do afeto. O silo priorizava sempre o primeiro animal.

## Aplicação autoral
Nas carreiras configuradas, zebus recebem bem-estar 0..100, inicial 60. Cada noite alimentada recupera 4, mais 2 quando houve escovação; sem alimento perde 12 de bem-estar e 1 de afeto. Alimentação garante 1 lote básico se houver espaço; o benefício opcional de +1 leite é determinado na noite se afeto >=8 e bem-estar >=75 depois dos cuidados. Limite de dois lotes regulares, cada um com no máximo um extra. Coleta não altera qualidade/quantidade passada, entrega o valor persistido e zera ambos os estoques. Consulta usa Gado.rendimento e Gado.previsao (cópia defensiva), igual à ação contextual e produção real. Interface exibe bem-estar e previsão de novo leite se nada mudar até dormir. Aviso no HUD quando zebus ficaram sem alimento. Silo insuficiente alterna a ordem dos zebus por dia; adultos e crias de aves mantêm prioridade existente. Preços, ração por animal, horários e capacidade de duas baias inalterados. Save v16 com ambos os campos completos, valores integrais, bônus <= lote regular, coexistência com v14/v15 e obras; antigas carreiras migram no primeiro ciclo preservando quantidade disponível naquele momento. Partidas legadas preservam a regra anterior.

## Validação e riscos
Suíte gado_bem_estar_tests.gd cobre previsão pura, ausência de retroatividade, cap, recuperação, cuidado parcial, ordem rotativa, ordenha física, versões, migração e 112 dias de simulação; integrada à CI. Testes foram escritos, ainda não executados nesta candidata. O modelo altera o incentivo de cuidado e evita bônus retroativo; máximo diário permanece 2 unidades por animal, e armazenamento de dois lotes pode alcançar 4 unidades (anteriormente 3 ao colher juntos com afeto alto). Leite base 70 moedas e ração 4/unidade, consumo 2/dia: margem bruta nominal antes de mercado, trabalho e capital 62 (lote básico) ou 132 (lote com extra). Não declarar equilíbrio econômico sem simulação de carreira e playtest. Sem novos ativos, gastos PixelLab, mudança de mapa ou reprodução de bovinos. A reprodução depende de capacidade e arte de bezerros; não há nova arte nem aprovação visual nesta rodada.

## Próxima frente
Após CI, integrar rotinas de abrigo/pasto dos animais ao clima e ao celeiro físico, preservando pegadas e navegação. Estudar reprodução bovina como fatia própria somente quando houver suporte visual e espacial adequado.
