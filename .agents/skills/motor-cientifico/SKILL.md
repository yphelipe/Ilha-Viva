---
name: motor-cientifico
description: Implementar simulação multiescala causal de clima, terreno, água, solo, microbiologia, flora e fauna.
---

# motor-cientifico

Status: procedimento inicial v1; validar e refinar com evidência de cada missão.

1. Ler AMBIENTACAO_EUA, GDD, checkpoint e código atual. Auditar unidades, schema e fronteiras. Separar regras genéricas, perfis de região, apresentação e save.
2. Definir estoques e fluxos de água, carbono, N/P quando implementados, biomassa e energia. Energia é dissipada, matéria transferida. Contabilizar entrada, saída, perdas, respiração, detritos e nutrientes; não duplicar recurso. Reservar consumo concorrente.
3. Implementar ticks determinísticos, RNG seeded quando necessário; passos espaciais simultâneos a partir de snapshot, não depender da ordem de varredura. Resolver limites e validação de valores finitos, não negativos; não esconder violações com clamps.
4. Microrganismos por grupos funcionais, indivíduos próximos e coortes distantes; preservar balanços e identidade ao trocar LOD. Calibrar por região e ficha, não transportar valores malgaxes.
5. Testar seca, chuva, congelamento, degelo, ausência de luz, competição, reprodução, equilíbrio plurianual e execução sem jogador conforme escopo. Relatar tolerância, unidade, seed, número real e limitações; testes sintéticos não são validação de campo.
Saída: módulo integrado, testes, dados versionados e feedback visível no HTML.

## Aprendizado verificado CP-2026-11-27-03
Para roteamento espacial, calcular disponibilidades a partir do estado anterior, registrar transferências separadamente e acumular em ordem canônica. Testar a mesma malha com travessia reversa, além de balanços globais com fronteiras explícitas. Evidência: scientific/us/world.test.mjs, commit 3142c0b8; 4.423 verificações em runtime JS. Estados das células coincidiram; ledger de somas pode diferir por arredondamento. Não confundir teste sintético com calibração física.

## Aprendizado verificado CP-07
Para consumo concorrente, agrupar demandas por célula, limitar ao estoque acessível, distribuir proporcionalmente e retirar massa uma única vez. Converter densidades por área antes de combinar com estoques absolutos dos agentes. Respiração, detritos, exportação por colheita e carcaças devem fechar C/N. Testar competição por estoque insuficiente, morte sem alimento, conservação diária e persistência. Evidência: food_world.test.mjs (732b085c), 11.021 verificações no runtime JS. Parâmetros não calibrados; balanço fechado não implica equilíbrio ecológico.

## Aprendizado verificado CP-08
Separar estoques orgânicos ativos/protegidos por transferências, sem alterar massa inicial total. Contabilizar deposição atmosférica como fluxo de fronteira, converter kg/ha para kg/m² e validar balanços acumulados, incluindo exportação por colheita. Comparar cenários com mesmas seeds e estoques totais; para inferência causal, variar um fator de cada vez e explicitar repartição inicial. Evidência: fertility.test.mjs (4af6c504), 14.674 verificações em JS. Balanço numérico não prova equilíbrio nem calibração. Não ajustar coeficientes apenas para ocultar perda.

## Aprendizado verificado CP-09
Usar ensaio fatorial com mesmas condições iniciais totais, seed, duração e intervenções para distinguir fatores combinados; explicitar quando um fator engloba vários processos ou uma condição inicial. Fixação deve registrar entrada de N e custo de C, não gerar fertilidade gratuita. Testar ausência de hospedeiro, seca, frio, escuro e inibição por N. Se o pool vegetal agregado satura e suprime fixação, separar espécies e demanda antes de ajustar taxas. Evidência microbiology.test.mjs e qa/continental_05.json (29.708 verificações em JS); não confundir conservação com calibração.

## Aprendizado CP-10
Separar grupos funcionais com estoques reais C/N e agregados de compatibilidade que não contam em duplicidade. Resolver competição por N a partir de demanda simultânea; fixação condicionada a hospedeiro, custo de C e disponibilidade ambiental, e testar ausência de hospedeiro. Reconciliar os subestoques depois de consumo/colheita e verificar persistência. Referência flora.test.mjs, 17.683 verificações em runtime JS. Nodulação é índice e não população real. Refatorar orquestração duplicada após integração.

## Aprendizado CP-15
Separar evaporação superficial de evaporação do solo e transpiração, limitar fluxo pelo estoque e somar uma única vez ao balanço total. Testar solo seco, frio, escuro, 365 dias com cisterna do hortelão e malha base. Efeito visual não adiciona água. Coeficientes não calibrados.

## CP-2026-11-28-18 | Campo 10: correção nutricional e fenologia visual
Base Campo 09 local CP-17. HTML Ilha_Viva_Campo_Continental_10.html, 2161234 bytes, SHA-256 c2e05752cb467464051266cda559007476ba92bbd843e58ee96e1fed2efb065c. ZIP Ilha_Viva_Campo_10_Continuidade.zip contém HTML 09/10, build.py, test.py, atlas 96×32, QA, capturas e ZIP de flora fonte. Corrigida causa do diagnóstico CP-17: em graze, take já estava em kg C, porém N era dividido pela área duas vezes. lvTakePlant calcula N kg = take kg C × N kg/m² / C kg/m²; debita densidades dividindo uma única vez por área. Teste analítico C .2 kg/m², N .008 kg/m², retirada 2 kg C em célula 100 m² => .08 kg N, restante .18 C e .0072 N kg/m². Cenário 21 dias: 48,67 kg C e 1,994272 kg N consumidos do pasto vs 0,024997 kg N no CP-17. Não retrocorrigir saves antigos: estoques históricos permanecem conservados sob modelo anterior. Índice de déficit N e consumo diário C/N por animal, preferência ponderada por N/C. Alvos C:N 20 aves, 30 mamíferos e pesos de utilidade são proxies sintéticos, não nutrição calibrada; não confundir N com proteína ou digestibilidade. Fontes https://extension.oregonstate.edu/catalog/em-9576-nutritional-value-pasture-forages-changes-through-growing-season e https://ask.ifas.ufl.edu/publication/ag332 . Fenologia por célula: calor acumulado ponderado por umidade/luz, reset frio/neve/perda forte de biomassa, cinco estados visuais de leguminosa usando trevo candidato em escala comum. Não há indivíduo, sementes, germinação/reprodução efetiva ou taxonomia validada; floração e pós-floração são potenciais visuais. Sem novos estoques de massa; integra ao mesmo campo. Migração de saves com campos opcionais, validação de fenologia. 38 verificações reais Chromium 144.0.7559.96 offline via set_content, incluindo suíte anterior adaptada, teste unidade N, atlas, migração, estado visual e duas trajetórias de 90 dias via liveStep (fenologia validada), balanços e colisões; zero JS errors/requisições externas. 5 animais e 127 sprites originais preservados. Sem Android físico, regressão histórica integral ou calibração. Código e binários da versão 10 ainda locais, checkpoint não equivale a sincronização funcional. Próximo: integração dos pacotes ao checkout, madeira/detritos com pools reais e fungos candidatos, ciclo de vida vegetal com sementes contabilizadas, ampliação de fauna. HTML primeiro, Godot posterior.

## Aprendizado CP-19
Separar madeira grossa e serapilheira em estoques C/N; reclassificação inicial sem criar massa. Transferências internas não são mineralização ou respiração. Vincular senescência aos detritos e estágio visual à massa restante. Cogumelo visível é proxy de frutificação até haver estoque fúngico explícito. Testar migração, frio/seca, balanços e ciclos anuais. Coeficientes experimentais.

## Aprendizado CP-20
Banco de sementes e frutos imaturos são estoques físicos C/N, com transferências explícitas, balanço independente e integração ao balanço do mundo. Testar parcela vazia, clima impeditivo, dispersão sem cascata, migração e cenário com/sem polinizadores. Não confundir visita entre células com genética, polinizador funcional com organismo individual ou retenção de sementes com fisiologia de dormência. Preservar reprodução vegetativa como mecanismo separado. Coeficientes experimentais, consultar CP-20.

## Aprendizado CP-23

Separar tecido, reservas e estoque gestacional. Ao migrar uma espécie que ainda não tinha corpo material, registrar a biomassa inicial como entrada explícita. Ao morrer, transferir tecido, reservas e gestação à carcaça. Ver Campo 15, qa/test15.py para C/N e água no mesmo tick.


## Aprendizado CP-36 (Godot M04)
- Portar do oráculo com fixtures (`tools/export_m04_fixtures.py`) e comparação por célula e chave. Clima e solo atingiram erro de 1e-15.
- Emular `Math.imul`/`>>>` em u32.
- Não serializar doubles por JSON no Godot quando o determinismo importa.
- Testes que alteram estoques devem lançar a alteração no razão (ex.: jejum lançado como respiração).


## Aprendizado CP-37 (Godot M05)
- Crescimento proporcional à biomassa torna zero um estado absorvente: exigir banco de sementes ou reserva de coroa.
- Pastejo sempre com resíduo mínimo e cercado; capacidade de suporte pela produção primária líquida medida.
- O leite deve ter C:N compatível (6,5), senão o N da mãe zera e os filhotes morrem.
- Teste que altera um estoque deve lançar no razão.
- (M12) Estados novos do solo vivem DENTRO de `soil` com nomes que não terminam em C/N (os balanços somam chaves que terminam em C/N); chaves de célula fora de `soil` somem a cada passo (`world_advance` recria a célula). Pisoteio fino em grade separada (PackedByteArray) e erosão como transferência interna conservando C e N. Teste de chuva: use `Land.world_advance` com clima explícito; teste de cadeia: compare seca x normal (mais água nem sempre cresce mais: lixiviação).
