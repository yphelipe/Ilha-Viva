# MM43J | Coleta, alimentação e incubação

13 de dezembro de 2026 · Ilha Viva · YNOVIQ Studios

A [correção d422e0e](https://github.com/yphelipe/Ilha-Viva/commit/d422e0e6576993ce4848fc7cbb781393efb6634d) parte da MM42 `da57fb8`. A equipe de arte recebeu esse commit para integração na MM44 após fechar a MM43. O teste local não incluiu as duas imagens em avaliação na MM43.

## O que o jogador percebe

Na porta do galinheiro, a ação do botão A muda assim que o jogador pega os ovos. Se as aves têm fome, a próxima ação oferece ração. Se estão alimentadas e há vaga, a próxima ação coloca um ovo para chocar. Na MM42, um segundo toque após 100 ms consumiu ração. Outro toque logo após a refeição iniciou a incubação. A simulação aceitou as duas ordens porque a primeira já tinha terminado.

A correção evita uma segunda operação de manejo no mesmo alvo por 0,30 segundo após o sucesso. A regra vale na mesma partida, local e dia. O personagem pode andar e mudar de ferramenta durante esse intervalo. Com 0,35 segundo entre as ordens, o teste confirmou a alimentação intencional. O intervalo é uma escolha de implementação e ainda precisa de avaliação em aparelho físico.

A confirmação informa quantos ovos ou laranjas entraram na mochila. A placa distingue o galinheiro vazio, os pintinhos alimentados e o ovo no ninho. Quando há apenas pintinhos alimentados, a mensagem do cocho acompanha a ração visível.

## Evidência

Os testes usaram Godot 4.7.2 em Linux sem janela. Foram 22 execuções locais com armazenamento isolado. As falhas de toque e das mensagens foram reproduzidas na base antes da correção. Após a mudança, todas as execuções terminaram sem erro.

| Ensaio | Resultado |
|---|---|
| Controles por toque | 137 verificações. Coleta de dois ovos sem alimentar por engano. Uma alimentação deliberada sem iniciar incubação por repetição. |
| Conservação e recarga | 120 verificações. Com espaço para uma unidade, o lote de duas fica intacto na árvore ou no ninho. Ao liberar espaço, a coleta entra uma vez. |
| Crias | 34 verificações. Cocho e porta refletem o estado de uma criação sem adultas. |
| Partidas de outono | As duas origens chegaram ao dia 69 com dois ovos. A ferramenta confirmou a recarga, o estoque e a noite de crescimento do nabo. |
| Pomar | 12 árvores, 47 aproximações livres em 48. O galinheiro ocupa o lado oeste da primeira. As 12 copas atenuaram a imagem na passagem por trás. |
| Simulação prolongada | 336 dias por perfil na partida ativa, casual e diversificada. O teste avalia estabilidade e economia. A diversão ainda depende de jogadores. |

O carregamento recusa datas de coleta impossíveis e quantidades fracionárias de aves alimentadas antes de alterar a partida aberta. O formato de gravação foi preservado. Um arquivo antigo sem histórico de flores segue válido. O teste MM03 agora usa o dia da partida para registrar a coleta, pois a amostra anterior colocava o dia 3 em uma partida do dia 1. Há cobertura negativa separada para datas futuras.

## Como repetir

Depois da importação do projeto no Godot, rode `python3 tools/qa_quintal.py` em Linux. Para comparar em série, use `--jobs 1`. Cada percurso deve comprovar o personagem correto e o dia seguinte. Mantenha a [verificação completa do GitHub](https://github.com/yphelipe/Ilha-Viva/actions/runs/49113307990), a avaliação em cena e o teste físico de Android separados desta checagem local.

Antes de liberar uma versão, testar no aparelho a distância entre os toques, a leitura da confirmação em movimento, a saída e o retorno do aplicativo e as duas artes avaliadas na mesma câmera.
