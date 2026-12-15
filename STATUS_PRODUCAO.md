# STATUS DE PRODUÇÃO · Ilha Viva

Atualizado em 15/12/2026. Produção principal transferida do Codex para Claude. Este arquivo é a fonte única de acompanhamento externo: reescrever a cada etapa publicada.

## 1. Branch e commit de referência
- **Branch de produção:** `claude/producao-ilha-viva` (PR de produção → base `novo-rpg/primeira-pescaria-galinheiro`, para o diff mostrar só o trabalho novo).
- **Base de continuidade:** `novo-rpg/primeira-pescaria-galinheiro` @ `1e88eb3f` (PR #38). Escolhida por ancestralidade: é descendente direta de `#37 rota-vila-foz-encosta` (0d03af1b), `#35 encosta-baunilha`, `padaria-moinho`, `#33 alas-vila-revisao`, da cadeia G1/G2/Cabo/Tinturaria (`tmp-integracao-cabo-30`, `qa-tinturaria-29`…) e da antiga `claude/novo-rpg-base-limpa` (9c188098, minha MM21-F). Nenhuma branch remota tem avanço posterior ao `1e88eb3f` (verificado com `git merge-base --is-ancestor` e `rev-list --count` em 12 branches).
- **Não integrados (a avaliar, não perdidos):** `novo-rpg/arquitetura-vila-3` (+2: 4a8b5877 três plantas/toque nas alas, 541cf385 matriz histórica), `jarbas/plantas-vila-dez14` (+1: 14440468 alcova/galeria/sala de montagem). `git cherry` mostra os três como patches ainda não presentes. `main` (ba3811fc, 28/11) está 830 commits atrás e 50 à frente por história antiga: não usar.
- PRs abertas examinadas: #33 (alas da vila), #35 (Encosta da Baunilha, passarelas, apicultura), #37 (rota Foz→Encosta), #38 (primeira pescaria e galinheiro); #11–#32 são a cadeia experimental/QA empilhada (cada uma sobre a anterior).

## 2. Etapa atual
**Correção de direção (Yan, 15/12/2026): a casa do jogador (`casa_d`, fachada e interior) é a referência de traço do jogo inteiro; não foi alterada.** Critério, exemplos e medições em `Obsidian/GUIA_TRACO_CASA_D.md` e `tools/check_traco.py` (relata 26 artes de fachada/interior que destoam: só a casa_d tem contorno escuro fechado, 90 cores e textura densa; as demais têm 10–31 cores, 0 pixel quase preto e áreas lisas).
**P1 · Casa das Poedeiras (galinheiro) — integrada como candidato, MAS SINALIZADA PARA SUBSTITUIÇÃO** (traço liso, divergente da casa_d; origem do gabarito de massa desenhado por script `tools/guias/` a confirmar por Yan sob a regra "nada desenhado por código"; os pixels finais são do PixelLab). Permanece na cena só porque a alternativa é a capoeira vermelha já reprovada.
**Tentativas de gerar o galinheiro no traço da casa_d (todas PixelLab, nenhuma integrada):** pixflux+gabarito (5 var.), pixen (a, d, e), bitforge style_image=casa_d (a, b), pixflux init=casa_d (a). Resultado: pixen reproduz o traço (contorno escuro, telha por telha) mas sai **isométrico** (ignora `view=side`/`direction=south`), bitforge sai ruidoso/cinza, init=casa_d reproduz a mesma casa. Nenhum método testado entrega frontal + traço da casa_d. Próximo passo proposto (sem gastar além do saldo): pixen com seeds/descrições da própria casa_d (prompt original truncado no ledger), ou pixflux por componentes (telhado/parede/porta) montados por script de integração.
Próximas entregas, em ordem: P2 substituir as fachadas destoantes seguindo o guia (começar pelo galinheiro) → interiores (mobiliário próprio por morador: hoje a oficina e a mercearia reutilizam cama de retalhos, abajur e fogão de pedra da casa_d nos anexos = mesmo cômodo repetido) → P3 vegetação/terreno → P5 animais/personagens/UI → integrar `arquitetura-vila-3` e `jarbas/plantas-vila-dez14`.
Integrado nesta rodada sem arte nova: sacos de feno e barril de água (recortes PixelLab `H1_moveis_loja_f1`/`H1_moveis_benef_f1`) na parede do interior do galinheiro, com colisão (células 5 e 7); ferramenta `captura_predio.gd` (`--qa-livre`, `--interiores`); CI passa a rodar em `claude/producao-**`.
## 3. Artes criadas e efetivamente integradas
| Arte | Estado | Observação |
|---|---|---|
| `sprites/galinheiro_casa_poedeiras` (94×78, H3 variante e) | **Integrada (candidato; SUBSTITUIÇÃO sinalizada)** | Traço divergente da casa_d; ver §2. Testes `arquitetura`, `mm12_id`, `mm11`, `obras_prop`, `aves`, `primeira_pista`, `sala_save` verdes. |
| galinheiro_producao a–d; casa_producao_a; galinheiro_casad a, d, e (pixen); galinheiro_bitforge a, b; galinheiro_deriva_a | Geradas e **rejeitadas, não integradas** | MANIFEST `status: rejeitado` + nota. casa_producao_a foi gerada antes da correção do Yan (não substitui a casa_d). |
Medição de visibilidade ao entardecer (captura 18h e 19h, 1170×540, personagem em cena): a protagonista de chapéu e a porta do galinheiro nova se destacam do caminho e do canteiro; o vermelho dominante da capoeira antiga desapareceu. Capturas em `Obsidian/producao/` (ver §6).
## 4. Créditos PixelLab
- **Saldo inicial desta produção (API, 15/12):** 446,6. O ledger herdado dizia 455,6: **9,0 gastos externos** não publicados, registrados como `CONC_001` (pendência: Yan/Codex confirmarem a origem).
- **Custo desta rodada (lote H3, 1,0 por chamada, separado dos externos): 13,0** em 13 chamadas liquidadas (inclui `H3_galinheiro_puro_p1`, pixflux sem init, rejeitada: vista de canto): `H3_galinheiro_producao_a…e` (5), `H3_casa_producao_a` (1), `H3_galinheiro_casad_a/d/e` (3, pixen), `H3_galinheiro_bitforge_a/b` (2), `H3_galinheiro_deriva_a` (1). `H3_casa_producao_b` foi **cancelada antes do envio** (status `failed`, 0,0; saldo da API conferido; lock órfão removido após conciliação).
- **Saldo atual confirmado pela API: 433,6** (446,6 − 13,0). Ledger concilia (`pixellab_saldo.consultar()`).
- **Origem verificada:** todas as chamadas vão para `https://api.pixellab.ai/v2` (`tools/pl.py`: pixflux, pixen, bitforge); cada resposta guardada em `godot/art/_respostas/<ID>.json` traz `usage: {generations: 1.0}`, e o saldo da API caiu 1,0 por chamada. IDs de geração = `<ID>:sync` no ledger; arquivos em `art_candidatos/` e `art_rejeitados/`. Nenhuma credencial é gravada (token injetado pelo proxy; os scripts usam valor fictício).
- Política vigente (14/12): saldo existente como único limite; sem compra/recarga/saldo negativo; fila paga única com dedup, recibo, hash e conciliação.
## 5. Testes e problemas
Godot 4.6.3 headless: `arquitetura_tests` OK (corrigido: a arte nova substitui a composição `aviario_view.fachada`; teste agora mede a arte real), `mm12_id` 250/0, `mm11` 163/0, `obras_prop` 154/0. Gates Python (15/12 mesmo): `check_art`, `check_escala`, `check_implantacao`, `check_mapa_estrutura` OK; `make_layout.py` regenerado (só o objeto `galinheiro` mudou). **Ainda não executados nesta branch:** CI espelho completo, QA em cena completo, APK, aparelho físico.
Problemas: `*.uid` e `import.log`/`mm14.log` aparecem como mudanças após rodar o Godot (não commitados).
## 6. Capturas reais do jogo
Godot 4.6.3 (xvfb, 1170×540, HUD, mesma câmera e hora): `Obsidian/producao/antes_depois_galinheiro.png` (acima: antes, HEAD 1e88eb3f; abaixo: depois), `antes_casa_galinheiro.png`, `depois_casa_galinheiro.png` (casa original + galinheiro + protagonista, mesmo zoom/hora/HUD), `antes_comparativo_casa_d_galinheiro.png`, `comparativo_interiores_casa_d.png` (interior da casa do jogador ao lado de mercearia, Teo, oficina, galinheiro e galpão de secagem, mesmo zoom, protagonista como medida). Capturas das 13 construções (`captura_predio.gd`) revisadas em 15/12: casa, casa_teo, oficina, mercearia, padaria, moinho, tinturaria, secagem, trancado, apiário, cura, entreposto, ruína/cabana e lotes sul.
## 7. APK
Último APK ARM64 de teste publicado pelo PR #38: **41.554.095 bytes** (41.504.009 → 41.554.095, +0,050086 MB). Meta de crescimento do projeto: 400 MB de conteúdo útil (AGENTS.md). Este trabalho ainda não gerou APK.

## 8. Pendências de integração
1. Aceite artístico de Yan/direção para cada arte nova (CI verde não equivale a aceite).
2. Integrar `arquitetura-vila-3` e `jarbas/plantas-vila-dez14` (plantas distintas de Teo/Bento/Lúcia, alcova/galeria) após conferir conflitos de `farm_layout.json`/`make_layout.py`.
3. Teste em aparelho físico Android: não realizado.
4. Origem dos 9,0 créditos externos.
