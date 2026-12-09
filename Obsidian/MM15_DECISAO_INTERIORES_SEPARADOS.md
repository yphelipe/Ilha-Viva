# Decisão de direção | MM15: interiores separados

**Data:** 09/12/2026. **Aprovada por Yan:** após comparar as capturas da residência contínua do Teo, aceitou a recomendação de usar troca de área para construções fechadas, como em Stardew Valley. Esta decisão revoga a exigência anterior de interiores sem troca de tela; não altera a meta global Stardew Valley melhorado, arte autoral PixelLab, perspectiva, escala, ecologia ou orçamento.

## Evidência e motivação

Base 0413db9, CI 48345016458 concluída com sucesso (testes e APK). O piloto 7×7 demonstrou funcionamento técnico de portais, câmera, oclusão, luz e máscara de chuva, mas as capturas em Obsidian/evidencias/mm15/teo_continuo mostram espaço apertado, laterais marrons chapadas, corte de fachada e mobiliário simples. Não há aceite artístico. A restrição de encaixar todo o interior na projeção da fachada gerou um custo de qualidade e de produção que o usuário decidiu evitar. Não apagar o código, os testes, evidências ou as artes rastreáveis da MM15.

## Padrão definitivo

- Exterior contínuo com mapa, clima, animais, NPCs e circulação real.
- Ao atravessar porta de casa, mercearia, oficina, celeiro fechado ou outra construção fechada, transição curta e suave (proposta inicial 0,18–0,25 s; calibrar em aparelho), sem splash/carregamento longo. Sala própria, enquadramento confortável, controle preservado, retorno à porta correta. Sem escurecer a tela inteira permanentemente como substituto de composição.
- Plantas internas podem ser maiores que a projeção externa, desde que a linguagem arquitetônica, função, proporção de portas e mobiliário sejam coerentes. Não forçar formato quadrado nem 7×7; a planta deve surgir do uso e da circulação. Identidade própria por morador, objetos e micro-histórias, possibilidade de reformas e decoração.
- Aproveitar componentes modulares, Y-sort por base, luz interna, colisão, rotinas, portais e testes já produzidos. Mundo contínuo reservado a estruturas abertas ou exceções futuras explicitamente autorizadas. Não replicar o piloto de Teo em todas as casas.

## Retorno seguro: primeira tarefa do Claude

Não reverter commits nem instalar APK antigo para simular a decisão. A sala contínua ativa do Teo tem revisão 1; o layout atual escreve v10 com revisoes_salas={"teo":1}. A função SalaSave.preparar hoje recusa qualquer conjunto de revisões diferente. Desativar a flag continua isoladamente também seria incorreto: renderer separado não tem necessariamente a arte compatível, e o gate atual reprova planta revisionada sem modo contínuo.

1. Preservar a CI verde de 0413db9 como referência. Recuperar a definição legada 11×9 de `godot/data/pilotos/teo_legado_v9.json` e a arte `sprites/interior_teo_f1` como retorno técnico inicial, sem declarar a arte aprovada. Se outra planta for escolhida, medir antes de alterar. A planta definitiva pode ser maior e modular.
2. Manter save v10 e criar revisão 2 para Teo. Implementar migrações explícitas das revisões 0 (v9 e anteriores) e 1 (v10 do piloto) para a nova planta. Preservar posição válida quando a geometria realmente coincidir; senão mapear regiões funcionais para piso seguro e acessível. Preservar todos os demais campos, inclusive saves no exterior e em outras salas. Recusar revisão futura/desconhecida antes de mutar estado; nunca retirar metadados para fingir compatibilidade. Manter publicação atômica.
3. Generalizar o gate de plantas para admitir sala separada revisionada, exigindo procedência, dimensões, colisão, saída e migração seguras. Preservar o gate e os testes de continuidade na fixture experimental. Não remover provas nem relaxar critérios para fazer CI passar.
4. Restabelecer o enquadramento interior próprio, somente a sala visível, NPC sem duplicação, interação, iluminação, ausência de chuva no interior e transição breve. Tratar saída/entrada, loja fechada, toque, colisão, save/reload, sono e eventos. Testar movimentos reais, posições de todos os pisos da revisão 1, v9→v10 rev2, v10 rev1→rev2, v10 rev2 roundtrip, recusa de revisão desconhecida, save em disco, QA em cena, desempenho e APK. Evidências antes/depois e revisão no S23 antes do aceite.
5. Após estabilizar Teo, avançar mercearia com planta própria, casa principal e oficina, mas não limitar a missão a interiores. Retomar as frentes B/C/D da MM15: ambiente, fauna, agricultura, moradores, economia, animações.

## Orçamento e registro

Último saldo do ledger: 1075,4, reserva 300 intacta. Lote F 98/120; arquitetura 22/22, sem saldo dessa categoria. Não usar os 22 restantes em arquitetura sem autorização ou realocação explícita. Retorno técnico e migração não exigem novas gerações pagas. Usar ativos existentes rastreáveis; novos ativos só com categoria autorizada e validação pré-pagamento. Esta decisão não autoriza gasto adicional.

A decisão está registrada no GDD, checkpoint, AGENTS.md, CLAUDE.md e skills. Este commit contém somente documentação, não modifica a execução do mapa. O Claude deverá aplicar a primeira tarefa acima em código com validação independente. Não confundir aprovação da direção com aprovação da arte ou conclusão da migração.
