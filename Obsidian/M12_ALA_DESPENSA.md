# M12 · Do balcão de Bento à despensa

[Jogo cb813b7e](https://github.com/yphelipe/Ilha-Viva/commit/cb813b7e) · [PR 42](https://github.com/yphelipe/Ilha-Viva/pull/42) · [Godot em movimento, 51,6 s](producao/m12/ala/da_oficina_a_despensa.mp4) · [CI do jogo](https://github.com/yphelipe/Ilha-Viva/actions/runs/50491970090) · [Execução Android](https://github.com/yphelipe/Ilha-Viva/actions/runs/50491970296)

## Onde usar a reforma

Na oficina, peça **Casa ampliada** a Bento depois de reformar o quarto e alcançar Agricultura 6. Custa as mesmas 9.000 moedas. O orçamento separa o repouso por desmaio às 2h do sono normal. A noite da obra ainda usa 85%. Depois da entrega o desmaio recupera 100%. Se a casa já estiver ampliada no save, basta entrar.

Passe à direita do fogão, entre ele e a antiga caixa de pedra. São duas células de passagem e vinte de piso livre. Aproxime-se da estante com a mão. Toque de novo ou use A de frente, escolha **Colheitas** e confira o total. Confirmar guarda de uma vez as culturas que cabem na despensa. Sementes ficam na mochila. A caixa antiga e o fogão consultam a mesma reserva. A operação mantém o grau de seleção e verifica de novo alcance, quantidades e espaço antes de transferir.

## Antes e depois em 1× com HUD

Mesma posição, avatar, estação e câmera (168, 96), em 585 × 270. Para comparar, a prova desloca apenas a câmera do antigo bddbbd79 até o centro que a casa ampliada usa hoje. No jogo a câmera muda ao receber a obra e volta ao enquadramento original nas casas menores. A planta-base, a cama, o fogão, os acessos e a circulação da família permanecem nas coordenadas antigas.

| Cena | bddbbd79 | cb813b7e |
|---|---|---|
| História às 10h30 | ![Antes](producao/m12/ala/antes/feminino_630.png) | ![Depois](producao/m12/ala/depois/feminino_630.png) |
| História às 21h | ![Antes](producao/m12/ala/antes/feminino_1260.png) | ![Depois](producao/m12/ala/depois/feminino_1260.png) |
| Vida livre às 10h30 | ![Antes](producao/m12/ala/antes/masculino_630.png) | ![Depois](producao/m12/ala/depois/masculino_630.png) |
| Vida livre às 21h | ![Antes](producao/m12/ala/antes/masculino_1260.png) | ![Depois](producao/m12/ala/depois/masculino_1260.png) |
| Orçamento | ![Anterior](producao/m12/ala/antes/feminino_orcamento.png) | ![Atual](producao/m12/ala/depois/feminino_orcamento.png) |
| Amanhecer após a compra | ![Antes](producao/m12/ala/antes/masculino_manha.png) | ![Depois](producao/m12/ala/depois/masculino_manha.png) |

Os originais 26 e 41 do catálogo de 83 orientaram a janela, os móveis encostados e o espaço de trabalho. A vista 38 orientou a queda da luz à noite. A primeira montagem manteve luz diurna na ala. O acabamento passou a usar a luz da sala e o centro da nova janela. Houve também uma abertura só visual por diferença de tipo numérico na leitura das linhas do mapa. A prova de colisão detectou o bloqueio e hoje exige a passagem completa.

A [montagem](../godot/scripts/world/reformas_lar.gd) usa trechos de parede, piso e caixilho da própria interior_casa_d, a estante de oficio_mercearia_estoque e os potes de oficio_mercearia_conservas. São peças PixelLab já ativas. Cada pixel continua no tamanho original. Nenhum pedido ou consulta à PixelLab. Saldo histórico de 1,6 preservado. Parecer visual em aberto.

## Da compra à recarga

[Percurso](../tools/percurso_ala_m12.gd) no Godot 4.6.3, nas duas carreiras. A gravação no desktop acompanha a partida História com HUD, 1.032 quadros a 20 Hz e uma coluna preta adicional na borda direita para codificação do vídeo. O teste começa com uma cópia da partida da oficina do dia 617, após quatro reformas. Cancelar preserva 12.300. O toque duplo desconta 9.000 uma vez. A caminhada liga oficina, vila, lavoura, porta da casa e cama sem troca de partida. A manhã do dia 618 credita 400 da meta Lar completo, uma vez. Saldo de 3.700 antes e depois de reabrir.

| Ação | História | Vida livre |
|---|---|---|
| Retomar | ![Casa](producao/m12/ala/depois/feminino_recarga.png) | ![Casa](producao/m12/ala/depois/masculino_recarga.png) |
| Chegar à estante | ![Ala](producao/m12/ala/depois/feminino_ala.png) | ![Ala](producao/m12/ala/depois/masculino_ala.png) |
| Conferir a colheita | ![Lote](producao/m12/ala/depois/feminino_conferir_horta.png) | ![Lote](producao/m12/ala/depois/masculino_conferir_horta.png) |

- [Quatro partidas](producao/m12/ala/qa/carreiras.txt) com cinco obras, cancelamentos e pagamentos repetidos por toque. Em cada carreira, percurso por toque e em outra execução por direcional virtual. Portas e telas por toque. Quinze recargas por percurso, inclusive ao lado da prateleira. Os 80 nabos passaram à despensa, duas sementes permaneceram na mochila.
- [História](producao/m12/ala/qa/feminino.txt) e [Vida livre](producao/m12/ala/qa/masculino.txt). Abrimos os saves da versão anterior gravados no pagamento e na manhã seguinte. Reproduzir com M12_BASE=1 no projeto antigo e M12_BASE=0 no novo, no mesmo SAVES19 isolado. Testamos também as 12 combinações de níveis, 192 células antigas e as bordas novas por avatar.
- [Convivência controlada](../tools/familia_lar_m12.gd). Com votos e reforma preparados para isolar o caso, o jogador vai da cama à mesa, ao fogão e à nova ala, sai e volta. Teste dos dois avatares nos dois controles e seis horários de Teo, incluindo ida à vila e retorno. O casamento não foi jogado desde o início.
- [Limites](producao/m12/ala/qa/limites.txt). Proposta vencida, saldo, perícia, disco cheio, entrega simultânea e repouso antes e após a obra. A [prova de estoque](../tools/lote_lar_m12.gd) inclui duas culturas, pilha quase cheia, qualidade, cancelamento por mudança de quantidade e retirada pela caixa antiga.

## Custo da caminhada na lavoura

O alerta anterior foi de 28,522 para 32,635 ms no p95 do intervalo de desenho. Repetimos em outra janela de execução do host. Os valores absolutos de sessões diferentes não provam ganho. Usamos [o mesmo teste](../tools/perfil_quadro_m09.gd), hash do save 00fb6b558246c463012621e698887e65a8c9eaf68031b376560fd9e0beb344b1, Xvfb, Mesa llvmpipe, OpenGL 3, três threads, 585 × 270, VSync desligado e passo fixo de 20 Hz. Por rodada, 60 quadros de aquecimento e duas travessias antes das seis medidas. A ordem ABCCBABACCABACBBCA e sua inversa equilibram as três versões. Cada processo usou uma pasta de saves nova.

Mediana / p95 em ms, 2.520 quadros de marcha por versão, sem descartar extremos.

| Versão | Controle | Preparo | Desenho | Quadro completo |
|---|---:|---:|---:|---:|
| A · c3da2176 | 1,218 / 1,746 | 0,233 / 0,579 | 10,914 / 16,330 | 12,478 / 18,665 |
| B · bddbbd79 | 1,170 / 1,657 | 0,229 / 0,619 | 10,820 / 15,093 | 12,346 / 17,292 |
| C · cb813b7e | 1,185 / 1,756 | 0,234 / 0,668 | 10,792 / 16,738 | 12,391 / 19,002 |

[Por rodada](producao/m12/ala/qa/desenho.csv) · [7.560 quadros, tempos em µs](producao/m12/ala/qa/quadros.csv). O último quadro teve o mesmo hash nas 36 execuções e a contagem de chamadas coincide quadro a quadro. O p95 anterior de A para B não se reproduziu no agregado. De B para C a mediana de desenho caiu 0,028 ms e o p95 aumentou 1,645 ms. Há dispersão entre rodadas da mesma versão. O intervalo entre os sinais do motor inclui espera e não mede a GPU isoladamente.

### Verificação dos picos

Os primeiros 69 quadros da caminhada, ainda com iluminação de amanhecer, custam mais que os últimos 133. Examinamos esses intervalos separadamente, mantendo também os oito quadros de transição no cálculo geral. A retirada de luzes de janelas e portas só numa cópia de diagnóstico não eliminou a diferença. Testamos dividir o terreno para limitar a área processada por luz. Nos [dois experimentos](producao/m12/ala/qa/experimentos.txt), a mediana baixou, mas o p95 no trecho inicial piorou. A divisão em cinco faixas preservou os hashes dos 210 quadros de caminhada, mas aumentou o p95 geral de 15,909 para 16,571 ms. Descartamos ambas as alterações. Não há correção comprovada para os picos nesta revisão.
