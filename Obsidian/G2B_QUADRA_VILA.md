# G2-B · Quintais de trabalho e praça

Levantamento da cena de c020823 (#21), antes da intervenção. [Setor 1×](evidencias/g2b/antes/quadra_1x.png) · [2×](evidencias/g2b/antes/quadra_2x.png). Jardim entre Teo e Bento, largos públicos e corredores em células de 16 px. Origem no noroeste. O pé do volume determina sombra e ordem de desenho.

| Local | Fachada, sólido e sombra | Soleira, saída e limites | Serviço e percurso |
|---|---|---|---|
| Lúcia | mercearia_f5, 44–51/11–16, frente sul | 49–50/17, retorno 50/18, sem portão | 08–20 h. Da via ao balcão pelo sul. Vitrine 44–45/17, banco 51–52/17 e varal no lado de serviço 52–54/13. Comércio, sem moradia visitável de Lúcia. |
| Teo | casa_teo_v2, 58–64/5–10, anexo de pesca a leste | porta 60/11, retorno 60/12, portões 59–61 e 62–63/12 | Casa privada acessível mesmo quando Teo sai. Da praça ao norte pelo eixo 57 até a curva da casa. Secagem 54–56/8 e barco 66–68/10 junto ao lago. |
| Bento | oficina_f1, 64–71/12–17, ferramentas a oeste | 69–70/18, retorno 69/19, portões 64–67 e 68–72/18 | 07–18 h. Da praça pela via leste. Corredor de carga 75–76, acesso lateral às pilhas de 73–74 nas linhas 12 e 14, prensa na 16 e água na 18. |
| Praça pública | barraca 53–55/18, poço 56–57/19, quadro 60/18, banco 53–54/22 | evitar sombra de mobiliário sobre a circulação central 58/19–21 | Entrar pelo sul, feira a oeste, agenda ao norte de 60/19. Saída para a loja pelo banco, para a casa pelo caminho a oeste do jardim e para a oficina pela rua leste. |

## O que experimentar

Com a mão, aproxime-se pelo sul e use A. O guia normal calcula o percurso. Nada é cobrado para consultar. O centro de cada objeto continua atendendo às leituras antigas.

| Onde ficar, olhando ao norte | Uso | O que observar |
|---|---|---|
| 52/14, ponta oeste do varal | horário e rota de Lúcia | A veneziana fecha às 20 h. De manhã os sacos voltam. O portão da carga corre para oeste sem cruzar a porta dos clientes. |
| 56/9, direita do secador | casa de Teo e indicação de presença | O cesto acompanha as saídas de Teo. Em dia útil, procure-o no barco de manhã e na praça a partir das 11 h. A varanda e o secador compartilham tábuas da casa. |
| 74/13, sob o telheiro | horário e rota do balcão de Bento | Há passagem entre pilhas e barril. A reserva junto da bancada sai quando a ampliação do galinheiro entra na fila. A prensa mantém sua própria progressão. |
| 52/18, bilhete no banco da loja | rota do quadro | O painel ganha outra folha se há pedido ativo. Em 60/19 leia a agenda. O banco sul continua reservado aos encontros. |

A grade e os gatilhos de passagem são os de c020823. Cinco vãos respondem ao pé do jogador ou do morador. O vão largo de Bento conserva a faixa de duas células da porta mesmo à distância. Lúcia tem loja, estoque e serviço de lavagem. A moradia dela não existe como destino visitável. Não há novos interiores, compras de arte nem mudanças de save. Foram usados recortes nativos das próprias fachadas, móveis de trabalho, malha, mourão e pisos do acervo PixelLab ativo.

## Comparar no motor

[Filme contínuo com HUD](evidencias/g2b/quadra.mp4) · [Percurso e portões](evidencias/g2b/percurso.txt) · [24 provas de interação](evidencias/g2b/rota). O filme mostra a volta exterior após o atendimento, 250 quadros de simulação de 100 ms, 25 s, Godot desktop a 1170 × 540. Não mede FPS.

Mesmo script de vistas nos dois estados, primeiro no controle sem as alterações e depois no piloto. Primavera, dia 3, sol, 10h00 e vista noturna às 20h10. Câmera fixa e mesma protagonista em cada par. As vistas posicionam a câmera para inspeção, separadamente da caminhada. Abra cada imagem para examinar na resolução original.

| Ponto | Antes em 1× | Piloto em 1× | Detalhe em 2× |
|---|---|---|---|
| Setor | ![Antes](evidencias/g2b/antes/quadra_1x.png) | ![Depois](evidencias/g2b/depois/quadra_1x.png) | [Antes](evidencias/g2b/antes/quadra_2x.png) · [Depois](evidencias/g2b/depois/quadra_2x.png) |
| Lúcia | ![Antes](evidencias/g2b/antes/lucia_1x.png) | ![Depois](evidencias/g2b/depois/lucia_1x.png) | [Antes](evidencias/g2b/antes/lucia_2x.png) · [Depois](evidencias/g2b/depois/lucia_2x.png) |
| Teo | ![Antes](evidencias/g2b/antes/teo_1x.png) | ![Depois](evidencias/g2b/depois/teo_1x.png) | [Antes](evidencias/g2b/antes/teo_2x.png) · [Depois](evidencias/g2b/depois/teo_2x.png) |
| Bento | ![Antes](evidencias/g2b/antes/bento_1x.png) | ![Depois](evidencias/g2b/depois/bento_1x.png) | [Antes](evidencias/g2b/antes/bento_2x.png) · [Depois](evidencias/g2b/depois/bento_2x.png) |
| Praça | ![Antes](evidencias/g2b/antes/praca_1x.png) | ![Depois](evidencias/g2b/depois/praca_1x.png) | [Antes](evidencias/g2b/antes/praca_2x.png) · [Depois](evidencias/g2b/depois/praca_2x.png) |
| Fechamento | ![Antes](evidencias/g2b/antes/noite_1x.png) | ![Depois](evidencias/g2b/depois/noite_1x.png) | [Antes](evidencias/g2b/antes/noite_2x.png) · [Depois](evidencias/g2b/depois/noite_2x.png) |

## Verificação e limites

- Código de jogo `a12aabe`, ensaios `3d58400`, versão 0.1.62-debug. [Execuções da branch](https://github.com/yphelipe/Ilha-Viva/actions?query=branch%3Anovo-rpg%2Fg2b-quadra-vila). Usar o SHA e os links de jobs da PR para o resultado remoto e a medição assinada. O teste Android só conta após os prólogos, a reabertura do save de desktop na praça e o toque em A no emulador em modo avião.
- Godot 4.6.3 local, dois perfis independentes. Cada avatar fez 1.009 passos de simulação exterior e três aproximações por toque no chão. Dinheiro inicial de ensaio de 690 moedas, cinco sementes de nabo por 90, uma ampliação encomendada por 600 e saldo zero. Entrou pelas três portas, falou com Lúcia, Teo e Bento, leu a mesa de limpeza, voltou ao quadro, abriu a agenda e recarregou. A vara só é liberada a partir do dia 2.
- O percurso inicial procurou Teo em casa quando ele já pescava. O guia agora distingue o barco. A indicação da praça foi para o banco da loja após detectar conflito com o encontro no banco sul. O aviso que sobrepunha o relógio passou para a faixa de leitura. Em 59/14 as flores encobriam a personagem. As folhagens do corredor e os telheiros agora cedem quando ela passa atrás.
- Circulação com 205 verificações, 46 travessias e sete portas. Implantação de 961 objetos, 444 cenários de acesso e 6.132 verificações, plantas funcionais e projeção da vila passaram. Dois saves MM58 reabertos nos portões em 60/12 e 69/18. Regressão local da costa, Vigia, rotinas, salas e portões passou. A CI repete o conjunto na revisão publicada.
- Reproduzir após importar o projeto com Godot 4.6.3, usando uma tela ou Xvfb. Rodar `bash tools/qa_quadra_g2b.sh` e `bash tools/qa_costa_mm60.sh`. Os PNGs de controle foram obtidos com `tools/vistas_quadra_g2b.gd` em c020823, com VISTA49 apontando para pasta própria. Para filmar, rodar a rota com FILME_G2B=1, COSTA_OUT e ROTA_AVATAR definidos.
- P2 para a direção e Codex na revisão conjunta com #22. Conferir a transição entre a soleira da loja e a rua, a repetição da madeira no depósito e a densidade do jardim de café em tela pequena. Permanecem duas células isoladas fora do piloto (100/33 e 101/32) registradas pelo teste de circulação. O lote mantém 32 destinos. Marco parcial, sem alteração de áudio ou compressão.
- #20, #21 e #22 preservadas. Não promover até a decisão da direção sobre G1, a revisão das vias G2-A e a inspeção visual desta quadra.
