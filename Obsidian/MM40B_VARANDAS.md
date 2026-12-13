# MM40B | O que muda entre a casa e a lagoa

13 de dezembro de 2026 · Ilha Viva · YNOVIQ Studios · Godot 4.6.3

[APK ARM64 testado](https://github.com/yphelipe/Ilha-Viva/actions/runs/49099907487/artifacts/16670054614) · [Fotos e registros Android](https://github.com/yphelipe/Ilha-Viva/actions/runs/49099907487/artifacts/16669933821) · [Partida filmada](https://github.com/yphelipe/Ilha-Viva/actions/runs/49100120704/artifacts/16670077930) · [83 referências](MM40B_83_REFERENCIAS.md) · [Missão MM41](MM41_MISSAO_CODEX.md)

O principal contraste com as referências está na leitura do espaço. A porta precisa mostrar onde se trabalha, o chão precisa mostrar onde a enxada passou e a margem precisa convidar o jogador a se aproximar. A primeira entrega prioriza esses três usos do quintal.

## O que se vê na partida

| Momento | Antes | Depois |
|---|---|---|
| Outono com 40 cultivos, às 11h15 | [![MM40](evidencias/mm40/depois/outono.png)](evidencias/mm40/depois/outono.png) | [![MM40B](evidencias/mm40b/outono.png)](evidencias/mm40b/outono.png) |
| Confirmação de ração | [![MM40](evidencias/mm40/depois/cocho.png)](evidencias/mm40/depois/cocho.png) | [![MM40B](evidencias/mm40b/manejo.png)](evidencias/mm40b/manejo.png) |

A primeira linha usa foco fixo em (288,162) e imagens de 1152 × 648, sem interface. Na segunda linha, o ponto de ação é o mesmo, mas a posição das aves pode variar. A confirmação precisa informar a quantidade e o estado do cocho ao mesmo tempo. O teste confere se a ação atual é a ração para evitar uma captura prematura do texto da porteira.

A lateral da cerca reaproveita a madeira PixelLab. O poste permanece em pé e a direção das travessas acompanha a passagem. Aberta, a folha aparece junto ao poste do norte. A célula de desvio permanece utilizável. [Ensaio de fechamento e recarga](../tools/cerca_mm40b.gd) · [432 verificações de posicionamento dos avisos](../tools/rotulo_mm40b.gd).

## A mesma entrada às 22h30

| Iluminação local desligada na MM40B | Iluminação local ligada na MM40B |
|---|---|
| [![Controle](evidencias/mm40b/noite_sem_luz.png)](evidencias/mm40b/noite_sem_luz.png) | [![Luz da varanda](evidencias/mm40b/noite.png)](evidencias/mm40b/noite.png) |

[Manhã](evidencias/mm40b/dia.png) · [19h30](evidencias/mm40b/entardecer.png) · [25 verificações em cena](../tools/varanda_mm40b.gd)

O recorte de vidro acompanha o desenho e as cores de cada fachada. Um perfil radial compartilhado se soma à área da porta e da soleira. De dia, os dois efeitos ficam invisíveis. Ao entrar em sala, a iluminação exterior é suspensa. A mercearia fecha às 20h. O teste confirma que a janela da casa clareia, a soleira recebe luz e uma amostra da mata distante permanece igual. O ensaio com as luzes desligadas é um controle interno da MM40B.

## A primeira enxadada no APK

| Mira | Sulco seco |
|---|---|
| [![Mira](evidencias/mm40b/android/roca.png)](evidencias/mm40b/android/roca.png) | [![Sulco](evidencias/mm40b/android/lavrar.png)](evidencias/mm40b/android/lavrar.png) |
| Semente | Rega |
| [![Plantar](evidencias/mm40b/android/plantar.png)](evidencias/mm40b/android/plantar.png) | [![Regar](evidencias/mm40b/android/regar.png)](evidencias/mm40b/android/regar.png) |

No Android, o percurso de Vida livre abriu o mapa, selecionou a mercearia e voltou ao campo. O personagem alcançou a roça pelo analógico. A leitura do arquivo salvo confirmou um único nabo em (7,14), lavrado e molhado, 93 de energia, 15 de água e as seis linhas de piso [73,72,72,72,72,72]. [Saída de casa](evidencias/mm40b/android/fazenda.png) · [Edição de caminhos depois da rega](evidencias/mm40b/android/quintal_editado.png).

O [ensaio de lote](../tools/lote_mm40b.gd) prepara as expansões no modelo, posiciona o avatar em um vizinho livre de cada alvo e verifica o comando de lavrar. Começa em 60, passa a 70 e 80, depois recarrega a partida menor. Foram 270 verificações, incluindo as repetições. O editor continuou com 60 células. A trilha de dez posições cedeu lugar à ampliação e reapareceu ao retornar à partida menor. A textura original se recompôs com os mesmos bytes. O regador encheu nos quatro estados. Um plantio em (6,12) confirmou a retirada de uma só pedra e a persistência do nabo regado. Este ensaio mede acesso e consistência, sem simular 270 caminhadas.

## Leitura da água

| Outono | Inverno |
|---|---|
| [![Margem da lagoa](evidencias/mm40b/agua_lagoa_68.png)](evidencias/mm40b/agua_lagoa_68.png) | [![Gelo](evidencias/mm40b/agua_lagoa_91.png)](evidencias/mm40b/agua_lagoa_91.png) |

A amostra entre x=27 e 36, y=11 e 16 registrou 21 células de margem, 15 intermediárias e sete profundas. O [teste de água](../tools/agua_mm40b.gd) compara a coloração, o gelo e o retorno da água. Não há alteração de colisão, pescaria ou entrada na água. A margem mantém o traço dos arquivos PixelLab. A parte mais escura ajuda a situar o centro da lagoa.

## O que falhou e como foi verificado

1. A [primeira tentativa no Android](https://github.com/yphelipe/Ilha-Viva/actions/runs/49099072893) abriu o jogo, mas o gesto produziu uma única amostra de marcha de 640,88 ms. O avatar parou cedo e o teste recusou o slot vazio. A versão seguinte trocou as quatro luzes dinâmicas exteriores pelo perfil local. O percurso e a exigência do nabo foram preservados. A primeira inicialização da infraestrutura dessa nova revisão encontrou uma resposta 403 na atualização de pacotes do sistema. A repetição passou.
2. O script de captura encerrou com um recurso em uso após o último quadro. A revisão `d0c1ebb` parou os canais e aguardou o descarte antes de sair. A nova execução produziu 518 quadros, com as cinco posições de destino atingidas e sem o erro de encerramento.
3. A análise sazonal somava o relógio e a barra de ferramentas à área de tons quentes. O quadro completo do campo registrou 374.005 pixels quentes no outono e 189.201 no degelo, razão 1,98. O [teste corrigido](../tools/check_capturas_mm26.py) registra os totais e exclui da razão apenas as duas placas fixas, em todas as regiões e estações. O limite continua acima de duas vezes. Passou a exigir também que mais de 15% da tela mude de verde na primavera para quente no outono nas mesmas coordenadas. A contagem de água segue usando a tela inteira.

| Cena | Quentes no outono sem placas | Quentes no degelo sem placas | Razão | Verde que virou quente |
|---|---:|---:|---:|---:|
| Campo | 353.592 | 169.678 | 2,08 | 179.559 |
| Lagoa | 311.391 | 133.392 | 2,33 | 175.682 |
| Lago | 201.407 | 81.503 | 2,47 | 118.676 |
| Fonte | 214.600 | 61.013 | 3,52 | 149.028 |

Os números acima foram medidos com o método revisto nas [capturas da execução anterior](https://github.com/yphelipe/Ilha-Viva/actions/runs/49100120704/artifacts/16670825882). A troca deliberada da foto de outono pela de degelo foi rejeitada. O mesmo ocorreu ao substituir o gelo da lagoa pela água descongelada. A análise só se aplica às capturas padronizadas de 1170 × 540 com o HUD nessa posição.

## Reproduzir e retomar

A base vem de `70d875b`. A revisão do Android é `bf0f2bc`. A pasta godot tem a mesma árvore Git em `bf0f2bc`, `d0c1ebb` e `7328a57`. Os dois últimos commits só mudam testes e infraestrutura. [Execução Linux e segunda exportação](https://github.com/yphelipe/Ilha-Viva/actions/runs/49100919424). Para a instalação, preferir o artefato do ensaio Android no início deste documento.

- O APK tem 34.556.115 bytes. Assinaturas v2 e v3 válidas com chave de depuração. A verificação local de integridade e o registro do Android coincidem em SHA-256 `47e6cded7f2c9edd3850d4eadce43b9cb6f5912e615be658af26fcbb62415b51`. [Composição detalhada](MM40B_PESO.md).
- A instalação de teste usa `com.ynoviq.fazenda.varanda40b`. Instala separadamente da MM40 e mantém a partida antiga naquele aplicativo. As duas introduções foram executadas em sessões próprias no emulador Android 15, com conferência do avatar e da carreira salvos.
- As quatro janelas longas de marcha no emulador tiveram entre 27 e 29 amostras por trecho. As medianas variaram entre 123,51 e 125,82 ms por quadro. Os percentis 95 variaram entre 136,24 e 148,41 ms. O ensaio em x86_64 com suporte ARM64 e renderização por software ainda é lento e não permite prever a taxa de quadros em um Galaxy S23. As execuções usaram máquinas diferentes e a troca de luz não foi isolada como causa exclusiva.
- O filme registra uma simulação preparada no dia 68, em passos de 50 ms, com sol e duas aves. A sequência vai da casa à porteira, ao cocho, ao pomar, à enxada e ao regador. São 25,9 s sem cortes nem áudio, 1170 × 540 a 20 quadros por segundo. Não mede desempenho em tempo real. SHA-256 do MP4 entregue `7ca0d5c1ec6a760c704be8cda6800fcd1fa7a3a2da1d0e3aaef9520aed6fe81a`.
- O HTML privado contém sete comparações, quatro momentos Android e os 83 arquivos de referência identificados na ordem original. Arte e som do APK coincidem por conteúdo com a MM40. Os materiais comerciais não foram importados. A rodada não consumiu créditos PixelLab. A consulta anterior ao serviço falhou e o saldo atual segue sem confirmação.

O telhado do galinheiro ainda perde volume ao lado da casa, as copas repetem o mesmo perfil e algumas pedras terminam sem ligação visual com o próximo caminho. A [missão MM41](MM41_MISSAO_CODEX.md) começa nessas três diferenças e exige avaliação na escala da partida antes de produzir variações.
