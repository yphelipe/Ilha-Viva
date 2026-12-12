# MM24 · Território, orientação e mutirão da mata

Base documental 9a68387, CI 48952928990 aprovada. Branch novo-rpg/mm22c-codex. Candidata incremental sobre o jogo da MM23. A planta técnica é gerada por `python tools/check_mundo_mm24.py /tmp/planta_mm24.svg`. A CI a distribui em qa-capturas, com mundo_mm24.json e as vistas de jogo. A prancha serve para ler caminhos, terreno e colisões. Nenhum desenho técnico entra na arte do jogo.

## Decisão espacial

Manter a origem atual no noroeste, o exterior contínuo de 128 × 38 e os interiores separados. A linha de costa existente delimita o sul. Evitar prolongar a estrada indefinidamente a leste. Para expansão futura, estudar o acesso ao planalto pelo norte do pedral e um vale úmido junto à cabeceira nordeste. Antes de admitir coordenadas negativas, separar índices de armazenamento das coordenadas mundiais, inclusive no save e nos caminhos. Não há novo relevo físico ou aumento de área nesta entrega.

O gerador `tools/mundo_mm24.py` compila as máscaras a partir das margens e de marcos na terra. A propagação cardinal em terra respeita a água e resolve empates pela ordem dos marcos. As duas ilhotas costeiras sem passagem não recebem destino. Conexões são adjacências geográficas, não promessa de trânsito. A orientação usa pegadas e portais ativos. Desconsidera pessoas e animais em movimento, de modo que pode ser preciso esperar ou contornar. Mudar de posição atualiza o rumo, mudar de dia recalcula a grade. O guia é temporário e não interfere nas partidas salvas.

| Região | Destino e motivo de viagem |
|---|---|
| Fazenda | Casa, lavoura e galinheiro |
| Terras do sul | Estrada entre os lotes de obras, pasto |
| Povoado | Praça, mercearia, oficina, casa de Teo e saída leste |
| Nascente | Pesca junto ao povoado e agenda de Teo |
| Mata dos Baobás | Clareira e caminhos entre savana e floresta |
| Alto do riacho | Cabeceira nordeste, riacho e lago de pesca |
| Acampamento | Barril, banco, aloé e acesso ao pedral |
| Costa | Mar e enseada, pesca costeira |

Cada componente de água recebe um ID por preenchimento desde uma origem conhecida. A lagoa da fazenda (43 células) e a nascente da vila (37) partilham o manejo anterior. O riacho e seu lago (85) conservam o estoque mata. O mar inteiro (526) usa enseada. Isso muda a captura nas 227 células marítimas do oeste antes ligadas à lagoa. Nenhum peixe é duplicado ou transferido ao carregar. Os três saldos e fórmulas da MM23 continuam iguais. Nenhum objeto, sala, posição ou cultivo foi transladado.

## Vila e serviços

1. Em Planejar → Rotas, escolha Quadro. Leia o objetivo na praça. Vá à oficina de Bento entre 7h e 18h, converse na parte central da bancada e escolha Mutirão. Entregue quatro madeiras e duas pedras juntas.
2. Oriente-se até Barril. Com a mão, instale o suporte no barril de chuva. O regador pode ser abastecido ali. Volte à mercearia entre 8h e 20h. A abertura à esquerda do balcão é de serviço. Quem já estava dentro do estoque ao salvar pode sair. A circulação de Lúcia é independente.
3. No balcão de Lúcia, uma unidade de milho e um ovo financiam três refeições para a trilha. A primeira chega no dia seguinte. Com a mão, use Banco da mata uma vez por dia para recuperar até 24 de energia. Energia cheia não consome uma porção. Reabasteça na mercearia depois da terceira.

As contribuições são voluntárias e explícitas. A receita imobiliza bens vendáveis em troca de até 72 de energia ao longo de três visitas. Não garante lucro e não rende dinheiro. Milho guardado pode ser útil no inverno. O projeto usa as estatísticas de progresso persistentes, com validação de sequência, datas e quantidades. Conservar os insumos quando falta material, o balcão está fechado ou o jogador está longe. Consumir normais antes dos selecionados. Saves anteriores começam sem marcadores e mantêm sua versão.

## Evidências e limites

- 0e32646 implementa máscaras e rotas. b5ffe51 acrescenta o banco como 15º destino, compartimentação e mutirão. e9ead34 integra o guia ao HUD e os testes à CI.
- Regeneração determinística, 444 combinações de obras, irrigação e recursos. Teste de desvio até o acampamento com um ponto da estrada ou da clareira indisponível. Caminhada em chuva e neve no Godot, separada da auditoria de busca em largura.
- A estrutura da mercearia usa a abertura do piso já visível. A validação física de duas salas passa pelo verificador de plantas. A oficina continua com bancada na planta legada. São dois serviços em edifícios existentes. As novas construções, residências e moradores dependem de projeto, identidade visual e validação próprios.
- Abertura jogada pelo controle em cena, consulta das rotas e orientação até o barril. Os testes de balcão posicionam o personagem para isolar transações e horários. As fotos regionais usam pontos fixos. Nenhum desses testes mede o esforço humano do circuito completo.
- 637d9fb e 39fa615 isolam autenticação e saldo. Consultar [procedimento seguro](MM24_PIXELLAB_AUTH_CLOUD.md). Sem credencial nova disponível no preflight, sem consulta remota ou geração. Seguem pendentes tomate adulto colhido, rebrota, personagens, fauna e baobá marco. Não alterar ledger, manifesto, reserva ou bloqueios de interiores por conta dessas pendências.
