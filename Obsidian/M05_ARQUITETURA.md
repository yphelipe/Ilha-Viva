# M05 · Da varanda à venda de broa

[PR de produção 42](https://github.com/yphelipe/Ilha-Viva/pull/42) · base 350d81b9, com c97ece33 · jogo 9eab04ed · anexos e paisagem 8d98a2a5

[Filme da partida](producao/m05/rota/percurso.mp4) · [Giro da roda](producao/m05/rota/roda.mp4) · [Medições de marcha e eventos](producao/m05/percursos.txt) · [Continuação nas margens](M06_M07_MARGENS_E_CLIMA.md)

O primeiro filme acompanha os dias 1 e 7 da protagonista em Vida livre. Gravação do Godot desktop com HUD, 1170 × 540, acelerada, 45,42 s. No segundo, os seis segundos de giro usam a máquina sob carga em uma pose preparada. As imagens de comparação também usam poses. As rotas de carreira abaixo testam a progressão.

## Casa inicial · revisão visual pendente de M05 e M12

Em 16/12, Yan reprovou o interior da casa inicial. O print 703355.png mostra uma divisória que estreita a faixa direita, piso alaranjado com pouco contraste entre tábuas e móveis e uma saída difícil de distinguir. Confirmar a versão do print reproduzindo a cena em carreira nova antes de alterar a planta.

1. Registrar a entrada com o HUD visível. Sem mover o personagem, identificar a cama, a passagem para a área lateral e o ponto de saída. Registrar a primeira hesitação de um jogador sem roteiro.
2. Comparar uma planta com divisória recuada e vão alinhado à área de circulação. Dar função ao espaço lateral com os móveis já desbloqueados. Preservar as diferenças entre casa inicial, quarto ampliado e cozinha da M12.
3. Separar o piso da mobília pelo valor das cores, reduzir a repetição das tábuas e conferir sombras de contato nos pés dos móveis. Alinhar a soleira com o vão da fachada e o destino do toque. Usar arte original PixelLab conforme as diretrizes do projeto.
4. Com os dois protagonistas, ir da varanda à cama e voltar por toque e analógico. Testar os cantos da divisória, dormir, recarregar e conferir a passagem em cada reforma. Verificar que o aviso de ação corresponde ao objeto ao alcance.
5. Anexar antes e depois no mesmo enquadramento a 1×, de dia e à noite, em 16:9 e 19,5:9. Separar prova visual, teste de circulação e validação física no S23. A rota da broa não comprova a qualidade da casa.

## Como jogar

1. Desça da varanda. A faixa de terra entre a pedra e a primeira fileira leva à horta. Com a mão livre, toque na terra fora de alcance para ir até lá. De perto prevalece a interação com o plantio.
2. Siga à direita e passe pela porteira. No galinheiro, a parte alta da porta humana dá acesso aos ninhos. Embaixo fica a coleta. O cocho ocupa as duas casas seguintes. A portinhola da direita é a saída das aves. O toque nessa rampa não transporta a pessoa para o interior.
3. Compre as sementes na mercearia e cultive o milho. No moinho do Ribeirão, a leste, leve três milhos à moega central. Depois de 30 minutos de jogo, retire dois fubás no ensaque à direita. A medida na bica indica moagem e a saca aparece ao terminar.
4. Volte pelo caminho da vila até a padaria da praça. Passe pelo vão do balcão e leve o fubá ao forno recuado. A pá e a luz identificam a atividade. O cesto sinaliza a retirada. Venda a broa no lado oeste da feira e volte pela varanda.

Com a mão, toque na soleira para percorrer a entrada ou saída. Uma rota traçada para o chão ignora portais intermediários. Tocar na moega, na saída de fubá ou no forno de longe apenas aproxima. Use novo toque ao alcance ou A. Interrompa a caminhada com o analógico. A partida conserva as receitas, os horários e os estoques.

## Escolha da fachada

A comparação com a casa foi feita no ponto (18,8). No ensaio antigo, uma faixa de cumeeira ainda deixava o telhado vermelho sem fiadas e a frente plana. Mantivemos a Casa das Poedeiras integrada na produção, com telhas, frontão, fundação e duas aberturas diferentes. A versão de 92 × 67 e os estados de obra e ampliação de 96 × 68 são originais PixelLab já inventariados. A madeira escura ainda reduz a separação da porta humana ao anoitecer. A revisão visual permanece aberta.

| Relógio | Ensaio antigo, fora do jogo | Produção com quatro vagas | Abrigo com seis | Alpendre com oito |
|---|---|---|---|---|
| 10h10 | ![cumeeira](producao/m05/ensaio/terreiro610.png) | ![base](producao/m05/depois/terreiro610.png) | ![abrigo](producao/m05/depois/abrigo610.png) | ![completo](producao/m05/depois/ampliado610.png) |
| 17h30 | ![cumeeira](producao/m05/ensaio/terreiro1050.png) | ![base](producao/m05/depois/terreiro1050.png) | ![abrigo](producao/m05/depois/abrigo1050.png) | ![completo](producao/m05/depois/ampliado1050.png) |

O ensaio veio da árvore preservada, com outros elementos históricos. A base comparável abaixo é sempre 350d81b9. O cocho sumia sob a ampliação porque os dois desenhos compartilhavam a ordem de profundidade. Um pixel a mais na ordenação, compensado no deslocamento local, preserva desenho, alcance e apoio. A luz acompanha a fachada entregue e apaga durante a obra. No abrigo, a primeira e a segunda melhorias agora acrescentam travessas distintas.

## Antes e depois

Capturas diretas com `tools/vistas_m05.gd` em 576 × 270, HUD ativo e céu limpo. A câmera espera o fim do escurecimento da transição. O clique abre o PNG original a 1×. As duas últimas linhas de atividade usam `tools/fachadas_oficios.gd`.

| Lugar | Antes 10h10 | Depois 10h10 | Antes 21h | Depois 21h |
|---|---|---|---|---|
| Varanda e horta | ![Varanda e horta antes](producao/m05/antes/varanda610.png) | ![Varanda e horta depois](producao/m05/depois/varanda610.png) | ![Varanda e horta antes](producao/m05/antes/varanda1260.png) | ![Varanda e horta depois](producao/m05/depois/varanda1260.png) |
| Casa inicial | ![Casa inicial antes](producao/m05/antes/lar610.png) | ![Casa inicial depois](producao/m05/depois/lar610.png) | ![Casa inicial antes](producao/m05/antes/lar1260.png) | ![Casa inicial depois](producao/m05/depois/lar1260.png) |
| Portas | ![Portas antes](producao/m05/antes/terreiro610.png) | ![Portas depois](producao/m05/depois/terreiro610.png) | ![Portas antes](producao/m05/antes/terreiro1260.png) | ![Portas depois](producao/m05/depois/terreiro1260.png) |
| Primeira ampliação | ![Primeira ampliação antes](producao/m05/antes/abrigo610.png) | ![Primeira ampliação depois](producao/m05/depois/abrigo610.png) | ![Primeira ampliação antes](producao/m05/antes/abrigo1260.png) | ![Primeira ampliação depois](producao/m05/depois/abrigo1260.png) |
| Cocho e alpendre | ![Cocho e alpendre antes](producao/m05/antes/ampliado610.png) | ![Cocho e alpendre depois](producao/m05/depois/ampliado610.png) | ![Cocho e alpendre antes](producao/m05/antes/ampliado1260.png) | ![Cocho e alpendre depois](producao/m05/depois/ampliado1260.png) |
| Ninhos e cocho | ![Ninhos e cocho antes](producao/m05/antes/aviario610.png) | ![Ninhos e cocho depois](producao/m05/depois/aviario610.png) | ![Ninhos e cocho antes](producao/m05/antes/aviario1260.png) | ![Ninhos e cocho depois](producao/m05/depois/aviario1260.png) |
| Poleiros ampliados | ![Poleiros ampliados antes](producao/m05/antes/poleiro610.png) | ![Poleiros ampliados depois](producao/m05/depois/poleiro610.png) | ![Poleiros ampliados antes](producao/m05/antes/poleiro1260.png) | ![Poleiros ampliados depois](producao/m05/depois/poleiro1260.png) |
| Ribeirão | ![Ribeirão antes](producao/m05/antes/ribeirao610.png) | ![Ribeirão depois](producao/m05/depois/ribeirao610.png) | ![Ribeirão antes](producao/m05/antes/ribeirao1260.png) | ![Ribeirão depois](producao/m05/depois/ribeirao1260.png) |
| Moega | ![Moega antes](producao/m05/antes/moinho610.png) | ![Moega depois](producao/m05/depois/moinho610.png) | ![Moega antes](producao/m05/antes/moinho1260.png) | ![Moega depois](producao/m05/depois/moinho1260.png) |
| Praça | ![Praça antes](producao/m05/antes/pracinha610.png) | ![Praça depois](producao/m05/depois/pracinha610.png) | ![Praça antes](producao/m05/antes/pracinha1260.png) | ![Praça depois](producao/m05/depois/pracinha1260.png) |
| Vitrine e forno | ![Vitrine e forno antes](producao/m05/antes/padaria610.png) | ![Vitrine e forno depois](producao/m05/depois/padaria610.png) | ![Vitrine e forno antes](producao/m05/antes/padaria1260.png) | ![Vitrine e forno depois](producao/m05/depois/padaria1260.png) |
| Soleira térrea | ![Soleira térrea antes](producao/m05/antes/teo610.png) | ![Soleira térrea depois](producao/m05/depois/teo610.png) | ![Soleira térrea antes](producao/m05/antes/teo1260.png) | ![Soleira térrea depois](producao/m05/depois/teo1260.png) |
| Toras laterais | ![Toras laterais antes](producao/m05/antes/bento610.png) | ![Toras laterais depois](producao/m05/depois/bento610.png) | ![Toras laterais antes](producao/m05/antes/bento1260.png) | ![Toras laterais depois](producao/m05/depois/bento1260.png) |

| Atividade | Antes | Depois | Antes da retirada | Depois da revisão |
|---|---|---|---|---|
| Moinho | ![giro](producao/m05/antes/giro_1x.png) | ![giro](producao/m05/depois/giro_1x.png) | ![descarga](producao/m05/antes/descarga_1x.png) | ![descarga](producao/m05/depois/descarga_1x.png) |
| Padaria | ![assando](producao/m05/antes/assando_1x.png) | ![assando](producao/m05/depois/assando_1x.png) | ![fornada](producao/m05/antes/fornada_1x.png) | ![fornada](producao/m05/depois/fornada_1x.png) |

[Varanda 2×](producao/m05/rota/varanda_2x.png) · [Moinho 2×](producao/m05/rota/moinho_2x.png) · [Padaria 2×](producao/m05/rota/padaria_2x.png) · [Balcão](producao/m05/rota/lucia_balcao.png) · [Mesa de Teo](producao/m05/rota/teo_mesa.png) · [Galpão](producao/m05/rota/teo_galpao.png) · [Bancada de Bento](producao/m05/rota/bento_bancada.png)

## Provas no Godot 4.6.3

- `percurso_m05.gd` acompanhou uma carreira em História com o protagonista e outra em Vida livre com a protagonista, cada uma por toque e analógico. Foram quatro execuções desde a criação, sem injetar a produção. O teste chama a compra da simulação na loja. Com 250 moedas no início, gastou 140 nas sementes. Colheu 3 milhos no dia 7, moeu, assou, vendeu por 360 e recebeu 40 pela missão. Ao reabrir havia 590 moedas e nenhuma broa. Testou cancelamento, mochila no limite em cópia isolada, dupla ação nos quatro postos, reentrada e 50 destinos.
- Nas execuções sem janela houve 2.631 amostras de movimento por toque, 13 recargas e 2.346 amostras por analógico, 9 recargas. Mais seis noites por partida. Erro máximo de apoio de 0,5 px. A gravação renderizada por toque teve uma amostra e um toque a mais.
- `vila_m05.gd` repetiu as quatro combinações. Oito entradas, oito saídas e cinco recargas por percurso. Houve compra, desistência, espera pela chegada de Teo, conversa, alcova, galpão e volta à oficina. Quando dois pés livres dividiam a célula (48,10), Teo parava às 14h50. Agora só pode se afastar se não interceptar o jogador. A reserva das outras pessoas permanece. Toras de Bento e base térrea de Teo preservadas.
- `soleiras_m05.gd` verificou 17 salas, 144 trocas e seis recusas. A saída por toque também funciona ao encontrar uma loja fechada. `varanda_mm40b.gd` passou 39 verificações. Quatro rotas M04 foram repetidas. Os controles são eventos simulados, distintos de toque em aparelho.

### Anexos e ruína

O ensaio `tools/anexos_m05.gd` passou no Godot 4.6.3 headless com os dois avatares. Nas nove plantas, 558 das 558 células livres têm ligação com a entrada sem usar a saída como atalho. A conta estática inclui soleiras, exclui sólidos e desconsidera moradores em movimento.

| Imóvel | Grade | Livres ligadas | Volta à rua | Uso conferido |
|---|---:|---:|---|---|
| Tinturaria | 19×10 | 47 | 101,42 | Semear uma flor |
| Galpão de secagem | 18×10 | 65 | 85,42 | Pendurar as hastes |
| Casa de trançado | 21×10 | 63 | 73,48 | Terminar a faixa |
| Casa de Apicultura | 16×11 | 66 | 98,10 | Extrair dois favos e envasar o mel |
| Casa de Cura | 17×11 | 69 | 109,19 | Escaldar e abafar na arca |
| Casa das Mudas | 18×12 | 83 | 30,59 | Plantar a estaca e irrigar na cisterna |
| Entreposto | 20×12 | 91 | 82,16 | Pesar e despachar por 165 moedas |
| Estufa de mudas | 14×10 | 30 | 6,33 | Plantar nabo em vaso no lote sul A |
| Celeiro | 15×10 | 44 | 8,33 | Transferir três rações ao silo no lote sul A |

Foram 26 interações de serviço, 18 reconstruções de save em memória, 36 trocas de área e 2.430 quadros de movimento. O teste prepara o histórico e os insumos junto à entrada, avança o relógio na extração do mel, usa o planejador de toque para caminhar, aciona o comando da simulação e valida o estado após recarregar e sair. A estufa e o celeiro usam cenários separados. A prova mede acessos e efeitos locais. A progressão do milho à venda tem ensaio próprio desde a criação da carreira.

Na travessa ao norte da mercearia, a ruína oferece o painel da reforma com trava de dia mínimo no primeiro dia. Durante a obra avisa o prazo. Pronta, a Casa de Beneficiamento atende na rua, sem portal de interior. Os dois avatares retornaram nos três estados sem débito pela consulta. O sobrado com escada interna é uma proposta da [diretriz](DIRETRIZES_YAN_ARQUITETURA_GEOGRAFIA.md). Não há segundo pavimento cadastrado no mapa de produção.

## Procedência

Os nove [recibos do ensaio](../ledger/ensaio_rocal/README.md) esclarecem os 9 créditos já incluídos em CONC_001. O histórico registra 455,6 → 446,6. Nenhuma dessas peças foi promovida. Saldo vivo nesta rodada de 156,6 e custo novo zero. O telhado do moinho usa a superfície da melaria e o esteio do moinho. A medida, as pás e o luzeiro são do acervo ativo. Luz e oclusão são calculadas sobre os próprios sprites.

O ZIP contém 83 imagens. Para as divisórias e os recuos foram abertos 02, 05, 08, 11, 35 e 41. Para a vista do trabalho e as proporções, 03, 13, 24, 51, 52, 62, 67 e 83. A casa da imagem 03 orienta a leitura à distância e a 51 separa descanso e alimentação. Os planos do forno e da moega continuam distintos. Referências comerciais não foram enviadas a geradores nem incluídas no jogo. [Jornada](REFERENCIA_JORNADA.md#vila) e [levantamento anterior da Wiki](DIRETRIZ_PERMANENTE_STARDEW_WIKI_IMAGENS.md) usados em conjunto. Nesta instância o proxy negou com 403 [edifícios](https://stardewvalleywiki.com/Category:Building_images), [vila](https://stardewvalleywiki.com/Category:Pelican_Town_images) e [carpintaria](https://stardewvalleywiki.com/Carpenter%27s_Shop).

## Soleiras dos anexos

A verificação final de `tools/vistas_anexos_m05.gd` compara as caixas visíveis dos dois rótulos com o personagem e cada célula da saída. Foram 36 pares com a mesma câmera. As interseções caíram de 14 para zero por avatar. A contagem inclui duas células de uma mesma soleira quando um rótulo cobria ambas. Os botões de toque mantiveram o tamanho. Em Secagem e Trançado, que já usavam a faixa superior, a imagem se manteve.

| Serviço | Antes e depois às 10h10 | Antes e depois às 21h | Segundo avatar |
|---|---|---|---|
| Tinturaria | [antes](producao/m05/anexos/antes/tinturaria610.png) → [depois](producao/m05/anexos/depois/tinturaria610.png) | [antes](producao/m05/anexos/antes/tinturaria1260.png) → [depois](producao/m05/anexos/depois/tinturaria1260.png) | dia [antes](producao/m05/anexos/antes_m/tinturaria610.png) → [depois](producao/m05/anexos/depois_m/tinturaria610.png) · noite [antes](producao/m05/anexos/antes_m/tinturaria1260.png) → [depois](producao/m05/anexos/depois_m/tinturaria1260.png) |
| Secagem | [antes](producao/m05/anexos/antes/secagem610.png) → [depois](producao/m05/anexos/depois/secagem610.png) | [antes](producao/m05/anexos/antes/secagem1260.png) → [depois](producao/m05/anexos/depois/secagem1260.png) | dia [antes](producao/m05/anexos/antes_m/secagem610.png) → [depois](producao/m05/anexos/depois_m/secagem610.png) · noite [antes](producao/m05/anexos/antes_m/secagem1260.png) → [depois](producao/m05/anexos/depois_m/secagem1260.png) |
| Trançado | [antes](producao/m05/anexos/antes/trancado610.png) → [depois](producao/m05/anexos/depois/trancado610.png) | [antes](producao/m05/anexos/antes/trancado1260.png) → [depois](producao/m05/anexos/depois/trancado1260.png) | dia [antes](producao/m05/anexos/antes_m/trancado610.png) → [depois](producao/m05/anexos/depois_m/trancado610.png) · noite [antes](producao/m05/anexos/antes_m/trancado1260.png) → [depois](producao/m05/anexos/depois_m/trancado1260.png) |
| Apiário | [antes](producao/m05/anexos/antes/apiario610.png) → [depois](producao/m05/anexos/depois/apiario610.png) | [antes](producao/m05/anexos/antes/apiario1260.png) → [depois](producao/m05/anexos/depois/apiario1260.png) | dia [antes](producao/m05/anexos/antes_m/apiario610.png) → [depois](producao/m05/anexos/depois_m/apiario610.png) · noite [antes](producao/m05/anexos/antes_m/apiario1260.png) → [depois](producao/m05/anexos/depois_m/apiario1260.png) |
| Cura | [antes](producao/m05/anexos/antes/cura610.png) → [depois](producao/m05/anexos/depois/cura610.png) | [antes](producao/m05/anexos/antes/cura1260.png) → [depois](producao/m05/anexos/depois/cura1260.png) | dia [antes](producao/m05/anexos/antes_m/cura610.png) → [depois](producao/m05/anexos/depois_m/cura610.png) · noite [antes](producao/m05/anexos/antes_m/cura1260.png) → [depois](producao/m05/anexos/depois_m/cura1260.png) |
| Mudas | [antes](producao/m05/anexos/antes/estufim610.png) → [depois](producao/m05/anexos/depois/estufim610.png) | [antes](producao/m05/anexos/antes/estufim1260.png) → [depois](producao/m05/anexos/depois/estufim1260.png) | dia [antes](producao/m05/anexos/antes_m/estufim610.png) → [depois](producao/m05/anexos/depois_m/estufim610.png) · noite [antes](producao/m05/anexos/antes_m/estufim1260.png) → [depois](producao/m05/anexos/depois_m/estufim1260.png) |
| Despacho | [antes](producao/m05/anexos/antes/entreposto610.png) → [depois](producao/m05/anexos/depois/entreposto610.png) | [antes](producao/m05/anexos/antes/entreposto1260.png) → [depois](producao/m05/anexos/depois/entreposto1260.png) | dia [antes](producao/m05/anexos/antes_m/entreposto610.png) → [depois](producao/m05/anexos/depois_m/entreposto610.png) · noite [antes](producao/m05/anexos/antes_m/entreposto1260.png) → [depois](producao/m05/anexos/depois_m/entreposto1260.png) |
| Estufa | [antes](producao/m05/anexos/antes/estufa610.png) → [depois](producao/m05/anexos/depois/estufa610.png) | [antes](producao/m05/anexos/antes/estufa1260.png) → [depois](producao/m05/anexos/depois/estufa1260.png) | dia [antes](producao/m05/anexos/antes_m/estufa610.png) → [depois](producao/m05/anexos/depois_m/estufa610.png) · noite [antes](producao/m05/anexos/antes_m/estufa1260.png) → [depois](producao/m05/anexos/depois_m/estufa1260.png) |
| Silo | [antes](producao/m05/anexos/antes/celeiro610.png) → [depois](producao/m05/anexos/depois/celeiro610.png) | [antes](producao/m05/anexos/antes/celeiro1260.png) → [depois](producao/m05/anexos/depois/celeiro1260.png) | dia [antes](producao/m05/anexos/antes_m/celeiro610.png) → [depois](producao/m05/anexos/depois_m/celeiro610.png) · noite [antes](producao/m05/anexos/antes_m/celeiro1260.png) → [depois](producao/m05/anexos/depois_m/celeiro1260.png) |

![Saída da tinturaria antes](producao/m05/anexos/antes/tinturaria610.png)
![Saída da tinturaria depois](producao/m05/anexos/depois/tinturaria610.png)

### Duas proporções de tela

Em `tools/vistas_anexos_m05.gd`, use `M05_LARGURA=480` para 16:9 e `M05_LARGURA=585` para 19,5:9. A altura é de 270 pixels. O padrão é 576 × 270 para reproduzir a prancha anterior. Cada execução usa uma pasta própria em `COSTA_OUT`, com `ROTA_AVATAR=feminino` ou `masculino`. Nos nove anexos, em duas luzes, 72 inspeções adicionais com o Godot desktop ficaram sem interseção dos rótulos com as saídas ou o corpo. São quadros de inspeção, com personagens posicionados. As provas de deslocamento são as rotas separadas acima.

| Local | 16:9 | 19,5:9 |
|---|---|---|
| Tinturaria · 10h10 | ![Tinturaria compacta](producao/m05/telas/tinturaria480.png) | ![Tinturaria larga](producao/m05/telas/tinturaria585.png) |
| Entreposto · 21h | ![Entreposto compacto](producao/m05/telas/entreposto480.png) | ![Entreposto largo](producao/m05/telas/entreposto585.png) |

[Log das medidas de tela](producao/m05/telas/verificacao.txt)
