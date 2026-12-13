# Ilha Viva | As primeiras pistas

**MM39A · 13/12/2026 · YNOVIQ Studios · Android em paisagem**

[APK ARM64 do emulador](https://github.com/yphelipe/Ilha-Viva/actions/runs/49089281881/artifacts/16665931979) · [Conteúdo e SHA-256](MM39A_PESO.md) · [Registros e capturas do Android](https://github.com/yphelipe/Ilha-Viva/actions/runs/49089281881/artifacts/16665842768)

A [revisão 61431cd](https://github.com/yphelipe/Ilha-Viva/commit/61431cd246b7c738f999c5715cf67fd5dd8627e0) inclui a [MM38](MM38_HISTORIAS.md) até `7158508`. Use a branch de integração `novo-rpg/mm39-primeiras-pistas`. A versão de teste instala como `com.ynoviq.fazenda.pistas39a`, com dados separados. Mantenha as instalações antigas para acessar suas partidas. Não há cópia automática entre aplicativos.

## Por onde começar

No modo História, antes da primeira visita à casa, abra Mapa, selecione Barco ou Caixote e toque em Guiar. Outra opção é abrir Diário, Minha história e escolher o lugar. Ao chegar, vire para cima e use a mão livre. A partida registra a pista quando o personagem examina o objeto. Quem preferir pode ir direto para casa. Em Vida livre, o jogo preserva a exploração independente dessas cenas.

### A Volta da Lua

Uma lua entalhada no casco indica onde o tio fazia a curva do rio. A fazendeira pode visitar o barco antes de olhar o desenho na gaveta. Ao voltar, ela gira a folha para alinhar o desenho com a marca na madeira. A rota percorreu 68 passos até o barco e 69 até a porta de casa.

![Rota até o barco de Teo](evidencias/mm39a/guia_feminino.png)

[Diário na partida](evidencias/mm39a/partida_feminino.png) · [Diário após examinar o casco](evidencias/mm39a/volta_feminino.png)

### A tabuleta da feira

Uma conta em giz no caixote da mercearia liga dois bolinhos à placa da banca. O fazendeiro encontra uma impressão de tinta e pode procurar o pedido no livro em casa. A rota percorreu 46 passos até o caixote e 47 até a porta.

![Rota até o caixote de Lúcia](evidencias/mm39a/guia_masculino.png)

[Diário na partida](evidencias/mm39a/partida_masculino.png) · [Diário após virar a tabuleta](evidencias/mm39a/volta_masculino.png)

## O que precisa continuar funcionando

- Uma prévia de rota preserva estado, dinheiro e destino ativo. O guia acompanha a caminhada. A pessoa controla os passos.
- Examinar a pista antes de casa enfileira a cena opcional `rastro_origem`. A cena continua pendente se o jogador salvar e reabrir antes da leitura. Repetir a interação não duplica a recompensa.
- A porta de casa ainda conclui a chegada e paga 20 moedas. A cena de reencontro consulta a leitura da nova pista. Partidas antigas com o objeto já lido mantêm a página original. No dia seguinte, a carta da rota pode ser lida.
- O jogador pode consultar as possibilidades posteriores no mapa e confirmar a decisão no mundo. Preservar os quatro desfechos da MM38.

## Conferência visual

| Ponto | MM38 | MM39A |
|---|---|---|
| O nome da Foz deve ficar livre do marcador | [Antes](evidencias/mm38/rota_feminino.png) | [Depois](evidencias/mm39a/rota_feminino.png) |
| A página da carta deve ficar dentro da moldura | [Antes](evidencias/mm38/prologo_feminino.png) | [Depois](evidencias/mm39a/prologo_feminino.png) |

O marcador da medição continua na posição original. Na rota da Foz, a chegada pede o regador para baixo. A pista inicial usa a mão voltada para cima. As capturas do Godot mostram a leitura em 1170 × 540. O emulador confirmou a posição do contador nas duas aberturas.

## O que foi testado

[CI do jogo](https://github.com/yphelipe/Ilha-Viva/actions/runs/49089281867) · [Cenas e logs das duas histórias](https://github.com/yphelipe/Ilha-Viva/actions/runs/49089281867/artifacts/16665816580) · [Android API 35](https://github.com/yphelipe/Ilha-Viva/actions/runs/49089281881)

- O Godot 4.6.3 simulou 230 passos no exterior com o relógio e os atores ativos. A simulação conferiu o apoio dos pés e a porta, sem trocar a posição do personagem por código durante os percursos. O ensaio da primeira pista passou nas 533 verificações com capturas. Também passaram as 286 do contador, as 5.564 dos rótulos, as 460 dos capítulos, as 154 do Diário e os 806 passos de circulação adicionais.
- O APK de teste abriu as duas histórias com toques em um emulador Android 15. O ensaio conferiu perfis, avanço do prólogo e gravação. Em Vida livre, usou mapa e guia, caminhou, lavrou, plantou e regou. O arquivo salvo continha um nabo regado em (7, 14), energia 93 e água 15. O emulador não percorreu integralmente as duas rotas da pista.
- A assinatura v2 e v3 foi validada com apksigner. O ZIP íntegro e o SHA-256 coincidem com o pacote da execução Android. O APK tem 34.530.861 bytes. A diferença de 4.096 bytes sobre a MM38 inclui 2.975 bytes a mais de scripts compactados. Imagens e áudio permaneceram idênticos por hash. Nenhum crédito PixelLab usado.
- A caminhada no emulador com renderização por software foi lenta. Nos quatro blocos com pelo menos 24 amostras, as medianas ficaram entre 141,62 e 147,33 ms por quadro. O áudio do emulador estava desligado. Faltam medir desempenho e ouvir o som em aparelho físico. A revisão visual do autor continua aberta.

## Compatibilidade das partidas

O [ensaio de leitura](../tools/legado_mm39a.gd) gerou oito partidas com o código da MM38 em `44ad9f8` e comparou os dados depois de carregá-las na MM39A. Os dois perfis passaram nos quatro cenários, sem diferenças no JSON normalizado. Os casos cobrem começo, objeto examinado antes de casa, chegada pendente e Vida livre. O ensaio prepara estados e não transfere arquivos de um aplicativo Android para outro.

Para repetir, importe os dois projetos previamente e defina MM38_GODOT como o caminho absoluto para a pasta godot da versão antiga. Execute na raiz do repositório da MM39A.

```bash
export LEG_OUT="$(mktemp -d)"
LEGADO=gerar godot --headless --path "$MM38_GODOT" -s "$PWD/tools/legado_mm39a.gd"
LEGADO=ler godot --headless --path godot -s "$PWD/tools/legado_mm39a.gd"
```

## Próxima região

O exterior conserva as 4.044 células ligadas pelo guia. Os [seis trajetos de referência](MM39_BASE_COSTA.md) chegam às margens que poderão ligar o Pomar e o Rancho ao viveiro. A [missão de expansão](MM39_MISSAO_CODEX.md) reúne [sete referências visuais](MM39_REFERENCIAS_COSTA.md) e o [estudo das culturas](MM39_CULTURAS_COSTEIRAS.md). A região nova ainda não integra este APK.
