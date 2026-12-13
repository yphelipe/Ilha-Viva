# MM40 | Da porta de casa ao terreiro

13 de dezembro de 2026 · YNOVIQ Studios · Godot 4.6.3 · Candidata de jogo

[APK ARM64 validado no Android 15](https://github.com/yphelipe/Ilha-Viva/actions/runs/49095722885/artifacts/16668547267) · [Fotos e registros Android](https://github.com/yphelipe/Ilha-Viva/actions/runs/49095722885/artifacts/16669235206) · [Vídeo de 25,9 s](evidencias/mm40/partida.mp4) · [Escala nativa](evidencias/mm40/depois/escala.png) · [GDD](GDD_FAZENDA.md) · [Registros locais](evidencias/mm40/ensaios.txt)

O vídeo segue o personagem da casa ao cocho, ao pomar, à terra e à lagoa. A porta da esquerda serve para o manejo e a abertura baixa da direita acompanha as aves. Para abrir a porteira a partir da trilha, fique em (18,10), selecione a mão e toque a peça à direita. Para contornar, desça uma casa. A primeira entrega a Lúcia pode acontecer já no sexto dia.

## A mesma câmera

| Estado às 11h15, com sol | MM39B | MM40 |
|---|---|---|
| Dia 1, vazio | [![Antes](evidencias/mm40/antes/inicio.png)](evidencias/mm40/antes/inicio.png) | [![Depois](evidencias/mm40/depois/inicio.png)](evidencias/mm40/depois/inicio.png) |
| Dia 11, 40 cultivos | [![Antes](evidencias/mm40/antes/primavera.png)](evidencias/mm40/antes/primavera.png) | [![Depois](evidencias/mm40/depois/primavera.png)](evidencias/mm40/depois/primavera.png) |
| Dia 68, 40 cultivos | [![Antes](evidencias/mm40/antes/outono.png)](evidencias/mm40/antes/outono.png) | [![Depois](evidencias/mm40/depois/outono.png)](evidencias/mm40/depois/outono.png) |
| Marcha com controles, Godot Linux | [![Antes](evidencias/mm40/antes/controle.png)](evidencias/mm40/antes/controle.png) | [![Depois](evidencias/mm40/depois/controle.png)](evidencias/mm40/depois/controle.png) |

As três primeiras linhas vêm de [fazenda_mm36.gd](../tools/fazenda_mm36.gd), com safras preparadas, foco (288,162), 1152 × 648. A última linha usa 1170 × 540, Vida livre e a mesma marcha em ambas as revisões. O vídeo é uma partida automatizada do Godot Linux com controles, sem áudio, sem cortes nem saltos de dia. O [roteiro](../tools/partida_mm40.gd) prepara o dia 68, sol, duas aves por alimentar, duas cargas de água e o personagem dentro da casa. A simulação avança 50 ms por quadro. Os 20 quadros por segundo do arquivo são a velocidade de reprodução.

## O que mudou em cena

[Antes de ampliar](evidencias/mm40/depois/base.png) · [Após a entrega](evidencias/mm40/depois/ampliado.png) · [Chuva](evidencias/mm40/depois/chuva.png) · [Cocho](evidencias/mm40/depois/cocho.png) · [Editor](evidencias/mm40/depois/cultivo.png)

O cocho conserva as duas casas de alimentação. A porta humana conserva a prioridade dos ovos, o acesso à chocadeira e as ações anteriores. A portinhola fica escura enquanto há aves fora e fecha quando todas se recolhem. A rampa e o beiral usam regiões de texturas ativas montadas ao criar o mundo. O último teste de compra acrescentou duas vagas e cobriu a baia. Não há novo interior de galinheiro. Aves saem e voltam pelo ponto (21,8). Os dados de produção sobrevivem à recarga, mas o bando reconstrói as posições e rotas. No teste, a gravação foi feita com ave andando e dois ovos disponíveis.

[Pomar por trás](evidencias/mm40/depois/pomar_2.png) · [Lateral](evidencias/mm40/depois/pomar_3.png) · [Frente](evidencias/mm40/depois/pomar_4.png)

A [medição do pomar](MM39B_POMAR.md) motivou separar sombra e pé. A versão preserva a colisão, o calendário, os IDs e os dois estados das árvores adultas. Remove o espelhamento e varia discretamente o tom por ID. A flor 101_1 passou de (31,4) para (32,5). O [teste](../tools/pomar_mm40.gd) encontrou 47 dos 48 lados livres. O oeste de pomar0 toca o galinheiro. As 12 copas atenuaram por trás. As 29 flores foram colhidas e recarregadas.

![Conversa de Lúcia](evidencias/mm40/depois/pedido.png)

[Reencontro](evidencias/mm40/depois/reencontro.png) · [Colheita na mercearia](evidencias/mm40/depois/lucia.png)

A [semana](../tools/semana_mm40.gd) usa o calendário e as ações do jogo, posicionando o personagem nos postos. Cinco nabos plantados, água buscada na lagoa, quatro noites, colheita no dia 5, um nabo remetido e quatro reservados. A remessa rendeu 40. A oferta do dia 6 rendeu 224 de ouro e amizade. Houve recarga antes e depois, sem segundo pagamento. O dia 7 conservou a memória. O [teste de interface](../tools/balcao_mm40.gd) acionou Guardar e depois Entregar sobre uma partida preparada. A [análise da MM30](MM30_MEMORIA_E_ENGENHARIA_REVERSA.md) orientou a fala específica, que respeita a feira e conversas especiais.

## Circulação e controles

Cinco peças físicas em (19,9), (19,12), (20,12), (25,10) e (25,11) retiram cinco das 4.050 células iniciais do guia. A porteira fechada retira mais uma. Com ela aberta são 4.045, fechada são 4.044. Permanecem os cinco pontos isolados e sete soleiras fora da busca. Na feira, o morador ocupa (57,21). A caminhada terminou na posição de conversa (56,21), com 49 passos em cada sentido, recarga e desvio de quatro passos com a porteira fechada. A recarga retirou pés antigos das seis novas pegadas.

| Destino | Diário da Foz | Entrada do rancho | Entrada do pomar | Rancho | Foz | Pomar |
|---|---:|---:|---:|---:|---:|---:|
| Passos em cada ensaio | 63 | 72 | 61 | 73 | 62 | 50 |

O [ensaio da costa](../tools/base_costa_mm39.gd) repetiu as seis caminhadas em sol, chuva, feira, aves em trânsito e porteira aberta. O cenário padrão mantém a porteira fechada. As quatro rotas da MM38 somaram 806 passos. A Volta da Lua mantém o barco de Teo e A tabuleta da feira mantém o caixote de Lúcia. O teste de solo cobriu arrasto, cancelamento, diagonal, toque duplo, mudança de ferramenta, virada, pés imóveis no contato e rega repetida. Falta a rotação física da tela durante o gesto.

## Android 15 · API 35

[Execução Android](https://github.com/yphelipe/Ilha-Viva/actions/runs/49095722885) · [Abertura e percurso em texto](evidencias/mm40/android.txt) · [CI do jogo](https://github.com/yphelipe/Ilha-Viva/actions/runs/49095722904)

O ZIP do APK validado contém Fazenda.apk de depuração com ID isolado `com.ynoviq.fazenda.quintal40`. SHA-256 do APK dentro do ZIP, calculado antes da instalação no emulador, `b81ded873f88269b9f34e75cf52466cc20279afe2ee35585f6095b616cc7044a`. O aparelho virtual Pixel 5 x86_64 anunciou suporte arm64-v8a. A execução confirmou o quadro de abertura e o percurso em Vida livre. O slot continha um nabo regado em (7,12), energia 93, água 15 e linhas de piso [73,72,72,72,72,72]. As aberturas também passaram. O percurso emulado não inclui a semana toda.

Compare [a fazenda da base](evidencias/mm39b/fazenda.png) e [a edição da base](evidencias/mm39b/quintal_editado.png) com fazenda.png e quintal_editado.png no [arquivo da MM40](https://github.com/yphelipe/Ilha-Viva/actions/runs/49095722885/artifacts/16669235206). A automação registra 1170 × 540. A execução anterior está em [MM39B](https://github.com/yphelipe/Ilha-Viva/actions/runs/49091852202). As medições abaixo descartam a primeira janela curta e informam os extremos das quatro janelas de marcha após a retomada.

| Android com renderização por software | Amostras por janela | Mediana | p95 |
|---|---:|---:|---:|
| MM39B | 26–27 | 129,16–131,99 ms | 137,64–161,45 ms |
| MM40 | 14–15 | 233,40–243,66 ms | 271,44–295,76 ms |

A MM40 demorou mais por quadro no emulador. As duas execuções registraram Linux Azure com KVM e o mesmo perfil de emulador, em jobs diferentes. As janelas da candidata têm menos de 24 medições. Os resultados são descritivos. A causa da diferença permanece em aberto. A queda observada exige acompanhamento em hardware fixo. O [relatório de conteúdo local](MM40_CONTEUDO_LOCAL.md) resulta de outra exportação do mesmo código, com assinatura própria de depuração. Seu hash é diferente. A execução Android também rodou auditar_conteudo_mm38.py e incluiu conteudo.md no arquivo de evidências.

## Medição local

[Marcha reproduzível](../tools/marcha_mm40.gd) em OpenGL, Mesa llvmpipe, Xvfb, VSync desligado, Godot 4.6.3, 1170 × 540. Foram descartados 30 quadros e medidos 240 por rodada. Cada rodada executou uma versão por vez. A segunda inverteu a ordem.

| Rodada | Versão | Quadro mediano | Quadro p95 | Atualização mediana | Atualização p95 |
|---|---|---:|---:|---:|---:|
| 1 | MM39B | 83,56 ms | 179,08 ms | 3,84 ms | 11,40 ms |
| 1 | MM40 | 67,87 ms | 156,77 ms | 3,45 ms | 10,43 ms |
| 2 | MM39B | 64,16 ms | 173,64 ms | 3,39 ms | 11,34 ms |
| 2 | MM40 | 67,76 ms | 183,11 ms | 3,61 ms | 10,36 ms |

Na rodada 1 a candidata foi mais rápida. Na rodada 2 foi 3,60 ms mais lenta na mediana e 9,47 ms no p95. Nenhuma versão se aproximou de 16,7 ms em software. A cena passou de 2.714 a 2.746 nós. A textura do chão manteve uma única instância em cada percurso. O sinal da diferença mudou com a ordem dos ensaios, portanto o resultado não demonstra ganho de desempenho.

O [microensaio de montagem](../tools/custo_mm40.gd) mediu três composições forçadas da textura e 101 chamadas para o recorte do cocho e a atualização da visão. As medianas da MM40 variaram entre 866 e 955 ms para compor o chão, 0,234 e 0,292 ms para recortar o cocho e 1,176 e 1,711 ms para atualizar a visão. Na MM39B os intervalos foram 860–1.080 ms, 0,145–0,178 ms e 0,682–0,918 ms. A composição usa a chave das linhas e superfícies. Os recortes só são criados na montagem. A largura da folha só é atualizada quando a porteira muda de estado. O custo medido da visão subiu. Falta atribuir essa variação em aparelho com GPU.

## Oclusão e regressões

Na revisão b1e44d6, a CI concluiu os dois jobs com sucesso, incluindo jogada completa, oclusão, interiores, desempenho, exportação e abertura do pacote. A versão intermediária agrupou os elementos de serviço para removê-los do interior da casa. A [CI dessa tentativa](https://github.com/yphelipe/Ilha-Viva/actions/runs/49094520894) identificou um segundo plano de ordenação por altura. A correção mantém as peças diretamente no mundo, cada uma com seu pé, e altera sua visibilidade na transição. O teste de oclusão original passou localmente em 995 grupos. A reprodução verifica as peças antes e depois da porta.

Os testes locais cobriram 2.944 verificações de apoio, 498 de animações, 2.314 de caminhos e 348 do HUD. Os verificadores de implantação, plantas, procedência, escala e composição passaram. Permanecem quatro entradas inferiores e uma não verificada na classificação do acervo. A revisão de arte é independente dos resultados técnicos.

## Reprodução e limites

A branch de trabalho parte de `a5d6347c3b8db19de0001781b0317f72eafc5e77`, que inclui `c063e19`. Jogo em `b1e44d6883527aa74b5d6358fca03c58cec2a538`. Os testes externos foram publicados separadamente em `bc07766` e `b32553d` e complementados na correção de oclusão. Para as partidas antigas foram usados oito arquivos da MM38 em `44ad9f8`, oito da MM39A em `455436b` e oito da MM39B com piso personalizado. O gerador da última série usa PISO_MM40=1 e LEGADO=gerar no projeto da base. Cada grupo exige uma pasta LEG_OUT separada. A leitura usa LEGADO=ler no projeto atual.

A consulta de saldo do PixelLab foi bloqueada pelo túnel HTTP 403. Sem chamadas pagas, sem mudanças no ledger, reserva 300. A composição G8 permanece candidata. Faltam a fachada inédita com ventilação e acabamento da família casa_d, a amostra de raiz curta, as três silhuetas maduras nos dois estados e a fase jovem de plantio. A casa, o interior aprovado e os quadros das ferramentas permaneceram intactos. A expansão da costa segue na fila. Faltam avaliação no S23, áudio em aparelho, observação humana da primeira semana e aprovação visual de Yan.

### Como repetir o percurso

Na raiz do projeto, use Godot 4.6.3 e uma tela virtual com OpenGL para os ensaios visuais. A pasta de saída abaixo é temporária. Os scripts de captura ficam fora do APK.

```bash
set -e
export QUINTAL_OUT="$(mktemp -d)"
export FOTO="$QUINTAL_OUT/controle.png"
export FILME="$QUINTAL_OUT/quadros"
mkdir -p "$FILME"
godot --headless --path godot --import
for caso in semana_mm40 retorno_mm40 pomar_mm40 base_costa_mm39 flores_mm39b aves_mm37; do
  timeout 120 godot --headless --path godot -s "$PWD/tools/$caso.gd"
done
for cenario in chuva feira aves aberta; do
  COSTA_MM40="$cenario" godot --headless --path godot -s "$PWD/tools/base_costa_mm39.gd"
done
for caso in fazenda_mm36 patio_mm40; do
  godot --path godot --resolution 1152x648 --audio-driver Dummy -s "$PWD/tools/$caso.gd"
done
for caso in balcao_mm40 marcha_mm40 custo_mm40 partida_mm40; do
  godot --path godot --resolution 1170x540 --audio-driver Dummy --disable-vsync -s "$PWD/tools/$caso.gd"
done
ffmpeg -framerate 20 -i "$FILME/%04d.png" -c:v libx264 -crf 17 -pix_fmt yuv420p -movflags faststart "$QUINTAL_OUT/partida.mp4"
```
