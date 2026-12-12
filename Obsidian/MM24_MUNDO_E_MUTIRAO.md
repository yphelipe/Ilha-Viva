# MM24 · Território, orientação e mutirão da mata

Base documental 9a68387, CI 48952928990 aprovada. Branch novo-rpg/mm22c-codex. Candidata incremental sobre o jogo da MM23. A planta técnica é gerada por `python tools/check_mundo_mm24.py /tmp/planta_mm24.svg`. A CI a distribui em qa-capturas, com mundo_mm24.json e as vistas de jogo. A prancha serve para ler caminhos, terreno e colisões. Nenhum desenho técnico entra na arte do jogo.

## Decisão espacial

A origem permanece no noroeste. A expansão e963420 acrescenta 18 linhas ao sul, de 128 × 38 para 128 × 56. O gerador conserva as 38 linhas e os 769 objetos anteriores por inteiro, com verificação de assinatura sobre a base ec56892. Acrescenta 79 instâncias de objetos do catálogo existente. A maior parte da extensão a sudeste é mar. Os interiores continuam separados.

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
| Vale do Sul | Pomar, fonte, curva do rio e foz |
| Rancho da Foz | Posto aberto de pesca, encontro com Teo e projeto de restauração |

Cada componente de água recebe um ID por preenchimento desde uma origem conhecida. A lagoa da fazenda (43 células) e a nascente da vila (37) partilham o manejo anterior. O riacho e seu lago (85) conservam o estoque mata. O mar incluindo o braço de maré (2.159) usa enseada. Isso muda a captura nas 227 células marítimas do oeste antes ligadas à lagoa. Nenhum peixe é duplicado ou transferido ao carregar. A recuperação adicional da enseada depende das margens plantadas. Nenhum objeto, sala, posição ou cultivo foi transladado.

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

## Vale do Sul e Rancho da Foz · e963420

Planejar → Rotas → Rancho da Foz. No varal de peixes, inicie o projeto com a mão. Nas placas da Fonte do vale, Curva do rio e Foz, use o regador. Cada trecho requer duas madeiras e três águas, dispensadas as águas na chuva. Não se planta no inverno. Três galhadas renováveis a cada cinco dias suprem a obra. O pomar dá laranjas no verão e no outono. Teo parte para o rancho às 7h nos dias 9 e 23 de sol, volta à praça ao meio-dia, segue para a foz às 14h e volta às 17h. Eventos prioritários prevalecem.

O plantio rende 4 XP de coleta por trecho. Na manhã seguinte aparecem três plantas de margem por placa e cada trecho repõe 1% do déficit remanescente da enseada após a recuperação natural. O cálculo é compartilhado com Planejar → Pesqueiros. A cota diária continua global. A lagoa e a mata não recebem o bônus. A data de início e os três dias de plantio ficam em progresso.stats. Datas futuras, IDs de trecho inválidos e plantio sem início impedem a carga.

A CI exige vale_fonte, vale_restaurado, vale_curva, vale_foz, vale_rancho e vale_pomar em PNG, durante o verão em cena Godot. A comparação da fonte usa os mesmos pés e câmera antes e depois de dormir. Há testes independentes das caminhadas sob chuva e neve e dos trajetos de Teo nos dias 9 e 23. As ninfeias ficam na água doce. O índice de gatilhos consulta apenas os candidatos da célula, preservando a ordem e reavaliando a condição de cada obra. O posto é aberto. Faltam fachadas e interiores inéditos, novas famílias e fauna, animações e aprovação visual. Conservar o bloqueio de interiores e a fila PixelLab.

Perfil local no Godot 4.6.3 com Mesa llvmpipe, 1170 × 540. Foram 367 chamadas de desenho, 19,2 MB de texturas, 68,5 MB de memória estática, 2.460 nós estáveis e p95 de 18,84 ms andando. Medição da cena padrão, sem extrapolar para GPU móvel. A captura de regiões emitiu aviso de instâncias ao sair. Verificar ciclo de encerramento e repetir no S23.
