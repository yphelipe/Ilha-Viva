# MM17 | Colisões e apoio no solo


## MM17 | Física de contato e QA real (relato de Yan)
Base 2851cbb. Pegadas únicas: humano 10×5 px acima do apoio, zebu 24×6 e ave 8×6 centradas; movimento do jogador usa interseção física dos corpos e células estáticas. NPC exterior/interior testa a pegada em subpassos até 1 px, replaneja sem atravessar sólidos/jogador/outros NPCs. Aves evitam corpos na criação e caminhada; zebus verificam terreno atual e outros corpos nos subpassos e no ponto de entrega. Teste dedicado tenta cruzar bordas sólidas reais, NPC e zebu; simula 360 ticks dos animais. QA em cena verifica apoio nas capturas. Não equivale a revisão visual de todas as pegadas de construções/móveis nem de trajetos de cutscenes; S23 e CI combinada pendentes. Sem alterações em arte, saldo ou saves válidos. Não promover APK como corrigido antes dos resultados.
