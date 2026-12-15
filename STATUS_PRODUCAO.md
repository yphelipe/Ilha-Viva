# STATUS DE PRODUÇÃO · Ilha Viva

Atualizado em 15/12/2026. Produção principal transferida do Codex para Claude. Este arquivo é a fonte única de acompanhamento externo: reescrever a cada etapa publicada.

## 1. Branch e commit de referência
- **Branch de produção:** `claude/producao-ilha-viva` (PR de produção → base `novo-rpg/primeira-pescaria-galinheiro`, para o diff mostrar só o trabalho novo).
- **Base de continuidade:** `novo-rpg/primeira-pescaria-galinheiro` @ `1e88eb3f` (PR #38). Escolhida por ancestralidade: é descendente direta de `#37 rota-vila-foz-encosta` (0d03af1b), `#35 encosta-baunilha`, `padaria-moinho`, `#33 alas-vila-revisao`, da cadeia G1/G2/Cabo/Tinturaria (`tmp-integracao-cabo-30`, `qa-tinturaria-29`…) e da antiga `claude/novo-rpg-base-limpa` (9c188098, minha MM21-F). Nenhuma branch remota tem avanço posterior ao `1e88eb3f` (verificado com `git merge-base --is-ancestor` e `rev-list --count` em 12 branches).
- **Não integrados (a avaliar, não perdidos):** `novo-rpg/arquitetura-vila-3` (+2: 4a8b5877 três plantas/toque nas alas, 541cf385 matriz histórica), `jarbas/plantas-vila-dez14` (+1: 14440468 alcova/galeria/sala de montagem). `git cherry` mostra os três como patches ainda não presentes. `main` (ba3811fc, 28/11) está 830 commits atrás e 50 à frente por história antiga: não usar.
- PRs abertas examinadas: #33 (alas da vila), #35 (Encosta da Baunilha, passarelas, apicultura), #37 (rota Foz→Encosta), #38 (primeira pescaria e galinheiro); #11–#32 são a cadeia experimental/QA empilhada (cada uma sobre a anterior).

## 2. Etapa atual
**P0 · Recuperação e arquitetura** (concluída nesta publicação): base escolhida, ledger conciliado, ZIP de referências lido (83 arquivos, 81 distintos, mesmo conjunto catalogado em `MM40B_83_REFERENCIAS.md`).
**P1 · Casa das Poedeiras (galinheiro) – construção central de telhado vermelho REPROVADA pela direção.** Diagnóstico: arte `oficio_pesqueiro_capoeira` (96×75) é chapada, sem contorno escuro, telhado em placa única sem telhas legíveis, parede baixa, porta e janela sem moldura; destoa do acabamento de `casa_d` (régua de acabamento).
Próximas entregas, em ordem: P1 nova fachada do galinheiro (PixelLab, com sombra/base/terreno) → P2 revisão das demais construções da fazenda e da vila contra a régua → P3 vegetação por ambiente, caminhos e colisões → P4 interiores com personalidade → P5 animais e personagens (masculino/ferramentas) → integração das branches paralelas.

## 3. Artes criadas e efetivamente integradas
Nenhuma nova nesta publicação (ver seção 4). Inventário herdado: 2.255 ativos no manifesto, 1.334 PNG.

## 4. Créditos PixelLab
- Saldo real confirmado pela API em 15/12/2026: **446,6**. Ledger conciliado (`pixellab_saldo.consultar()` → "ledger confere", 0 pendências).
- **Divergência encontrada e conciliada:** o ledger de `1e88eb3f` dizia 455,6; a API informou 446,6. Foram 9,0 créditos debitados fora de qualquer ledger publicado (provavelmente execução local do Codex não publicada; nenhuma branch remota tem entrada posterior). Registrado como `CONC_001` (`tools/conciliar_saldo.py`, saldo lido da API, nunca digitado). **Pendência: Yan/Codex confirmarem a origem dos 9,0.**
- Gastos desta produção: 0,0 até aqui.
- Política vigente (14/12): saldo existente como único limite, sem reserva nem cota; sem compra/recarga/saldo negativo.

## 5. Testes e problemas
Ainda não executados nesta branch (apenas o ledger/arte): `check_art` OK (ARTE_PROCEDENCIA_OK). Problema conhecido: `import.log`/`mm14.log` e `*.uid` surgem como mudanças após testes; não commitar os logs.

## 6. Capturas reais do jogo
Antes (HEAD 1e88eb3f, Godot 4.6.3 headless/xvfb 1170×540): `Obsidian/producao/antes_casa_galinheiro.png` (a construção reprovada ao centro).

## 7. APK
Último APK ARM64 de teste publicado pelo PR #38: **41.554.095 bytes** (41.504.009 → 41.554.095, +0,050086 MB). Meta de crescimento do projeto: 400 MB de conteúdo útil (AGENTS.md). Este trabalho ainda não gerou APK.

## 8. Pendências de integração
1. Aceite artístico de Yan/direção para cada arte nova (CI verde não equivale a aceite).
2. Integrar `arquitetura-vila-3` e `jarbas/plantas-vila-dez14` (plantas distintas de Teo/Bento/Lúcia, alcova/galeria) após conferir conflitos de `farm_layout.json`/`make_layout.py`.
3. Teste em aparelho físico Android: não realizado.
4. Origem dos 9,0 créditos externos.
