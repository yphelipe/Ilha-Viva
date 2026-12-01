# Campo 19 | Mapa físico, interiores e fauna

Base `2ac209c10ed4e41fb2bf3c7c9bf968c5dc733555`, branch `missao/campo-continental`. O commit que contém este relatório identifica a entrega.

**HTML offline** · 2.289.642 bytes · SHA-256 `933404c291f9718eb3a5b4df57ef14804a8a98b7d60137a62c69e200cfaeace3`. [HTML](../../runtime/campo-continental/Ilha_Viva_Campo_Continental_19.html)

## Geometria e arte

| Frente | Entrega |
|---|---|
| Mapa | O caminho principal liga a ponte e os ramais da casa, do celeiro, do galinheiro e do depósito. O traçado abre passagem na cerca do pasto e liga a sede à horta. Sinalização e vegetação de margem usam posições fixas. |
| Arquitetura | A casa e o celeiro preservam os recortes Gemini originais do atlas de cenário. O galinheiro e o depósito usam fachadas procedurais autorais em pixels. As quatro plantas usam os mesmos vértices para piso, paredes, porta, colisão e indicação de interior. |
| Interiores | No mesmo mundo e câmera, a entrada ativa a representação sem cobertura e sem parede frontal alta do prédio ocupado. O piso, as paredes internas baixas e os móveis compartilham o espaço, com móveis ordenados pelo ponto de apoio. O telhado das demais construções permanece. Ao sair pela porta, o exterior reaparece. |
| Margem e objetos | Foram incorporados junco e taboa do lote de oficina, mais placas, cama, mesa, baús, caixas, feno e ninho. A boia permanece no catálogo de candidatos. As novas fachadas e os móveis aguardam revisão artística humana. |

A troca de arte preserva o recorte das duas construções Gemini para manter o alinhamento das portas. O mundo mantém os dois atlas das demais peças em memória. O Pillow conferiu o manifesto de 135 PNGs. O MCP local `davidkim9/pixel-art-mcp` na revisão auditada `b99835bb76041c2364933a6ab7724f0c90f44fd0` confirmou dimensões e alfa, em comparação com o Pillow, no atlas Gemini e nos dois sprites de margem. Os arquivos originais e suas atribuições foram preservados. A produção usou o acervo presente no checkout e a oficina local. [Evidência MCP](../../runtime/campo-continental/qa/evidence19/art-mcp.json)

## Continuidade visual e ecologia

O teste reproduziu no Campo 18 a substituição de uma rota em exibição por um novo avanço de dia. No Campo 19, o botão aguarda o término da apresentação. Física, animação e tick usam critérios separados. O movimento por direção usa histerese e o passo avança pela distância efetivamente percorrida. Os recursos gráficos aquecem em cache, o zoom repinta o canvas e os eventos de nascimento e morte têm momento de apresentação. O fallback inicial mantém o protagonista visível enquanto a imagem decodifica. O teste contabiliza desenhos solicitados e perdidos.

O alerta usa alcance por espécie e segmento livre na geometria do mapa. Coelhos ganham tempo de reação e fuga, cardeais usam altura visual na decolagem, esquilos buscam refúgios e as aves domésticas procuram abrigo. Gado privilegia distância. A raposa saciada repousa. A caça exige percepção e contato em subpassos de navegação antes de registrar consumo. Estoques e metabolismo continuam no tick diário, preservando os balanços e a mortalidade.

Saves de Campo 19 incluem o identificador de layout. Arquivos legados mantêm inventários, dia, células e nutrientes. Se uma posição anterior cair na área ocupada pelas novas construções, a migração procura o primeiro exterior válido próximo. O save de Campo 19 preserva coordenadas internas e reabre o interior correto.

## Verificação local

- Campo 14 passou em 23 testes no Chromium. As suítes Chromium dos Campos 15, 16, 17 e 18 também passaram em seus próprios HTMLs. Os builds 16 e 17 foram reconstruídos a partir das revisões históricas e o 18 a partir do HEAD de entrada. O modelo aquático executou 4.810 verificações em 730 dias.
- Campo 19 passou em dez grupos de verificações de simulação/integração e sete grupos de navegador, em Chromium 156 no Linux com viewport móvel, offline e toque emulado. Foram auditadas 296 referências a quadros com limites e alfa. Na execução arquivada, houve 369 desenhos do protagonista para 369 solicitações e zero quadros perdidos, com dois fallbacks iniciais. Foram registrados 31.896 desenhos de atlas do mundo, zero erros JS e zero requisições externas.
- A suíte entrou e saiu das quatro construções, testou paredes, móveis, ponte, trajetos do caminho principal, troca de arte e persistência, incluindo migração de uma posição antiga ocupada pelo depósito. As capturas mostram o mesmo local por dentro e por fora. [QA e capturas](../../runtime/campo-continental/qa/evidence19/)
- Em 730 dias de simulação, com 90 dias repetidos de forma determinística, o maior resíduo foi 1,17 × 10⁻¹¹ kg C e 5,39 × 10⁻¹³ kg N. Houve 11 fugas, zero capturas, morte da raposa por fome e extinção dos coelhos até o fim do segundo ano no cenário testado. O comportamento é experimental e não está calibrado.
- A média local foi de 9,89 ms por tick e o heap JS ao fim da amostra foi de 9,2 MB. FPS, desempenho de GPU e Android físico permanecem sem medição. A vila, a loja e as regiões adjacentes seguem após a validação deste mapa.

Reprodução local em `runtime/campo-continental`: `python build.py`, `CHROMIUM_PATH=/usr/bin/chromium python qa/test19.py` e `python art/review.py`. O workflow integra toda a regressão, o catálogo e as evidências.
