# MM30 · Onde fica o balcão?

[Diretriz permanente de Yan e auditoria de Jarbas](DIRETRIZ_PERMANENTE_IDENTIDADE_ARQUITETONICA.md) incorporadas com 7014644. Engenharia em 5c0ae83. Abaixo, a rua em produção e o ensaio dos ambientes com a mesma escala de jogo. Avaliar sem ler a legenda primeiro.

![](evidencias/mm30/identidade/prancha.png)

À esquerda, a oficina. À direita, a barraca que serve a cozinha comunitária, no centro da praça. A loja de telhado verde ao fundo é a mercearia. **Falta uma fachada própria da cozinha.** O ponto de rua não abre este interior. A prancha aproxima dois estados para revisão e não representa uma transição instalada.

| Turno | Antes | Ensaio atual |
|---|---|---|
| Bento às 13h | ![](evidencias/mm30/salas/oficina_780.png) | ![](evidencias/mm30/identidade/oficina_780.png) |
| Lúcia às 13h | ![](evidencias/mm30/salas/cozinha_comunitaria_780.png) | ![](evidencias/mm30/identidade/cozinha_comunitaria_780.png) |
| Atendimento | ![](evidencias/mm30/identidade/oficina_1080.png) | ![](evidencias/mm30/identidade/cozinha_comunitaria_960.png) |

## O que cada ambiente ensina

Análise dos registros visuais individuais e fontes [reunidos por Jarbas](DIRETRIZ_PERMANENTE_IDENTIDADE_ARQUITETONICA.md#estudo-comparativo-da-referência), da [biblioteca autorizada](../referencias/stardew_valley/biblioteca_mm17/04_INTERIORES_E_MOBILIARIO.md) e dos nossos testes no Godot. O APKS não estava disponível. A wiki respondeu HTTP 403 nesta instância. As observações de referência vêm do material já publicado. As relações entre função e material abaixo são decisões autorais.

| Local estudado | Pergunta de projeto | Aplicação verificável |
|---|---|---|
| Carpintaria e laboratório | Como indicar uma mudança de atividade sem sair do prédio? | O depósito de madeira e a sala de projetos têm superfícies próprias. Mudar o piso de projetos em teste deixa todos os outros canais intactos. |
| Ferraria | Como mostrar a diferença entre pedir uma melhoria e executá-la? | Balcão e espera na frente, trabalho em pedra ao fundo. O visitante compra madeira e não atravessa o acesso de produção. O profissional alcança a bancada. |
| Salão | Como receber comida sem interromper quem prepara? | Lúcia passa da despensa e do fogo ao serviço e às mesas. As duas posições no balcão permanecem separadas. Ingredientes só saem uma vez, inclusive ao repetir o pedido. |
| Clínica | Como tornar uma área de trabalho reconhecível? | Cerâmica clara e faixa lavável apenas no preparo. A altura de parede preserva um rodapé único. Abertura alta recebe uma moldura. |
| Mercearia e dependências | Quando faz sentido repetir um objeto? | Caixas permanecem nas áreas de estoque. A bancada de serviço substitui a mesa de Teo. O armário fechado guarda louça ou documentação conforme a sala. A porta reserva o estoque à equipe. |

## Famílias e materiais

O [inventário por zona e peça](../tools/familias_mm30.json) liga os IDs do manifesto a funções, faixas de repetição da parede em pixels nativos e âncoras de luz. O [verificador](../tools/check_identidade_mm30.py) reconcilia SHA-256, job PixelLab e ledger de cada recorte. As peças do antigo conjunto MM17-INT permanecem candidatas de engenharia. Esta comparação não reabre a produção suspensa.

- **Bento** conserta e guarda o que ainda pode servir. Fachada de telhado assimétrico, frente de trabalho aberta e pilhas de lenha. No fundo, pedra escura, ferramentas e uma luz de tarefa sobre a prensa. Na entrada, tábuas claras e madeira escura, banco e lampião. Depósito em tábuas brutas. Projetos em madeira grisalha junto à janela. Faltam torno, morsa, prensa própria, ferragens e desenhos de trabalho. A bancada no posto do torno é substituta.
- **Cozinha** recebe vizinhos em refeições coletivas. Propõe-se varanda ventilada com letreiro próprio. Lúcia passa pela despensa de piso mineral escuro, pelo preparo de ladrilho claro e pela bancada com vaso antes de chegar às mesas. O salão tem tábuas avermelhadas, meia parede e assentos. Luz concentrada no fogão e na mesa de apoio. Faltam pia, forno, balcão de passe e louça próprios. O segundo fogão e o barril de água são substitutos. As luminárias de mesa e algumas bancadas excedem visualmente a pegada. Rever antes da aprovação.
- Há 26 recursos distintos na oficina e 28 na cozinha. Quatro são comuns. Além de armário e caixas, a mesa com luminária é um apoio neutro e o painel de madeira da oficina serve como lateral do salão. Não há kit estrutural casa_d nesses ensaios. Um índice numérico de diferença jamais aprova a composição.
- **Próximas provas após autorização específica**. Primeiro um módulo de torno e um de balcão de passe, cada um em seu contexto. Depois conferir uma fachada de cozinha com entrada alinhada ao destino. Reavaliar materiais e peças de parede antes de multiplicar o lote. Nenhum gasto nem alteração do manifesto, do ledger ou da trava neste adendo.

## Testes e limites

A planta mantém a grade física de 968dce1, quatro zonas na oficina e três na cozinha. As assinaturas físicas cobrem máscara, objetos bloqueantes, postos, entradas, saída, cliente e migração. O Godot percorre a entrada até o atendimento com movimento real, testa colisão do balcão e tentativa de atravessar cada porta restrita. A equipe aguarda o posto ocupado e retoma a caminhada com o cliente presente. Bento percorreu 2356 px em 12 paradas e Lúcia, 1879 px em 14. Testes de salas legadas cobriram 609 células e 211 verificações de save. A migração dos pilotos continua regional e externa. Teste de reforma em aparelho físico e validação no S23 seguem pendentes.

Na primeira imagem de depuração, a moldura aparecia duas vezes na divisória de 64 px e a faixa de madeira invadia a parede clara. A nova composição preserva o intervalo da textura declarado em cada zona e escolhe uma moldura ao sul da passagem. Os contratos anteriores conservam o recorte original. A CI rejeita famílias ou zonas principais idênticas sem justificativa, peças ausentes e deriva física.

Para repetir com Godot 4.6.3 em sessão gráfica, na raiz do projeto:

```bash
python tools/check_identidade_mm30.py
saida=$(mktemp -d)
python tools/ambientes_mm29.py > "$saida/salas.json"
MM28_OUT="$saida" godot --path godot --rendering-driver opengl3 --audio-driver Dummy -s "$PWD/tools/turnos_mm28.gd" -- "$saida/salas.json"
```

Para a revisão humana, identificar sem legenda onde encomendar, onde estão as ferramentas e por onde a equipe chega à despensa. Registrar também se as portas parecem transitáveis, se o vaso oculta o atendimento e se as fachadas anunciam o que existe dentro. Nenhuma decisão visual de Yan foi presumida.
