# MM17 | Resultado cumulativo do Claude (09/12/2026)

Registro honesto da continuação MM17 (produção massiva). Atualizado a cada marco. Nada aqui declara paridade com Stardew Valley: o alvo permanece "Stardew melhorado", sempre medido pelo Teste do Jogador (IV-21). CI verde não é aprovação artística; a arte nova é **candidata** até Yan aprovar.

## 1. Integração da branch do Jarbas (9a4abd4)
- Merge `ed71f4a` preserva as alterações locais (mercado, pesca pelo Teo, mandioca, eventos narrativos). Modos História/Vida livre, dificuldades Tranquilo/Clássico/Desafio, criação com seleção, introdução opcional e save **v11** são os do Jarbas; `FarmSim.nova_carreira_configurada(cfg)` é a única porta de uma carreira nova (retorna `null` para perfil inválido).
- `perf_tests.gd` corrigido sem remover a proteção de saves: a introdução só é marcada como vista ao **concluir ou pular**; o teste agora prova abrir, fechar sem concluir (não marca), interromper e retomar (reabre), e concluir (marca e persiste).
- `mm17_carreira_tests.gd` (122 verificações) + `carreira_integracao_tests.gd` (80, Jarbas) + suíte completa local: ver §7.

## 2. Pesca introduzida pelo Teo e loja de pesca
- Nova carreira começa **sem vara**: a pesca só é liberada quando o Teo a entrega (dia ≥ 2, cena `teo_pesca` de 4 páginas, `vara_entregue`), uma única vez, sem recompensa duplicada, persistida no save. Partidas legadas continuam com a vara (nada muda em saves existentes).
- Teo passa a ter **comércio especializado de equipamento de pesca** (vara melhor e viveiro da lagoa): botão "Pesca" no diálogo (só depois de a vara ser entregue) → catálogo "Equipamento do Teo". A compra só vale **conversando com ele** (`comprar_servico(id, "teo")` valida contexto), só aceita as duas obras de pesca e usa a mesma fila de entrega/validação das demais compras (chega na manhã seguinte).
- Testes: catálogo só com equipamento de pesca; longe do Teo recusa; obra fora do serviço recusa; compra conversando; sem repetir; botão ausente sem vara e presente com vara; botão emite o pedido uma vez e fecha o diálogo.

## 3. Economia: mercado único, saturação e simulações de 336 dias
- Uma função (`valor_item`) cota e liquida (remessa e dormir), com demanda diária cheia por categoria (cultura 10, animal 12, peixe 5, coleta 6, prato 6), queda de 6% por unidade excedente com piso de 50% e recuperação de 50%/dia; a UI da remessa mostra "preço cheio até N" e "mercado saturado". Só carreiras novas (save v11) usam o mercado v2; saves antigos só mudam por migração/decisão explícita.
- Simulações (bot determinístico, Clássico salvo indicação, 336 dias = 3 temporadas+; ouro final = depois de reinvestir):

| perfil / estratégia (acerto) | receita total | gastos | ouro final | detalhe |
| --- | ---: | ---: | ---: | --- |
| Clássico agricultor (100%) | 87 304 | 87 268 | 2 646 | cultura 64 280 + animal 23 024; insumos 44 418; melhorias 41 650; 8 galinhas, 20 missões |
| Clássico novato (12 sementes, 100%) | 60 270 | 59 412 | 3 068 | 1ª colheita dia 5, 1ª venda dia 6, 1ª reforma dia 18, 1º animal dia 11 |
| Clássico misto (70%) | 139 174 | 117 626 | 24 338 | cultura 66 336 + animal 23 398 + peixe 49 404 (2 074 lançamentos) |
| Clássico pescador (90%) | 120 877 | 44 574 | 76 573 | peixe 97 361 (3 588 lançamentos) + animal 23 516 |
| Tranquilo agricultor (112 d, 90%) | 31 810 | 30 026 | 3 694 | — |
| Desafio agricultor (112 d, 90%) | 23 113 | 23 154 | 1 569 | 1ª reforma só no dia 41 |
| Desafio pescador (112 d, 90%) | 27 871 | 21 150 | 6 891 | — |

  Primeiros 28 dias (novato 12 sementes): 3 469 de receita, mínimo de ouro 96, nenhum dia abaixo de 30 → o início não trava. Novato com 6 sementes chega ao dia 28 com 682 de ouro (mais lento, não bloqueia).
- **Achado aberto (prioridade de balanceamento):** o pescador puro rende ~2,5× o patrimônio líquido do agricultor puro (ouro final 76 573 contra 2 646, mais melhorias 35 250 contra 41 650). O mercado de peixe (5/dia cheio) amortece, mas não equilibra: ~290 de renda/dia em 10,7 lançamentos/dia, com custo de insumo ~6× menor. **Não foi aplicado nerf arbitrário**; a correção planejada é *estoque real da lagoa* (H3 do plano MM17: população de peixes que se esgota com sobrepesca e se recupera com descanso/viveiro, coerente com a ecologia do jogo) e diversidade sazonal de espécies, medidos de novo pelas mesmas simulações. Enquanto isso o ganho do pescador é registrado como risco, não como equilíbrio.
- Não verificado: simulações de acerto 50/70/100% do pescador, estratégia pecuarista/coletor/social, 3 anos completos; carreira com humano real (S23).

## 4. Narrativa e cenas
- 12 cenas ligadas a objetivos (`hist_<id>`), **somente** em carreiras novas no modo História, uma única vez, sem recompensa extra; Vida livre e saves legados não recebem texto obrigatório. Cada texto cabe na caixa (≤330 caracteres), testado. A carta de abertura e a do Teo têm botão **Pular**.
- Ainda abaixo do alvo: cenas dirigidas por dados com movimento de atores/câmera (cutscenes reais) e orçamento de arte de cutscene (5/5/5/15) permanecem pendentes.

## 5. Arte PixelLab (H1: 42 de 170 créditos gastos — arquitetura 9, vegetação/terreno 12 (Q5: 8), culturas 12, fauna 6, objetos/UI 3; saldo ≈1029,4; reserva 300 intacta)
Integradas e verificadas em cena real: **mandioca** (4 estágios + ícones + semente, nova cultura de campo com classe `cultura_grande_inicial`), **tamarindo**, **jacarandá**, **palmeira-ráfia** (17 árvores no mapa: 6 genéricas convertidas + 11 novas por habitat) e **cafeeiro** (6 arbustos de quintal, classe `arbusto_florido`); colisão de 1 célula, sombras e variação por id. Evidência: `Obsidian/evidencias/mm17/cafeeiros_quintal_povoado.png`, `arvores_novas_povoado.png`, `arvores_novas_fazenda.png`, `culturas_campo_com_mandioca.png`. Leitura honesta: o jacarandá lê como árvore azul-lilás de copa em bola (boa variação de cor, silhueta ainda simples); a palmeira-ráfia lê bem na lagoa; o tamarindo combina com o conjunto. Yan decide a aprovação.

Reprovadas por **escala** (arte boa, tamanho errado, motivo no manifesto e no ledger): batata-doce (estágios incoerentes, refazer com canvas graduado), casa_vila_b_f1/f2, celeiro_f1/f2, estufa_f1, lemure_f1/f2 e pato_f2 (ver diagnósticos); o cafeeiro_f2 foi reprovado por engano (comparado com a classe errada) e reabilitado na revisão — erro registrado no ledger.

### Diagnósticos de método (comprovados no ledger/saídas)
1. **O conteúdo gerado não preenche o canvas.** Pixflux devolve o sujeito recortado: pedido 112×96 → 82×77; 144×120 → 128×108 (razão não linear, depende da cena). Canvas de construção precisa ser iterado até o *conteúdo* entrar na classe da régua (casa_empena 88–116 × 78–100). Os pilotos 64×64 foram erro meu de canvas (62×55 de conteúdo = cabana).
2. **Pixflux tem mínimo 32×32 e o sujeito ocupa o canvas**; lêmure/pato "tiny" saem com 24–29 px (altura do protagonista = 28), inúteis. Solução implementada em `tools/pl_fluxo.py`: `MOTOR=pixen` (quadrado 16–512, múltiplo de 4, sem paleta/init/shading/isometric; custo observado 1,0) — só para fauna e plantas pequenas. Validado em dry-run; resultados das gerações reais abaixo.
3. O verificador de método barrou `single color black outline` em objetos (exige `selective outline`) **sem gastar crédito** — a trava funcionou como projetada (3 falhas com custo zero).

## 6. Pendências cumulativas (não encerradas)
- Q4 (pixen: lêmure 20, pato 16, camaleão 16; casa 124×104) e integração dos aprovados; celeiro/estufa precisam de classe de régua e lote no mapa.
- Lúcia andando (canvas 48×40 vs 32), batata-doce graduada, ícone da galinha no catálogo, novos moradores, interiores próprios das quatro salas, fauna ambiente, sub-bosque/mato, tomate estágio 1.
- Cutscenes dirigidas por dados e arte própria; 25–40 eventos.
- Estoque real da lagoa (balanceamento da pesca) — §3.
- APK/CI da rodada, teste no S23 (humano), aprovação artística de Yan, auditoria independente do Jarbas.


## Q5 | Vegetação tropical/sul (09/12/2026)
8 pixflux (8 créditos): acácia, frangipani, pandano, buganvília, aloe, pervinca, samambaia integrados (324 objetos no layout; régua `arvore_pequena` nova; terreno mato≥40, rural_state e check_implantacao verdes após realocação). Tulipa-africana reprovada (disco rosa no chão). Capturas: `evidencias/mm17/vegetacao_q5_*.png` (sul_oeste, sul_leste, povoado_quintal). Limitação: avaliação visual é minha; aprovação artística é do Yan e auditoria do Jarbas.

## CI após Q5 (09/12/2026)
- `371f7e0` falhou no CI (passo "Testes da simulacao"): cafeeiros de quintal em (4,8)/(5,8) bloqueavam o spawn do teste de movimento; corrigido em `cc3a639` (cafeeiros realocados).
- `cc3a639` travou >25 min no passo "QA em cena real" (cancelado): o catálogo paginado de 5 em 5 (`370eef2`) quebrou `qa_play.gd`, que indexava a ração na 1ª página; o erro de script deixa o QA pendurado em vez de falhar. Reproduzido localmente (rc=124), corrigido em `3e984ca` (navega até a página da ração). Lição: ao mudar paginação/UI, rodar `--qa` local antes do push; erro de script no QA aparece como timeout.
- `3e984ca`: CI completo **success**. Suíte local verde, `QA_FIM falhas=0`. Isso não é aprovação artística (Yan) nem auditoria (Jarbas).


## H1-B | Propriedade transformável: obras, materiais, beneficiamento e silo (09/12/2026)
**Estado: CANDIDATO. Não aprovado por Yan; não auditado por Jarbas; sem teste humano no S23.**

### O que entrou (jogável, persistente)
- **Mapa 80×26 → 80×38**, só para baixo (nenhuma coordenada existente muda; saves e solos preservados): *Terras do Sul* (3 lotes de obra com placa, alameda ligada à estrada principal, vegetação tropical de borda, costa/baía a leste).
- **Reforma da cabana da estrada** (a ruína do povoado): encomenda na própria ruína (480 moedas + 10 madeira + 6 pedra, prazo 3 dias, a partir do dia 3). Durante a obra a ruína fica com canteiro (pilhas de lenha, rótulo "Obra em andamento: faltam N dias"); pronta, vira a casa reformada (`casa_vila_b`) com função real: **Casa de Beneficiamento** (máquina genérica entrada→tempo→saída, 2 bancadas: farinha de mandioca, fubá de milho, achard de tomate; 1 dia; margens +33%/+43%/+33% sobre vender cru, guarda-corpo no teste).
- **Celeiro em lote** (900 moedas + 16 madeira + 10 pedra, prazo 4 dias, exige 6 vagas no galinheiro): escolhe-se o lote pela placa; vira silo (60 de ração) que alimenta o bando toda manhã.
- **Estufa de mudas** (terceiro projeto de lote; 1400 moedas + 18 madeira + 10 pedra, prazo 5 dias, a partir do dia 8): 6 vasos protegidos do tempo; planta-se qualquer cultura em qualquer estação (inclusive tomate em pleno inverno) pela tela da estufa, sem regar, e colhe-se com a mão quando pronto. Persistência v12 (`estufa`). Arte `estufa_f3` (PixelLab, 90×68, 1 crédito; f2 rejeitada e arquivada). **Placa de lote com vários projetos:** a tela oferece seletor Celeiro/Estufa; projeto já encomendado em outro lote sai da lista (defeito real achado pelo QA em cena: a placa do lote do Meio dizia "Construir o celeiro: pronta" com o celeiro já erguido; corrigido em `_ctx_obra` + `obra_ui`; teste de regressão com mutação comprovada).
- **Prévia fantasma** da obra sobre o terreno enquanto a tela de obra está aberta (o mundo atualiza mesmo com o jogo pausado).
- **Materiais**: pedras soltas (somem ao juntar) e galhadas (rebrotam em 5 dias) rendem pedra/madeira com a mão; Bento também vende madeira e pedra.
- **Ícones PixelLab** de madeira, pedra, farinha, fubá e achard (1:1 nos slots e na tela do beneficiamento).
- **Segurança**: se uma obra termina sobre a célula do jogador (ex.: desmaio ao ar livre), ele é realocado ao pé livre mais próximo; save v12 só é gravado quando há obras/silo/beneficiamento/recursos (saves antigos continuam v9–v11 e carregam).

### Provas
- `obras_prop_tests.gd`: 100 verificações (71 originais + estufa/seletor de lote) (recusas sem efeito/atomicidade, prazo, troca ruína→cabana, save v12 + recarga, lote, silo, beneficiamento, coleta, validação de save corrompido, realocação, balanceamento). Mutações comprovadas: prazo 3→2, cobrança de moedas zerada e remoção da realocação **reprovam** o teste.
- QA em cena real (`qa_play.gd`, `h1_obras`): caminha de verdade até a pedra, a ruína, a casa, o lote e o silo, abre as telas e aperta os botões; `QA_FIM falhas=0`. Watchdog novo: `QA_TIMEOUT` explícito (exit 2) após `--qa-limite=` (420 s), em vez de travamento silencioso.
- Suíte local completa verde; gates `check_art`, `check_escala`, `check_implantacao` (agora reconhece objetos mutuamente exclusivos), `check_mapa_estrutura` (80×38).
- Evidências: `Obsidian/evidencias/mm17/h1/` (diálogo com prévia, canteiro, cabana pronta, beneficiamento, lote, celeiro pronto).

### Arte e custos observados (lote H1)
- galhada_f1 **rejeitada** (disco chato de gravetos; resposta bruta arquivada em `art_rejeitados/`); **galhada_f2** candidata (classe de régua nova `galhada`); icone32_madeira_b **rejeitado** (lia como fardo de feno); `icone32_madeira` candidato fraco (pequeno, listrado — limitação registrada). 7 créditos no total desta rodada (galhada ×2, ícones ×5) + 1 da regeração rejeitada = 8; saldo verificado **1020,4** (após estufa_f3), reserva de 300 intacta. H1: 51/170 gastos — objetos_ui 11/15, arquitetura 10/40 (estufa_f3), personagens 0/40, fauna 6/20, vegetação 12/35, culturas 12/15, cutscenes 0/5.

### Limites honestos (pente-fino)
- Os três lotes do Sul leem como campos ainda ralos (placa, pedras, galhadas, pinheiros/mangueiras): falta identidade própria (cercas de lote, caminhos de acesso, mais props) para superar Stardew. **Inferior até prova em contrário.**
- Ferramentas machado/picareta não entram: o template de animação do PixelLab não tem corte; coleta é feita com a mão.
- Canteiro usa pilhas de lenha existentes; não há arte própria de andaime/obra.
- Lagoa com estoque, pequeno animal (teste pixen), cutscene dirigida por dados e novos moradores seguem pendentes (ver §Pendências).

### Pendências cumulativas (H1)
Arte de canteiro/andaime; identidade visual dos lotes; mais projetos de lote (depósito, galinheiro 2); revisar legibilidade visual da estufa ao lado do celeiro (silhueta/escala aprovadas só pelo verificador, falta Yan); lagoa com estoque finito; pequeno animal controlado; cutscene dirigida por dados (Teo); Lúcia andando; simulações econômicas 7/28/112/336 dias com beneficiamento; teste no S23; aprovação de Yan; auditoria de Jarbas.

### H1-B | Economia (09/12/2026, simulação pura 336 dias, `inicio_sim.gd`, perfil clássico)
- **Achado e correção:** o catálogo ganhou madeira/pedra e o bot comprava tudo cegamente (gasto_insumo 85.868 vs 44.496; agricultor terminava com 909 em vez de 14.182). Materiais de obra agora ficam fora da compra cega do bot (`bot_jogador.gd`); um jogador real só compra para obra.
- **Resultado com a correção = baseline pré-H1, byte a byte:** agricultor ouro 7/28/112/224/336 = 552/1022/2779/3624/**14.182**; mista = 405/1325/4097/16526/**63.131**; mínimo de ouro 36 nos dois. A H1 é aditiva: não altera a economia existente.
- Pescador (estratégia só pesca, sem correção do bot na época) terminou em 46.536 — a **dominância da pesca sobre a lavoura segue aberta** (mista 63.131 e pesca 46.536 vs agricultor 14.182). Estoque finito da lagoa continua pendente.
- **Ganho do beneficiamento é limite analítico, não simulação:** 2 bancadas × (+85…+95 moedas por lote, 1 dia) ≤ 190/dia; com 24 canteiros em ciclo de 6 dias ≈ 4 colheitas/dia ≈ 1,3 lotes/dia ≈ +110/dia (≈ +50% sobre a receita de cultura do agricultor, ~223/dia) **apenas** para mandioca/milho/tomate. Custo de entrada ≈ 864 moedas (480 + 10 madeira a 72/4 + 6 pedra a 84/3). Retorno estimado em ~8 dias de uso. Teste guarda margem +25…+60% e ganho/dia ≤ 220. **Falta** simular o jogador que processa (bot com política de beneficiamento) — pendente.

## H1-C | Interiores caminháveis, plantas funcionais e revisão de arte (09/12/2026)
- **Integração:** Jarbas b19a75b (após CI success) mesclado: diretriz de arquitetura espacial, contratos (`godot/data/contratos_arquitetura.json`), `tools/check_plantas_funcionais.py` (flood fill, acessos distintos por zona, mutações) e guarda `obra_local_incorreto` em `ObrasProp.encomendar`.
- **Plantas e contratos:** casa, mercearia, Teo, oficina, estufa e celeiro têm contrato com zonas medidas; pranchas anotadas (arte + grade + colisão + zonas) em `evidencias/mm17/h1/plantas/` (`tools/prancha_planta.py`). A mercearia foi remedida sobre a arte: balcão nas linhas 6–7, corredor da atendente (linhas 4–5) com acesso lateral. **Limite honesto:** o jogador consegue entrar atrás do balcão pelas laterais; o contrato exige que Lúcia seja alcançável, a loja não bloqueia o corredor.
- **Estufa e celeiro agora são salas separadas e caminháveis** (`salas.estufa` 14×10, `salas.celeiro` 15×10), com arte interior própria PixelLab pelo método do gabarito geométrico + `MANTER_FUNDO` (1 crédito cada: `interior_estufa_f1`, `interior_celeiro_f1`), colisão medida sobre a arte, portal derivado da porta do edifício ativo, gatilhos funcionais por célula (`Layout.sala_gatilho`) e as mecânicas existentes preservadas: o silo é abastecido no cocho do celeiro e a estufa planta/colhe nos canteiros, com as culturas desenhadas nos vasos (`world_view._atualiza_estufa_sala`). `Defs.SALAS_EXTRAS` agora valida `estufa` e `celeiro` em saves; sem mudança de versão (v12 condicional).
- **Revisão de arte (candidatas, não aprovadas):** `estufa_f4` (isométrica) e `celeiro_f4` (fachada chapada vermelho+branco, fora da paleta) **rejeitadas** e movidas para `art_rejeitados/`; `celeiro_f3` e `estufa_f3` permanecem candidatas, a fachada da estufa continua achatada (pendência).
- **Testes:** `obras_prop_tests` 111/0 (silo/estufa dentro das salas, travessia pela porta, colisão), QA em cena `QA_FIM falhas=0` com fotos reais (`evidencias/mm17/h1/interiores/`), suíte completa verde após atualizar quatro testes antigos para a nova geometria da mercearia (agenda_povoado, inicio_carreira, mm12, servicos_povoado). Ledger: 4 créditos nesta rodada (2 interiores usáveis, 2 rejeitados), saldo ≈1016,4, reserva 300 intacta.
- **Nada aprovado por Yan; sem teste humano no S23.**

## MM17-INT | Interiores compartimentados: engenharia preservada, arte candidata arquivada (09-10/12/2026)
- **Engenharia (preservada, testada, sem arte nova no jogo):** `tools/plantas_producao.py` (planta autoral -> producao: paredes de 2 celulas, comodos, portas), `tools/salas_producao.py`, `godot/scripts/world/sala_modular.gd` (casca por componentes) + suporte em `world_view.gd` (moveis independentes ordenados por Y). Piloto `godot/data/pilotos/mercearia_modular.json` (23x21, 3 comodos, 2 portas internas), gate `tools/check_interiores_modulares.py` e teste `sala_modular_tests.gd` (no CI).
- **Arte (candidata, arquivada):** 7 kits de material + 5 folhas de moveis (casa, naval, oficina, benef, rural) + folha da loja, em `art_candidatos/kit_interior/` e `godot/art/sprites/kit_*`/`mov_*` (manifesto: `candidato`, ledger `H1_kit_*_f1`/`H1_moveis_*_f1`, 13 creditos). **Divergem da linguagem de `interior_casa_d.png`** (paleta salmao, contorno fino, texturas chapadas, sem luz), confirmado no comparativo `Obsidian/evidencias/mm17/interiores_modulares/COMPARATIVO.md`. Nenhum entrou em `farm_layout.json`; o jogo segue com a arte anterior. Trava de geracao `tools/bloqueio_interiores.json` (lida por `gen_sprite.py`).
- **Causa provavel da deriva (hipotese a testar):** a arte aprovada `interior_casa_d` foi gerada pelo endpoint **pixen** (texto -> cena, sem paleta forcada); os kits usaram **pixflux + paleta autoral de arquitetura + gabarito**, que puxa para salmao/terracota e perde contorno/sombra.
- **Mercearia (arte anterior):** o balcao virou DIVISORIA FISICA (linhas 6-7) com portinhola em (1,6)-(1,7): comodos `loja` e `servico` (gate de plantas passa com contrato estrutural). Casa/estufa/celeiro: ambiente unico justificado; Teo/oficina: legado pendente (contratos H1-C retidos em `contratos_retidos`).
- **Direcao definitiva (Yan, 10/12):** `interior_casa_d` = padrao global (`Obsidian/MM17_PADRAO_VISUAL_DEFINITIVO.md`). Proximo passo: UMA sala modular + UMA fachada em cena nesse padrao antes de multiplicar.

## MM17-INT | Retomada com direção definitiva (padrão casa_d) — piloto modular a custo 0
- Integrado 0dea7c2 (controle de identidade visual) e lido `MM17_PADRAO_VISUAL_DEFINITIVO.md`. Estado: 1f388a0 + commits seguintes na branch de produção.
- Piloto de sala: `casa_inicial` (planta autoral) montada pelo motor modular com **componentes extraídos da `interior_casa_d`** (`tools/extrair_casa_d.py`, 16 peças `candidato`, custo 0, original intacto). Evidência: `Obsidian/evidencias/mm17/padrao_casa_d/` (comparativo 3x + COMPARATIVO.md). Veredito honesto: pisos/móveis equivalentes à casa_d; paredes (altura) e composição ainda inferiores; interiores `*_f1` em produção estão em outra linguagem.
- Gates: `check_escala` agora classifica kit/móvel candidatos (régua `kit_modulo_32`, `kit_soleira`, `kit_padieira`, `interior_movel`); `check_interiores_modulares` valida 2 pilotos; `sala_modular_tests.gd` cobre 2 pilotos.
- Sem créditos gastos nesta etapa (saldo 1003.4, reserva 300 intacta). Fachada piloto: 1 teste pago (pixen, 1,0 crédito, saldo 1002.4) **reprovado** — acabamento rico porém projeção isométrica; hipótese 'pixen mantém o acabamento' refutada para fachadas; fachada continua NÃO validada (ver COMPARATIVO.md, seção Fachada). Integrada também a branch de exteriores (8a69ee5) e escrito `MM17_ESTUDO_ARQUITETURA_STARDEW.md`.

## MM17-H1-C4 | Lagoa com estoque finito de peixes (10/12/2026) — CANDIDATO, não aprovado
- `godot/scripts/sim/lagoa_peixes.gd` + integração em `FarmSim`: estoque por espécie (carpa 24, truta 14, bagre 16; +70% de capacidade por degrau de manejo), rebrota logística noturna (r 0,35) com imigração do rio (0,5/noite), sem extinção definitiva. Captura retira 1; fuga não retira; lagoa esgotada ⇒ "A lagoa está sem peixes: deixe repovoar" (`lagoa_vazia`). Lagoa cheia = sorteio idêntico ao anterior (determinismo e testes antigos preservados). Save: campo opcional `lagoa_estoque` (validado; ausente = cheio), sem bump de versão.
- Balanceamento medido em 336 dias (`lagoa_estoque_tests.gd`, no CI): 3 lançamentos/dia = 3,00 peixes/dia sem dia vazio; 6/dia (limite da lagoa selvagem) colapsa para 2,30/dia com 213 dias esgotados — pesca abusiva rende menos (consequência ecológica sem violência). Economia da pesca cai ≈ 50% para quem pesca no limite; a escolha do manejo (viveiro) restaura capacidade proporcional.
- Limitações: sem arte/UI nova (só o rótulo); sem indicador visual do estoque; ajuste fino depende de playtest real; suíte completa verde, QA em cena ainda por rodar na entrega final.

## MM17-H1-C5 | Cutscene dirigida por dados — NÚCLEO (10/12/2026) — CANDIDATO, não integrado à cena
- `godot/scripts/sim/cena_dirigida.gd`: motor puro (sem nós) com passo fixo 1/60. Passos: `camera{foco,dur}`, `mover{ator,para,vel,paralelo}`, `fala{ator,texto}` (espera `confirmar`), `esperar{s}`, `fim`. API: `validar`, `iniciar`, `avancar(dt)` (eventos fala/fim), `confirmar`, `pular` (vai ao estado final e emite só `fim` com `pulada`), `para_dict`/`de_dict` (retomada após JSON). Dados: `godot/data/cenas/chegada_teo.json` (jogador + Teo, 3 falas, câmera).
- `FarmSim`: `cenas_vistas` (campo opcional do save, validado ≤64 ids ≤40 chars, sem bump de versão), `cena_vista(id)`, `cena_marcar(id)`.
- Provas: `cena_dirigida_tests.gd` (no CI e na suíte, 52 passos verdes): validação negativa, determinismo, dt grosso = mesmo estado final, fala só avança com `confirmar`, `pular` = estado final da cena completa, retomada após ida e volta em JSON, save/carga, save antigo sem o campo, campo adulterado recusado. **Mutação provada:** quebrando a câmera em `pular`, o teste "pular = estado final" falha (falhas=1); restaurado, falhas=0.
- **Integração em cena (mesmo dia):** `ui/cena_view.gd` apresenta a cena no mundo real: jogador e Teo andam com a arte de caminhada existente (sem teleporte: maior passo por quadro 7,7 px), a câmera acompanha o foco (`world_view.foco_camera`), falas numa caixa (toque/A confirma; 0,25 s de guarda contra pulo acidental), botão **Pular** (canto superior esquerdo), HUD e controles escondidos durante a cena, jogo congelado e **sem salvar** no meio (`_salvar_sessao` recusa). Ao fim/pular o estado é restaurado (posição do jogador, presença/posição/rota do Teo, câmera) e a cena fica marcada em `cenas_vistas` (não repete). Gatilho: depois da carta de introdução de uma **carreira nova** (não toca em saves carregados; fora do modo QA).
- **Provas em cena:** QA em cena real (`h1_cena`, `QA_FIM falhas=0`): cena inicia e congela, não inicia duas, 3 falas confirmadas, câmera acompanha (64 px), Teo chega perto do jogador, estado restaurado, não repete, pular restaura. Teste headless: todo trecho de movimento da cena está livre de obstáculos no mapa real. `mm17_carreira_tests` atualizado (agora 123 checks): depois da carta abre a cena e pular libera o jogo. Capturas reais: `Obsidian/evidencias/mm17/cena_dirigida/` (`c5_01_inicio`, `c5_02_fala`, `c5_03_depois`). Achado corrigido pelas capturas: HUD/joystick apareciam por cima e o Pular cobria o relógio.
- **Limites (honestos):** a caixa de fala da cena não mostra o retrato PixelLab do Teo (o diálogo normal mostra); só 1 cena autoral (chegada, 3 falas); sem música/efeitos dedicados; sem teste no S23; nada aprovado por Yan.

## Pente-fino | QA em cena intermitente no CI (77efd4f) — corrigido no harness
- Sintoma: CI 77efd4f falhou em "QA em cena real" (`FAIL travado a caminho de (57, 15)`), embora 2b506c6 (mesmo código) e 325a32e passassem; localmente `QA_FIM falhas=0` (2 execuções). Diff 2b506c6→77efd4f é só docs/ledger/manifesto: não houve mudança de código.
- Causa (log do CI): o Teo, na rotina das 11h30, sai da lagoa para a praça e ocupa por instantes a célula (57,15) do corredor estreito; moradores presentes bloqueiam a célula (`_bloqueada_exterior`) e o bot do QA tratava isso como "travado" após 20 quadros. Em CI lento o cruzamento coincide; local não.
- Correção: `qa_play.gd::caminhar` espera (teto de 900 quadros) enquanto um morador ocupa a célula-alvo, e a mensagem de falha agora informa morador/espera; bloqueio permanente continua reprovando. Verificação: QA em cena local `falhas=0` após a mudança. **Limite:** a intermitência não foi reproduzida de forma determinística localmente; a causa vem do log do CI. Falta confirmar em novo run de CI.

## MM17-H1-C3 | Ferramentas de lavoura como serviço físico do Bento (10/12/2026) — PARCIAL, CANDIDATO
- Enxada e regador (melhorias `mel_enxada`, `mel_regador`) agora se compram no **balcão da oficina** (mesa de encomendas, horário 7h–18h, mesma fila "chega amanhã"), como já era a vara/viveiro com o Teo. O catálogo genérico da estrada segue como fallback (nenhum save/preço mudou). Catálogo do Bento ordenado por `OBRAS_BENTO` (obras primeiro, depois ferramentas e materiais).
- Provas: `servicos_povoado_tests` 32 checks (lista de 9, compra recusada longe do balcão sem alterar o estado, cobrança 400/350, efeito na manhã seguinte, vara continua fora do Bento). **Mutação provada:** removendo as ferramentas de `OBRAS_BENTO` o teste falha (4 falhas). Suíte completa verde.
- **Atualização H1 (serviço físico, 10/12/2026):** no balcão do Bento a melhoria de enxada/regador passou a ser um **serviço**: 15% mais barato que a encomenda pela estrada (340/298 em vez de 400/350), prazo de 1/2/3 dias conforme o degrau-alvo, ferramenta **emprestada em nível base** durante o serviço (nunca indisponível: sem softlock; a água do regador é limitada à capacidade emprestada), aviso no HUD ao amanhecer do prazo (`aviso:`), e o nível só sobe na **retirada** gratuita no balcão. Estado em `Progresso.servicos` (campo opcional do save, validado: ferramenta conhecida, alvo = nível real + 1, prazo inteiro); saves antigos (sem o campo) seguem válidos. A encomenda pela estrada (fluxo antigo) ficou intacta. UI: entradas "pronta no dia N" (desabilitada, informativa) e "Retirar" (preço 0) com o ícone da ferramenta.
- Provas: `servico_ferramenta_tests` 43 checks (preço, prazo, empréstimo com nível real > 0, retirada antes/depois do prazo, atomicidade, save em andamento, save antigo/adulterado, UI) e `servicos_povoado_tests` 34 checks atualizado. **Mutações provadas:** empréstimo quebrado (`nivel_efetivo` devolvendo o nível real) → 4 falhas; retirada sem checar prazo → falhas. Limitação: vara (Teo) e demais obras seguem o fluxo antigo; o serviço não tem arte própria (só ícone e texto).
- **Não feito (honesto):** ~~prazo de serviço em dias com a ferramenta "na oficina", retirada no balcão~~ (feito acima), e **reforma visual progressiva da casa** (exterior/interior por degrau de `mel_casa`) — exigem arte de fachada/interior no padrão casa_d, ainda não validada (ver fachada reprovada) e a trava de gerações de interiores segue ativa. Machado/picareta/foice não existem como ferramentas do jogador na mecânica atual.

## Pente-fino | Lição de verificação (10/12/2026)
- Meus commits a0d488c e 3c0cbc1 falharam no CI em `perf_tests` (esperava o jogo livre logo após a criação; agora a cena de chegada entra). Causa de processo: a suíte local que eu rodava **excluía** os testes que exigem display (`perf`, `estacao`, `oclusao`, `interior_renderer`). Corrigido em 875cf0a (teste valida a cena e pula antes de medir; vazamento de nós 1335→1335) e esses 4 testes passam a ser rodados com xvfb antes de cada push. CI 875cf0a: **verde (testes + APK)**; 939a3dc (correção do flake do QA) também verde.
