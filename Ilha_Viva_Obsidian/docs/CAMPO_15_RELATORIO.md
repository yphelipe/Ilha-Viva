# Campo Continental 15 | Relatório técnico CP-23

Branch `missao/campo-continental`. Revisão de entrada `bb0650fca40099110748f6925bf1ae27c69913e4`. Importação validada em `a4c0e63cb244120596bf09089840eb3f00222c99`. A revisão de entrega é o commit que contém este relatório.

| Artefato | Bytes | SHA-256 |
|---|---:|---|
| Campo 14 | 2.251.580 | `1f28430d301b323ae4c04c71f726f359636abb1af67b8d777dcde8b160e3f37d` |
| Campo 15 | 2.262.606 | `d988dc069020987502366b15d15aeacac384b9bb5a3537635797bd577bbdf88d` |

## Código e gameplay

- `runtime/campo-continental/src/fauna.js` contém estoques, metabolismo, forrageio, memória e reprodução. `src/game.js` integra o tick com solo, plantas, carcaças, navegação, apresentação e persistência. O template mostra a população, gestações, nascimentos e condição da raposa.
- Coelhos pastam em locais alcançáveis, evitam a raposa próxima, retornam a locais produtivos observados e disputam biomassa finita. Nascem com estoque materno, mamam por transferência da reserva da mãe e crescem quando há C e N disponíveis. Fome e idade podem causar morte. Sob escassez, a gestação pode ser interrompida. A raposa caça, come carcaças e frutos locais, e pode morrer de fome. Sem reprodução de raposas ou imigração.
- A memória guarda posição e dia da última alimentação bem-sucedida. A decisão depende de distância, validade e estoque atual. O replay depende da seed, do dia e do identificador. O modelo roda localmente e o relógio avança enquanto o jogo está aberto.
- Saves v1 mantêm o formato externo, com `predation.schema=2`. Na migração, coelhos vivos preservam identidade, posição e matéria. Carcaças e fluxos antigos são preservados. A abertura da biomassa da raposa migra como entrada explícita de 0,93 kg C e 0,195 kg N, pois o Campo 14 só contabilizava o corpo das presas. Os dois fundadores recebem idades e sexos sintéticos.
- Foram reutilizados os 135 PNGs de runtime, incluindo os 127 quadros do protagonista. Coelhos juvenis usam os sprites do atlas de fauna em escala reduzida, mantendo o apoio no chão. Não houve nova arte, alteração de licença ou acesso aos 560 recortes complementares. `assets/runtime/manifest.json` identifica os assets do CP-22.

## Hipóteses e balanços

O passo é diário. Tecido, reservas, gestação e carcaças estão em kg de C e N, e os estoques do solo em kg por m², convertidos para células de 100 m². Forragem e frutos saem do solo, carne é transferência interna, e a ingestão é repartida entre reserva e devolução ao solo. Manutenção respira carbono e devolve N quando cataboliza tecido. A morte transfere o estoque restante inteiro, inclusive o gestacional. A água do campo e do bebedouro fecha separadamente em litros. O modelo não incorpora água corporal.

Foram adotados 28 dias de gestação e 18 de aleitamento dentro das faixas descritas na literatura de referência. A ninhada fixa de dois, maturidade de 100 dias, alcances de percepção, limites de reserva, custo basal de 0,014 kg C/d para coelho adulto e 0,035 kg C/d para raposa são parâmetros sintéticos. Não há calorimetria, nutrição calibrada, genética, território contínuo ou dieta completa. [Animal Diversity Web — coelho-oriental](https://animaldiversity.org/accounts/Sylvilagus_floridanus/) · [Animal Diversity Web — raposa-cinzenta](https://animaldiversity.org/accounts/Urocyon_cinereoargenteus/)

## Reprodução do build e evidências

- Na raiz, `python transferencia/cp22/importar_leve.py` importou e reproduziu o Campo 14. O importador destina-se a um checkout anterior à importação. A suíte original `python qa/test14.py` passou 23/23 no Chromium, com 365 dias de simulação e resíduo máximo de 1,15 × 10⁻¹¹ kg nos balanços C/N reportados.
- Em `runtime/campo-continental`, `python build.py` e `CHROMIUM_PATH=/usr/bin/chromium python qa/test15.py` geraram o HTML e aprovaram 18 verificações de simulação e cinco grupos de verificações de navegador. São 730 dias no cenário padrão, 90 dias de repetição byte a byte do estado, mais um ano sem caça e cenários controlados de escassez, verão, envelhecimento e recuperação. Resíduo máximo de 2,29 × 10⁻¹¹ kg nos balanços C/N e 6,23 × 10⁻¹⁰ L no balanço diário de água. Tolerâncias absolutas de 10⁻⁷ kg e 10⁻⁷ L acomodam arredondamentos. A migração foi exercitada com saves produzidos no próprio Campo 14 antes e depois de uma caça.
- Chromium 156 em Linux, modo offline e viewport móvel. O documento foi fornecido localmente pelo Playwright porque a política do Chromium deste ambiente bloqueia a navegação `file://`. Zero erros de JavaScript e zero solicitações HTTP(S) além da navegação interceptada. Média de 3,52 ms por tick em amostra de 30 ticks, 0,108 s de tarefas e 9,16 MB de heap JS ao término da amostra. São medições do computador de teste, sem FPS, perfil de memória nativa ou teste em Android físico.
- Campo 04 histórico passou 26 verificações Chromium. Os dois testes de atlas e as cinco suítes Node existentes de água superficial, agricultura, flora, hortelão e clima/dossel também passaram.
- Capturas de Chromium em paisagem e retrato e resultados estruturados em [qa/evidence15](../../runtime/campo-continental/qa/evidence15/). O workflow mantém a regressão histórica e publica HTML, QA e capturas do Campo 15.

## Resultados e próximos passos

No cenário padrão, a raposa fez uma captura e morreu de fome. A população de coelhos chegou a zero ao fim de 730 dias. Sem caça, o cenário de um ano produziu dez nascimentos. A raposa consumiu frutos no verão controlado. A escassez prolongada extinguiu a população sem reaparecimento automático, enquanto sobreviventes de uma interrupção breve recuperaram reservas. Esses resultados caracterizam os cenários testados.

Campo 16 prevê riachos e lagos com temperatura, oxigênio dissolvido, recursos finitos e decomposição aquática. A sustentabilidade alimentar da raposa permanece como condição para sua reprodução. Para um port futuro, verificar equivalência do tick, dos balanços, do roteamento e da migração de saves. A entrega atual é HTML5 offline.
