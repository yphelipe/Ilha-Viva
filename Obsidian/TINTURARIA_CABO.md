# Tinturaria do Cabo

Branch isolada da PR #29 em a13931d. Ensaio visual no Godot 4.6.3 sem alterar a experiência da branch de origem.

## Piloto de Kanto

O coque com lenço ouro e o avental índigo distinguem a tintureira. Corpo de 14 × 29 px úteis, ao lado do protagonista. A fachada com empena acertou a soleira, mas perdeu a trama da vitrine. Avaliar marcenaria e tecido antes de fechar a composição.

![Kanto 1×](tinturaria_cabo/piloto_1x.png)
![Kanto 2×](tinturaria_cabo/piloto_2x.png)

Foram descartadas a [fachada plana](tinturaria_cabo/plana.png) e a [base oblíqua](tinturaria_cabo/obliqua.png). Até o lenço, 12 créditos liquidados, 771,6 → 759,6. A autorização posterior de Yan permite consumir a reserva se necessário. Sem compras. Falta o aceite humano para ampliar direções e animações.

## Integração experimental sobre a PR #29

O corpo de Kanto em 72175e6 recebeu autorização da direção criativa delegada por Yan para marcha e direções. A equipe ainda precisa revisar o acabamento do conjunto. O pé de Kanto repousa em y30 ou y31. A marcha escolhe o quadro conforme os pixels percorridos. As oito rotações e os oito quadros de passo não apresentaram contorno preto puro.

|Cena|PR #29|Tinturaria no Godot|
|---|---|---|
|fachada 1x|[Base](evidencias/tinturaria/fachada_1x.png)|[Revisão](tinturaria_cabo/fachada_1x.png)|
|fachada 2x|[Base](evidencias/tinturaria/fachada_2x.png)|[Revisão](tinturaria_cabo/fachada_2x.png)|
|fase2 1x|[Base](evidencias/tinturaria/fase2_1x.png)|[Revisão](tinturaria_cabo/fase2_1x.png)|
|fase2 2x|[Base](evidencias/tinturaria/fase2_2x.png)|[Revisão](tinturaria_cabo/fase2_2x.png)|
|fase3 1x|[Base](evidencias/tinturaria/fase3_1x.png)|[Revisão](tinturaria_cabo/fase3_1x.png)|
|fase3 2x|[Base](evidencias/tinturaria/fase3_2x.png)|[Revisão](tinturaria_cabo/fase3_2x.png)|
|fase4 1x|[Base](evidencias/tinturaria/fase4_1x.png)|[Revisão](tinturaria_cabo/fase4_1x.png)|
|fase4 2x|[Base](evidencias/tinturaria/fase4_2x.png)|[Revisão](tinturaria_cabo/fase4_2x.png)|
|fase5 1x|[Base](evidencias/tinturaria/fase5_1x.png)|[Revisão](tinturaria_cabo/fase5_1x.png)|
|fase5 2x|[Base](evidencias/tinturaria/fase5_2x.png)|[Revisão](tinturaria_cabo/fase5_2x.png)|

![Enseada](tinturaria_cabo/fachada_1x.png)
![Florada](tinturaria_cabo/fase2_1x.png)
![Conversa](tinturaria_cabo/kanto5_1x.png)

[Pedido](tinturaria_cabo/kanto5_2x.png) · [Após a entrega](tinturaria_cabo/kanto6_2x.png) · [Noite](tinturaria_cabo/noite_2x.png)

O percurso de quatro dias em Godot 4.6.3 atravessa o Cabo, semeia, retoma, colhe, tinge, tece, conversa e troca a faixa por duas sementes. As tentativas duplicadas não geram outro pagamento. Circulação de 47/47 células na sala e 444 cenários de obra com 6.576 acessos verificados. A prova histórica retira separadamente os seis objetos e 83 células da enseada antes de reconstituir o Cabo, a Ponta e a MM55.

### Runtime

O checkpoint e8ad690 continha 23 texturas em `godot/art/sprites/*tinturaria_cabo*.png`. Planta em `godot/data/farm_layout.json`, receita e colisão em `godot/scripts/sim/{tinturaria,kanto,farm_sim}.gd`, composição em `godot/scripts/world/tinturaria_view.gd`, conversa em `godot/scripts/ui/dialogo.gd` e retrato em `godot/data/retratos.json`. Recibos, hashes e avaliações em [ledger](../ledger/tinturaria_cabo.json). Até a urdidura, 21 pedidos por 22 créditos, de 771,6 a 749,6. Sem compra. Não há aprovação final da arquitetura. O APK experimental deve ser comparado contra 40.946.735 bytes da #29, com inventário CTEX e capturas no artefato de boot.

## Revisão da régua e da circulação

No primeiro checkpoint [e8ad690](https://github.com/yphelipe/Ilha-Viva/tree/e8ad690), o teste da régua detectou 23 sprites sem classe. A revisão cadastra cada recurso no arquivo de escala e fixa os retângulos alfa e os pés medidos em [medidas](../ledger/tinturaria_cabo.json). O teste permanente `tools/check_tinturaria.py` cruza PNGs, manifesto e recibos sem consultar a rede. Os oito quadros de Kanto em movimento têm 17 a 19 px de largura e 29 a 30 de altura. A cuba mede 26 × 25, o tear 46 × 48 e o beiral 117 × 44. A revisão soma o mostruário com três lamba de 44 × 30 e o canteiro de 60 × 39. As faixas de classe anteriores foram preservadas.

A sombra da casa passou a seguir o atlas de parede recortado. A verificação de hidrografia conta as 83 células da enseada antes de comparar as máscaras históricas. O caminho recompilado é idêntico byte a byte ao mapa do jogo. O gesto da carreira História precisa ser retomado depois da narrativa ao voltar para a cama. A prova avança as páginas e volta a caminhar. A saída e as interações continuam sujeitas ao alcance e às colisões.

|Godot 4.6.3|História|Vida livre|
|---|---|---|
|Feminino|Dia 4, 14 sementes|Dia 4, 14 sementes|
|Masculino|Dia 4, 14 sementes|Dia 4, 14 sementes|

As quatro partidas começaram com 12 sementes e uma flor coletada no mapa. O roteiro conversa com Kanto antes e depois da troca, verifica falas diferentes e preserva o ouro da transação. [História no segundo protagonista](tinturaria_cabo/historia_masculino_2x.png). A suíte de limites cobre falta de espaço, fechamento às 22h e quatro recargas na secagem com 960 passos sem sobreposição.

[Vídeo da marcha no Godot desktop com HUD](tinturaria_cabo/marcha.mp4). Nove segundos, 180 amostras de 50 ms simulados. Na execução local, tempo de lógica mediano de 1,212 ms e p95 de 4,587 ms, excluindo renderização, espera de tela e gravação. Não equivale a FPS no aparelho.

23 pedidos originais liquidados. Dos 44 PNGs resultantes, 25 estão vinculados ao jogo experimental, cinco rotações ficam externas e 14 PNGs de sete pedidos foram recusados. As diagonais não são necessárias na travessia lateral. A pose sul conserva o próprio corpo aceito. A volta usa a marcha a leste espelhada. A autorização de marcha não dá aceite final à composição da arquitetura. Rota, diálogos e sala continuam em revisão na [PR #31](https://github.com/yphelipe/Ilha-Viva/pull/31).

Custo acumulado de 24 créditos, 771,6 → 747,6, conferido por consulta gratuita sem pendências locais. Inclui todos os descartes. Nenhuma compra. Os arquivos da resposta do fornecedor ficam fora da exportação. A prova de boot contém o inventário de texturas em `texturas.json` e capturas `android/faixa.png` e `android/sementes.png` quando a etapa alcança a troca no emulador.

## Primeira medição assinada

A [execução 49325351396](https://github.com/yphelipe/Ilha-Viva/actions/runs/49325351396) exportou e verificou a assinatura do ARM64 de e8ad690, SHA-256 `95c9b38b802ac3756f9f337090727ec7a60943364fa92c9965d8bbc1fb1ec3ca`. De 40.946.735 bytes em a13931d a 40.993.367, +46.632 bytes (+0,046632 MB). Os 23 CTEX importados conferiram byte a byte com a exportação e ocuparam 14.570 bytes ZIP. Pela mesma referência #28, 24.835 − 5.638 = +19.197 bytes úteis sobre #29 sob compressão padronizada. Total parcial. O boot alcançou a Vigia offline, mas falhou no percurso da roça, com o alvo ainda em (7,11) nas posições y171,718 e y174,075. Não houve validação da sala nesse APK. [Evidências do emulador](https://github.com/yphelipe/Ilha-Viva/actions/runs/49325351396/artifacts/16775361220).

A correção do gesto começa dentro do raio do analógico para não abrir a mira de toque no terreno. Só há correção de posição se a parada for anterior ao primeiro canteiro. O terceiro arrasto tem tempo para compensar os quadros perdidos. Não há repetição de cultivo. Os valores de sucesso e a prova de nabo regado persistido não mudaram.
