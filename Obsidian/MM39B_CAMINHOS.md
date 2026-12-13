# Ilha Viva | Caminhos da roça

**MM39B · 13/12/2026 · YNOVIQ Studios · Godot 4.6.3**

[APK ARM64 validado em emulador](https://github.com/yphelipe/Ilha-Viva/actions/runs/49091852202/artifacts/16667391470) · [Conteúdo e SHA-256](MM39B_PESO.md) · [Android 15](https://github.com/yphelipe/Ilha-Viva/actions/runs/49091852202) · [Testes do jogo](https://github.com/yphelipe/Ilha-Viva/actions/runs/49091852285) · [Missão do Codex](MM40_MISSAO_CODEX.md)

A branch `novo-rpg/mm39b-caminhos` contém o [código c063e19](https://github.com/yphelipe/Ilha-Viva/commit/c063e1902f8f814617cf5960b1b396210ea651a5) e inclui a [MM39A](MM39A_PRIMEIRAS_PISTAS.md). O pacote de teste `com.ynoviq.fazenda.quintal39b` instala separado. Mantenha a instalação anterior para acessar as partidas. Não há transferência automática entre aplicativos.

## O que dá para fazer

Abra **Menu → Planejar → Caminhos**. A casa fica ao norte da grade. Escolha Cruzamento, Dois corredores ou Só terra. Toque em uma casa livre para pôr ou tirar uma pedra. O desenho fica na partida. A enxada recolhe a pedra só no alvo e prepara o solo pelo custo normal da ação. Plantios e solo já lavrado ficam protegidos quando se muda o desenho. Os 60 pontos iniciais continuam cultiváveis, sem custo extra. A edição se limita à roça inicial.

| Como encontrar o editor | Escolha de piso | Proteção da muda |
|---|---|---|
| [![Planejar](evidencias/mm39b/planejar.png)](evidencias/mm39b/planejar.png) | [![Editor](evidencias/mm39b/editor.png)](evidencias/mm39b/editor.png) | [![Cultivo](evidencias/mm39b/cultivo.png)](evidencias/mm39b/cultivo.png) |

## Da foto ao jogo

Na foto de outono que Yan enviou, as entradas e as faixas de passagem continuam fáceis de achar entre canteiros cheios. A imagem foi usada para análise privada. A [galeria oficial](https://www.stardewvalley.net/media/) e a [documentação de mapas da comunidade](https://stardewvalleywiki.com/Modding:Maps) complementam o [levantamento anterior de 259 mapas](MM30_MEMORIA_E_ENGENHARIA_REVERSA.md). No nosso código, o chão que se vê, o estado do cultivo e o bloqueio físico têm responsabilidades distintas. O piso salva seis linhas de dez bits, sem alterar a geometria da roça. Partidas que não contêm as linhas usam o cruzamento inicial, retirando pedras sobre cultivos e solo já lavrado.

| Captura anterior | MM39B |
|---|---|
| [![Início na MM38](evidencias/mm38/inicio.png)](evidencias/mm38/inicio.png) | [![Início na MM39B](evidencias/mm39b/inicio.png)](evidencias/mm39b/inicio.png) |
| [![Primavera na MM37](evidencias/mm37/depois/primavera.png)](evidencias/mm37/depois/primavera.png) | [![Primavera na MM39B](evidencias/mm39b/primavera.png)](evidencias/mm39b/primavera.png) |
| [![Outono na MM38](evidencias/mm38/outono.png)](evidencias/mm38/outono.png) | [![Outono na MM39B](evidencias/mm39b/outono.png)](evidencias/mm39b/outono.png) |

O [ensaio de câmera fixa](../tools/fazenda_mm36.gd) usa 1152 × 648, sol às 11h15, posição (168,254) e foco (288,162). As 40 plantas da primavera e as 40 do outono são safras preparadas no teste. A cena inicial sem plantas mostra a roça disponível. A MM39B aquece o chão de outono, distribui as flores em grupos e completa a trilha da lagoa até o abastecimento. Nas duas ampliações, a trilha de serviço cede espaço à lavoura. O piso do editor continua na roça original.

## Controle e salvamento no Android

[Saída de casa](evidencias/mm39b/fazenda.png) · [Desenho feito por toque](evidencias/mm39b/personalizado.png) · [Registros e capturas](https://github.com/yphelipe/Ilha-Viva/actions/runs/49091852202/artifacts/16666723491)

![Partida no emulador após alterar as passagens](evidencias/mm39b/quintal_editado.png)

No emulador a 1170 × 540, Vida livre percorreu o mapa, marcou destino, preparou o solo, plantou e regou um nabo. O teste escolheu Dois corredores, acrescentou a pedra do canto superior esquerdo, fechou o painel e pôs o aplicativo em segundo plano. O arquivo da partida registrou [73, 72, 72, 72, 72, 72] nas linhas, o nabo molhado em (7,14), 93 de energia e 15 de água. As duas aberturas do modo História também passaram, incluindo retorno. Verificado o hash do APK da execução Android, a integridade do ZIP e as assinaturas v2 e v3.

## Ensaios e limites

- O [relatório do quintal](https://github.com/yphelipe/Ilha-Viva/actions/runs/49091852285/artifacts/16666786901) registra 2.314 verificações das passagens, 348 da interface, a continuidade da trilha em 97 pixels consecutivos e o abastecimento na ponta em (26,15). A volta ao tamanho inicial recuperou o recorte. As 29 flores foram colhidas por ação a partir de pontos acessíveis e os 29 identificadores sobreviveram à recarga. O teste de flores posiciona o personagem junto de cada flor.
- A [medição da costa](../tools/base_costa_mm39.gd) passou de 4.044 para 4.050 células ligadas pelo guia. O exterior continua em 128 × 56, com 2.324 células de água, 782 bloqueios em terra, sete soleiras excluídas da busca e cinco pontos livres isolados no início. As [seis caminhadas anteriores](MM39_BASE_COSTA.md) mantiveram as distâncias. A rota pelo barco de Teo fez 66 passos na ida e 67 até a casa. O caminho pelo caixote de Lúcia conservou 46 e 47.
- Oito arquivos gerados em `44ad9f8` e oito em `455436b` foram carregados na MM39B. As partidas preservaram os dados normalizados, incluindo as cenas pendentes. Para repetir, importe as três versões, defina MM38_GODOT e MM39A_GODOT como os caminhos absolutos das pastas godot antigas e use um diretório novo por grupo.
- As quatro janelas de marcha do emulador com pelo menos 24 medições ficaram entre 129,16 e 131,99 ms por quadro na mediana. A caminhada ficou lenta no renderizador por software. Falta avaliar fluidez e áudio em aparelho físico. Os arquivos de áudio e imagem têm o mesmo hash da MM39A. Nenhuma geração paga.
- Ainda faltam uma fachada de galinheiro mais legível e variação de copa e apoio no pomar. Uma flor em (31,4) está parcialmente sob a copa. Consulte o [estudo de silhueta](MM39B_POMAR.md) e a [próxima entrega](MM40_MISSAO_CODEX.md). A revisão artística segue aberta.

```bash
set -e
export LEG_OUT="$(mktemp -d)"
LEGADO=gerar godot --headless --path "$MM38_GODOT" -s "$PWD/tools/legado_mm39a.gd"
LEGADO=ler godot --headless --path godot -s "$PWD/tools/legado_mm39a.gd"
export LEG_OUT="$(mktemp -d)"
LEGADO=gerar godot --headless --path "$MM39A_GODOT" -s "$PWD/tools/legado_mm39b.gd"
LEGADO=ler godot --headless --path godot -s "$PWD/tools/legado_mm39b.gd"
```
