# Campo 20 | Continuação da missão Campo 19

Base `badbcab4ff20746c0178946d94a8a98d8526b0ee` na branch `missao/campo-continental`. O HTML offline tem 2.291.877 bytes e SHA-256 `a32b1068b5677d76ef4966cf044ed346a569a0fca7aae6d3ba8f6356ae1aa86a`.

A suíte reproduziu no Campo 19 a ordem incorreta de desenho na frente da casa. A ordenação usava o ponto mais avançado da fachada para todos os pixels. Casa e celeiro agora ordenam colunas do exterior pelo contato com o chão obtido da planta. A lógica de interiores, os caminhos e colisões continuam na mesma geometria. O exterior Gemini permanece intacto no atlas. Os interiores receberam detalhes nas paredes traseiras. O MCP local de pixel art e o Pillow voltaram a conferir dimensões e alfa do atlas. [Evidência](../../runtime/campo-continental/qa/evidence20/atlas-gemini-mcp.json)

O comprimento acumulado das rotas é calculado por trajetória e reaproveitado durante a apresentação. O teste cobre pontos coincidentes e alternância de zoom durante um tick em exibição. A raposa registra o último ponto de avistamento e pode investigá-lo por dois dias simulados, respeitando as rotas e a prioridade de alimento. O save preserva a memória opcional e segue compatível com o Campo 19.

`python qa/test20.py` e `CAMPO_TEST_BUILD=20 CAMPO_TEST_EVIDENCE=qa/evidence20/integracao python qa/test19.py` passaram em Chromium 156 em modo offline. A suíte integrada auditou 296 referências de quadros e registrou 370 desenhos para 370 solicitações do protagonista. Foram exercitados os quatro interiores, a ponte, a troca de arte, o toque, teclado, zoom e migração dos saves. Sem erros JavaScript e sem requisições externas. [Testes e capturas](../../runtime/campo-continental/qa/evidence20/)

Em 730 dias, com 90 dias repetidos, houve uma captura, nove fugas, morte da raposa por fome e extinção dos coelhos no cenário padrão. O maior resíduo de carbono foi de 1,29 × 10⁻¹¹ kg. A média de 9,86 ms por tick foi medida no navegador de teste. O particionamento da fachada aumentou o número de operações de desenho. A taxa de quadros e o resultado em Android físico seguem sem medição. Vila, loja e regiões adjacentes seguem após validação do mapa.
