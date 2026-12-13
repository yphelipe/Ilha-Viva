# MM49 | Da colheita à praça

Primeira comparação jogável, base 9cc7cee, APK bafea32 de 40.660.407 bytes e 28 destinos. Sem fusão dos Serões. As fotos usam Godot 4.6.3, dia 68, 11h15, sol e o mesmo enquadramento a 1× e 2×. Os pedidos e o estoque nas fotos estão em estados controlados. A rota separada anda de verdade com os dois protagonistas.

| Área | MM48 | Primeiro encaixe com acervo ativo |
|---|---|---|
| Praça | ![](evidencias/mm49/antes/feira_1x.png) | ![](evidencias/mm49/primeira/feira_1x.png) |
| Obra | ![](evidencias/mm49/antes/obra_1x.png) | ![](evidencias/mm49/primeira/obra_1x.png) |
| Saída | ![](evidencias/mm49/antes/ampliado_1x.png) | ![](evidencias/mm49/primeira/abrigo_1x.png) |

[Praça 2×](evidencias/mm49/primeira/feira_2x.png) · [obra 2×](evidencias/mm49/primeira/obra_2x.png) · [abrigo 2×](evidencias/mm49/primeira/abrigo_2x.png). Os primeiros ensaios da rota já vendem duas laranjas a 36 cada ou atendem Lúcia por 64 e duas rações. Conferir a montagem final do pomar na continuação.

Primeiro lote H2 PixFlux, saldo 811,6 → 809,6. O [dossel](evidencias/mm49/pilotos/dossel_feira_mm49_2x.png) saiu de canto. A primeira requisição da bancada recebeu HTTP 422 antes da geração por área inferior a 1024 px, sem débito. Corrigida a pré-validação, a [mesa de ripas](evidencias/mm49/pilotos/mesa_ripas_mm49_2x.png) veio diagonal. Dois pilotos reprovados a 1 crédito cada. Nada desses pedidos entrou no jogo.

## O circuito no jogo

[Filme de duas partidas](evidencias/mm49/rota/feira.mp4) em seis trechos, Godot 4.6.3 desktop, 1170 × 540 com HUD, 20 quadros/s, 55,15 s, sem som. São toques simulados através da interface. O jogo anda pelo mapa. A prova Android é independente.

| Área | Base 9cc7cee | MM49 com acervo ativo | Zoom 2× |
|---|---|---|---|
| Terreiro | ![](evidencias/mm49/antes/terreiro_1x.png) | ![](evidencias/mm49/jogo/terreiro_1x.png) | [antes](evidencias/mm49/antes/terreiro_2x.png) e [depois](evidencias/mm49/jogo/terreiro_2x.png) |
| Obra | ![](evidencias/mm49/antes/obra_1x.png) | ![](evidencias/mm49/jogo/obra_1x.png) | [antes](evidencias/mm49/antes/obra_2x.png) e [depois](evidencias/mm49/jogo/obra_2x.png) |
| Seis vagas | ![](evidencias/mm49/antes/ampliado_1x.png) | ![](evidencias/mm49/jogo/ampliado_1x.png) | [antes](evidencias/mm49/antes/ampliado_2x.png) e [depois](evidencias/mm49/jogo/ampliado_2x.png) |
| Pomar | ![](evidencias/mm49/antes/pomar_1x.png) | ![](evidencias/mm49/jogo/pomar_1x.png) | [antes](evidencias/mm49/antes/pomar_2x.png) e [depois](evidencias/mm49/jogo/pomar_2x.png) |
| Praça | ![](evidencias/mm49/antes/feira_1x.png) | ![](evidencias/mm49/jogo/feira_1x.png) | [antes](evidencias/mm49/antes/feira_2x.png) e [depois](evidencias/mm49/jogo/feira_2x.png) |

[Segunda obra](evidencias/mm49/jogo/obra_abrigo_2x.png) · [oito vagas](evidencias/mm49/jogo/abrigo_2x.png) · [duas laranjas](evidencias/mm49/jogo/vila_cheia_2x.png) · [uma](evidencias/mm49/jogo/vila_ultima_2x.png) · [esgotada](evidencias/mm49/jogo/vila_esgotada_2x.png) · [geleia no dia seguinte](evidencias/mm49/jogo/vila_geleia_2x.png) · [chuva](evidencias/mm49/jogo/vila_chuva_2x.png) · [noite](evidencias/mm49/jogo/vila_noite_2x.png).

O cesto de ovos, as porções, o andaime, o alpendre, o calçamento curto, a mesa de triagem, a peneira, o cesto de transporte, a fibra sobre a banca, o vidro da geleia, o mostruário de safra e a placa da loja são montagens do acervo em uso. O [inventário de fontes e a régua](MM49_REGUA_E_ANGULOS.md) separam materiais reutilizados dos pedidos novos. Não se contam duas vezes as fases de um mesmo objeto.

O roteiro com Lúcia rende 64 e duas rações, o varejo 72 na cotação inicial dos testes. Depois da compra de 600 com Bento e da manhã de chuva, os saldos são 84 e 92. As duas rotas passaram com 980 e 1007 quadros registrados. O teste de estado passou com 37 recusas, 18 recargas e oito migrações. A regressão integrada passou de ponta a ponta, inclusive a costa, a Casa das Redes e as seis canções da base. Nenhuma música nova.

## Produção PixelLab separada

[Avaliações com originais, fotos e custos](MM49_PILOTOS.md). Medidas comparadas no jogo, incluindo o protagonista. O catálogo MM40B está disponível, o ZIP comercial não está neste ambiente. Não foi usado como entrada. As telas de pilotos são ensaios externos em que apenas a peça em teste muda. O aceite pertence à direção de arte.

## Um lote, do pé à última venda

A sequência usa as artes efetivas de b9ccc4c, sem as peças que ainda aguardam direção. [Prova de estados](../tools/estados_cesta_mm49.gd) com a mão, posições controladas, dia 68 às 11h15 e as mesmas câmeras da comparação MM48. A simulação remove as duas laranjas da mochila uma única vez. A venda das duas rendeu 72 na cotação desta partida. O teste exige o estoque, o que aparece na mesa, a troca de placa por estandarte e a recusa de mais uma venda. O filme do percurso mostra a caminhada separadamente.

| Antes | Depois |
|---|---|
| [![](evidencias/mm49/ciclo/01_madura_1x.png)](evidencias/mm49/ciclo/01_madura_2x.png) | [![](evidencias/mm49/ciclo/02_colhida_1x.png)](evidencias/mm49/ciclo/02_colhida_2x.png) |
| Laranjeira disponível | Copa após colher |
| [![](evidencias/mm49/ciclo/03_separada_1x.png)](evidencias/mm49/ciclo/03_separada_2x.png) | [![](evidencias/mm49/ciclo/04_retirada_1x.png)](evidencias/mm49/ciclo/04_retirada_2x.png) |
| Duas na mesa | Cesta em trânsito |
| [![](evidencias/mm49/ciclo/05_chegada_1x.png)](evidencias/mm49/ciclo/05_chegada_2x.png) | [![](evidencias/mm49/ciclo/06_estoque_2_1x.png)](evidencias/mm49/ciclo/06_estoque_2_2x.png) |
| Chegada à praça | Duas na banca e estandarte à esquerda |
| [![](evidencias/mm49/ciclo/06_estoque_1_1x.png)](evidencias/mm49/ciclo/06_estoque_1_2x.png) | [![](evidencias/mm49/ciclo/06_estoque_0_1x.png)](evidencias/mm49/ciclo/06_estoque_0_2x.png) |
| Ainda há uma | Sem estoque, placa visível |

O outro balcão, em frente à mercearia, responde à safra e às vendas. [Nabo](evidencias/mm49/jogo/vila_caixote_0_2x.png) · [milho](evidencias/mm49/jogo/vila_caixote_1_2x.png) · [abóbora](evidencias/mm49/jogo/vila_caixote_2_2x.png) · [inverno](evidencias/mm49/jogo/vila_caixote_3_2x.png) · [passagem por trás](evidencias/mm49/jogo/vila_costas_2x.png). A sombra acompanha o deslocamento do caixote sobre o balcão e o móvel mantém seu próprio apoio no piso.

[Filme da manhã seguinte](evidencias/mm49/cafe/cafe.mp4) · [condições da captura e hash](evidencias/mm49/cafe/LEIA.md) · [ambos os finais com os dois protagonistas](MM49J_CAFE_DA_FEIRA.md). As gravações são de desktop, sem sobreposições ou áudio adicional.
