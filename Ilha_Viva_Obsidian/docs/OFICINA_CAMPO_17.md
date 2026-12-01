# Oficina Campo 17: planejamento de arte e mundo
| Lote | Entidades prioritárias | Prova de integração |
|---|---|---|
| A | caminhos, cercas conectáveis, ponte, margem, pedras, taboa, junco, placas | mapa sem sobreposição, sombra e colisão coerentes |
| B | casa, celeiro, galinheiro, depósito, interiores, portas, cama | entrar/sair, trabalho e repouso |
| C | ferramentas, sementes, plantas por estágio, colheita, inventário | ações com item e animação |
| D | galinha/galo/vaca, coelho/raposa, esquilo, cervo | quatro orientações quando necessárias; marcha/repouso/comer, sem deslizamento |
| E | peixes regionais, insetos aquáticos, anfíbios, pesca | espécies com estoques, anatomia, condição da água, animações |
| F | moradores com ocupações e rotinas, comércio, vila, eventos | NPCs com agenda, interiores e economia |
Cada item: escala relativa, perspectiva oblíqua, paleta, pivô, transparência RGBA, origem, licença, atlas, animações por comportamento, colisão e oclusão. Candidato não equivale a aprovado. Catálogo não substitui prova no cenário.
## Estrutura
Fazenda inicial (sede, horta, pátio, riacho), mata e prados conectados por trilhas, vila e comércio em região adjacente, lago e floresta em expansão futura. Regiões por chunks; simulação diária resumida longe do jogador, agentes detalhados no entorno. Não misturar unidades de render e simulação.
## Codex: MCP
Seguir ferramenta gratuita já auditada em FERRAMENTAS_CONTINENTAIS.md: davidkim9/pixel-art-mcp revisão b99835bb76041c2364933a6ab7724f0c90f44fd0. Verificar Node, rede, build e handshake. Se Codex não oferecer servidor MCP stdio, usar CLI/scripts Pillow e editor compatível. Não instalar dependência global nem serviços pagos. Manter ferramentas fora da runtime offline. Lote A primeiro; desenhar e revisar antes de inserir. Executar python runtime/campo-continental/art/review.py para gerar inventário e três candidatos.
