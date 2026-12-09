# MM11 | Resultado (Claude, 10/12/2026) | candidato, NÃO aprovado pelo Yan

Branch `claude/novo-rpg-base-limpa`. Missão: `MM11_MISSAO_CLAUDE.md`. Nada aqui declara aprovação artística, paridade com Stardew ou CI verde de uma versão específica sem a evidência citada.

## Entregas (com prova)
| # | Item | Estado | Prova |
|---|---|---|---|
| 1 | Composteira física junto ao galinheiro (vazia/ativa/pronta, interação local, colisão, derivada do save v9) | integrada, candidata | commit 765057f; `mm11_tests`; `evidencias/mm11/composteira_3_estados.png`, `comp_*.png` |
| 2 | Reservatório de irrigação físico e condicional (cheio/vazio por `irrigacao.agua`, só existe com a rede de gotejo, sem campo novo no save) | integrado, candidato. **Cobertura/emissor NÃO tem arte** (amostra rejeitada: diagonal, não repete em tile) | commit 28442ab; `res_*.png`, `reservatorio_estados.png` |
| 3 | Lagoa: 2 taboas/juncos de margem (6 objetos sem colisão, só em grama que toca a água) + 2 ninfeias na água (decoração de chão, só em água interior, espaçadas) | integrada, candidata | commits 9a245d9, 8f57253; `lagoa_ANTES_mm10.png` x `lagoa_DEPOIS_mm11.png` (mesmo zoom 3 e posição), `lagoa_variantes_zoom3.png` |
| 4 | Ícones: 4 de 5 integrados (adubo, caldo_peixe, molho_peixe, truta); **semente_nabo reprovada** (22x31 > área útil 28x28) e mantém a sigla | parcial | `icones_lote_e_slots.png`; `ui_tests` (18 com ícone, 1 sem) |
| 5 | Galinhas | **arte animada NÃO feita** (ver abaixo). Só apresentação provisória sem arte nova: pulinho de 1 px inteiro ao andar, bicada periódica, repouso 1 px abaixo, relógio próprio | `world_view._atualiza_galinhas` |
| 6 | Povoado navegável | implementado, candidato (ver abaixo) | commit do povoado; `povoado_*.png`; `mm11_tests` (155 checks) |
| 7 | G8 | revisado, sem gasto | abaixo |

## Povoado (MM11-6)
- **Topologia:** o mapa passou de 40x26 para 72x26. A estrada que já saía da fazenda em (39,20) continua a leste até uma praça de 9x5; trilha norte até a casa do Teo; trilha até a mercearia. Travessia 100% a pé: sem portal, sem teleporte, câmera e colisão contínuas (a câmera usa `lay.w`). Nenhuma mudança no save (posição em px; layout não é save); o save v9 antigo carrega igual.
- **Determinismo:** o povoado é um post-step de `tools/make_layout.py` com gerador próprio, depois de toda a aleatoriedade da fazenda: nenhuma árvore, flor ou objeto das células x<40 mudou (a CI roda `make_layout && git diff --exit-code`).
- **Atividade útil:** o balcão da mercearia abre o mesmo catálogo da placa da estrada (compra paga agora, entrega na manhã seguinte). Teo **mora** no povoado: sai pela porta da casa dele (entrada [59,13]), anda ~50 células pela estrada até a lagoa, e volta a pé (antes surgia do nada na borda do mapa). Feira do portão (38,20) inalterada.
- **Mobiliário da praça com arte original já existente:** caixotes (`caixa_a`), barris (`reservatorio_cheio`), placas (`placa_a`). Construções: `casa_d` espelhada e com tom levemente diferente (modulate, sem pixel novo).
- **Testes** (`mm11_tests`): caminho a pé da casa da protagonista até a porta do Teo e o balcão; cruza o antigo limite x=39 sem portal; colisão das construções; entrada do Teo e célula de retorno livres; nada sobre água; interação de frente ao balcão = catálogo; Teo surge na própria porta, nunca salta (maior passo medido) e chega à lagoa até as 11h. QA em cena real (xvfb) 0 falhas após adaptar a expectativa ao novo trajeto.
- **O que ainda é INFERIOR (não vender como pronto):** as duas construções do povoado são a mesma `casa_d` (identidade visual repetida, sem interior); não há segundo morador; praça sem fonte/barracas animadas; sem sombra de relevo; mato e árvores de borda por ruído simples. A primeira fatia do lote F (MM12) é justamente dar identidade própria à mercearia e à casa do Teo.

## Galinhas: investigação do fluxo animal (sem gasto)
Fatos do OpenAPI sincronizado (`tools/pixellab_schema.json`):
- `/create-character-v3` aceita `template_id` `custom` ("para corpos que nenhum template serve; não usa animações por esqueleto") e `bear/cat/dog/horse/lion`; **não há template de ave**. `view` aceita `side`, `low top-down`, `high top-down`.
- `/animate-character` (por `character_id`) tem `mode='v3'` (ação livre por texto, `frame_count` 4-16, custo OBSERVADO 1,0 por direção em tela 40x40 para humanos) e `mode='pixminimax'`; `skeleton-v3` exige esqueleto (inexistente para `custom`) e custa 2-4/direção.
- `/animate-with-text-v3` anima qualquer imagem (até 256x256) sem `character_id`, **mas o custo nunca foi observado** (proibido no lote E: sem calibração desconhecida).
- O fluxo atual (`pl_fluxo.personagem/animar`) é humano: `template_id=mannequin`, tela de personagem, 8 giros, verificadores de altura/pé calibrados na protagonista. Trocar só o nome da categoria **não** serve.
Plano mínimo viável (não executado): criar a galinha do zero em tela 32 com `template_id=custom` (custo OBSERVADO 2,0 do `create-character-v3` do zero) + animar `v3` bicar e andar em 2 direções (leste e sul; oeste = espelho) = 4,0, total 6,0 = todo o `animais` do lote E, sem folga para falha, **e** exigiria um verificador animal novo (altura 9-14 px, âncora de pé, 11 px de largura da galinha atual). Risco real: a galinha tem 11x12 px, abaixo do que o `pixminimax`/`v3` costumam sustentar; no M17 a fauna gerada foi rejeitada. Decisão: **não gastar agora**; registrar e seguir com outras famílias, como a missão manda. Pré-requisito para gastar: verificador animal testado com API simulada (`test_fluxo_api`), amostra única comparada em cena e autorização de teto que cubra uma segunda tentativa.

## G8 (abertura das aves e telhado)
Revisão em cena (zoom 3, `captura_arquitetura`): a portinhola das aves e a porta aparecem como duas aberturas escuras legíveis e o bando se concentra na frente; o telhado do G8 (90x69) segue 0,79x da altura da `casa_d`. A medição não prova que uma única regeração de 1,0 corrija a proporção sem alterar a silhueta (o G8 já custou várias tentativas no lote D). **Não gastei os 5 restantes de arquitetura D.** G8 continua candidato, não aprovado.

## Orçamento (ledger conciliado)
Saldo 1173,4; reserva 300 intacta. D 46,0/60 (teo 6/12, arquitetura 15/20, interface 20/20, vegetação 5/8). E 12,0/22 (composteira 3, irrigação 3, interface 5, correção 1). Restam D: teo 6, arquitetura 5, vegetação 3. Restam E: vegetação 4, animais 6. Uma geração (semente_nabo) foi **evitada** por estouro da categoria `correcao`.

## CI: causa comprovada da falha "sem jobs"
Todos os runs desde 765057f falharam **sem nenhum job**: o `ci.yml` ficou com YAML inválido (nome de etapa com `: ` sem aspas, linha 77, introduzido na etapa MM11 do 765057f). Provado com `yaml.safe_load` (erro na linha 77, coluna 63) e corrigido (nome entre aspas; `safe_load` lê `testes` e `apk`). Como nenhuma etapa havia rodado, reexecutei localmente o equivalente de cada etapa: checks Python (paleta, arte, escala, personagens, método, fluxo API), `make_layout` determinístico, todos os testes headless da CI, `estacao_tests` e QA em cena real sob xvfb, `perf_tests` sob xvfb. O QA acusou 6 falhas legítimas (Teo agora sai de casa no povoado e leva mais quadros; o limiar de salto foi ajustado para 12 px porque o passo é VEL x dt do quadro e um teleporte passaria de 16 px). **Esta versão só será declarada tecnicamente validada com o run do Actions concluído (link no checkpoint).**

## Desempenho (renderer real; headless mente)
`perf_tests` sob xvfb: antes do povoado 356 draw calls; com o povoado 427 (orçamento 450). Corrigi a causa (tiles de terra e água soltos): agora grama + mato + terra + água são assados UMA vez na textura estática, recomposta só se o layout muda (hash das linhas; a melhoria Roça do leste converte gramado em canteiro): **193 draw calls**, 641 nós, 14,2 ms médio ocioso. Diferença visual medida entre antes/depois do assamento: máx. 4/255 por canal (arredondamento do tingimento da água).

## Pendências cumulativas (não esconder)
1. Arte de cobertura/emissor do gotejo (rejeitada; categoria irrigação sem saldo).
2. semente_nabo sem ícone (sigla).
3. Galinhas sem frames próprios (fluxo animal bloqueado, ver acima).
4. Identidade visual própria da mercearia e da casa do Teo; interiores; segundo morador (MM12/lote F).
5. Caixa de remessa reconhecível e revisão espacial do branch QA `novo-rpg/mm11-integracao-qa` 643fa79 (remessa reposicionada, arbusto/cerca): merge consciente pendente (conflito provável em layout/ledger); MM10-A (Jarbas) segue aguardando APK.
6. APK não foi gerado nem testado em aparelho nesta rodada (S23 não testado).
7. Nenhum aceite do Yan; nenhum ativo novo é aprovado.

## CI final do head integrado
Run 48278960540 (2cad27d): jobs `testes` e `apk` = success; artefatos Fazenda-APK-debug e qa-capturas. Sem teste em aparelho; sem aprovação artística declarada.
