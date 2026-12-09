# Registro cumulativo de aprendizado | Game Design

Cada registro deve conter data, fonte, fato observado, inferência, decisão/teste e veredito. Regras de Yan são superiores às propostas técnicas; não se confundir aprendizado documental com treino do modelo.

## 08/12/2026 | MM09 | v1.0
- Pesquisa: entrevistas PC Gamer 2016, Apple, Game Developer 2017 e NPR 2024; descrição e changelog oficiais Stardew; MDA; FAO; Godot; acessibilidade. Ver corpus da skill.
- Princípios aprendidos: iterar com prova, pensar em sensação de pertencimento, repetir com progresso, evitar incentivos que tornam atividades obrigatórias, não confundir volume com profundidade. Aplicação: loops, decisões, modelo de economia, ciência e arte/engenharia juntos.
- Evidência interna: MM08-C2 CI verde; 7/8 receitas lucrativas por comparação de preço base; longrun não cozinha. Regra: testar incentivo por estratégia, não declarar dominância sem medição. Diagnóstico em AUDITORIA_GAME_DESIGN_MM09.md.
- Próxima revisão: quando houver bot culinário e auditoria de feiras/tempo, registrar valores medidos, proposta de balanceamento e testes. Próximas fontes devem ser direcionadas à fatia em execução; não refazer pesquisa genérica.
- Limitações: esta skill é documentação operacional compartilhada; não foi testada em sessões de Claude/Codex nem retreinou ChatGPT. Avaliar cenários de ativação/revisão definidos no SKILL.md e aprimorar com resultados reais.


## MM09-A | Culinária com propósito (candidato)
Referência direta: entrevista de Eric Barone à Apple (https://apps.apple.com/us/story/id1440669118, consultada em 08/12/2026, Brasília): evitar incentivo para cozinhar todos os ingredientes apenas por dinheiro. Apoio: https://www.gamesradar.com/stardew-valley-how-one-of-the-best-indie-breakouts-in-years-came-from-one-fans-attempt-to-save-his-favourite-game/. Aplicação autoral: pratos para energia, amizade, XP, missões e concursos; lucro comercial eventual em feiras é decisão proposta, não cópia.
- Achado: cozinha pausa o jogo, e FarmSim.cozinhar não debita minutos nem energia; 7/8 receitas antes davam ganho imediato frente à venda direta. Ajuste candidato de preço base: omelete 50→22, ensopado 110→82, salada 70 mantida, truta ervas 130→56, caldo 95→60, bolinho 70→27, sopa 220→200, molho 210→115. Energia, ingredientes, XP, inventário, missões, taxas de feira e schema preservados. Sopa 200 mantém pontuação de concurso 120 (>119). Preços de pratos existentes passam à nova tabela; ouro já recebido não é alterado.
- Cotação pura em FarmSim e tela de cozinha com energia e comparação prato/insumos ao preço vigente. Pratos ainda vendidos, feira pode premiar preparo com margem moderada; teto de 25% testado para a cesta atual (não política de preço remoto). Processamento comercial com máquinas e capacidade permanece pendente.
- Teste CULINARIA_ECONOMIA: 8 receitas ×112 dias (896 contextos), 40 pares de venda real pela caixa ao dormir; confere consumo, XP, cotações, pagamento, duplicação, utilidade energética e margem. Compara cesta idêntica de insumos (fornecida ao teste) entre vender cru, cozinhar tudo e escolher maior cotação; não é bot que cultiva/pesca nem prova diversão/economia multianual. Atualizados testes de preço/feira e contrato de incentivo antigos, sem reduzir outras garantias. CI e captura em cena pendentes; branch novo-rpg/mm09a-economia-culinaria. Nenhum PixelLab gasto.
