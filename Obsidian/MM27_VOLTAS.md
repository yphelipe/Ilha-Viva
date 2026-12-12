# MM27 · Voltas da ilha

12/12/2026 · novo-rpg/mm22c-codex · base b76d814 · primeira integração f4c34b5. A primeira CI detectou que a reconstrução perdia a edição do mapa. O gerador agora aplica as vias e o gatilho do torno. A auditoria reverte somente as trocas declaradas de pavimento antes de comparar o hash histórico. O teste de layout também levou à retirada de três tiles próximos demais da lavoura.

## Como jogar

Abra Planejar → Voltas. Cada estação dá uma lista e uma rota até o balcão. Os passos podem ser feitos em qualquer ordem. As ações contam depois de concluídas e preservam os produtos conforme as regras de cada atividade. A cozinha consome os ingredientes. O presente exige conversar dentro do horário antes da virada. Uma lembrança da cozinha vem primeiro. Com a pilha cheia, abra espaço e fale novamente.

| Estação | Atividades | Presente |
|---|---|---|
| Primavera | Plantar, colher e recolher ovos | Lúcia entrega dois adubos |
| Verão | Colher laranjas, pescar no mar e servir um vizinho | Bento entrega três pedras |
| Outono | Juntar folhas no pasto, na vila e no pomar | Lúcia entrega duas sementes de batata-doce |
| Inverno | Pescar na lagoa ou fonte, na Mata e no mar | Bento entrega quatro madeiras |

No primeiro dia, prepare o canteiro e regue. O nabo leva quatro noites regadas. A carreira pode exigir adquirir as aves antes de recolher ovos. Na primeira quarta de primavera, Teo mantém o encontro da manhã na fonte da vila. Nas demais quartas de sol, Teo passa pela lagoa na primavera ou pelo pomar no verão, almoça na praça e segue para a mercearia ou a enseada. Feira tem prioridade.

O selo fica ao receber o presente. É possível completar estações perdidas no ano seguinte. Com quatro selos, use o torno à esquerda da oficina entre 7h e 18h para fazer uma medida de ração. O terceiro prato da estação passa a render sete rações em vez de cinco. Acréscimo máximo de oito rações por ano completo, sem pagamento em dinheiro. Datas opcionais em progresso.stats preservam saves anteriores. A recompensa não é retroativa para trios já servidos.

## Comparação no Godot 4.6.3

1170 × 540, câmera de jogo, sol às 10h. Variações de atores e animação são possíveis. Nos caminhos foram alteradas células do mapa e a orientação dos tiles internos de terra. A distribuição usa mais fragmentos da mesma samambaia sob as copas. O aviso de gelo ganhou contraste e orientação por habitat. O padrão de água permanece visível. Ainda há repetição de terreno, escala e acabamento desiguais na arquitetura e vegetação. Falta aprovação artística.

| Local | MM26 | MM27 |
|---|---|---|
| Campo | ![](evidencias/mm27/antes/campo_outono.png) | ![](evidencias/mm27/depois/campo_outono.png) |
| Pomar | ![](evidencias/mm27/antes/pomar_outono.png) | ![](evidencias/mm27/depois/pomar_outono.png) |
| Praça | ![](evidencias/mm27/antes/praca_outono.png) | ![](evidencias/mm27/depois/praca_outono.png) |
| Mata | ![](evidencias/mm27/antes/lago_inverno.png) | ![](evidencias/mm27/depois/lago_inverno.png) |

[Planejar](evidencias/mm27/depois/planejar.png) · [Voltas](evidencias/mm27/depois/voltas.png) · [Primavera](evidencias/mm27/depois/praca_degelo.png) · [Verão](evidencias/mm27/depois/praca_verao.png) · [Inverno](evidencias/mm27/depois/praca_inverno.png)

## Estudo aplicado e testes

Releitura em 12/12 dos agregados autorizados Android 1.6.15.3 (245) em [biblioteca MM17](../referencias/stardew_valley/biblioteca_mm17/). Sem extração nova. Os números descrevem o acervo e as escolhas de design são hipóteses autorais.

- metricas_mapas_il_mm20 e metricas_mapas_tbin registram 259 mapas, 1196 camadas e Paths em 134. Separar pavimento, circulação e interação permitiu curvar vias sem mover objetos. Layout validou a faixa de grama, check_mundo_mm24 cobriu 21 destinos e check_acessos_edificios confirmou 6132 acessos em 444 cenários.
- metricas_mobiliario registra 474 de 645 entradas com dimensões visuais e físicas explícitas. Usamos a pegada do torno como gatilho. O teste plantas_mm27 usa o corpo humano 10 × 5, passos de um pixel, ida e volta aos móveis e bloqueio das portas de serviço. [Oficina MM17](plantas/MM17_PLANTAS_AUTORAIS_V1.md) com quatro ambientes e 183 células alcançadas pela equipe, 31 pelo público. [Cozinha MM27](plantas/MM27_COZINHA.json) com preparo, despensa e refeitório, 137 e 69. São pilotos físicos isolados, sem renderer, atendentes ou migração. A oficina ativa mantém a planta aberta. A cozinha usa a barraca.
- Estudos 05, 23, 28, 34 e 39 e metricas_eventos_progresso registram ações de movimento e fala separadas e 656 grupos de condições. Agenda e presença física regem percursos e resgate. mata_baobas exercitou os novos percursos de Teo sem teleporte. agenda_povoado passou 177 verificações. Escala medida em 432 quadros de ação, 35 de repouso e 144 de caminhada. Sem nova animação.
- Os estudos 26 e 30 motivaram o reconhecimento do trabalho em quatro estações. estacoes_mundo testou plantio, rega, coleta, cozinha, peixe, gelo em 111 células, retomada, prêmio pendente, memória, fraude, torno e sete rações no segundo ano. mesa_praca passou 676 verificações. Economia passou 221, longrun 94. Não medimos diversão humana.
- Linux Xvfb llvmpipe, perf_tests a 1170 × 540, boot 1487 ms, p95 parado 19,97 ms e andando 23,14 ms com outras suítes em execução, 369 chamadas de desenho, 2460 nós antes e depois. Captura e shader sazonal passaram. Conferir CI e Android boot do SHA final no GitHub. S23 físico pendente.

## PixelLab

A configuração de origem coincide com a última versão publicada (sufixo 6b1d50438fd4819297b97a2dc75283db). O serviço de ambiente não expõe o nome amigável. PIXELLAB_API_TOKEN está disponível como variável de execução. PIXELLAB_HTTP_TOKEN não está vinculado. O proxy restrito a package_managers recusou CONNECT para api.pixellab.ai com 403 antes da autenticação em /v2/balance e /v2/background-jobs. A solicitação de liberação não se completou. Nenhuma credencial alterada. Saldo e jobs remotos desconhecidos. Zero chamadas pagas, zero consumo, reserva 300, saldo histórico 918,6, 382 liquidações e 16 falhas históricas. Ledger e manifesto receberam só notas de auditoria.

Manter [fila MM23](MM23_ARTE_FILA.md), começar pelo tomate adulto colhido após pré-verificação de custo, saldo e jobs. Sem ativos novos, sem promoção de candidatos. Faltam gelo desenhado, geada e fissuras, variações das estações, rebrota, identidades e ferramentas, ícones, fauna, baobá monumental, fachadas, interiores e moradores inéditos. Trava de interiores mantida. Revisão de Yan necessária.

MM27 · A rua ao sul da oficina ocupava cinco células da campina em b5b91c1. A troca de grama por estrada preservou a passagem humana e impediu o zebu de chegar ao abrigo. Restauradas as cinco células, gado_tests passou 51 verificações, com ida de 78 segundos no relógio da simulação. Ao alterar vias, testar também rebanho e abrigo.
