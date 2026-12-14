# Ilha Viva | Circulação interna, 14/12/2026

Base PR #20 a7a0950. Ensaio técnico isolado b621157. Sem promoção de etapa ou alteração do APK. [[GDD_FAZENDA]] · [[G1_PILOTO_A_COSTA]]

Na raiz, rodar `node tools/inspecionar_rotas_salas.mjs --test` e `node tools/inspecionar_rotas_salas.mjs > /tmp/salas.html`. Abrir o HTML para comparar a arte original e as células. A busca parte do spawn e usa quatro direções em piso f descontando objetos sólidos. Cada grupo requer ao menos um vizinho alcançável. Não verifica prioridade das ações nem NPCs móveis.

|Sala|Células alcançáveis|Grupos acessíveis|
|---|---:|---:|
|Teo|26|4|
|Bento|45|8|
|Lúcia|65|2|

A bancada visível termina perto de x=160 px. Os bloqueios (10,5) e (10,6) atingem x=175, sobre piso vazio. Teste em cópia da planta liberou ambas as casas, retirou a leitura sobre (10,6) e manteve os outros dois alvos da leitura. Resultado de 47 células, 8 grupos, sem perda de rota. O arquivo da oficina mede 240 × 159 e foi preservado em escala nativa. Não atribuir o bloqueio lateral à diferença vertical de um pixel.

Antes de aplicar, validar em cena a passagem pelo lado direito nos dois sentidos, leitura, conversa com Bento, encomendas e retorno após recarregar. A revisão visual da costa depende das capturas do polimento #21. O antes/depois da #20 mostra concentração junto à placa sul. Não duplicar a intervenção da #21.
