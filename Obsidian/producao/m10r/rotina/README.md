# M10 · Rotina entre a casa e o pasto

[Ver o percurso no Godot](rotina.mp4) · [Consultar as medições em cena](ensaios.txt)

Aos 3,75 s a protagonista sai pela varanda. Aos 16 s os três nabos estão plantados e regados. A porteira fica aos 19 s, o cocho aos 22 s, o celeiro aos 32 s e o silo aos 36 s. Aos 55 s a trilha passa pela oficina. Aos 58 s Mimosa recebe a escovação.

A gravação contínua mostra 1.270 quadros da partida em História no Godot 4.6.3 para desktop, com o passo normal de simulação de 0,05 s, sem áudio. As entradas usam eventos de toque, arrasto do direcional e botão A. O vídeo exibe cada pixel em 2 × 2 para a codificação H.264. As capturas preservam os 585 × 270 pixels da janela, o HUD e a escala 1×. O retorno à noite foi jogado em seguida e aparece nas imagens e no registro.

## Referências e cenas

Os números identificam os originais abertos no ZIP conforme o catálogo MM40B. A comparação usa o jogo na base `2dd63507` e nesta revisão, no mesmo dia 72, horário, posição e clima da carreira Vida Livre. Os avisos temporários podem desaparecer em quadros distintos. A arte das referências permanece fora do jogo.

| Referência | Leitura e ajuste | Antes | Revisão |
|---|---|---|---|
| 03 e 52 · Aves junto à horta | Faltava demarcar a passagem pela porteira. Uma pedra em cada lado dá continuidade à saída dos canteiros, sem cobrir a folha móvel. As aves continuam saindo pela abertura baixa. | [Porteira](antes/porteira.png) | [Porteira](depois/porteira.png) |
| 24 · Percurso de produção | A grama separava o pasto da trilha de serviço. O desgaste e a curva de pedra levam da estrada de Bento à campina, sem cerca nova. | [Campina](antes/campina.png) | [Campina](depois/campina.png) |
| 48 · Escala de manejo | Girassóis e capim escondiam a aproximação e os cascos. A folhagem que cobre os atores recua no manejo e volta ao afastar. Os dois girassóis passaram de opacidade total para 15% e voltaram a 100% ao sair. | [Mimosa](antes/mimosa.png) | [Mimosa](depois/mimosa.png) |
| 51 · Cocho e baias | Faltava continuidade no acesso ao celeiro. Pedra sob as duas folhas e terra de apoio nas laterais seguem o lote da obra. A prova com lotação completa está abaixo. | [Entrada](antes/entrada.png) | [Entrada](depois/entrada.png) |
| 12 · Luz à noite | A lateral do telhado ficava quase preta. A empena, a janela acesa e o piso de entrada localizam o portão na volta. | [22h10](antes/portao_noite.png) | [22h10](depois/portao_noite.png) |

Os recortes sem reescala mostram a base à esquerda e a revisão à direita, de cima para baixo na porteira, no celeiro, na campina e na volta noturna.

![Quatro comparações com os dois pés no terreno](cortes.png)

## Duas carreiras, duas cargas de trabalho

**Uma galinha e uma zebu.** A prova começa em cópia do save de carreira junto à Lúcia, no dia 71. Das 1.652 moedas saíram 300 pela ave, 1.100 pela zebu e 24 pelas seis porções de ração. Depois de dormir e reabrir, a rota passa pela [varanda](depois/historia_varanda.png), pela [horta](depois/historia_horta.png), pelo [cocho](depois/historia_cocho.png), pelo [silo](depois/historia_silo.png) e pela [escovação](depois/historia_mimosa.png). O solo, as três sementes plantadas, as três regas, o afeto, o dinheiro e as cinco porções do silo foram conferidos após a volta. A versão anterior recolhia Mimosa em (11,32) e a recolocava na campina (63,22) ao reabrir às 23h50. Na revisão ela continua em repouso na mesma baia.

**Seis galinhas e duas zebus.** Outra cópia do mesmo save rendeu seis remessas de 18 laranjas até alcançar 4.154 moedas. A compra dos animais e de 18 porções ao balcão no dia 146 deixou 82 moedas. O novo dia começou com os dois abrigos lotados. [Antes da porteira](lotacao/antes_porteira.png) e [depois](lotacao/porteira.png) repetem a mesma câmera. Antes, a quarta ave interrompia o acesso [dois passos antes do cocho](lotacao/antes_cocho.png), com o pé em (20,10). Agora o mesmo toque [chega a (20,8)](lotacao/cocho.png) e o HUD oferece a ração. Nessa última dupla a câmera acompanha o deslocamento. As aves mantêm colisões e as oito touceiras ao lado do corredor reservado. As seis porções chegaram ao bando. Às 22h20 [as duas zebus descansavam](lotacao/pouso.png) fora das portas. A segunda entrada pelo portão confirmou [as doze porções no silo](lotacao/silo_noite.png). A [volta à casa](lotacao/casa_noite.png) e a recarga à meia-noite mantiveram o estoque e as posições.

Em História e Vida Livre, o percurso simples registrou 1.695 passos de simulação com deslocamento em cada carreira. A lotação completa registrou 4.429 em cada uma. Os controles atuaram no lote sul A. A prova adicional de geometria usa cópias em memória para os três lotes, verifica uma baia ocupada pelo jogador, dados antigos sem baia e serialização JSON. A recarga aceita índices distintos 0 ou 1 de descanso efetivo, sem coordenadas livres. A posição em pleno trajeto não é persistida. O marcador é opcional e saves antigos continuam legíveis.

Reprodução com projeto importado e saves isolados em `tools/qa_animais_m10.sh`. Os dois percursos usam `tools/rotina_rural_m10.gd` e `tools/rotina_rural_m10_lotacao.gd`. A primeira falha de acesso no registro documenta a base, antes da correção. O vídeo é do Godot em desktop. A validação Android e a decisão visual de Yan são independentes deste ensaio.
