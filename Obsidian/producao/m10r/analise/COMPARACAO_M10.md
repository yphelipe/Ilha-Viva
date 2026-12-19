# M10 · Aderência dos quatro cascos no jogo

A zebu percorreu o mesmo trajeto nas duas revisões. A mediana do deslocamento aparente da sola caiu de **7,07 para 0 px**. Ainda há encontros entre contornos das pernas e uma troca de projeção perceptível quando o animal muda de vista.

## Durante o apoio

![Pares de recortes da mesma câmera e do mesmo instante. Amarelo indica o ponto de apoio e azul a referência de chão](apoios_pares_1x.png)

Godot, 585 × 270, 20 Hz. Cada par mostra o mesmo casco nos mesmos quatro instantes, em escala nativa. A legenda inferior mede a posição da marca amarela em relação à azul. As anotações ficam só na prancha. No exemplo da baia, entre i2969 e i2976, o antigo casco dianteiro passa de (−55, −48) a (−53, −43) em relação à placa. Na revisão, fica em (−54, −46) enquanto o animal avança 4,9 px.

| Medida em pixels do jogo | 2dd63507 · mediana / p95 / pico | Revisão · mediana / p95 / pico |
|---|---:|---:|
| Centro da borda visível durante o apoio completo | 7,07 / 8,50 / 8,56 | 0 / 1,50 / 2,00 |
| Mesma borda, mesmos instantes de contato nos dois lados | 3,08 / 5,50 / 5,59 | 0 / 1,50 / 2,00 |
| Ponto marcado da sola, com cor e transição inferior conferidas | 7,07 / 9,00 / 9,06 | 0 / 0 / 0 |

Os 732 pares de capturas têm o mesmo minuto, jogador, trajetória da zebu e câmera. Medimos os trechos i1320–1399, i2530–2800 e i2950–3121. A partida com outro animal na frente ficou na inspeção das curvas. O bambu, o toco e a placa servem como referências fixas nos três planos. Nos 478 quadros em marcha de cada lado, a correlação de um recorte de 15 × 15 px do terreno confirmou a mesma posição, com busca de até dois pixels para cada lado.

- A distância é o maior deslocamento euclidiano desde o primeiro contato até levantar, descontando a posição do terreno em cada quadro. As poses antigas foram marcadas na borda opaca e os apoios novos vêm da animação. Contatos cortados pela virada, pelo fim da marcha ou pelo enquadramento ficam fora dessa medida.
- Conferi [a cor da sola e o limite inferior nos PNGs](solas_1x.csv). A tolerância é de 3 níveis por canal em relação à cor sob a iluminação da cena. O pixel imediatamente abaixo deve diferir em mais de 3 níveis. O centro da sequência horizontal de mesma cor dá a segunda leitura, que detecta inclusive o encontro de dois contornos. No resultado novo, 58 dos 100 apoios têm borda imóvel. Nos demais, a projeção da borda varia de 0,5 a 2 px mesmo com o ponto marcado parado.
- Das [70 janelas antigas e 119 novas](apoios_pares.csv), 67 e 100 têm a borda identificável em todos os quadros. Isso representa 748 e 756 amostras válidas nessas janelas. As demais aparecem na tabela, com as falhas de leitura por folhagem e sobreposição das patas. Na vista lateral o casco dianteiro distante novo ficou legível do início ao fim em só uma janela.
- A passada mudou de duração. A mediana do percurso por apoio observado passou de 7,6 para 4,8 px. O controle [pareado](pareados.csv) usa as 44 interseções com o mesmo casco apoiado por 4 a 8 quadros comuns às duas filmagens.

## Viradas e parada

![Sequências sem ampliação na partida, parada, duas curvas, entrada e repouso](curvas_pousos_1x.png)

Os algarismos indicam os pés em apoio. A ordem de pouso é traseiro 1, dianteiro 1, traseiro 2 e dianteiro 2, numerados de 0 a 3. [Mudanças quadro a quadro](transicoes.csv).

- Nas duas frenagens, em i1404 e i3077, os dianteiros e traseiros se acomodam em pares. D1 e T2 sustentam até o pouso dos outros dois. Os quatro estão em apoio em i1407 e i3080. Em 3.486 observações, 10.322 pares consecutivos de apoio na mesma vista e seção mantiveram as coordenadas de contato.
- A troca de direção reinicia a ancoragem na nova projeção. Na partida, oeste → sul → leste em i793 e i795 desloca a projeção até 11 px. Nas duas curvas em i2660 e i2775, T1 muda 11,18 px e D1 muda 2 px entre vistas. Na entrada, em i3031, D1 muda 2 px. O erro zero do ponto de contato numa vista fixa não se estende a essas trocas.

Para repetir, usar as duas capturas de `tools/filme_zebu_m10.gd` e executar `python3 tools/apoios_visuais_m10.py ANTES DEPOIS SAIDA --base CAMINHO_GODOT_2dd63507`. O número `i` é o índice da simulação gravado em `roda.csv` e em `recortes.csv`. O [estudo dos dois filmes anteriores](LEITURA_M10.md) usa outra amostra. A aprovação visual continua com Yan.
