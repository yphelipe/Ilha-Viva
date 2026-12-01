# Progressão do jogador e metas — M06 rodada 4

Código: `godot/scripts/sim/progress.gd`; interface: aba **Diário** do menu; testes: `progress_tests.gd` (`M06_PROGRESS_OK`).

## Referências de design e o que foi aproveitado
- **Stardew Valley** — habilidades que sobem com o uso e liberam comodidades (aqui: bônus de tempo/preço/madeira), culturas que dependem de nível, diário de metas com prêmios pequenos.
- **Harvest Moon** — ritmo de cuidado diário com os animais (alimentar, recolher ovos, fechar o galinheiro) e bem-estar visível.
- **Vintage Story / Eco** — a sobrevivência e a economia respeitam matéria: nenhum bônus cria ou destrói carbono/nitrogênio; a progressão só mexe em tempo, ferramentas e preço.

## Habilidades (nível 0–10; nível = ⌊√(XP/16)⌋)
| Habilidade | XP ganho por | Bônus por nível |
|---|---|---|
| Agricultura | plantar 5, colher 8, regar 1 | ações da horta 4% mais rápidas; libera cenoura (nv 1) e tomate (nv 2) |
| Pecuária | comprar galinha 3, coletar ovos 2/ovo, pôr ração 1 | ovos vendidos +2% |
| Coleta | recolher madeira 3 | +5% de madeira e 3% menos tempo |
| Construção | concluir obra 25 | obras 5% mais rápidas, 3% menos madeira (mín. 70%) |
| Comércio | vender (1 + valor/8) | preços de venda +1,5% |
| Pesca | — | atividade em preparação |

Nível 0 reproduz exatamente o comportamento anterior (testado). Nada altera o balanço de massa (testado em 60 dias de campanha com ações e habilidades subindo).

## Metas (15) — prêmio único, inteiro, idempotente
Primeiro plantio, primeira colheita, primeira galinha, galinheiro/cerca/depósito reformados, cesta de ovos, primeira venda, caixa em dia, horta cheia, uma semana e um mês de noites, "mão boa" (nível 3), dono da propriedade, ciclo completo. Prêmios somam 297 moedas e ficam em `fin.rewards`, separados da renda de mercado.

## Agricultura e pecuária
- Culturas novas **cenoura** e **tomate** (janelas e temperaturas próprias; geada mata; rebrota), desbloqueio por nível de Agricultura (loja mostra "BLOQUEADO: exige…").
- **Bem-estar das galinhas** (derivado, sem matéria): alimentadas × meta do dia, galinheiro reformado, porta fechada; a tela de Status mostra o rótulo e dicas ("cocho vazio", "feche a porta à noite").
- Saves anteriores migram: mercado dos itens novos criado sob demanda; progresso criado na primeira ação; esquema do save inalterado (3).

## Limites
Não há ainda: pesca e nado como mecânica, preparar canteiro com enxada, derrubada de árvores, criação de outros animais (vaca/cabra), efeitos de habilidade na fauna (apenas preço dos ovos). Metas e habilidades são ajustáveis por dados no código; balanceamento fino depende de teste de jogo humano.
