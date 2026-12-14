# Caminho da restinga

Experimento isolado após [Tramas](TRAMAS.md), checkpoint 1a5dd08. Sem promoção no #15. Mesmo mapa e economia. Nenhum crédito ou novo arquivo de arte no jogo.

## Escolha da região

Sonda estática com a mão no início do dia 1, sem gravar partida. Uma rota mínima por par ordenado dos 32 destinos conectados, 992 percursos pelo desempate do guia. Contar casas sucessivas da mesma região sem destino nem contexto utilizável em qualquer direção. A última coluna admite também ação ou destino a um passo cardinal. As casas com ação são posições de atendimento, nunca número de conteúdos. A sonda inclui conversas disponíveis naquele instante e não simula a agenda inteira, ferramentas, itens futuros ou todos os desvios. Ausência de ação no eixo não significa ausência de atividades no entorno.

| Região | Casas na malha | Destinos | Casas com ação antes → depois | Maior intervalo direto | Com desvio |
|---|---:|---:|---:|---:|---:|
| fazenda | 695 | 1 | 143 → 143 | 23 → 23 | 13 → 13 |
| pasto | 592 | 1 | 92 → 92 | 16 → 16 | 15 → 15 |
| vale_sul | 444 | 4 | 28 → 28 | 25 → 25 | 24 → 24 |
| vila | 557 | 6 | 96 → 96 | 21 → 21 | 21 → 21 |
| costa | 1338 | 12 | 92 → 104 | 100 → 71 | 50 → 41 |
| rancho | 200 | 1 | 18 → 18 | 19 → 19 | 19 → 19 |
| nascente | 190 | 1 | 5 → 5 | 14 → 14 | 13 → 13 |
| mata_baobas | 525 | 1 | 98 → 98 | 26 → 26 | 25 → 25 |
| riacho | 231 | 1 | 6 → 6 | 13 → 13 | 10 → 10 |
| acampamento | 227 | 4 | 34 → 34 | 12 → 12 | 8 → 8 |

Antes, a costa liderava tanto na rota casa–mirante (100) quanto na casa–banca (50 com desvio). Depois, os maiores intervalos ficam na direção do mirante. Permanecem trechos vazios a leste. Reproduzir com Godot 4.6.3 e tools/lacunas.gd nos dois commits, primeiro sem DESVIO e depois com DESVIO=1. Para o checkpoint anterior, usar o mesmo script externo. A sonda não comprova carreira.

## Conteúdo percorrido

Quadro → Tramas → Outro caminho, ou comece direto pela samambaia da ponte oeste. Guia opcional, mão e A. Três interações iniciais, uma poda recorrente. Os outros lados, dicas, espera e repetições não contam como conteúdo adicional.

* Dia 1 às 9h50, [separar muda](evidencias/tramas/restinga/feminino_broto1.png). Às 10h, [recolher cascas](evidencias/tramas/restinga/feminino_casca1.png) por toque no cafeeiro. Às 10h30, plantar sob a ráfia. [Moita sobre os pés](evidencias/tramas/restinga/antes_moita.png) e [mesmo plantio após reservar a projeção](evidencias/tramas/restinga/feminino_plantar1.png).
* Continuar em nova instância no canteiro. Voltar para dormir em casa. [Poda no dia 2](evidencias/tramas/restinga/feminino_podar2.png), [espera no dia 3](evidencias/tramas/restinga/feminino_esperar3.png) e [nova poda no dia 5](evidencias/tramas/restinga/feminino_podar5.png). De volta à casa às 11h, dois resíduos persistidos e 270 moedas incluindo Conhecer a casa. Não gera adubo pronto, não substitui a cama do galinheiro, não paga ouro.
* Automação em tools/rota_restinga.gd com planejador, botões sintéticos e carregamento normal. Sem injeção de itens, datas ou saldo. Casos artificiais de capacidade cheia, save inválido e limite de pilha ficam em tools/limites_tramas.gd. Executar tools/qa_quadra_g2b.sh com Xvfb após importação. Android mede o pacote, boot e guia pelo quadro separadamente. Não certifica a rota integral no telefone.

## Limites visuais e físicos

Reuso nativo de vaso, cofo e samambaia. Para distinguir os estágios sem ler o HUD faltam uma muda de samambaia em torrão, cofo raso com cascas de café, cobertura morta e frondes cortadas em 3/4. Sem nova família ou aceite artístico. Conferir na PR o APK ARM64 assinado, diferenças líquidas contra MM48, exclusões e recorte conservador dos três módulos. Este recorte já integra a estimativa acumulada. Não somar tamanhos de branches, capturas ou testes. A meta segue parcial.
