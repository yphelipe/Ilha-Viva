# MM40C | Passagem livre entre as galinhas

13 de dezembro de 2026 · Ilha Viva · Godot 4.6.3 · ARM64

[APK testado](https://github.com/yphelipe/Ilha-Viva/actions/runs/49102186568/artifacts/16671462764) · [Evidências Android 15](https://github.com/yphelipe/Ilha-Viva/actions/runs/49102186568/artifacts/16671592371) · [Testes de jogo](https://github.com/yphelipe/Ilha-Viva/actions/runs/49102186575) · [Conteúdo do APK](MM40C_PESO.md) · [Missão seguinte](MM41_MISSAO_CODEX.md)

A MM40C reúne [as mudanças visuais da MM40B](MM40B_VARANDAS.md) e a correção do primeiro passo ao tocar no chão. A pasta godot vem da revisão `7a0697fe2a2fb46d02b094e008fc18ba812a0af0`. O aplicativo de teste é `com.ynoviq.fazenda.passagem40c`. Mantém as versões anteriores separadas e não transfere automaticamente as partidas.

## Caminho até Lúcia

Na [execução que revelou o bloqueio](https://github.com/yphelipe/Ilha-Viva/actions/runs/49100919424), o personagem parou em (392, 154,9228) a caminho da praça. Uma galinha ocupava a parte inferior da mesma célula. As oito tentativas não encontraram uma saída direta. A distância para Lúcia impediu também o disparo do encontro. A moradora chegou à praça normalmente.

O ponto de alinhamento da célula (24,9) é (392,158). Forçar o retorno até ele colocaria o pé dentro da ave. A correção permite deslocar primeiro na horizontal até x=408 e depois descer até y=158, quando ambos os segmentos estão livres. Esse exemplo não é uma rota fixa. O algoritmo também testa outros vizinhos, considera a posição real das aves, verifica a pegada a cada passo de até um pixel por eixo e rejeita portas e células bloqueadas. A alteração se aplica ao planejamento do toque inicial e à recuperação da caminhada de teste. Se outro obstáculo entrar no percurso depois da escolha, a marcha ainda pode parar. O controle manual segue disponível.

## Como reproduzir

Com o projeto importado, execute os dois comandos na raiz do repositório.

```sh
godot --headless --path godot -s "$PWD/tools/desvio_mm40c.gd"
godot --headless --path godot -s "$PWD/tools/toque_mm40c.gd"
```

- [Duas aves paradas](../tools/desvio_mm40c.gd). As posições reproduzem a ocorrência sem depender da velocidade da máquina. O centro ocupado não aceita o corpo, o ponto inicial aceita. A rota de recuperação leva a (60,21) usando movimento físico. Três destinos locais em quatro intervalos de tempo completaram 12 trajetos. Cerca, ave e porteira fechada continuam rejeitadas.
- [Toques simulados na cena](../tools/toque_mm40c.gd). A entrada de pressionar e soltar passa pelo controle móvel da cena, com o mundo em movimento. O teste local chegou aos dois lados em oito de oito casos, com intervalos de 16, 50, 120 e 250 ms.
- Os ensaios locais confirmaram o percurso em sol, chuva, fim de tarde e inverno, colheita de quatro nabos no dia 5, semana de Lúcia, retorno das aves e circulação na costa. A sequência de 518 quadros foi repetida sem exportar outro MP4. O vídeo disponível no caderno é da MM40B, com a mesma composição de cena. O comparador e as quatro etapas de plantio usam capturas da MM40C.

## A primeira manhã em Android 15

| Mira | Enxada |
|---|---|
| [![Alvo](evidencias/mm40c/roca.png)](evidencias/mm40c/roca.png) | [![Preparo](evidencias/mm40c/lavrar.png)](evidencias/mm40c/lavrar.png) |
| Plantio | Rega |
| [![Semente](evidencias/mm40c/plantar.png)](evidencias/mm40c/plantar.png) | [![Terra molhada](evidencias/mm40c/regar.png)](evidencias/mm40c/regar.png) |

A abertura, Vida livre, o mapa, o guia e a edição dos caminhos foram exercitados em Android 15 emulado. O teste leu um nabo regado em (7,13), 93 de energia, 15 de água e o piso [73,72,72,72,72,72]. As duas aberturas de História foram exercitadas em partidas independentes e o avatar correto foi recuperado nos dois arquivos. A reprodução específica das aves usa o Godot local e a suíte Linux. O roteiro Android não força essa posição.

O APK de depuração tem 34.556.115 bytes e SHA-256 `fb4461170ac7f06931919cc7f3a6e36a58ef273e7cc32f245ac703109df486cb`. A assinatura v2 e v3 foi conferida, assim como a integridade de todas as 2.547 entradas. O único script compilado de jogo que mudou da MM40B para a MM40C foi trajeto_toque.gdc. As categorias de imagem e áudio permaneceram idênticas, e os 1.085 bytes extras de código foram compensados por mudanças de alinhamento e estrutura do APK.

As quatro sequências de marcha após a retomada tiveram 18 ou 19 amostras cada. As medianas variaram de 179,13 a 186,92 ms por quadro e os percentis 95 de 192,78 a 241,02 ms. O emulador por software está lento. Os números são piores que os da execução anterior em outra máquina. Não há medição do S23 físico ou evidência suficiente para atribuir a diferença ao desvio.

Ainda faltam variações autorais de copa, uma fachada de galinheiro com o acabamento da casa e melhor ligação da pedra com a terra nas pontas de trilha. Nenhuma geração paga nesta rodada. Preservar a reserva de 300 créditos e as regras de autorização. [Fontes e aplicações das 83 imagens](MM40B_83_REFERENCIAS.md).
