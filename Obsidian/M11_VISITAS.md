# Visitas aos ofícios e cuidado no poleiro

[PR 42](https://github.com/yphelipe/Ilha-Viva/pull/42) · [Código f8f34581](https://github.com/yphelipe/Ilha-Viva/commit/f8f34581) · [CI inicial](https://github.com/yphelipe/Ilha-Viva/actions/runs/50197031885) · [Android](https://github.com/yphelipe/Ilha-Viva/actions/runs/50197032074) · [Medições](producao/visitas1812/qa/medicoes.csv) · [Provas e câmeras](producao/visitas1812/qa)

Dezembro de 2026. Base e1fa21a5. A árvore de jogo da base é a mesma de fb2e80cb. Cada par traz a versão anterior à esquerda, com HUD na mesma escala, câmera, hora e clima da revisão à direita. As comparações usam Godot 4.6.3 para desktop. Os [hashes de cada captura original](producao/visitas1812/qa/pares.csv) permitem conferir os pares. O vídeo é um ensaio dirigido a 20 quadros de simulação por segundo.

## M11 · Reconhecer a ave que entrou

Com a mão selecionada, toque na galinha pousada para se aproximar. De frente para ela, confirme com outro toque ou A. A linha de contexto mostra o nome e a alimentação. Depois do carinho, mostra o vínculo. O poleiro cheio tem quatro postos no centro e mais dois em cada ponta. As pontas ficam acessíveis pela frente, sem roubar o toque nos sacos ou no ninho. O poleiro vazio mantém a leitura coletiva.

[Vídeo da passagem pelo cocho e pelos oito postos](producao/visitas1812/aves/poleiro.mp4) · [Pipoca no centro](producao/visitas1812/aves/ave_0.png) · [Fubá na ponta](producao/visitas1812/aves/ave_4.png) · [Outra carreira](producao/visitas1812/aves/ave_4_masculino.png)

![Nome e ração no poleiro](producao/visitas1812/aves/ave_4.png)

[Carinho](producao/visitas1812/aves/cuidado_0.png) · [Após recarregar](producao/visitas1812/aves/recarga.png) · [Mesma Pipoca no terreiro](producao/visitas1812/aves/terreiro.png) · [Retirada dos ovos](producao/visitas1812/aves/ninho.png)

A identidade da galinha vem do mesmo registro na sala e no pátio. Uma segunda interação no mesmo dia não concede vínculo de novo, mesmo depois de sair ou carregar. A galinha permanece em repouso. Quando há incubação e nenhum ovo para recolher, leia no ninho quantas noites faltam. Para as crias, consulte no cocho abastecido as noites com ração até a próxima crescer. Sem mudança de preços, receita, nutrição ou formato do save.

[Prova no Godot](producao/visitas1812/qa/aves_portas.txt) com História e Vida Livre. O ensaio usa dinheiro e ração de teste para comprar as ampliações e lotar 4 → 6 → 8 posições. Foram 41 toques, 258 quadros de deslocamento, quatro aves alimentadas e oito carinhos por carreira. Depois de reabrir, os oito vínculos e a distribuição parcial de ração persistiram. Para conferir o mesmo dia sem esperar pela próxima manhã, o roteiro varia hora, clima e posição de inspeção no pátio. Reencontrou cinco IDs em movimento, sem novo carinho. No dia seguinte, dois toques no ninho renderam quatro ovos, uma vez só. Segunda recarga sem produto duplicado.

**Do primeiro ovo à fase adulta no Godot.** Reabrimos cópias da [carreira feminina](producao/visitas1812/qa/cria_feminino.txt) e da [masculina](producao/visitas1812/qa/cria_masculino.txt) da M10. Dia 72, três compras de ração na mercearia, 252 → 180 moedas. Incubação no dia 73, eclosão no 77, duas adultas no 82. As 17 porções consumidas deixaram uma no estoque e nove ovos na mochila. Cada partida somou 314 toques, deslocamento por analógico e quatro recargas nos dias 73, 77, 80 e 82. A [prova](../tools/primeira_cria_m11.gd) usa os saves de qa_legado_moinho19.sh, o cocho, o ninho e o sono, sem editar inventário ou avançar o relógio por código. Os seis originais conservaram os SHA-256. O emulador cobriu compra e entrega, sem essa sequência de dez noites.

A M11 continua parcial. O jogo tem galinhas, pintinhos, zebus e crias. A diversidade adicional requer famílias próprias aprovadas. Ficam em aberto a ampliação da diversidade, a revisão das animações por espécie e a avaliação artística. Nenhum animal provisório ou item de menu foi acrescentado.

### Do pasto ao berçário · 74c5772c

Na versão 8a72ba35, seis entradas na ficha dos zebus e seis confirmações de cuidado geraram **12 erros por carreira**. O Godot ainda entregava o toque quando a ficha retirava o próprio botão da árvore. Isso acontecia também no primeiro toque, mesmo quando o animal aparecia no dia certo. Os controles de animais que reconstroem a página agora bloqueiam o toque repetido e esperam o fim do evento. A troca só acontece se o botão ainda estiver ativo na árvore e visível. Repetimos a mesma jornada com os dois protagonistas e obtivemos zero erros, mantendo iguais os resultados de cada dia. [Controle e trecho do erro](producao/visitas1812/bercario/controle.txt).

Na [carreira feminina sem janela](producao/visitas1812/bercario/f.txt) e na [masculina com imagem](producao/visitas1812/bercario/m.txt), saímos da casa no dia 72 em cópias independentes dos saves M10. Sete compras de ração consumiram 168 das 252 moedas. Ordenha, alimentação e escovação seguiram o alcance no pasto. Com oito de afeto, em Animais → Ver zebus, reservamos a segunda baia no dia 79. A bezerra nasceu no dia 86 e recebeu um leite por dia até o dia 90. As duas adultas saíram ao pasto no dia 91, sem vaga adicional. Restaram 84 moedas, 6 rações e 24 leites. Houve 1.651 toques e cinco recargas por carreira, inclusive a do salvamento automático da manhã final. Os seis saves de origem conservaram os hashes.

[Reserva](producao/visitas1812/bercario/bercario_79.png) · [Gestação](producao/visitas1812/bercario/depois_79.png) · [Antes do leite](producao/visitas1812/bercario/bercario_86.png) · [Uma mamada](producao/visitas1812/bercario/depois_86.png) · [Quinta mamada](producao/visitas1812/bercario/depois_90.png) · [Pasto](producao/visitas1812/bercario/adultas.png). A imagem inclui animais da região. A contagem das duas zebus da propriedade é feita pelos registros individuais e pelas baias.

O [percurso](../tools/primeira_bezerra_m11.gd) usa controles no Godot 4.6.3, sem injetar recursos. A [regressão curta da CI](../tools/toque_bercario_m11.gd) usa estado dirigido, seis pares de toques na mesma atualização, uma reserva, um leite e duas solicitações de salvamento. A prova de Android cobre compra e entrega. O ciclo de crescimento acima foi medido no desktop. As medições de caminhada da seção abaixo são da revisão anterior à correção do menu.

### A venda na caixa da fazenda

Reabrimos cópias das duas linhas de criação separadamente em [História](producao/visitas1812/venda/f.txt) e [Vida Livre](producao/visitas1812/venda/m.txt). Em cada uma, levamos a produção até a caixa (4,11), cancelamos e refizemos a remessa. O [roteiro](../tools/venda_criacao_m11.gd) exige a mesma quantidade na mochila ao cancelar e a mesma cotação depois de salvar, dormir e reabrir. O segundo amanhecer conserva o saldo. Quatro recargas e 49 toques por protagonista no Godot com imagem.

| Remessa | Saldo inicial | Recebido | Saldo nos dois dias seguintes | Provas 1× |
|---|---:|---:|---:|---|
| Dia 82 · 9 ovos | 180 | 108 | 288 | [Caixa](producao/visitas1812/venda/feminino_ovo.png) · [Dia 83](producao/visitas1812/venda/feminino_ovo_pago.png) |
| Dia 91 · 24 leites | 84 | 1.420 | 1.504 | [Caixa](producao/visitas1812/venda/masculino_leite.png) · [Dia 92](producao/visitas1812/venda/masculino_leite_pago.png) |

A [primeira execução de CI com a nova ficha](https://github.com/yphelipe/Ilha-Viva/actions/runs/50287951406) apontou cinco falhas encadeadas no teste da divisória. A prova emitia dois sinais seguidos, sem terminar o gesto de instalação antes de solicitar a troca. Passou a exigir instalação, proteção ao segundo toque imediato e troca de prioridade só no próximo gesto pelo viewport. Todas as verificações de estoque, silo e 336 dias foram mantidas. Resultado local de 712 verificações sem janela e 714 em cada resolução de 585 × 270 e 960 × 540, todas sem erro.

## Pacote de 4c884d5e · código de jogo 74c5772c

[APK ARM64](https://github.com/yphelipe/Ilha-Viva/actions/runs/50287951294/artifacts/17222432782) · [Evidências de abertura](https://github.com/yphelipe/Ilha-Viva/actions/runs/50287951294/artifacts/17222328083) · [Ensaios Android](https://github.com/yphelipe/Ilha-Viva/actions/runs/50287951294). Abertura em modo avião, mapa, canteiros e texturas passaram. Tamanho assinado 41.932.343 bytes, igual ao de f8f34581 e +20.667 sobre fb2e80cb. SHA-256 `d94a5e8a7f4eeec4e470efcf401d5ded6288aeb12864878df988e69e11b3d40b`. Na primeira tentativa o catálogo perdeu o foco antes da compra e o APK base não registrou a primeira caminhada. A segunda usa os mesmos binários. [Resultado atualizado no PR](https://github.com/yphelipe/Ilha-Viva/pull/42). A alteração posterior da divisória atinge somente o teste em scripts/tests, excluído pelo preset Android.

## Dezoito alertas em cena

A [casa do jogador](producao/fachadas1812/dia/casa.png) mede 128 × 104 px e orienta a espessura das linhas, luz, recorte dos vãos e volume. Preservamos os [rascunhos de implantação](TRILHAS_ILHA_1712.md) de 2da1896c. As referências MM40B vieram dos originais do ZIP das 17h12. No poleiro usamos 48 para porte, 51 para o caminho de manejo com lotação e 52 para a saída do terreiro. Nas tabelas, as dimensões são pixels nativos e x indica o eixo local de acesso. Os códigos de referência descrevem a leitura da cena, sem incorporar imagens externas.

A [triagem estática](producao/visitas1812/qa/traco.txt) mantém os 18 avisos e os mesmos limites. Há seis alertas reais de fachada inteira, três parciais de fachada por camadas, três interiores com fundos ainda visíveis que pedem redesenho e seis falsos positivos quanto ao fundo inteiro. Isso deixa doze frentes de arte. Não há pedido em espera para nenhuma delas. P1, P2 e P3 ordenam a revisão pela importância dos acessos e pelo desvio ainda visível. Não constituem autorização de despesa.

![A passagem atrás da Cura](producao/visitas1812/rua/cura_costas.png)

### Fachadas e obras · Referências de execução

| Peça e dimensão | Atrito e correção na versão jogável | Próximo desenho e prova 1× |
|---|---|---|
| P1 · Entreposto 108 × 71 · 12/24 | Em (82,12) o telhado escondia a pessoa. Agora cede na passagem. Claraboia assentada e vaso na janela quando a pesagem está reservada. | Reforçar telha e fundação, descarga lateral, x54. [Despacho](producao/visitas1812/rua/entreposto_aguardando.png) · [costas](producao/visitas1812/rua/entreposto_costas.png) · [noite](producao/visitas1812/rua/entreposto_noite.png) |
| P1 · Cura 92 × 90 · 12/24 | O jogador sumia em (109,14). Transparência na passagem, luz pelo vidro leste e feixes sob a aba só com a arca pronta. | Reforçar beiral e junção da varanda, x46. [Arca](producao/visitas1812/rua/cura_arca.png) · [noite](producao/visitas1812/rua/cura_noite.png) |
| P1 · Viveiro 106 × 84 · 12/24 | Corrigida a oclusão em (30,55). A exposição passa da bandeja ao vaso enraizado. | Separar vidro, madeira, arcos e portal, x53. [Muda](producao/visitas1812/rua/estufim_plantada.png) · [enraizada](producao/visitas1812/rua/estufim_enraizada.png) · [costas](producao/visitas1812/rua/estufim_costas.png) |
| P2 · Ruína 90 × 74 · 76 | Eixo da porta 2 px à direita entre os alvos (46,8) e (47,8). Samambaia no sólido existente. Trave e esteios durante os três dias de obra. | Palha, frestas e viga curva. Conservar o sólido 6 × 5. [Antes da obra](producao/visitas1812/rua/ruina_dia.png) · [obra](producao/visitas1812/rua/obra_dia.png) |
| P2 · Beneficiamento 118 × 89 · 12/24 | Prédio e prévia 5 px à direita, soleira 32 × 7 e luz ao entardecer. Uma saca adicional indica máquina ocupada. Atendimento externo mantido nos dois alvos. | Individualizar telhas, folhas e balcão. Conservar o sólido 8 × 6. [Lote](producao/visitas1812/rua/lote_dia.png) · [à noite](producao/visitas1812/rua/cabana_noite.png) |
| P2 · Estufa particular 90 × 68 · 01/47 | Corrigido o desvio de 8 px nos três lotes e nas prévias. Armação durante a obra. Bandeja só com vaso ocupado. | Rever o caixilho e os planos de vidro. Sólido 6 × 4. [Obra](producao/visitas1812/rua/canteiro_dia.png) · [vasos](producao/visitas1812/rua/vaso_dia.png) |
| P2 · Secagem 120 × 80 montada · 12/62 | Alerta parcial. A cobertura ventilada já é outra camada. Retirei os feixes dourados permanentes. A baia vazia fecha e as fibras acompanham o tendal. | Rever tábuas e postes, x56. [Vazia](producao/visitas1812/rua/secagem_sol.png) · [úmida](producao/visitas1812/rua/secagem_umida.png) · [pronta](producao/visitas1812/rua/secagem_seca.png) |
| P3 · Trançado 120 × 90 montado · 12/62 | Alerta parcial na cobertura de palha e alpendre. Faixa exposta quando a troca com Kanto fica disponível. | Rever batentes, vão x40 e sombra da varanda. [Faixa](producao/visitas1812/rua/trancado_faixa.png) · [noite](producao/visitas1812/rua/trancado_noite.png) |
| P3 · Tinturaria 122 × 79 montada · 12/62 | Alerta parcial. Dos 122 × 87 só 122 × 40 formam a parede. A luz da soleira poupa o tecido. | Rever encontro da empena com a cobertura 117 × 44. Preservar pórtico de 30 × 38 em x37. [Vitrine](producao/visitas1812/rua/tinturaria_vitrine.png) · [noite](producao/visitas1812/rua/tinturaria_noite.png) |

As seis entradas de serviço acendem com pouca luz e apagam às 22h. A transparência das três fachadas que encobriam o jogador passa de alfa 1,00 para 0,32 na passagem. As iluminações e os recortes acompanham o prédio, inclusive quando o avatar está atrás. O lado norte da tinturaria continua sendo água. [Outra carreira na Cura](producao/visitas1812/rua/cura_costas_masculino.png) · [viveiro](producao/visitas1812/rua/estufim_costas_masculino.png) · [Entreposto](producao/visitas1812/rua/entreposto_costas_masculino.png)

### Interiores · Revisão dos nove fundos

| Sala | Leitura do alerta e trabalho restante | Comparação com a câmera de entrada |
|---|---|---|
| P1 · Celeiro 240 × 160 · 51 | Real. Luz da janela central e foco noturno no cocho. Faltam volumes próprios de feno, travessas e suportes de baia. | [12h](producao/visitas1812/dentro/celeiro_dia_1x.png) · [21h](producao/visitas1812/dentro/celeiro_noite_1x.png) |
| P2 · Estufa 224 × 160 · 08 | Real. Luz pelas três folhas e faixa de serviço à noite. Redesenhar os montantes e a ligação entre bancada, piso e canteiros. | [12h](producao/visitas1812/dentro/estufa_dia_1x.png) · [21h](producao/visitas1812/dentro/estufa_noite_1x.png) |
| P2 · Tinturaria 304 × 160 · 26/35 | Real. Tábuas alternadas, luz comum da parede ao tear, sombra sob a cuba e tapete na saída. Redesenhar fundo, vão cego e piso excessivamente alaranjado. | [12h](producao/visitas1812/dentro/tinturaria_dia_1x.png) · [21h](producao/visitas1812/dentro/tinturaria_noite_1x.png) |
| Lúcia 416 × 224 · 29/41 | Fundo inteiro falso. Peitoris, estoque e balcão recebem luz pelas mesmas janelas. | [12h](producao/visitas1812/dentro/mercearia_dia_1x.png) · [21h](producao/visitas1812/dentro/mercearia_noite_1x.png) |
| Bento 416 × 224 · 35 | Fundo inteiro falso. Vidros da oficina e do anexo alinhados. Apoio das ferramentas e da bancada. | [12h](producao/visitas1812/dentro/oficina_dia_1x.png) · [21h](producao/visitas1812/dentro/oficina_noite_1x.png) |
| Teo 288 × 224 · 02/11 | Fundo inteiro falso. Corrigidos o feixe sobre o fogão e o encontro do chapéu com o cofo ativo. | [12h](producao/visitas1812/dentro/teo_dia_1x.png) · [21h](producao/visitas1812/dentro/teo_noite_1x.png) |
| Galpão de redes 304 × 192 · 26/35 | Fundo inteiro falso. Mantidos a bancada e a baia lateral. | [12h](producao/visitas1812/dentro/remendos_dia_1x.png) · [21h](producao/visitas1812/dentro/remendos_noite_1x.png) |
| Trançado 336 × 160 · 11/41 | Fundo inteiro falso. Mantidos o tear, a aula aberta e o nicho de trabalho. | [12h](producao/visitas1812/dentro/trancado_dia_1x.png) · [21h](producao/visitas1812/dentro/trancado_noite_1x.png) |
| Secagem 288 × 160 · 33 | Fundo inteiro falso. Luz diurna alinhada às duas janelas. Corredor preservado. | [12h](producao/visitas1812/dentro/secagem_dia_1x.png) · [21h](producao/visitas1812/dentro/secagem_noite_1x.png) |

![A luz acompanha o tear e o acesso na tinturaria](producao/visitas1812/dentro/tinturaria_noite_1x.png)

Nos seis falsos positivos, a planta em alas tem precedência sobre a imagem antiga e pode aproveitar recortes dela. Não há motivo técnico para encomendar seis salas inteiras com base no aviso. A avaliação visual continua em aberto. O teste de Teo media uma nassa que já havia saído da montagem. A prova agora usa os retângulos alfa do ator e do cofo presentes em cena. Em 98 amostras por avatar a distância mínima mudou de −6 para +9 px com o apoio em y49. O acesso à carta e à alcova foi preservado. O rótulo da mão continua sem tocar a soleira da Lúcia em 16:9 e 19,5:9.

[Recorte ampliado de Teo em tela larga](producao/visitas1812/dentro/cesto_19x9.png) · [segundo protagonista](producao/visitas1812/dentro/cesto_19x9_masculino.png) · [entrada da Lúcia](producao/visitas1812/dentro/entrada_19x9.png)

## Percurso, colisões e persistência

- [Seis saves de e1fa21a5](producao/visitas1812/qa/legado.txt) em cópias isoladas da casa, da rua e da moega. Foram abertas 12 cópias por Continuar e feitas oito recargas no jogo novo. História e Vida Livre, toque e analógico, portas por toque. Em cada uma das quatro rotas, 205 mudanças de célula na rua, ponte nos dois sentidos e duas visitas com leitura da moega. Preservados o dia 72, 252 moedas, inventário, uma galinha e uma zebu. Os hashes dos seis arquivos de origem permaneceram intactos.
- [Soleiras](producao/visitas1812/qa/soleiras.txt) em 18 salas, dois avatares, 148 transições, seis recusas e zero falhas. Os recortes da tinturaria cobrem 20.736 px² sem lacunas ou sobreposição. O mapa regenerado em ensaio confere com o versionado.
- [Acessos e produção](producao/visitas1812/qa/aves_portas.txt) com 12 visitas de ida e volta por toque nos seis serviços, 20 verificações de alvo na propriedade e 24 transições da estufa, incluindo as duas entradas em cada um dos três lotes. A Casa de Beneficiamento recebe o pedido no exterior. Não há porta falsa. Os produtos expostos e obras foram vistos em estados dirigidos da simulação.
- [Regressões](producao/visitas1812/qa/regressoes.txt) com 120 travessias, 24 colisões laterais, 292 casos do Vale, 214 pistas, 2.318 verificações de safra e HUD. [Oito regiões](producao/visitas1812/qa/rotas.txt) nos dois sentidos, ambos os protagonistas por toque e analógico, com os 50 destinos.
- A prova em janela usa 585 × 270 nas ruas e no aviário, 576 × 270 nas nove salas, HUD ativo a 1×. A prova adicional das soleiras usa 960 × 540 e 1170 × 540. Os roteiros fixam o início de cada visita em solo livre e controlam as condições de clima e horário. As posições e as câmeras estão nos registros da [primeira](producao/visitas1812/qa/camera_feminino.csv) e da [segunda carreira](producao/visitas1812/qa/camera_masculino.csv).

## Renderização da caminhada

Comparamos a mesma versão do motor, OpenGL Compatibility, Mesa llvmpipe em Linux, 585 × 270, VSync desligado, três threads de renderização por software e passo de simulação de 50 ms. Os tempos são de trabalho até o fim do desenho de cada quadro, sem apresentar como intervalo de atualização de um celular. O trecho entre os sinais de desenho inclui sincronização do driver. As séries AB/BA/AB e BA/AB/BA alternaram e1fa21a5 e f8f34581 em processos novos com dados isolados. Os pares usaram o mesmo save da lavoura. Na Serra o roteiro inicia em (99,11) e confere a sequência completa de posições, incluindo a curva junto à gruta.

| Mediana / p95 em ms | Quadros por versão | Base | Revisão | Desenhos por quadro na mediana |
|---|---:|---:|---:|---:|
| Lavoura · renderização | 1.260 | 14,527 / 29,144 | 13,816 / 32,953 | 265 → 258 |
| Lavoura · quadro completo | 1.260 | 16,477 / 34,297 | 15,791 / 38,269 | |
| Serra · renderização | 3.798 | 12,911 / 25,359 | 12,525 / 22,125 | 314 → 296 |
| Serra · quadro completo | 3.798 | 14,982 / 28,819 | 14,637 / 25,291 | |

A mediana do quadro melhorou em cinco dos seis pares da lavoura e em quatro dos seis da Serra. Os picos da lavoura variaram muito. Na primeira metade, o p95 de desenho piorou de 35,185 para 38,371 ms. Na ordem inversa caiu de 20,613 para 18,711 ms. O título também teve oscilação, mesmo com seis chamadas e imagem final idêntica. A amostra inteira mantém os picos. Não há demonstração de redução uniforme de p95.

A divisão do terreno em blocos de 128 px aumentou chamadas no amanhecer e ficou fora. As duas elipses de cada sombra de contato agora compartilham uma malha por par de raios, preservando a ordem de profundidade. Na prova de 78 formatos, foram 156 → 78 chamadas e zero diferença de cor. A composição final opaca dispensa leitura de luz e mistura de alfa. O passe dos vidros percorre só os vãos. A [prova de 12 máscaras](producao/visitas1812/qa/iluminacao.txt) compara pixel a pixel a versão integral e a recortada com a mesma intensidade. A área potencial caiu de 105.912 para 12.593 pixels, contando alternativas de ampliação que não ficam ativas ao mesmo tempo. Foram 93 verificações sem falha.

[Quarenta câmeras iguais](producao/visitas1812/qa/mundo.csv) nas oito regiões. [33 capturas sem mudança de pixel](producao/visitas1812/qa/mundo.txt), entre elas a [Serra](producao/visitas1812/rua/serra.png), a varanda, a praça e o Vale. As outras mostram a posição corrigida da claraboia do Entreposto ou da ruína nas bordas do enquadramento. [Lavoura no fim do percurso](producao/visitas1812/rua/lavoura.png) com a mesma imagem nas 12 execuções.

Uma [série de controle](producao/visitas1812/qa/controle.txt) repetiu 1.260 quadros por versão na lavoura após as demais cargas. Desenho 12,602 / 19,544 → 12,756 / 18,154 ms e quadro completo 14,435 / 22,098 → 14,528 / 20,817 ms. As chamadas caíram nas duas séries. A melhora de tempo na lavoura depende da rodada. A Serra mostrou redução mais consistente. Não cortamos elementos da cena para obter estes números.

## Pacote e validação de f8f34581 · anterior à correção do menu

[APK ARM64 offline de f8f34581](https://github.com/yphelipe/Ilha-Viva/actions/runs/50197032074/artifacts/17182814669) · [Abertura](https://github.com/yphelipe/Ilha-Viva/actions/runs/50197032074/artifacts/17182957734) · [Compra e entrega](https://github.com/yphelipe/Ilha-Viva/actions/runs/50197032074/artifacts/17183772829) · [Perfil em pares](https://github.com/yphelipe/Ilha-Viva/actions/runs/50197032074/artifacts/17184175800) · [Resultados do emulador](producao/visitas1812/qa/android.txt)

Android 35 emulado, paisagem, sem permissão de internet. APK assinado **41.911.676 → 41.932.343 bytes**, +20.667 bytes (+0,020667 MB, +0,0493%). SHA-256 do arquivo testado `cc565707e62c0802f5ba744bca6480839bfc501c367ff01e49bd21213cb0de4d`. [Auditoria complementar das exportações locais](producao/visitas1812/qa/apk_local.json) com 1.370 CTEX, 44 efeitos e 12 faixas Ogg idênticos. O acréscimo veio principalmente dos scripts. A versão de teste continua abaixo da meta de expansão.

Nas duas carreiras, o ensaio Android cancelou as duas compras, conferiu toque duplo, falta de saldo e 1.652 → 1.352 → 252 moedas. Reabriu na véspera e após a chegada de uma galinha e uma zebu. Os oito poleiros e a Serra foram exercitados no Godot de desktop. Sem medição no S23 físico.

Na comparação do APK anterior fb2e80cb com o atual, a caminhada aquecida na lavoura em 18 trechos por versão deu 179,81 / 291,98 → 178,34 / 292,67 ms, mediana e p95. O desenho isolado passou de 171,752 / 522,276 para 169,949 / 523,252 ms. As métricas usam grupos diferentes de quadros e não se somam. A mediana da abertura foi de 14,521 para 14,700 s. O custo de renderização por software continua alto e o p95 não melhorou no emulador.

A [CI da primeira publicação](https://github.com/yphelipe/Ilha-Viva/actions/runs/50197031885) parou no conjunto de acessos e poleiros. O download do log detalhado retornou 403. A reprodução local com tempo acelerado mostrou duas referências ao áudio de primavera após o encerramento em três de seis ensaios. A simulação continua com passo de 50 ms. Deixar o relógio do motor em tempo real no ensaio sem janela permitiu ao áudio encerrar nas seis repetições. [Prova local das etapas separadas](producao/visitas1812/qa/ci_local.txt). A verificação agora exige exatamente 258 quadros de deslocamento e 41 toques por carreira, além de rejeitar vazamentos. O jogo empacotado permanece idêntico. A [nova execução](https://github.com/yphelipe/Ilha-Viva/actions/runs/50285666957) isolou a falha nas seis fachadas. Sem confirmação da causa remota, acrescentamos diagnóstico por carreira e espera mínima real de 350 ms para o driver após a última foto, mantendo a câmera a passo fixo. Localmente passaram as 25 capturas e seis retornos de cada protagonista. Conferir o resultado da CI final no [PR 42](https://github.com/yphelipe/Ilha-Viva/pull/42).

## Acervo e limite

**Zero novos pedidos, zero créditos gastos.** Último saldo conciliado 1,6, preservado sem consulta externa nesta rodada. 954 recibos históricos e nenhuma reserva pendente. A trava de 422da926 veda débitos até nova autorização expressa. Não reativa por data nem após eventual recarga. [Procedência das composições](producao/visitas1812/qa/origem.txt). Algumas bases históricas já ativas ainda trazem a marca de candidata no manifesto. Não foram promovidas. O conteúdo de godot/art é idêntico ao da base. O aceite visual de Yan continua separado.
