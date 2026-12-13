# MM49 | A feira depende do pomar

Marco parcial sobre a MM48 de 40.660.407 bytes. Os 28 destinos continuam acessíveis. A obra, a triagem, as vendas e o café usam a geografia existente. As bancas não substituem a cozinha da praça.

[Comparações 1× e 2×](MM49_FAZENDA_POMAR_VILA.md#o-circuito-no-jogo) · [vídeo da obra e venda](evidencias/mm49/rota/feira.mp4) · [vídeo do café](evidencias/mm49/cafe/cafe.mp4) · [pilotos externos e decisões](MM49_PILOTOS.md#continuação-após-as-24-avaliações) · [recibos](../ledger/fazenda_mm49_resultados.json).

## Como jogar

1. Com a mão livre, abra a porteira do terreiro. Sirva em um dos dois pontos centrais do cocho e pegue os ovos à esquerda. A portinhola à direita continua dando passagem. O cesto acompanha o ninho e a porção parcial de ração acompanha o bando. Encomende a ampliação na oficina de Bento. Veja o andaime antes de dormir e o abrigo na manhã seguinte. São duas melhorias, de quatro para seis e depois oito vagas.
2. Ao lado do galinheiro há um canteiro de capim-limão em (23,6). Use a foice para obter ração uma vez. A planta volta no sexto dia. A composteira em (14–15,7) exibe um feixe do início do preparo até a retirada de adubo.
3. No verão ou no outono, colha duas laranjas. De frente para o norte na posição (25,5), use a mão para separar a fruta. Em (26,5), leve a cesta. Não é preciso colher de novo ao reabrir o jogo. A bancada ocupa duas células em terreno já livre. O teste de migração recupera a posição de oito saves cujos pés ficariam sobre ela.
4. Na praça, exponha a cesta na ponta esquerda da banca em (53,19). Escolha vender por unidade ali ou entregar as duas de uma vez a Lúcia pela direita em (55,19). O pano no oeste anuncia o estoque. A cozinha permanece acessível no centro. A mercearia mantém uma vitrine própria de safra.
5. Depois de esgotar a banca, volte na manhã seguinte entre 6h e 11h59, antes de expor outra cesta. Com a mão livre, vire para o norte em (55,19). Se entregou o par a Lúcia, gaste energia antes de comer. Se vendeu no varejo, leia o bilhete de Bento e confirme os dois ovos com um segundo gesto.

| Percurso com dois avatares | Resultado nas partidas medidas |
|---|---|
| Venda nas duas modalidades, compra na oficina por 600, sono e recarga na chuva | 64 moedas e duas rações na entrega ou 72 no varejo. Saldos finais de 84 e 92, seis vagas. |
| [Café](MM49J_CAFE_DA_FEIRA.md) sem a compra da obra | Energia 80 → 98 com Lúcia. No varejo, dois ovos e saldo 692 → nenhum ovo e 724 moedas. Repetir o gesto após recarregar não paga de novo. |
| Janela de serviço e persistência | 14 cenários, 208 recusas e 35 recargas. Mais 112 dias por modo em história, vida livre e legado com 24 recargas. O teste anual usa estoque fornecido. |
| [Laranjeira, triagem e cesta](MM49_FAZENDA_POMAR_VILA.md#um-lote-do-pé-à-última-venda) | Oito estados com posições controladas e transações da simulação a 1× e 2×. A rota de rua usa deslocamento e toques no HUD. |

A venda depende da cotação. Os saldos incluem os outros eventos de cada roteiro. As gravações foram feitas no Godot 4.6.3 desktop, com toques simulados e trechos selecionados. A primeira mostra a rota da obra antes do café. A segunda mostra as duas manhãs em b9ccc4c, já com a sombra corrigida. Nenhuma delas é uma gravação do emulador.

## Revisão visual e custo

O [catálogo MM40B e a régua](MM49_REGUA_E_ANGULOS.md) informaram o ângulo frontal, a diferença de tamanho entre portas, a passagem sob copas e o recuo da venda. O arquivo de imagens comerciais não estava disponível nesta instância. Nenhum desses pixels foi usado para gerar arte. As imagens de comparação usam a câmera e a escala do próprio Ilha Viva.

| Área | Novos originais em cena de teste | Recusados | Pendentes | Ativos com aceite de Jarbas |
|---|---:|---:|---:|---|
| Terreiro | 9 | 6 | 2 | Respiga da composteira |
| Pomar | 9 | 4 | 4 | Capim-limão |
| Praça | 10 | 7 | 2 | Estandarte enquanto há laranjas |
| Total | 28 | 17 | 8 | 3 |

Os três usos aprovados são os únicos novos originais exportados. Há ainda 15 fontes distintas do acervo em montagem, sem contá-las como produção nova. O sinal de incubação, a régua de frutos e a folha com pão e bilhete são exemplos de ensaios externos. O dossel e a mesa que saíram de canto ficaram fora. Não houve aprovação geral de fachada ou série. A evidência externa não entra no APK.

Fila única PixFlux, 30 solicitações com conciliação individual, 28 débitos de 1,0 e dois HTTP 422 de custo zero. Saldo confirmado de 811,6 para 783,6 créditos, sem pendências locais. H2 consumiu 21 e H3 consumiu 7. A conta operacional inclui as duas tentativas sem imagem. Não houve compra, mudança de permissão ou transferência de categoria. A reserva obrigatória de 300 foi mantida.

## Desempenho e diagnóstico

[Provas e método](evidencias/mm49/desempenho/LEIA.md) · [medições completas](evidencias/mm49/desempenho/resumo.txt). Comparação ABBA em quatro execuções de cada revisão, 2.880 atualizações por região e revisão. Medida do tempo de atualização sem rasterização. Os contadores de desenho vêm de uma segunda execução OpenGL.

| Área | Mediana MM48 → MM49 em ms | P95 em ms | Chamadas de desenho |
|---|---:|---:|---:|
| Terreiro | 1,004 → 1,008 | 1,684 → 1,618 | 313 → 328 |
| Pomar | 1,052 → 1,002 | 2,187 → 1,724 | 333 → 348 |
| Feira | 1,098 → 0,975 | 2,965 → 1,634 | 337 → 344 |

Acréscimo de 78 nós, 11 recursos e cerca de 0,63 MB de memória estática no desktop. A variação entre rodadas impede inferir ganho de desempenho. Não medimos FPS de aparelho físico.

A [CI de f75a3c0](https://github.com/yphelipe/Ilha-Viva/actions/runs/49134806180) detectou que a sombra ignorava os oito pixels de elevação do caixote. A correção em b9ccc4c distingue o apoio do caixote e o contato do móvel com o chão. As 3.238 verificações de apoio voltaram a passar.

Na [CI de b9ccc4c](https://github.com/yphelipe/Ilha-Viva/actions/runs/49135788939), falhou a etapa de caminhada. O GitHub reportou código 1 e o servidor de logs devolveu HTTP 403 no download. Não foi possível confirmar a causa remota. Em 24 repetições locais com diagnóstico detalhado do corte do capim, todas as ações passaram, mas uma sessão X11 emitiu BadAccess e BadShmSeg. A revisão 6fdec17 manteve o OpenGL e os erros fatais, desligou MIT-SHM apenas na tela virtual dessa suíte, aguardou a liberação das vozes antes de encerrar a prova e tornou os erros identificáveis por cena. As 24 novas repetições terminaram sem erros gráficos. A mesma revisão adicionou a verificação da cesta. A árvore Git de godot é idêntica entre b9ccc4c e 6fdec17, objeto 19930b109be380c8bd943df0971f900f99697b65.

Base de trabalho 9cc7cee, integração única de ec07902 em 5ab75c7. Serões, secador, queijaria e o ramo de produção de Jarbas continuam fora desta entrega.

## Provas locais

* [45 execuções de cena e simulação](evidencias/mm49/qa/rotas.json), Godot 4.6.3, OpenGL no Linux, pasta de save independente por caso. Incluem os três lotes, legado, caminhada nos dois sentidos, caixa cheia, safras, rebrota, efeitos da chuva, corte, toque repetido, persistência, feira, pesca e costa. São 1.312 verificações só para as seis canções preservadas.
* [49/49 na regressão de vila e cozinha](evidencias/mm49/qa/qa_mm45j.log), em três processos, usando o mesmo jogo de b9ccc4c. Há testes em comum entre as duas suítes. O resultado não é uma soma de casos únicos.
* 7 testes do medidor, 5 de projeção, 8 da auditoria de conteúdo. Conferência de 28 destinos, 6 interiores, 41 cartas, 40 pedidos, 15 técnicas, 8 profissões e 11 agendas.
* Para reproduzir, importe o projeto de godot com a versão 4.6.3 e defina GODOT com o caminho do executável. Na raiz do repositório use os comandos abaixo em uma sessão Linux com X11 ou a tela virtual da CI.

```bash
"$GODOT" --headless --path godot --import
python3 -B tools/test_auditar_conteudo_mm38.py
python3 -B tools/progressao_mm45j.py
python3 -B tools/test_apk_mm49.py
python3 -B tools/test_frente_mm49.py
python3 -B tools/auditar_fazenda_mm49.py
python3 -B tools/qa_mm45j.py --jobs 3
xvfb-run -a -s "-screen 0 1280x1024x24 -nolisten tcp -extension MIT-SHM" bash tools/qa_mm45.sh
```

## Validação da revisão 6fdec17

[Resultados do GitHub Actions](evidencias/mm49/qa/ci.json). A CI 49136610813 concluiu com sucesso os quatro trabalhos em 13/12/2026. Passaram os testes gerais, a fazenda com costa e feira, a caminhada filmada e o ensaio do pacote exportado. A execução 49136610825 confirmou separadamente o boot e os toques no emulador Android. A publicação de documentação preserva a mesma árvore de jogo.

## APK de teste parcial

[APK ARM64 assinado validado no emulador](https://github.com/yphelipe/Ilha-Viva/actions/runs/49136610825/artifacts/16686405451) · [provas e logs Android](https://github.com/yphelipe/Ilha-Viva/actions/runs/49136610825/artifacts/16685564900) · [abertura](https://github.com/yphelipe/Ilha-Viva/actions/runs/49136610825) · [CI](https://github.com/yphelipe/Ilha-Viva/actions/runs/49136610813) · [provas de costa, feira e cesta](https://github.com/yphelipe/Ilha-Viva/actions/runs/49136610813/artifacts/16686031425).

Versão de teste 0.1.49, commit `6fdec17f16b7ca656bb1b6a8728165cc33ca90b8`. SHA-256 de Fazenda.apk depois de extraí-lo do arquivo de artefatos do GitHub

```text
0bfa758a3fe86b183ca51cdce322b4c2050fdb43ac24bdfed079d1b65bc67353
```

Na [execução Android](evidencias/mm49/qa/android-6fdec17.json), o APK ARM64 foi assinado e verificado com apksigner. Emulador x86_64 API 35 com suporte a arm64-v8a, modo avião confirmado, sem permissão INTERNET e com verificação da imagem em paisagem. O gesto de 1.450 ms terminou em y=179,619. O teste confirmou enxada, plantio, rega, o nabo regado no slot, a retomada e os dois prólogos. Não houve ensaio em aparelho físico. Os percursos completos da MM49 são provas do Godot no desktop. O APK da etapa geral da CI passa por outra verificação de recursos e não é o arquivo acima.

| ARM64 de boot assinado | Bytes físicos | Diferença para bafea32 | Variação MB decimal | Destinos |
|---|---:|---:|---:|---:|
| MM48 bafea32 | 40.660.407 | +0 | +0,000000 | 28 |
| [f75a3c0](evidencias/mm49/qa/android-f75a3c0.json) | 40.694.548 | +34.141 | +0,034141 | 28 |
| [b9ccc4c](evidencias/mm49/qa/android-b9ccc4c.json) | 40.694.548 | +34.141 | +0,034141 | 28 |
| [6fdec17](evidencias/mm49/qa/android-6fdec17.json) | 40.694.548 | +34.141 | +0,034141 | 28 |

Cada medida é do arquivo assinado. Os totais iguais em bytes têm hashes diferentes. O denominador é sempre a MM48. Faltam **19.965.859 bytes físicos** para 60.660.407 e 359.305.452 para a referência progressiva de 400.000.000.

| Grupo no APK | MM48 em bytes | MM49 em bytes | Diferença |
|---|---:|---:|---:|
| Arte | 534.589 | 535.817 | +1.228 |
| Áudio | 10.285.193 | 10.285.193 | +0 |
| Dados | 46.011 | 46.138 | +127 |
| Scripts | 848.494 | 873.558 | +25.064 |
| Demais grupos e estrutura do pacote | 28.946.120 | 28.953.842 | +7.722 |

O [medidor](../tools/medir_apk_mm45.py) usou a base de SHA-256 `331b943f2b63d18c4ca02c8b8eac5d97004d1b417a4db31c1bfa793dd5fe15dc`. Comparou o conteúdo musical e a auditoria de originais conferiu a inclusão e exclusão de artes por nome. Nenhuma mudança de compressão. O áudio tem o mesmo hash antes e depois.

**O limite provisório do ganho elegível é +26.419 bytes.** A medida cobre o acréscimo em arte, scripts e dados depois da filtragem por categoria, referência de importação e hash. O ganho útil exato segue sem certificação. Para medi-lo ainda é preciso separar dados auxiliares, como a régua, e caminhos de código não exercitados. Não creditamos a diferença de embalagem, os metadados, o áudio, a engine, duplicatas, ensaios ou material inacessível. Mesmo pelo limite favorável faltam **ao menos 19.973.581 bytes de conteúdo útil**. A expansão de 20.000.000 úteis permanece aberta.
