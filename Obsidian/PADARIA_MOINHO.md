# Do milho à broa · seis plantas por ofício

Base [88f246aa](https://github.com/yphelipe/Ilha-Viva/tree/88f246aa) do Caminho dos Pescadores. Primeiro ponto recuperável [fabd046a](https://github.com/yphelipe/Ilha-Viva/commit/fabd046a), percurso [58afd5a3](https://github.com/yphelipe/Ilha-Viva/commit/58afd5a3) e rótulos [aced08d4](https://github.com/yphelipe/Ilha-Viva/commit/aced08d4). Trabalho isolado, sem merge.

### Como jogar

1. Colha três milhos. Consulte **Moinho do Ribeirão** no mapa. O caminho passa pela mata até a roda no rio. Entre pela carga em (75,7).
2. Passe pelo vão e, com a mão, use A diante da moega central. Em 30 minutos de jogo recolha os dois fubás na saída da direita. Há volta por trás da moega.
3. Siga para **Padaria da Praça**. Contorne a fachada pelo leste e entre em (58,27). O balcão informa a receita. Passe pelo vão até a cozinha e use A no forno. Depois de uma hora, retire a broa.
4. Vá a (52,18), à esquerda da banca da feira. Olhe à direita e venda com a mão. No ensaio clássico a venda rendeu 360 moedas. A cotação vem da economia da partida.

### Planta sem mobiliário

Máscaras nativas do piso a 16 px por célula, com base na grade física. Clique para ver os pixels originais. As imagens de paredes, no link ao lado, omitem os móveis adicionados pela cena. Parte do acabamento da parede já vem impressa na textura de origem.

| Ambiente | Piso | Organização |
|---|---|---|
| [Padaria com paredes](padaria_moinho/pisos/padaria_paredes.png) | ![Padaria](padaria_moinho/pisos/padaria_piso.png) | Entrada na ponta direita do salão, balcão em L, cozinha em recuo e despensa no extremo da ala. |
| [Moinho com paredes](padaria_moinho/pisos/moinho_paredes.png) | ![Moinho](padaria_moinho/pisos/moinho_piso.png) | Descarga baixa junto ao rio, sala de máquinas com circulação ao redor da moega e manga de ensaque. |
| [Teo com paredes](padaria_moinho/pisos/teo_paredes.png) | ![Teo](padaria_moinho/pisos/teo_piso.png) | A sala de cartas dá passagem à alcova por uma única abertura. |
| [Remendo com paredes](padaria_moinho/pisos/remendos_paredes.png) | ![Remendo](padaria_moinho/pisos/remendos_piso.png) | A baia das redes se estende para o lado e para baixo da oficina. |
| [Bako com paredes](padaria_moinho/pisos/trancado_paredes.png) | ![Bako](padaria_moinho/pisos/trancado_piso.png) | Piso livre para a aula, passagem de duas células até o nicho de acabamento. |
| [Secagem com paredes](padaria_moinho/pisos/secagem_paredes.png) | ![Secagem](padaria_moinho/pisos/secagem_piso.png) | Corredor transversal, dois setores recuados e acesso independente aos varais. |

### Capturas do Godot no desktop

A base repetia o perímetro externo retangular na casa de Teo, na aula e na secagem. Agora os vazios entre alas são paredes ou exterior inacessível. O ZIP de 83 imagens não estava disponível no ambiente. Foram usados os apontamentos enviados por Yan para 10, 12, 13 e 21, sem incorporar imagens de outro jogo.

Os terrenos anteriores foram fotografados em checkout separado de 88f246aa, nos pés (58,28) e (75,8). As quatro salas anteriores usam os registros da mesma base. A câmera do jogo acompanha as novas dimensões interiores. As duas primeiras colunas usam 576 × 270 e os links abrem o segundo enquadramento nativo de 1152 × 540.

| Local | Antes 1× | Depois 1× | Comparação 2× |
|---|---|---|---|
| Padaria | ![Antes](padaria_moinho/antes/padaria_1x.png) | ![Depois](padaria_moinho/padaria_1x.png) | [Antes](padaria_moinho/antes/padaria_2x.png) · [Depois](padaria_moinho/padaria_2x.png) |
| Moinho | ![Antes](padaria_moinho/antes/moinho_1x.png) | ![Depois](padaria_moinho/moinho_1x.png) | [Antes](padaria_moinho/antes/moinho_2x.png) · [Depois](padaria_moinho/moinho_2x.png) |
| Teo | ![Antes](evidencias/pescadores/depois/sala_1x.png) | ![Depois](padaria_moinho/teo/sala_1x.png) | [Antes](evidencias/pescadores/depois/sala_2x.png) · [Depois](padaria_moinho/teo/sala_2x.png) |
| Galpão | ![Antes](evidencias/pescadores/depois/galpao_1x.png) | ![Depois](padaria_moinho/teo/galpao_1x.png) | [Antes](evidencias/pescadores/depois/galpao_2x.png) · [Depois](padaria_moinho/teo/galpao_2x.png) |
| Bako | ![Antes](enseada_fibras/bako_1x.png) | ![Depois](padaria_moinho/bako/bako_1x.png) | [Antes](enseada_fibras/bako_2x.png) · [Depois](padaria_moinho/bako/bako_2x.png) |
| Secagem | ![Antes](enseada_fibras/vazio_1x.png) | ![Depois](padaria_moinho/bako/vazio_1x.png) | [Antes](enseada_fibras/vazio_2x.png) · [Depois](padaria_moinho/bako/vazio_2x.png) |

### Ações na partida

| Momento | 1× | 2× |
|---|---|---|
| Colheita | ![Colheita](padaria_moinho/colheita_1x.png) | [Abrir](padaria_moinho/colheita_2x.png) |
| Descarga | ![Descarga](padaria_moinho/moega_1x.png) | [Abrir](padaria_moinho/moega_2x.png) |
| Moagem | ![Moagem](padaria_moinho/moendo_1x.png) | [Abrir](padaria_moinho/moendo_2x.png) |
| Ensaque | ![Ensaque](padaria_moinho/sacos_1x.png) | [Abrir](padaria_moinho/sacos_2x.png) |
| Salão e forno frio | ![Salão e forno frio](padaria_moinho/sala_1x.png) | [Abrir](padaria_moinho/sala_2x.png) |
| Assando | ![Assando](padaria_moinho/aceso_1x.png) | [Abrir](padaria_moinho/aceso_2x.png) |
| Pronta | ![Pronta](padaria_moinho/pronto_1x.png) | [Abrir](padaria_moinho/pronto_2x.png) |
| Banca | ![Banca](padaria_moinho/banca_1x.png) | [Abrir](padaria_moinho/banca_2x.png) |
| Venda | ![Venda](padaria_moinho/venda_1x.png) | [Abrir](padaria_moinho/venda_2x.png) |
| História · moega | ![História · moega](padaria_moinho/masculino/moega_1x.png) | [Abrir](padaria_moinho/masculino/moega_2x.png) |
| História · padaria | ![História · padaria](padaria_moinho/masculino/sala_1x.png) | [Abrir](padaria_moinho/masculino/sala_2x.png) |
| História · venda | ![História · venda](padaria_moinho/masculino/venda_1x.png) | [Abrir](padaria_moinho/masculino/venda_2x.png) |

[Mapa do moinho](padaria_moinho/feminino_mapa_moinho.png) · [Mapa da padaria](padaria_moinho/feminino_mapa_padaria.png) · [Varal úmido](padaria_moinho/bako/umido_2x.png) · [Varal seco](padaria_moinho/bako/pronto_2x.png)

### Escopo das provas

- [Registro dos percursos](padaria_moinho/percurso.txt). Godot 4.6.3, Vida Livre com a protagonista e História com o protagonista. Em cada passagem, 685 passos registrados, colheita por A de três pés preparados maduros, portas, tentativas contra as estações sólidas, retirada, venda de 250 para 610 moedas e volta à casa. O percurso começa com os pés maduros para isolar o ciclo de processamento.
- `tools/rota_broa.gd` testa dois toques, rejeição do contexto antigo, recarga dos lotes, capacidade máxima das pilhas de fubá e broa e rotação da roda. `tools/rota_pescadores.gd` e `tools/rota_fibras.gd` completaram os pedidos com ambos os avatares, incluindo a ponte e o retorno a Kanto.
- `tools/alas_broa.gd` registrou 1.696 movimentos com ida e volta nas seis salas. A variável PLANTA_88 apontou para o JSON original exportado com `git show 88f246aa:godot/data/farm_layout.json`. Houve 168 posições internas e quatro externas verificadas em migração, zero falha. As posições livres internas passaram também por segunda leitura, com ouro e inventário preservados.
- Testes locais de UI, mapa, identidade e rótulos passaram. O mapa ganhou dois destinos (38 → 40). A adição ocupou o espaço do Juncal. A busca por outra área livre conservou o toque e passou em 19.460 verificações.

### Procedência e limites

Zero chamadas e zero créditos. Não houve compra, geração, arquivo de áudio ou novo PNG de runtime. A composição em [fornada_view.gd](../godot/scripts/world/fornada_view.gd) recorta materiais PixelLab da própria ilha em tamanho nativo. A roda usa aro, pás e vigas montados no Godot. A placa e a broa usam o recorte dourado do ícone `icone32_bolinho_bagre`. Faltam um pictograma exclusivo de pão e uma roda feita como peça única caso a direção rejeite essa leitura. As capturas e máscaras ficam fora do pacote. O conjunto está em revisão visual.
