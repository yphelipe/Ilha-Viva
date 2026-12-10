# MM17 | Economia de obras em partidas comparativas

Base: Claude 0aed611, CI 48418510953 success. Branch independente novo-rpg/mm17-economia-obras. Decisão de Jarbas nesta rodada: assumir a simulação econômica enquanto Claude trabalha na arquitetura e artes, sem alterar preço, save, renderer ou ledger em produção. O adendo responde à necessidade de aproveitar o limite semanal restante com frentes independentes. Não é declaração de equilíbrio econômico, nem aceite da arte.

## O que foi implementado
- Três hooks neutros em BotJogador; testes históricos preservam a política antiga quando não há objetivos de obra.
- BotEmpreendedor com política opt-in: poupa para obra antes de melhorias opcionais; compra somente a quantidade necessária de pacotes de madeira/pedra, com reserva de caixa; espera entrega normal; encomenda no ponto físico correto via ObrasProp. Usa catálogo da estrada (fallback atual), não injeta moeda, XP, colheita, material ou data de conclusão.
- Beneficiamento: recolhe lotes prontos, respeita fila e prazo, escolhe receitas cujo ganho marginal cotado no mercado atual seja positivo; não presume que preço de amanhã será igual. A margem cotada é indicador, não lucro realizado. Produtos entram na remessa normal.
- Estufa: seleciona cultura por margem esperada diária usando preço real do pacote e cotação de venda, encomenda sementes, entra pela porta ativa com FarmSim.mover, percorre rota local até o gatilho, planta/colhe usando APIs reais, volta pela saída. Registra falha de rota, não força retorno por mudança de loc.
- Teste de comparação: baseline sem alvos por 28 dias; fixture isolada para compra, prazo, consumo, beneficiamento, estufa, passagem real, save e recusa sem recursos; quatro políticas (base/benefício/estufa/ambos), um ano cada, dificuldade Clássico e acerto 70%, com registros nos dias 7/28/112. Os testes não impõem que determinada política seja lucrativa.
- Runner economia_obras_sim.gd permite 1–336 dias, dificuldades, estratégias agricultor/mista/pescador e acerto 0–100%, mesmos marcos e métricas. Exemplo de execução:
```sh
godot --headless --path godot -s res://scripts/tests/economia_obras_sim.gd -- --dias=336 --dificuldade=classico --estrategia=mista --acerto=0.7 --politica=ambos
```
Comparar com --politica=base e com beneficio/estufa separados. Medir lucro líquido, custo de obra e materiais, estoque, tempo até inauguração, quantidade processada, colheitas, ocupação, dinheiro e patrimônio; não confundir preço-base e mercado saturado. Rodar o mesmo perfil/estratégia antes de comparar.

## Limites e validação
O bot base aproxima tempo de ações e deslocamento exterior por posição de pé; não simula o relógio completo nem o comportamento humano. As rotas na estufa usam movimento real, mas não são prova da UX, desempenho ou toda circulação do cenário. O catálogo de estrada continua fallback para sementes fora de estação. A política de reservar dinheiro para obras compete com melhorias, por isso diferença entre estratégias não é efeito isolado de preço. Não é alteração do jogo jogável e não implementa lagoa ecológica, machado/picareta, narrativa ou arte. Simulações de 336 dias e diferentes perfis/acertos ainda devem ser executadas e comparadas após CI. Não usar o teste como prova de ausência universal de softlock. Sem teste S23. Nenhum crédito PixelLab consumido.

Commit de código 3686261. CI 48437067416 em execução na primeira consulta. Commit seguinte adiciona runner e documentação e requer CI própria. Preservar branch Claude; integrar somente após conferir resultados e conflitos. Os testes usam os contratos de salas e obras atuais, podendo necessitar adaptação se o Claude redesenhar entradas ou regras de loja. Não modificar arte por esta tarefa.
