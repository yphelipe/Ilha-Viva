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

23 texturas em `godot/art/sprites/*tinturaria_cabo*.png`. Planta em `godot/data/farm_layout.json`, receita e colisão em `godot/scripts/sim/{tinturaria,kanto,farm_sim}.gd`, composição em `godot/scripts/world/tinturaria_view.gd`, conversa em `godot/scripts/ui/dialogo.gd` e retrato em `godot/data/retratos.json`. Recibos, hashes e avaliações em [ledger](../ledger/tinturaria_cabo.json). Até a urdidura, 21 pedidos por 22 créditos, de 771,6 a 749,6. Sem compra. Não há aprovação final da arquitetura. O APK experimental deve ser comparado contra 40.946.735 bytes da #29, com inventário CTEX e capturas no artefato de boot.
