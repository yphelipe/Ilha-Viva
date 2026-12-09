# MM09 | Primeira auditoria com Stardew Game Director

Base auditada: 4986c021f8202a478703b5995a0a7688897d4b69. Data 08/12/2026 (Brasília). Pesquisa e diagnóstico por Jarbas, não aceite do Yan nem prova de paridade. A skill está em .claude/skills/stardew-game-director/SKILL.md. Dados de referência: entrevistas Apple, PC Gamer e Game Developer no corpus.

## A. Primeiro resultado concreto: economia de culinária

Leitura direta de godot/scripts/sim/defs.gd (ITENS, RECEITAS) e farm_sim.gd (pode_cozinhar, cozinhar). Venda base, sem bônus da feira, por execução de receita. Custo de oportunidade dos ingredientes = preço que teriam na venda direta, não custo de compra. A função cozinhar consome itens, produz prato, dá 5 XP e evento; não debita tempo ou energia explicitamente nela. É preciso confirmar o fluxo completo de UI/pausa e custo total em jogo antes de definir balanceamento. As receitas são propostas de ajuste, não preços alterados.

| Receita | Ingredientes | Venda prato | Delta | Retorno sobre venda dos insumos |
|---|---:|---:|---:|---:|
| Omelete | 24 | 50 | +26 | +108,3% |
| Ensopado | 92 | 110 | +18 | +19,6% |
| Salada | 94 | 70 | -24 | -25,5% |
| Truta com ervas | 63 | 130 | +67 | +106,3% |
| Caldo de peixe | 68 | 95 | +27 | +39,7% |
| Bolinho de bagre | 30 | 70 | +40 | +133,3% |
| Sopa de tomate | 210 | 220 | +10 | +4,8% |
| Truta ao molho | 130 | 210 | +80 | +61,5% |

**7 de 8** têm delta positivo. Não prova estratégia global dominante; identifica incentivo marginal de transformar insumos em pratos. O próprio Barone explicou preocupação análoga em [Apple](https://apps.apple.com/us/story/id1440669118). Em nosso jogo, diferenciar pratos de uso pessoal/social e processamento produtivo. Proposta: testar margem e tempo por receita, cotação de feiras por tipo, XP, energia, presentes e pedidos; escolher se ajustar preços, custo/tempo/limite ou deslocar o ganho para processamento com capital e capacidade. Evitar nerf cego e não mudar preço de remessa sem verificar missões e saves.

**Lacuna dos testes:** longrun_tests.gd tem dois bots (misto cultivo/pesca e somente galinhas), ambos usam deslocamento aproximado via posição e custo simulado, e não cozinham. Logo o sucesso do bot não valida incentivo culinário. Criar depois teste comparativo com bot cozinheiro/processador, pescador, agricultor, pecuarista, misto e casual, medir margens por tempo, energia, capital e estação. O bot de simulação não substitui teste de movimento real nem avaliação humana.

## B. Evidência técnica atual: MM08-C2

Actions run 48206822789, commit 4986c02: jobs testes e apk concluídos com sucesso. UI_CHECKS=120 e UI_TESTES_OK. LONGRUN checks=65, falhas=0; bot ativo no dia 337 (3 anos) com 81.574 moedas, 23 missões, 8 galinhas, agricultura/pesca 10; bot só galinhas com 10.324 moedas. Ambos sem bloqueio de primavera no teste. Ainda não demonstra variedade de endgame nem diversão.

APK ARM64 debug: artefato Fazenda-APK-debug, tamanho registrado pelo Actions 29.271.080 bytes; qa-capturas 7.385.526 bytes. Perfil Linux/xvfb (não S23): boot 558 ms, quadro ocioso p95 19,43 ms, andando p95 20,61 ms, memória estática 35,8 MB, texturas 10,3 MB, 340 draw calls, 439 nós. Essas medidas não prometem FPS em Android. Capturas e áudio não foram inspecionados nesta auditoria. Interface planejador está validada tecnicamente, ainda exige inspeção comparativa e celular.

## C. Prioridades de diretor (propostas, sem alterar escopo ou orçamento)

1. Fatia vertical de vida rural completa: revisar primeira semana jogável, arte da fazenda, controles, economia, interação e motivação; tornar início claro, agradável e com escolhas.
2. Agricultura/ecologia: ampliar diversidade de cultivos com arte aprovada e dados regionais; umidade/fertilidade, irrigação e manejo em mecanismos legíveis; vincular recursos, clima, cultivo e animais. Simular por zonas/ticks; simplificações explícitas.
3. Economia e profissões: auditar culinária e alternativas, processamento temporal, melhorias que poupam trabalho, objetivos variados, teste multianual com estratégias novas; não apenas aumentar preço de upgrades.
4. Povoado e natureza: mapa conectado e paisagem natural com marcos, primeiras famílias de NPCs com rotinas/histórias, animais com animação e habitats. Criar uma região bem acabada antes de multiplicar.
5. Reformas, eventos, relações e exploração: transformação visual da propriedade, interiores conforme regra, feiras completas e narrativa com consequências, objetivos de longo prazo e segredos. Preservar ausência de combate e autenticidade.
6. Polimento transversal: feedback em todas as ações, UI/ícones, áudio, arte sazonal, Android e teste humano. CI verde é condição técnica, não conclusão.

Não afirmar que isso é o que Barone pessoalmente faria. É uma aplicação de princípios pesquisados e da direção de Yan. Não há autorização nova de geração, não há mudança de calendário, preços, escopo ou assets neste adendo.


## MM09-A | Culinária com propósito (candidato)
Referência direta: entrevista de Eric Barone à Apple (https://apps.apple.com/us/story/id1440669118, consultada em 08/12/2026, Brasília): evitar incentivo para cozinhar todos os ingredientes apenas por dinheiro. Apoio: https://www.gamesradar.com/stardew-valley-how-one-of-the-best-indie-breakouts-in-years-came-from-one-fans-attempt-to-save-his-favourite-game/. Aplicação autoral: pratos para energia, amizade, XP, missões e concursos; lucro comercial eventual em feiras é decisão proposta, não cópia.
- Achado: cozinha pausa o jogo, e FarmSim.cozinhar não debita minutos nem energia; 7/8 receitas antes davam ganho imediato frente à venda direta. Ajuste candidato de preço base: omelete 50→22, ensopado 110→82, salada 70 mantida, truta ervas 130→56, caldo 95→60, bolinho 70→27, sopa 220→200, molho 210→115. Energia, ingredientes, XP, inventário, missões, taxas de feira e schema preservados. Sopa 200 mantém pontuação de concurso 120 (>119). Preços de pratos existentes passam à nova tabela; ouro já recebido não é alterado.
- Cotação pura em FarmSim e tela de cozinha com energia e comparação prato/insumos ao preço vigente. Pratos ainda vendidos, feira pode premiar preparo com margem moderada; teto de 25% testado para a cesta atual (não política de preço remoto). Processamento comercial com máquinas e capacidade permanece pendente.
- Teste CULINARIA_ECONOMIA: 8 receitas ×112 dias (896 contextos), 40 pares de venda real pela caixa ao dormir; confere consumo, XP, cotações, pagamento, duplicação, utilidade energética e margem. Compara cesta idêntica de insumos (fornecida ao teste) entre vender cru, cozinhar tudo e escolher maior cotação; não é bot que cultiva/pesca nem prova diversão/economia multianual. Atualizados testes de preço/feira e contrato de incentivo antigos, sem reduzir outras garantias. CI e captura em cena pendentes; branch novo-rpg/mm09a-economia-culinaria. Nenhum PixelLab gasto.
