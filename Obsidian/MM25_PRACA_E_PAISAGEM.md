# MM25 · A mesa da praça

12/12/2026 · Codex · novo-rpg/mm22c-codex · base a831033 · implementação 5e32b65. Candidata para revisão de Yan. O exterior contínuo permanece com 128 × 56 células. Nenhum recurso ou morador mudou de ID. A barraca da praça passa a servir em dias comuns. A pedra já integrada cobre 47 células de passagem entre ela e o poço. A circulação permanece livre nas duas direções.

## Comparação no Godot

Mesmo ponto de câmera, 1170 × 540, escala de jogo. A hora, os atores móveis e o quadro de animação podem variar. A captura posiciona o personagem para a comparação. Os percursos reais estão em mata_baobas_tests e na partida automatizada.

| Região | Antes · MM24 | Depois · MM25 |
|---|---|---|
| Mata, jogador atrás da copa | ![](evidencias/mm25/antes/04_savana_baobas.png) | ![](evidencias/mm25/depois/04_savana_baobas.png) |
| Rancho, margem e profundidade | ![](evidencias/mm25/antes/vale_rancho.png) | ![](evidencias/mm25/depois/vale_rancho.png) |
| Vila, barraca e poço | ![](evidencias/mm25/antes/mm24_vila.png) | ![](evidencias/mm25/depois/mm24_vila.png) |
| Vale restaurado | ![](evidencias/mm25/antes/vale_restaurado.png) | ![](evidencias/mm25/depois/vale_restaurado.png) |
| Fazenda | ![](evidencias/mm25/antes/mm24_fazenda.png) | ![](evidencias/mm25/depois/mm24_fazenda.png) |

| Pomar no outono, sob chuva | Pomar no inverno, sob neve |
|---|---|
| ![](evidencias/mm25/depois/pomar_outono.png) | ![](evidencias/mm25/depois/pomar_inverno.png) |

A captura da mata na base escondia o personagem atrás de uma árvore. As copas agora atenuam a opacidade quando encobrem o tronco do jogador e a recuperam ao sair. A sombra de contato, a âncora pelo pé e a colisão permanecem. A iluminação usa distância até a terra, sombra sob copas e influência de mata úmida na máscara de regiões. No shader, as cristas já desenhadas na água recebem reflexo mais fraco fora do sol. Há árvores adicionais com gradação sazonal. A vegetação perene e a neve ainda precisam de revisão lado a lado. O áudio reaproveita a distância até a água por célula visitada.

Estudo em 12/12/2026 da [galeria oficial](https://www.stardewvalley.net/media/), [press kit](https://www.stardewvalley.net/press/) e [captura da fazenda](https://www.stardewvalley.net/wp-content/uploads/2012/04/StardewValley_9-1024x587.png), sem versão indicada. O pátio separa trabalho e passagem pela superfície do chão e mantém silhuetas distintas. Aplicação na praça e no recorte das copas. Ver também o [corpus de terrenos](../referencias/stardew_valley/biblioteca_mm17/30_ECOSSISTEMA_TERRENOS_PRODUCAO.md). Nenhum ativo comercial copiado. Fontes do jogo em escala nativa, tile 16, sem ampliação dos rigs. Reutilização do acervo PixelLab em cena. Nenhum sprite ou retrato inédito.

## Roteiro de jogo e progressão

1. No primeiro dia consulte Amigos ou o quadro. Em Planejar → Rotas escolha Cozinha da praça. A barraca fica a oeste do poço. Vá de mão vazia entre 8h e 18h. No dia da feira ela mantém a função anterior.
2. Na primeira semana escolha entre vender insumos, cozinhar em casa e servir um prato. Na primavera, Lúcia pede omelete, Bento pede ensopado e Teo pede truta com ervas. Quem começa sem aves precisa construir sua produção. A confirmação consome da mochila primeiro os ingredientes comuns. O prato é do morador. Você recebe 5 XP de culinária e, ao servir os três na mesma estação, cinco porções de ração.
3. Procure o morador pessoalmente. Cada refeição rende uma memória e até 25 pontos adicionais de amizade uma única vez. A aba Amigos indica quem ainda espera conversa. A lembrança acompanha a estação do prato e atravessa a virada do calendário. Há 12 textos e oito receitas do catálogo na rotação. Um preparo por dia e um por pessoa em cada estação. Não há crédito de dinheiro nem consumo remoto da despensa.
4. Em carreiras com nutrição de pintos, converse com Bento na oficina após servir seu prato. Em Cocho, entregue quatro madeiras e uma pedra. Em Animais, instale a divisória diante da porta do galinheiro. O padrão continua adultas primeiro. Troque a prioridade para favorecer o crescimento das crias quando houver pouca ração. A troca vale para porções futuras, inclusive as do silo, e pode reduzir a postura da noite. Partidas legadas mantêm a regra anterior.
5. No ano seguinte o calendário reabre os pratos. A receita de inverno pode exigir guardar produtos de outra estação. O ciclo alonga o uso do estoque sem travar a progressão principal.

![Cardápio](evidencias/mm25/depois/cozinha_cardapio.png)

| Oficina | Galinheiro |
|---|---|
| ![](evidencias/mm25/depois/oficina_divisoria.png) | ![](evidencias/mm25/depois/cocho_pintos.png) |

## Integridade e evidência

O registro usa progresso.stats com datas de preparo, conversa, fabricação e instalação, além da escolha binária de prioridade. Ausência dos campos preserva a experiência anterior. A transação de estoque valida também espaço para a ração antes de retirar qualquer ingrediente. A fala usa o serviço de amizade e o limite normal de pontos. A UI do cocho é uma configuração interna do galinheiro, sem objeto gráfico novo. Em bancada e galinheiro os testes posicionam o personagem e usam comandos de toque em cena.

| Dias | Pratos | Valor dos insumos em moedas | Ração concedida |
|---:|---:|---:|---:|
| 28 | 3 | 187 | 5 |
| 112 | 12 | 957 | 20 |
| 336 | 36 | 2.871 | 60 |

Ensaio controlado de mesa_praca_tests com insumos fornecidos e noites reais de simulação. O valor é a soma de cotações da mochila, não renda de carreira. Cenários de jogo e estratégias permanecem separados no laboratório econômico. Foram testados datas adulteradas, horário, duplicação, espaço insuficiente, reencontro, estoque selecionado, JSON e alimentação por silo e mochila. A auditoria espacial cobre 21 destinos em 444 estados e 6.132 verificações de acesso. O MCP Ilha Viva passou em oito ferramentas e captura. Comparar o APK com estes pontos no S23.

## Arte e continuidade

[Auditoria de origem, saldo histórico e hashes](evidencias/mm25/auditoria.json). A instância iniciou sem configuração publicada identificável, sem vínculo HTTP e sem MCP PixelLab disponível. O preflight de saldo saiu com código 2 antes de abrir conexão. Ledger com 382 liquidadas, 16 falhas antigas, zero reservadas ou submetidas. Histórico de 918,6, reserva 300, gasto MM25 zero. Sem sinal remoto sobre jobs ou saldo. Ledger e manifesto canônicos ficaram intactos. Após vincular o ambiente publicado, executar a consulta gratuita, reconciliar jobs por ID e só então seguir a fila autorizada. Nunca usar o segredo antigo.

Faltam a amostra de tomate adulto após colheita e rebrota, o marco de baobá, arte específica de praia e de transição, novos moradores, retratos, expressões e animações, fauna inédita, casamento, família e prédios compartimentados. Manter o bloqueio artístico de interiores. A oficina atual tem bancada e circulação aberta. Estudar as plantas da MM17 antes de propor novas paredes. O piloto da cozinha aproveita a barraca aberta. Não houve aumento físico do mapa nem novo prédio. Revisão humana de diversão, perspectiva, ritmo anual e aparelho físico permanece independente da CI.

## Perfil e reprodução

Godot 4.6.3, Linux llvmpipe a 1170 × 540 em execução isolada. Primeiro quadro em 1.535 ms, p95 andando 17,24 ms, 368 chamadas de desenho, 69,3 MB estáticos, 19,3 MB de texturas e 2.460 nós antes e depois. Em paralelo com a suíte o p95 chegou a 55,97 ms. O número de objetos subiu de 4.300 para 4.307 no perfil isolado e requer observação em sessões longas. O teste regional para os canais de áudio antes de liberar a cena. O teste de abertura ainda pode emitir aviso de instâncias na saída.

A marca [android-boot] na mensagem do último commit desta branch aciona o fluxo Android dedicado. Ele exporta o próprio APK de depuração, registra o SHA-256 e tenta executá-lo em API 35 com tradução ARM64. O perfil de 120 quadros mede o intervalo da abertura do aplicativo em build de depuração. Conferir quadros.txt, memoria.txt e o frame real. A CI comum também exporta um APK ARM64 independente e executa seu pacote no Linux. Não intercambiar as evidências entre os dois binários.
