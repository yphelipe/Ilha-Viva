# Propostas completas de famílias e novos moradores | M11 (AGUARDANDO DECISÃO)
Fonte de dados: `godot/design/catalogo_moradores_m10.json` (`propostas_pessoas`). Nenhuma entrou no modelo de moradores, nenhuma tem arte e nenhum crédito foi gasto. Idades referem-se ao início da campanha (11 de abril do ano 1); aniversários são propostas. Cânone preservado: Helena Duarte 46, Tobias Wren 58, Clara Whitfield 29.

| Proposta | Idade | Papel | Profissão | Presença sugerida | Relações principais |
|---|---:|---|---|---|---|
| **Otávio Duarte** | 49 | marido de Helena | seleiro e sapateiro | no mapa | helena: casados há mais de vinte e cinco anos; ele fala pouco e ela fala por ele; tobias: velho amigo de bancada: trocam ferramentas e silêncio |
| **Lia Duarte** | 22 | filha de Helena e Otávio | estudante de agronomia (sazonal) | fora do mapa com visitas | clara: admira a veterinária e quer acompanhá-la nas rotas; helena: amor com atrito: a mãe quer que ela fique |
| **Davi Wren** | 30 | filho de Tobias | engenheiro civil | fora do mapa com cartas | tobias: afeto profundo, orgulho ferido dos dois lados |
| **Marta Whitfield** | 57 | mãe de Clara | professora aposentada | fora do mapa com cartas | clara: preocupação amorosa com a vida de estrada |
| **Edgar Whitfield** | 60 | pai de Clara | apicultor | fora do mapa com cartas | clara: cumplicidade silenciosa |
| **Inês Aragão** | 53 | moleira e padeira | moleira e padeira | no mapa | helena: fornecedora de farinha e pão para a venda; amizade com atrito sobre preço; tobias: ele conserta a roda; ela paga em pão; jonas: troca peixe por pão |
| **Jonas Ferraz** | 40 | pescador ribeirinho | pescador | no mapa | ines: troca peixe por pão; helena: vende peixe fresco às quartas; clara: consulta sobre os cães que o acompanham |
| **Rufino Salles (Fino)** | 26 | carteiro e tropeiro | carteiro-tropeiro | no mapa na rota | helena: deixa a correspondência e toma café; clara: traz as cartas dos pais; tobias: entrega as cartas do filho |

## Fichas

### Otávio Duarte (49 anos)
- **Personalidade:** calmo, minucioso, de humor seco; deixa Helena falar e resolve com as mãos.
- **História:** Herdou de um tio a oficina de selaria nos fundos da venda; conserta arreios, cintos e botas do vale e conhece cada animal pelo couro que usa.
- **Objetivos:** ensinar o ofício a alguém paciente; manter a oficina aberta sem competir com a venda.
- **Entrada sugerida:** depois de decidida a política de casamento/famílias.

### Lia Duarte (22 anos)
- **Personalidade:** curiosa e prática; discute com a mãe e imita o pai.
- **História:** Estuda agronomia na cidade e volta nas férias com perguntas sobre solo e cultivos; sonha em voltar com ideias novas, mas teme decepcionar a venda.
- **Objetivos:** voltar ao vale com um projeto de cultivo; descobrir o que quer da venda.
- **Entrada sugerida:** visitante nas férias, só após aprovação.

### Davi Wren (30 anos)
- **Personalidade:** reservado como o pai, mas escreve melhor do que fala.
- **História:** Deixou o vale para estudar engenharia depois de brigar com Tobias sobre seguir ou não o ofício; hoje projeta pontes em uma cidade portuária e guarda uma plaina do avô.
- **Objetivos:** reconciliar-se com o pai; voltar para uma visita sem pressa.
- **Entrada sugerida:** cartas e uma visita opcional, só após aprovação.

### Marta Whitfield (57 anos)
- **Personalidade:** orgulhosa, atenta, de conselhos longos.
- **História:** Professora de escola rural aposentada; ensinou meia região a ler e escreve cartas semanais com receitas e recomendações.
- **Objetivos:** ver Clara estabelecida em algum lugar.
- **Entrada sugerida:** cartas, só após aprovação.

### Edgar Whitfield (60 anos)
- **Personalidade:** paciente, observador, brincalhão.
- **História:** Apicultor; ensinou Clara a ler o comportamento de qualquer bicho esperando o tempo certo; manda potes de mel pela rota do carteiro.
- **Objetivos:** aposentar-se com as colmeias em ordem.
- **Entrada sugerida:** cartas e mel, só após aprovação.

### Inês Aragão (53 anos)
- **Personalidade:** firme e generosa; trata trigo como assunto de família.
- **História:** Mantém o moinho d'água do riacho a jusante que era do pai; viúva, faz pão toda manhã e vende farinha por peso certo, nunca por palpite.
- **Objetivos:** modernizar a roda do moinho sem perder o som; ter quem lhe traga grão do vale.
- **Entrada sugerida:** quando houver cultivo de grãos no jogo.

### Jonas Ferraz (40 anos)
- **Personalidade:** calado, contador de histórias quando se confia nele; territorial com os melhores poços.
- **História:** Pesca no riacho e no lago desde menino; defende o rodízio dos poços para o peixe não acabar e desconfia de quem pesca demais em um mesmo ponto.
- **Objetivos:** ensinar o rodízio dos poços; ter um comprador fixo.
- **Entrada sugerida:** depois de definidos o lago e as margens.

### Rufino Salles (Fino) (26 anos)
- **Personalidade:** sociável, curioso, bom de ouvido; leva e traz notícias com prudência.
- **História:** Faz a rota do vale com uma mula, entregando cartas e encomendas; sabe quem escreve para quem, mas só conta o que lhe pedem para contar.
- **Objetivos:** fechar a rota sem atrasar nenhuma carta; juntar para ter a própria mula de reserva.
- **Entrada sugerida:** quando houver parentes fora do mapa.

## Como entram sem inflar o elenco
Parentes de Helena, Tobias e Clara começam como **fora do mapa** (cartas, visitas opcionais pelo carteiro), sem sprite. Moleira e pescador só entram quando o jogo tiver grãos e lago/margens, pois cada um precisa de função econômica real (farinha e pão; peixe e rodízio de poços). O carteiro liga os parentes ao vale e vira o canal natural de notícias e encomendas.

## Arquitetura pronta (tudo desligado por padrão)
- `politicas_ativas` no catálogo: envelhecimento (calendário|congelado), romance, casamento, filhos (desligado|ligado). Qualquer política ligada exige proposta aprovada (`aprovado_por_usuario`); o validador rejeita o contrário.
- `Social.bump_romance` recusa enquanto a política estiver desligada; o modelo já separa afinidade, confiança e conflito, e a dimensão `romance` só nasce se a política for ligada.
- O sandbox permanente não depende de nenhuma delas; nada de tragédia nem descendência impostas ao jogador.

## Decisões que preciso de você
1. Aprovar, ajustar ou recusar cada pessoa acima (nomes, idades, papéis).
2. Política de envelhecimento: idade só no catálogo (congelada), avançando com o calendário (hoje), ou ciclo completo.
3. Romance/casamento: nenhum, amizades profundas, ou opcional.
4. Filhos/sucessão: nenhum, crianças visitantes, ou gerações.
Só depois dessas respostas libero dados no modelo e, em seguida, arte.