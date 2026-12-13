# MM57 | Ponta Viva, encontro com Teo

**Candidata em branch separada:** `novo-rpg/mm57-ponta-viva`, derivada da MM56; não substituir a base principal sem CI e Android aprovados.

## Conteúdo jogável implementado
- Teo usa a agenda real do povoado para ir à Ponta da Costa, ao mirante e ao bosque. Visita nos dias 7 e 21 da primavera, verão e outono, somente em sol ou céu nublado. Feira tem precedência e chuva cancela a visita.
- Há conversa contextual na região, feita com o NPC presencial, parado e ao alcance do jogador. Antes de conhecer todas as placas, Teo orienta a exploração; depois das três notas no Diário, revela um caderno de seu pai e dá **15 pontos de amizade uma única vez**.
- Progresso `pc_teo_encontro` fica em `progresso.stats`. Sem item fictício, teletransporte, duplicação de recompensa ou alteração estrutural de saves legados.
- Teste de regressão `ponta_costa_tests.gd`: agenda, acesso por BFS, movimento do NPC em Godot, interação presencial, três memórias, recompensa única, gravação/releitura do save e rejeição de datas futuras e memórias ausentes.

## Integração técnica
- `godot/data/agendas_npc.json`: especial `teo_ponta`.
- `godot/scripts/sim/ponta_costa.gd`: diálogo e validação atômica.
- `godot/scripts/sim/farm_sim.gd`: exposição do encontro e preflight do save.
- `godot/scripts/tests/agenda_povoado_tests.gd`: novos contratos sazonais.
- `.github/workflows/ci.yml`: cobertura de `PONTA_COSTA_OK`.

## Gates de QA
1. Todos os testes do novo branch devem ficar verdes, inclusive caminhada real do Teo, rotas, colisões e saves.
2. Renderizar e aprovar o encontro com a câmera do jogo; depois gerar um APK consolidado e fazer boot e teste de movimento em Android emulado.
3. Testar manualmente no Galaxy S23 antes de aprovar visual, leitura e controles em aparelho físico.
4. Interiores próprios da Ponta, moradores inteiramente novos, animações e artes PixelLab são **escopo futuro**. Não confundir esta visita real de Teo com esses sistemas.

**Critério de conteúdo:** expansão de jogabilidade importa mais que ampliar peso do APK. Nenhum crédito PixelLab foi usado nesta entrega.
