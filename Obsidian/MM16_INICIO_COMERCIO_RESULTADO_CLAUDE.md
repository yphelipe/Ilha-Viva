# MM16-E | Início, comércio e progressão — resultado de implementação e simulação (09/12/2026)
Base: estudo de Jarbas `MM16_INICIO_COMERCIO_ECONOMIA.md` (5ae43dd, integrado por merge b6866be sem sobrescrever o trabalho da MM16). Zero créditos PixelLab. Valores **candidatos**; revisão do Yan pendente antes de fixar valores definitivos.

## O que foi implementado (nova carreira apenas; saves intocados)
- `Defs.INICIOS`: `classico` (100 moedas, 12 sementes, 6 ração, 2 galinhas = baseline), `recuperacao` (**A**: 250, 12, 0, 0 galinhas), `recuperacao_folgada` (**B**: 300, 12, 0, 0). `FarmSim.new()` continua sendo o baseline que os 35 testes e os saves assumem; só `FarmSim.nova_carreira(id)` (usada pelo botão "novo jogo" em `main.gd`, perfil `Defs.INICIO_NOVA_CARREIRA = "recuperacao"`) aplica outra abertura.
- Save: campo **opcional** `inicio`; save sem o campo (v9/v10 existentes) carrega como `classico` sem tocar ouro, estoque, aves, missões, plantas ou posição; valor desconhecido é recusado por `validar` antes de mutar. Sem nova versão de save (campo aditivo com padrão explícito) — teste dedicado.
- Galinheiro vazio: nenhuma ave/ovo/ração; três noites sem aves não geram erro; missão "Bom dia, galinhas" muda de texto para a carreira de recuperação (“O galinheiro está vazio… encomende uma galinha na mercearia da Lúcia”) e **continua cumprível** (ovo), sem bloquear nenhuma outra missão.
- História: `intro_recuperacao` (voz do tio Almir preservada; casa cansada mas viva, galinheiro vazio desde o inverno, Lúcia/Bento/Teo apresentados). A carreira clássica mantém `intro`.
- Comércio por ofício (fonte única de preço/estoque/entrega/validação = `comprar()`):
  - Mercearia (Lúcia): `catalogo_mercearia()` = sementes **da estação** (entrega considera o plantio no dia seguinte), ração e galinha. Sementes e ração são entregues **no balcão** (mochila na hora); galinha é **encomenda** (chega na manhã seguinte, valida abrigo). Obras/melhorias recusadas (`fora_do_servico`), semente fora de época recusada (`fora_de_epoca`), tudo atômico (save idêntico após recusa).
  - Oficina (Bento): inalterada (obras com prazo). Estrada: catálogo completo mantido como **fallback** (ferramentas, vara, viveiro e ampliações ainda não têm outro ponto físico de venda; não removi a rota antes de existir substituto).
  - UI do catálogo usa o catálogo do ofício e mensagens distintas (“já está na sua mochila” × “chega amanhã”, “fora de época”).
- Sem botões falsos: machado/picareta/foice **não** foram criados (sem arte/ação/recurso); pesca inicial **não** foi restringida (vara de Teo no dia 2 permanece proposta).

## Simulação (jogador automático `bot_jogador.gd`, 3 perfis × 5 estratégias × 336 dias; 2 cenários de falha)
Tabela completa: `evidencias/mm16/inicio/tabela_336_dias.txt`, `tabela_cenarios.txt`, dados brutos `simulacoes.jsonl` (27 execuções). Estratégias: novato6 (6 canteiros), novato12, agricultor (24), pescador (sem lavoura), mista. Cenários: `tardio` (só planta no dia 3) e `perde_colheita` (lavoura inteira some no dia 7).
Ouro no fim do dia 7 / 28 / 112 / 336 (sem teleporte de estado; o bot anda, regar, planta, vende pela caixa e dorme):

| estratégia | classico | A (250/0) | B (300/0) |
|---|---|---|---|
| novato12 | 412 / 436 / 2676 / 4085 | 376 / 420 / 1540 / 3169 | 426 / 466 / 1834 / 3463 |
| agricultor | 552 / 1022 / 2779 / 14182 | 416 / 508 / 2760 / 14466 | 456 / 814 / 2773 / 14176 |
| mista | 405 / 1325 / 4097 / 63131 | 569 / 1215 / 3382 / 62946 | 399 / 1289 / 3456 / 63020 |
| pescador | 797 / 1955 / 3809 / 110587 | 589 / 1253 / 2549 / 108233 | 651 / 1339 / 2694 / 108535 |

Marcos (dia da primeira venda / colheita / animal / reforma): classico 3/5/1/7–13; **A 6/5/8–15/8–23**; B 6/5/7–11/9–20. A primeira venda de A coincide com a primeira colheita (nabo, dia 5; pagamento na manhã do dia 6), como previsto no estudo; sem ovos no dia 3.
- **Ninguém quebra nem trava**: mínimo de ouro ≥32 em todas as 27 execuções, 0 dias de “ouro<30 sem sementes”, saves válidos em todas; pescador puro (sem lavoura) se recupera (≥589 no dia 7). Cenário “perde colheita” e “começa tarde” também sem bloqueio.
- Leitura honesta: a abertura A **não é mais difícil de sobreviver, é mais lenta no primeiro mês** para quem lavra (d28: 508 × 1022 do clássico, pois não há 2 galinhas/ovos nem ração); B recupera parte (814). Do 3º mês em diante as curvas se confundem: a abertura é irrelevante para a economia de longo prazo (o que é bom: não cria vantagem permanente).
- A galinha (300) é **conquista acessível** em A: o jogador tem 250 e ganha ≥300 na primeira venda; o bot só compra a 600 (reserva de 300), então 8–17 dias é teto conservador de comportamento, não de possibilidade.

## Achado relevante (não corrigido aqui; MM16-6)
**Enriquecimento sem esforço na pesca**: o bot que só pesca (janela sempre acertada) chega a ~108–110 mil moedas em 3 anos; o misto ~63 mil; o agricultor ~14 mil. Mesmo descontando que o bot é teto (acerto perfeito), a pesca rende ~7× a lavoura — inverte a hierarquia desejada e viola o critério “evitar enriquecimento sem esforço”. Não alterei preços/limites globais porque isso mudaria a economia dos saves existentes; proponho (para revisão do Yan) rebalancear por **saturação do mercado de peixe** ou custo de isca/tempo, aplicável a todos mas testado contra os saves de longa duração. Pendência aberta MM16-6.

## Defeitos encontrados na validação em cena e corrigidos (pente-fino)
1. **A primeira execução (sem save) ignorava a abertura nova**: o `main.gd` só aplicava `nova_carreira` no botão “Novo jogo” do menu; sem save, o jogo ia direto à criação de personagem com o `FarmSim.new()` (baseline). Corrigido (`_comecar_carreira()` nos dois caminhos) e coberto por teste com a cena real (`Main`), incluindo “Continuar não altera save clássico” e “Novo jogo não apaga o save antigo”.
2. Diário: o texto longo do galinheiro vazio sobrepunha o título seguinte (2 linhas) — encurtado para uma linha; captura 03 conferida.
3. Catálogo da mercearia exibia “Entrega na manhã seguinte.” mesmo com entrega no balcão — mensagem por ofício.
Evidências reais (`evidencias/mm16/inicio/`): `inicio_01_carta` (carta nova), `inicio_02_hud_dia1` (250 moedas), `inicio_03_diario_galinheiro_vazio`, `inicio_04_mercearia_primavera` (somente nabo, milho, ração, galinha), `inicio_05_compra_racao_balcao` (226 moedas, “já está na sua mochila”). Limitação visível: ícones do catálogo ainda são siglas (SNb/SMl/Raç/Gal) — falta `icone32_semente_nabo` e arte de ração/galinha (MM16-6, sem crédito aprovado aqui).

## Testes e gates
- Novo `inicio_carreira_tests.gd` (CI): 42 verificações (inclui a cena real `Main`) — baseline intacto, A e B, perfil desconhecido recusado sem mutar, save/reload preserva abertura, **save sem `inicio` carrega clássico preservando ouro/aves**, abertura desconhecida recusada, três noites sem aves, texto do diário (recuperação × clássica), catálogo da mercearia (sazonal, sem obras), compra de obra/semente fora de época recusada atômica, ração/sementes no balcão, galinha por encomenda (cobra uma vez, chega no dia seguinte), abrigo cheio, sem dinheiro, loja fechada, longe do balcão, estrada como fallback, **primeiro dia sem teleporte** (anda do spawn até a porta da mercearia pelo `mover()` real, atravessa o portal sem salto, compra no balcão, loja fecha à noite).
- Refatoração: `Bot` extraído de `longrun_tests.gd` para `bot_jogador.gd` (compartilhado); partida longa inalterada (94 verificações verdes). Suite local: 35 testes GD rc=0, 9 gates Python, layout sem diff.
- Pendências: revisão do Yan dos valores A/B e do texto da carta; QA em cena do fluxo “novo jogo” com a abertura A (ver `00_CHECKPOINT`); ponto físico de venda para ferramentas/vara/viveiro (Teo/Bento) antes de remover o fallback da estrada; comerciante de animais próprio; diário/quadro com previsão de plantio visível na mercearia; testar dispositivo S23. Jarbas audita; Yan aprova arte. Nenhuma paridade com Stardew declarada.
