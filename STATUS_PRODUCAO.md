# STATUS DE PRODUÇÃO · Ilha Viva

Atualizado em 15/12/2026. Produção principal transferida do Codex para Claude. Este arquivo é a fonte única de acompanhamento externo: reescrever a cada etapa publicada.

## 1. Branch e commit de referência
- **Branch de produção:** `claude/producao-ilha-viva` (PR de produção → base `novo-rpg/primeira-pescaria-galinheiro`, para o diff mostrar só o trabalho novo).
- **Base de continuidade:** `novo-rpg/primeira-pescaria-galinheiro` @ `1e88eb3f` (PR #38). Escolhida por ancestralidade: é descendente direta de `#37 rota-vila-foz-encosta` (0d03af1b), `#35 encosta-baunilha`, `padaria-moinho`, `#33 alas-vila-revisao`, da cadeia G1/G2/Cabo/Tinturaria (`tmp-integracao-cabo-30`, `qa-tinturaria-29`…) e da antiga `claude/novo-rpg-base-limpa` (9c188098, minha MM21-F). Nenhuma branch remota tem avanço posterior ao `1e88eb3f` (verificado com `git merge-base --is-ancestor` e `rev-list --count` em 12 branches).
- **Não integrados (a avaliar, não perdidos):** `novo-rpg/arquitetura-vila-3` (+2: 4a8b5877 três plantas/toque nas alas, 541cf385 matriz histórica), `jarbas/plantas-vila-dez14` (+1: 14440468 alcova/galeria/sala de montagem). `git cherry` mostra os três como patches ainda não presentes. `main` (ba3811fc, 28/11) está 830 commits atrás e 50 à frente por história antiga: não usar.
- PRs abertas examinadas: #33 (alas da vila), #35 (Encosta da Baunilha, passarelas, apicultura), #37 (rota Foz→Encosta), #38 (primeira pescaria e galinheiro); #11–#32 são a cadeia experimental/QA empilhada (cada uma sobre a anterior).

## 2. Etapa atual
**P1 · Casa das Poedeiras (galinheiro) — ENTREGUE como candidato, aguardando aceite de Yan.** A construção central de telhado vermelho (capoeira `oficio_pesqueiro_capoeira`, 96×75, chapada, sem contorno, telhado em placa única, composição por sobreposição de peças) foi substituída por arte própria `sprites/galinheiro_casa_poedeiras` (94×78): telhado de ardosia azul com telhas individuais e lucarna, reboco claro com enxaimel castanho, embasamento de pedra, porta humana à esquerda (px 12–33, alinhada à célula-gatilho) e portinhola com rampa à direita (px 60–76). Sombra de contato reforçada (rx 42, alfa 0,24). Pegada de colisão recalculada (faixa dy=-4 agora bloqueia: 14 px de telhado) via `tools/make_layout.py`.
Próximas entregas, em ordem: P2 revisão das demais construções da fazenda e da vila contra a régua (casa_d é a régua de acabamento; mercearia/Teo/oficina/celeiro/estufa a auditar) → P3 vegetação por ambiente, caminhos e colisões → P4 interiores com personalidade → P5 animais e personagens (masculino/ferramentas) → integração das branches paralelas (`arquitetura-vila-3`, `jarbas/plantas-vila-dez14`).
## 3. Artes criadas e efetivamente integradas
| Arte | Estado | Observação |
|---|---|---|
| `sprites/galinheiro_casa_poedeiras` (94×78, H3, variante e) | **Integrada na cena** (candidato, sem aceite artístico) | Substitui a capoeira vermelha. Testes `arquitetura`, `mm12_id`, `mm11`, `obras_prop` verdes. |
| variantes a, b, c, d | Geradas e **rejeitadas** (custo registrado) | a/c: telhado azul chapado; b: telhado ondulado sem telhas; d: faixa vermelha, ninho de palha e porta de celeiro destoam. Em `art_candidatos/galinheiro_producao/`. |
Limitações vistas na captura: a "musgo" na cumeeira lê-se como pingos ocres; o telhado azul é mais frio que o restante da fazenda (intencional: identidade própria, mas precisa de aprovação); o postigo/rampa convivem com sobras de objetos antigos (barril e tábua) na soleira.
## 4. Créditos PixelLab
- Saldo real confirmado pela API: **441,6** (446,6 → 441,6 após 5 pedidos de 1,0 do galinheiro). Ledger concilia (`pixellab_saldo.consultar()`).
- **Divergência inicial conciliada:** o ledger de `1e88eb3f` dizia 455,6; a API informou 446,6. Foram 9,0 créditos debitados fora de qualquer ledger publicado (provável execução local do Codex não publicada). Registrado como `CONC_001` (`tools/conciliar_saldo.py`, saldo lido da API, nunca digitado). **Pendência: Yan/Codex confirmarem a origem dos 9,0.**
- Gastos desta produção (lote H3, arquitetura): 5,0 — `H3_galinheiro_producao_a…e`, 1 aproveitado, 4 rejeitados.
- Política vigente (14/12): saldo existente como único limite, sem reserva nem cota; sem compra/recarga/saldo negativo.
## 5. Testes e problemas
Godot 4.6.3 headless: `arquitetura_tests` OK (corrigido: a arte nova substitui a composição `aviario_view.fachada`; teste agora mede a arte real), `mm12_id` 250/0, `mm11` 163/0, `obras_prop` 154/0. Gates Python: `check_art`, `check_escala`, `check_implantacao`, `check_mapa_estrutura` OK; `make_layout.py` regenerado (só o objeto `galinheiro` mudou). **Ainda não executados nesta branch:** CI espelho completo, QA em cena completo, APK, aparelho físico.
Problemas: `*.uid` e `import.log`/`mm14.log` aparecem como mudanças após rodar o Godot (não commitados).
## 6. Capturas reais do jogo
Godot 4.6.3 (xvfb, 1170×540, HUD, mesma câmera e hora): `Obsidian/producao/antes_depois_galinheiro.png` (acima: antes, HEAD 1e88eb3f; abaixo: depois), `antes_casa_galinheiro.png`, `depois_casa_galinheiro.png`, `antes_comparativo_casa_d_galinheiro.png`.
## 7. APK
Último APK ARM64 de teste publicado pelo PR #38: **41.554.095 bytes** (41.504.009 → 41.554.095, +0,050086 MB). Meta de crescimento do projeto: 400 MB de conteúdo útil (AGENTS.md). Este trabalho ainda não gerou APK.

## 8. Pendências de integração
1. Aceite artístico de Yan/direção para cada arte nova (CI verde não equivale a aceite).
2. Integrar `arquitetura-vila-3` e `jarbas/plantas-vila-dez14` (plantas distintas de Teo/Bento/Lúcia, alcova/galeria) após conferir conflitos de `farm_layout.json`/`make_layout.py`.
3. Teste em aparelho físico Android: não realizado.
4. Origem dos 9,0 créditos externos.
