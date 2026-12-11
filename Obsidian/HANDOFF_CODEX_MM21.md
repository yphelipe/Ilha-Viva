# MM21 | Handoff único para Codex
11/12/2026, após Claude concluir tarefa MM21. Esta branch é candidata, não versão final. Yan determinou aproveitar o limite do Claude primeiro, depois Codex. Não pressupor que finalizar a tarefa significa esgotar o limite.

## Origem e evidências
- Claude `a298623c20bdea3506d7eb33365f7d835b468c71` (documentação de f9fc026), CI 48844944564 success, APK 16555777869, captura 16556817551, boot 16555438411. Mata dos Baobás 128x38, coleta de aloé, novas agendas Teo. Ver HANDOFF_CLAUDE_MM21.md e MM21_MATA_DOS_BAOBAS.md.
- Pesquisa e integração `aab660f462179c1c52527a986ac9476223c48eb7`, CI 48831054799 success. Avatar, profissões, recuperação narrativa, controle mobile e biblioteca de estudos cumulativa. A CI 48822507860 tinha falha de teardown apesar de 164/0; a posterior passou com runtime idêntico. Não apagar o histórico.
- Mercado e residentes `6dae8d925d8e15c20f2bec4da853e5571bffd152`, CI 48830266947 success (inclui ff5592a, CI 48820390273). Corrige quantidade a preço cheio e reposicionamento de NPC ativo em célula compartilhada.
- A árvore candidata integra os três pais e preserva as branches fonte. Não modificar a branch Claude; comparar novos commits antes de consolidar.

## Prova antes de promover
CI completa com testes de criação dos dois avatares, profissão/save v17, narrativa, multitoque, nova região, agenda, residência, economia, QA real, desempenho, boot APK. Não desativar gates; se recurso ainda em uso repetir diagnóstico de lifetime e reproduzir, não chamar intermitência de corrigida. Gerar artefato ARM64 e verificar o S23 (pendente). Conferir novo mapa via make_layout.py e patch encadeado, não edição direta do JSON. Avaliar escala/oclusão em movimento, capturas não equivalem a aceite visual.

## Macromissões seguintes, por dependência
1. Inventário e capacidade: Claude atingiu 36 IDs, mochila 12x3 e economy_tests limita catálogo. Não resolver apenas aumentando o teto sem UX: paginação real, categorias, seleção e transações atômicas; manter identidade base separada de qualidade/quantidade. Migrar save e todos os canais (remessa, despensa, receita, máquina, presente, pedido, alimentação, cartas/loja) antes de ativar qualidade. Gates de conservação e saturação base.
2. Agricultura/produção: rebrota, qualidade e fases com arte apropriada, preços equilibrados pelo laboratório 33; máquinas físicas, fila, tempo, entrada reservada e saída persistida; evitar duplicar ObrasProp.
3. Mundo e vida: região leste já jogável. Diferenciar habitats/pesca, melhorar circulação e pontos de interesse, aprofundar agendas e fauna. Progressão por escolhas, projetos comunitários, personagens e família. Não criar terreno vazio ou alegar IA autônoma sem prova.
4. Arte/experiência: acabamento conforme interior_casa_d.png, PixelLab obrigatório, rever árvores/sombras/água, baobá marco visual, ícones de aloé/leite e identidade do avatar masculino. Lêmure atual reprovado por escala, não ativar. Trava de interiores e reserva 300 intactas; não presumir orçamento novo ou aprovação. Saldo histórico 921,6.
5. Android, áudio, estabilidade: teste real S23, perfil de frame time/memória e retomada de save; controles e UI profissionais.

## Engenharia reversa preservada
Ler biblioteca_mm17 relatórios 31–39, matriz cobertura_referencia_mm19.json, métricas e ferramentas auxiliares. 3550/3550 cabeçalhos XNB, 69 catálogos centrais, 259 mapas, 23669 corpos IL disponíveis e fluxo estrutural; não alegar semântica ou execução integral. Recuperação do APKS pela Biblioteca, validar bytes reais e hash, nunca colocar binários comerciais em Git. Ver docs 35/36. Preservar arte, textos, código e áudio autorais.


## MM21-F | Passagem final Claude → Codex (11/12/2026)
Claude encerrou a última tarefa. Head 9c1880984691575da47bbfe64758e0a7fa8b0dce, CI 48861702189 success, APK 16565081422. Código 6a0045a CI 48861660060 success, anterior 50d737b CI 48860423683 failure. Base integrada c76cb5a37bb7d3f89b9744a640a9c54dccce8bf3 CI 48854171830 success, APK 16560403953. Reunidos os 19 arquivos da MM21-F sobre a base integrada, incluindo blobs PixelLab originais, manifesto, respostas, régua, ledger, renderer e regressões; apenas dois documentos exigiram concatenação de acréscimos. Dois pais, preservadas as branches anteriores. Saldo registrado 918,6 (3,0 gastos), reserva 300; não é consulta ao saldo ao vivo. Revisão visual independente das três evidências: ícone de leite legível; aloé com contraste baixo; planta pós-colheita sem espiga, mas com base e estilo discrepantes; sombras reforçadas discretamente, sem corrigir geografia/escala. Não aprovar arte automaticamente. Masculino/ferramentas, fauna, ponte e S23 pendentes. Nova CI conjunta obrigatória. Próxima frente MM22 inventário expansível, sem gerar novos itens/arte antes de eliminar limite estrutural de 36 IDs. Esta integração é via GitHub; nenhuma sessão externa Codex foi iniciada por esta ferramenta.

## MM22 | Entrega de continuidade
Antes de alterar o jogo: confira CI e head da candidata novo-rpg/mm21f-base-codex. Parta dela se verde. Não gerar arte nem itens para apenas preencher grade. Investigue mochila, despensa, remessa, cozinha, lojas, HUD e validações. Separar capacidade de apresentação de catálogo de itens; paginação/scroll com seleção estável, preservar todos os produtos existentes e saves. Introduzir transações autorais e invariantes de conservação em testes, antes de ativar qualidade, rebrota ou automação. Depois implementar fatias integradas e atualizar checkpoint. Não se declarar Codex executado por mera existência do handoff.
