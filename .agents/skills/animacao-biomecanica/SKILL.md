---
name: animacao-biomecanica
description: Criar sprites e animações de humanos e animais com anatomia, movimento, apoio e escala plausíveis.
---

# animacao-biomecanica

Status: procedimento inicial v1; validar e refinar com evidência de cada missão.

1. Identifique espécie, idade, anatomia, marcha e ação; consulte referência verificável de movimento. Use protagonista aprovado como régua.
2. Liste ações necessárias, quatro direções quando aplicável, poses-chave, contatos dos pés e cadência. Respeite alternância contralateral quando apropriada à marcha, distribuição de peso, orientação de ferramenta e contato com alvo.
3. Defina pivô de solo e posição lógica; ação estacionária não desloca entidade; locomoção sincroniza velocidade e ciclo. Em natação, escalada e repouso, ancoragem por estado e suporte anatômico.
4. Produza folha individual por entidade, alfa real, sequência e duração por quadro; não alterar sprites aprovados. Valide transições, continuidade visual, ausência de recortes de membros, deslizamento e espelhamento indevido de assimetrias.
5. Renderize em HTML com inspeção quadro a quadro, direções e ações no cenário. Teste automático valida contratos, não naturalidade. Revisão humana decide promoção.
Saída: folha, manifesto, visualizador/prova, resultados e pendências.

## Requisito aprovado: rigging híbrido 2D
Planejar rigs por família anatômica, hierarquia de ossos, FK/IK, limites articulares, contatos de mãos e pés, pivô de chão e ferramentas. Exportar quadros pixel art sem interpolação borrada; comparar com poses manuais e preservar animações aprovadas. Usar piloto separado e validação visual antes de substituir qualquer sprite. Este procedimento ainda não foi validado nesta sessão; Codex relatou um rig humano não publicado.

## Comparativo Flow/Gemini | Raposa, após CP-21
Pranchas 802885621_1795954417879298.jpg (WebP 857×1536, grade 2×5, dez poses laterais) e 405551823_1795954418613556.jpg (WebP 1536×1147, grade 4×3, doze poses, quatro de marcha). Recortes RGBA sem ampliação, pivô inferior central, largura mediana da marcha 400 vs 350 px, altura 216,5 vs 188 px. Ganho de resolução útil não garante nitidez nativa nem biomecânica. Poses semelhantes, não declarar ciclo aprovado. 44 verificações de recorte e seis testes Chromium em viewport móvel, sem erros ou pedidos externos. HTML Ilha_Viva_Raposa_Comparativo.html e ZIP Ilha_Viva_Raposa_Flow_Assets.zip locais, 22 recortes incluindo material de referência anterior; não adicionar todos como novos assets únicos. Não substituir atlas anterior, sem integração ao Campo 13. Usuário dispõe de 1020 créditos Flow, não houve gasto de créditos por ChatGPT. Priorizar geração de poses distintas, pranchas menores e vistas direcionais faltantes antes de considerar vídeo; manter reserva de créditos. Arquivos binários ainda locais.

## Flow | Raposa direcional
Fonte integral 692277.jpg (WebP 857×1536), dez poses em duas colunas. Selecionados seis recortes RGBA sem redimensionamento: frontal, traseira, diagonal frontal, variante diagonal frontal, diagonal traseira candidata e perfil com cabeça voltada para trás. Omitidas quatro poses redundantes (4,7,8,9). Células 414×317, pivô provisório [207,309]; contato real das patas, perspectiva e escala final pendentes. Não são ciclos de caminhada nem oito direções animadas. 24 verificações gráficas e 14 testes Chromium 144.0.7559.96 em viewport móvel, sem erros JS ou solicitações externas. HTML Ilha_Viva_Raposa_Direcoes.html e ZIP Ilha_Viva_Raposa_Direcoes_Assets.zip entregues localmente; sem integração ao Campo 13 ou sincronização binária. Evitar novas gerações da raposa até integração; usar Flow para vistas faltantes e reservar créditos de vídeo. Nenhum gasto de créditos pelo ChatGPT.

## Ovinos | lote de produção após CP-21
Fonte 108010824_1795989723998498.jpg, WebP 857×1536. 20 recortes candidatos: 10 ovelha e 10 carneiro, cada qual 5 vistas/variantes direcionais, 4 poses de marcha e 1 repouso deitado. Largura mediana 241 px; células 304×272, pivô provisório [152,260], sem ampliação. 60 verificações gráficas e 35 testes Chromium offline, zero erros JS e requisições externas. Pacote Ilha_Viva_Ovinos_Assets.zip e visualizador Ilha_Viva_Ovinos_Poses.html locais; não integrados nem sincronizados binariamente. Marcha não validada biomecanicamente. Poses de repouso em pé, corrida, alimentação, água, transições e cordeiro pendentes. Usuário rejeitou animação por vídeo Flow; manter geração de pranchas estáticas em lotes, rigging e polimento posteriores. Avançar cavalo/potro e demais espécies sem travar numa única família.

## Gemini | Lote doméstico de nove pranchas
Fontes 692673–692681.jpg (WebP 1536×1147), 144 slots. 128 recortes candidatos RGBA sem redimensionamento, 16 retidos por sobreposição de vegetação: ovelha 8, carneiro 4, cordeiro 4 retidos. Bovinos e equinos 16 candidatos por prancha. Identidade: ovelha, carneiro, cordeiro, vaca holandesa (não substituir Jersey anterior), touro, bezerro, cavalo, potro e equino candidato 692680 (não aprovado como burro; muito semelhante ao cavalo). Células 448×352, pivô provisório [224,336], recorte conexo e despill de borda. Grama e água de contato podem permanecer incorporadas; separar no polimento. Pivôs de repouso e escala física pendentes. 384 verificações de recorte e 148 verificações Chromium offline, zero erros JS e solicitações externas. Não equivale a aprovação biomecânica. ZIP Ilha_Viva_Domesticos_Gemini_Assets.zip e HTML Ilha_Viva_Domesticos_Gemini.html locais; ainda não integrados ao Campo 13 nem sincronizados binariamente. Preservar poses ovinas anteriores. Priorizar Gemini, Flow apenas complementar se desejado. Próximos lotes: suínos, aves domésticas, fauna selvagem e raposa-cinzenta com alimentação, caça e dieta oportunista. Não repetir pranchas inteiras por pequenas falhas. Exigir pranchas separadas sem vegetação decorativa; objetos consumíveis independentes, exceto poses de contato indispensáveis.

## 2026-11-30 | Inventário dos 30 originais Animais RPG
Recebido Animais rpg.zip com 30 JPEG, dimensões 2048×2048, 2304×1856, 2400×1792, 2752×1536 ou 2816×1536. Recortados sem ampliação 432 PNG RGBA: 263 fauna e 169 ecologia. 264 candidatos, 60 revisão de borda, 64 revisão de contexto, 16 revisão de asas, 28 bloqueados por identidade. 35 categorias operacionais. Raposa-cinzenta 20 poses + 12 de caça, variantes de pranchas 8, 15, 18 preservadas apenas como fontes. Coelho com poses de cervo, galo com poses de galinha, cervo macho sem chifres em parte do ciclo e esquilo dormindo com anatomia de cervo bloqueados. Suínos A/B sexo não confirmado; esquilo avermelhado não substitui automaticamente o cinzento. Preservar Jersey e demais assets já integrados. Ecologia reextraída dos originais maiores; estados botânicos inadequados, textos, cenário, desfoque e misturas excluídos seletivamente. Água, alimentos, presas e asas translúcidas requerem tratamento por camadas. Candidatos não são animações validadas. 2160 verificações de integridade gráfica e 46 verificações Chromium offline, sem erros JS ou requisições externas. Entrega local Ilha_Viva_Animais_RPG_Processados.zip (73.644.317 bytes), Ilha_Viva_Animais_RPG_Inventario.html (10.208.784 bytes), manifestos, fontes e scripts. Não alterado Campo 13, nem enviados binários ao GitHub. Próxima missão: integração seletiva ao jogo, ampliar reprodução/recursos alimentares e predação com balanço de matéria. Evitar nova rodada de artes antes de usar o acervo existente; faltantes específicos podem ser gerados em paralelo.

## Campo 19 | CP-27

Derivar passo da distância efetiva, usar histerese nas trocas de eixo e testar continuidade entre fases. Vincular entradas e saídas de indivíduos à janela de apresentação. Usar altura de voo interpolada a partir da posição lógica.


## Aprendizado CP-36 (Godot M04)
- **Gatilho:** animal "pisca" em movimento.
- **Procedimento:**
  1. Medir com `godot/scripts/tests/flicker_compare.gd`: trocas de pose abaixo de 0,22 s, vai-e-volta e silhueta.
  2. Nunca usar pose deitada ou sentada como "parado" de quem anda.
  3. Aplicar permanência mínima de pose, histerese de velocidade e de direção.
  4. Posicionar o sprite em pixel inteiro.
- **Evidência:** M03 com 3 trocas abaixo de 0,22 s e 11 alternâncias andar ↔ deitada em 20 s; M04 com 0.


## Aprendizado CP-37 (Godot M05, comprovado por `gait_tests.gd`)
- **Gatilho:** animal "arrasta" ou "patina".
- **Procedimento:** gerar os quadros por cinemática (perna de 2 ossos); o pé de apoio recua no corpo exatamente a distância percorrida: `D = S/duty` e, se o desenho for escalado por `k`, `D_px = D_local × k`. Avançar a fase com a distância, não com o tempo. Verificar alcance da perna (nenhum pé apoiado fora do alcance). Marcha por faixa de velocidade, histerese de ±10 px/s.
- **Falhas evitadas:** D em unidades locais com desenho escalado (deslizamento de 10–20%); stride e D independentes; pose deitada como "parado".
- **Evidência:** 13 marchas, deslizamento ≤ D/N; 0 violações em 392 quadros. **Limite:** a tolerância é um passo de quadro (até 4 px no galope); arte candidata sem aprovação humana.

## Aprendizado M16 (movimento em unidades físicas, comprovado por `hero_tests`/`animal_tests`/`moradores` e vídeos)
- **Gatilho:** personagem "desliza", corre sem motivo ou muda de velocidade de uma vez.
- **Procedimento:** defina velocidades em m/s (20,6 px/m): protagonista passeio 1,0, caminhada 1,5, corrida 3,4; moradores 26 px/min de jogo; animais por espécie em `movimento_m16.json`. Aceleração/desaceleração suaves; a passada avança com a DISTÂNCIA (ciclo D por corpo, `tools/calibra_heroi.py`, cadência natural: caminhada ≈ 1,6 Hz, corrida ≈ 2,6 Hz) e a tolerância de deslizamento é proporcional ao passo (`clampf(0.1*D,3,5)` px). Ciclos de caminhada com ≥ 8 quadros. Moradores nunca correm por padrão e sempre andam a um destino real (grafo, janelas de serviço dimensionadas pela distância real: obra do Tobias 6,5 h).
- **Falhas evitadas:** constantes de fase fixas nos testes (use as do player), janelas de serviço curtas demais para a nova velocidade (tempo de caminhada 1374 px ≈ 53 min).
