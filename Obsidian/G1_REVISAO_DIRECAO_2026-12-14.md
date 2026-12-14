# G1 | Revisão de direção artística e polimento da Ponta

**14/12/2026, horário de Brasília.** Candidato independente, baseado na entrega Codex G1 `a7a0950`, sem merge nem aprovação comercial. Edição destinada a **melhoria concreta da cena**, não a um novo pacote de referências.

## Evidências examinadas diretamente

- [Restinga MM60](evidencias/g1/antes/restinga_1x.png) e [G1](evidencias/g1/depois/restinga_1x.png): a nova areia, trilha e distribuição são perceptivelmente melhores, mas a massa verde ainda possui borda rígida e as placas coloridas disputam atenção com o serviço da Vigia.
- [Chegada G1](evidencias/g1/depois/caminho_1x.png): orientação melhorou, mas a composição acumula muitos objetos de folhas nas proximidades de outras plantas.
- [Vigia G1 com HUD](evidencias/g1/depois/feminino_vigia_baixa.png) e [dia 3](evidencias/g1/depois/feminino_vigia_alta.png): estados diferentes da Vigia e instrução contextual visíveis. Os controles na borda e os avisos competem pelo espaço visual em telefone, a avaliar no playtest.
- [Vila G1](evidencias/g1/depois/vila_1x.png): vista controle, **inalterada** pelo G1. Não confundir com aprovação do próximo piloto.

**Parecer:** piloto A teve avanço real e CI de `30559ba` aprovada, mas **não passou pelo gate artístico**. Não abrir B ou C ainda. O Android de G1 foi testado por automação e não por pessoa não familiarizada com o jogo.

## Correção isolada de direção

Branch `novo-rpg/g1-polimento-direcao`, derivada de `a7a0950`.

1. A tonalidade das três placas de exploração da Ponta foi ajustada para madeira mais discreta, conservando o sprite PixelLab original, IDs e gatilhos. Não são três novas artes.
2. Quatro instâncias decorativas foram retiradas de pontos em que se somavam sem função clara, para dar respiro a arbustos e caminhos.
3. Duas samambaias de áreas costeiras expostas passaram a usar o tipo costeiro `salina`, já aprovado.
4. Novo teste `tools/placas_restinga_g1.gd` verifica a paleta das três placas e se não há sobreposição de duas folhagens no mesmo tile. Incluído na suíte `tools/qa_costa_mm60.sh`.
5. Workflow de costa aceita branches de polimento `novo-rpg/g1-*`, mantendo também a branch original G1. Não foi gasto crédito PixelLab.

## Gates pendentes

- [ ] CI da costa e CI geral **verdes no novo commit**. A edição local via GitHub não executa Godot; não inferir resultado antes de aparecer no Actions.
- [ ] Capturas reais a 1x/2x no **mesmo enquadramento** para comparar a nova versão com G1 e MM60. Priorizar placa de entrada, placa da bifurcação e Vigia, mais recorte de vegetação.
- [ ] Verificar por caminhada que três placas continuam legíveis, sem objeto sobre NPC ou interação. Testar ambos os protagonistas e save/load.
- [ ] Inspeção da massa verde da restinga e desenho da transição com a areia. Não usar apenas a contagem da grama de base como medida.
- [ ] Entregar parecer visual de experiência sem assistência; manter a issue #18 aberta se ainda houver problemas.
- [ ] Validar no APK Android uma primeira sessão sem script e leitura de botões em tela pequena.

## Continuidade

A edição ocorre **fora da branch do Codex**. A fonte de verdade do piloto é [#18](https://github.com/yphelipe/Ilha-Viva/issues/18), com a [#15](https://github.com/yphelipe/Ilha-Viva/issues/15) como gate. A MM62 [PR #19](https://github.com/yphelipe/Ilha-Viva/pull/19) permanece apenas diagnóstico de interiores. Não iniciar novas construções, interiores nem geração paga antes da aprovação do piloto A; trabalhos independentes de testes/documentação podem continuar. PR ainda não integrada ao jogo distribuído.
