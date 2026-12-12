# Ilha Viva | Harmonia visual na praça

12/12/2026 · `novo-rpg/mm34-harmonia-visual` · base `9c272da` · cenário `ab4553e` · mobiliário e gerador `c7855c8`

## Comparação no Godot

O teste externo reproduz o enquadramento do print de Yan. Galinha e zebu são os do jogo. O cão e o gato aparecem apenas para comparar tamanhos. Os 16 estudos da MM34-C continuam fora da versão jogável.

| Captura original | Depois |
| --- | --- |
| [![Teste de porte anterior](evidencias/mm34/porte.png)](evidencias/mm34/porte.png) | [![Teste de porte atual](evidencias/mm34h/porte.png)](evidencias/mm34h/porte.png) |
| [![Personagem diante da feira na MM33](evidencias/mm33/vila.png)](evidencias/mm33/vila.png) | [![Personagem diante da feira agora](evidencias/mm34h/vila.png)](evidencias/mm34h/vila.png) |

Ver também a [entrada da mercearia](evidencias/mm34h/mercearia.png) e a [oficina](evidencias/mm34h/oficina.png). Capturas do [Godot 4.6.3 em CI](https://github.com/yphelipe/Ilha-Viva/actions/runs/49039199832/artifacts/16644785944) a 960 × 540, sobre 480 × 270 lógicos. A câmera e os sprites mantêm a escala do jogo. O primeiro ensaio tem os quatro animais na mesma ordem, posição e hora do ensaio anterior.

## O que destoava

As fachadas tinham frente paralela à tela. O telhado do poço e o tablado da barraca seguiam diagonais, como se o jogador visse esses objetos de outra direção. Os dois passavam na verificação de tamanho. Um segundo preenchimento na geração do mapa voltava a cobrir as bordas de terra. O rejunte contrastava com a pedra mais do que os detalhes da loja. Nas plantas extras, o teste de ocupação só considerava o pé. Algumas artes tinham margem transparente abaixo do contato com o solo.

| Decisão | Verificação |
| --- | --- |
| Reaproveitar a lona da mercearia, produtos de sua prateleira e a bancada da oficina | Barraca com dois pés, vão transparente e toldo horizontal. O deslocamento de três pixels respeita o espaço de três células e separa a mesa do banco. |
| Usar a alvenaria existente do poço com as telhas da oficina e a travessa da loja | Base sem tablado de grama, largura útil de 30 px e altura de 38 px. |
| Manter um único largo ao redor do poço | 47 para 28 células de acabamento. O miolo integral se repete 13 vezes, antes 29. Terra visível nas juntas e nas entradas. |
| Preservar portas, produtos e sinalização | Dez trocas de espécie ornamental em posições existentes. O flamboyant fica ao sul da loja, longe da área de repouso do rebanho. A máscara das plantas adicionais considera a projeção inteira dos objetos de uso. |
| Ancorar a sombra na última linha visível | A origem de ordenação e a pegada continuam físicas. Ao trocar a textura, a sombra acompanha o novo contato. A casa tinha 12 px de margem. |

### Comparação do piso

Nas duas capturas do teste com animais, o mesmo retângulo de pedra livre entre o gato e o zebu, de x = 528 a 587 e y = 272 a 287, teve uma redução de 89,6 para 42,9 na diferença entre os percentis 90 e 10 de brilho. Medida em RGB de 8 bits usando 0,2126 R + 0,7152 G + 0,0722 B. A queda de aproximadamente 52% nessa amostra explica por que o rejunte ficou mais discreto. É uma medida local, sem pontuação de qualidade artística.

### Origem e manutenção

[Montagem no Godot](../godot/scripts/world/mobiliario_vila.gd) usa retângulos nativos de `mercearia_f5`, `interior_mercearia_f1`, `oficina_f1` e `poco_f1`. O mapa carrega as duas texturas uma vez por processo. O projeto mantém os PNGs originais. Se uma das fontes mudar, conferir o recorte, as chaves de transparência, os pés da mesa, as mercadorias e os vãos na cena real. Nenhuma imagem de outro jogo entra no gerador.

O [estudo técnico anterior do APK fornecido](../referencias/stardew_valley/biblioteca_mm17/36_MAPAS_TEXTURAS_CORPOS_IL.md) registrou 259 mapas e 1.196 camadas com células de 16 px. Aplicamos a separação entre acabamento, objeto, acesso e colisão. A [galeria oficial de referência](https://www.stardewvalley.net/media/) ajuda a comparar a leitura de fachadas e ruas. A [documentação do Sprite2D](https://docs.godotengine.org/en/4.6/classes/class_sprite2d.html) descreve o retângulo local e a consulta de opacidade usados no teste de sobreposição.

### Novas artes

1. Comparar no enquadramento de jogo e no painel 1:1. A prancha mostra contorno e proporção. A cena mostra contraste, perspectiva, contato com o solo e interação com os vizinhos. As duas respondem a perguntas diferentes.
2. Em `gen_sprite.py`, fachadas e IDs de mobiliário de rua usam a vista frontal do gerador. Para uma peça nova com outro ID, usar `MOBILIARIO_VILA=1` na família `objeto`. Confirmar a frente voltada para baixo, linhas horizontais, topos rasos e fundo transparente. Testar primeiro sem pagamento. Não aplicar esse perfil aos animais.
3. Manter volume, cor, função e silhueta próprios por espécie e construção. Uma câmera comum ainda permite materiais e alturas diferentes. Analisar o resultado na rua antes de encomendar uma série.
4. Para os animais e moradores, manter as [restrições e as medidas da MM34-C](MM34_VIDA_E_REGUA.md). Um cão branco legível na praça pode perder o desenho das patas em movimento. Comprimento de cauda também interfere na largura aparente de um gato. Conferir tronco, apoio e marcha antes de promover.

## Validação

O gerador recompõe a praça de forma determinística. A reversão das dez espécies preserva o hash original dos objetos legados. O teste de acesso percorreu 444 configurações, com 6.132 verificações. O teste de mundo conferiu 21 destinos. Nenhuma coordenada, porta, ação, colisão ou recurso mudou. Localmente, 23 suítes Godot e 15 verificações Python passaram. Os dois testes focados registraram 4.183 e 2.944 verificações em modo sem janela. A integração também renderiza as três câmeras e o teste de porte em Linux.

```sh
python tools/test_projecao_vila.py
python tools/check_mundo_mm24.py
python tools/check_materiais_terreno.py
godot --headless --path godot -s res://scripts/tests/apoio_cenario_tests.gd
godot --headless --path godot -s res://scripts/tests/composicao_vila_tests.gd
```

Gasto da correção de cenário e dos testes simulados de geração igual a zero. O saldo de 828,6 e a reserva de 300 são os valores registrados no fim do lote anterior. Aceite artístico e teste no S23 permanecem em aberto.

O [teste completo de c7855c8](https://github.com/yphelipe/Ilha-Viva/actions/runs/49039199832) passou nas duas etapas, testes e APK. [Compilação de desenvolvimento](https://github.com/yphelipe/Ilha-Viva/actions/runs/49039199832/artifacts/16644921569). O pacote de ensaio cff10c3 muda somente o identificador, o nome e o alvo do teste de abertura no Android.
