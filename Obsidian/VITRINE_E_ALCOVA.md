# Vitrine de Lúcia e alcova de Teo

Referência jogável [f10ec2ed](https://github.com/yphelipe/Ilha-Viva/commit/f10ec2ed). Na consulta às branches e à PR #33 em fcb8451a, a mudança paralela tratava das plantas e do acesso aos interiores. Nenhum PNG concorrente dessas fachadas foi incorporado. As provas usam o ZIP das 17h12 só como referência de composição. Consultei 03, 07 e 83 para a distinção entre acesso e vitrine, 51 e 52 para a relação com a rua e 41 para a distribuição dos objetos de parede. [Régua do projeto](REGUA_VISUAL_83.md).

## O que entrou em cena

- Mercearia. Preservada a base de telhado verde `mercearia_f5` de 126 × 113. Toldo de barro e ouro, balança de dois pratos no frontão, porta de duas vidraças âmbar e madeira azul-escura. A folha antiga não foi editada. A veneziana fechada e os sacos durante o expediente voltam a acompanhar a vitrine. Depois da introdução da soleira, a montagem por índice usava o degrau como referência. A fachada voltou a ser o último filho, conservando a soleira junto ao vão. A padaria de telhado marrom permanece intacta.
- A oeste. O livro com folha em (38,18) abre o catálogo. A seta em (41,19) aponta para a feira e dá lugar à bandeira de colheita enquanto há fruta. O suporte não oferece outro serviço. Os dois pontos sólidos e os caminhos são os mesmos da base.
- Alcova. O leme de madeira ocupa o lado direito da janela e a candeia fica junto à cabeceira. São peças de parede, fora da passagem, sem gatilho ou área sólida adicional. A nassa, a janela da sala, o acesso à baia e o rótulo da ferramenta mantêm o ajuste anterior.

## Procedência

Oito respostas PixFlux, seis para a rua e duas para o quarto. Sete originais incorporados após inspeção. Uma placa com a inscrição SHOP ficou fora do jogo. Os arquivos de origem, recortes alfa e hashes podem ser conferidos por `python3 -B tools/auditar_oficios.py`. Cada geração custou um crédito. Saldo verificado imediatamente antes e depois do lote de 604,6 para 596,6. Sem compra ou pendência. Os IDs com sufixo sync identificam as respostas síncronas no ledger local.

## Extrato

| Pedido e resposta | PNG | Uso | Crédito | Saldo | SHA-256 |
|---|---|---|---:|---:|---|
| [H2_oficio_mercearia_toldo:sync](../ledger/oficios_exclusivos/H2_oficio_mercearia_toldo.json) | [50 × 15](../godot/art/sprites/oficio_mercearia_toldo.png) | Jogo | 1 | 603,6 | `1122bdee1efbf14daf91a9ed2d13e2a43fd7734f06516ccd9bb6e858f98bc389` |
| [H4_oficio_teo_leme:sync](../ledger/oficios_exclusivos/H4_oficio_teo_leme.json) | [31 × 32](../godot/art/sprites/oficio_teo_leme.png) | Jogo | 1 | 602,6 | `36622556b1b9f432c45489d0924832f548eaaffb3130185d32aea806e8d1bdf7` |
| [H2_oficio_mercearia_insignia:sync](../ledger/oficios_exclusivos/H2_oficio_mercearia_insignia.json) | [32 × 22](../art_candidatos/oficios_exclusivos/oficio_mercearia_insignia.png) | Recusada · texto | 1 | 601,6 | `63ecb5db60784f0e303fe5f4950825da14cdfc7f6f71a6f02498b1aec44d6cf3` |
| [H4_oficio_teo_candeia:sync](../ledger/oficios_exclusivos/H4_oficio_teo_candeia.json) | [14 × 24](../godot/art/sprites/oficio_teo_candeia.png) | Jogo | 1 | 600,6 | `b823666f9ce610e117890e496f2fc6ab2652792bce398cb4050b4057f3f6d91f` |
| [H2_oficio_mercearia_portinhola:sync](../ledger/oficios_exclusivos/H2_oficio_mercearia_portinhola.json) | [20 × 36](../godot/art/sprites/oficio_mercearia_portinhola.png) | Jogo | 1 | 599,6 | `ff40cbe0c4fa6595101033a0f7344f50b258729e20abb9e85edbdfd09633314c` |
| [H2_oficio_mercearia_catalogo:sync](../ledger/oficios_exclusivos/H2_oficio_mercearia_catalogo.json) | [26 × 27](../godot/art/sprites/oficio_mercearia_catalogo.png) | Jogo | 1 | 598,6 | `25c9105b4af6219b6f4fd665ee8504549ca67790c9e95a608a5aa1369fff5226` |
| [H2_oficio_mercearia_feirinha:sync](../ledger/oficios_exclusivos/H2_oficio_mercearia_feirinha.json) | [24 × 24](../godot/art/sprites/oficio_mercearia_feirinha.png) | Jogo | 1 | 597,6 | `3474c3c5672a01998275db301c774cb32e0868521aadc08db137e48c3ce6827e` |
| [H2_oficio_mercearia_pratos:sync](../ledger/oficios_exclusivos/H2_oficio_mercearia_pratos.json) | [32 × 19](../godot/art/sprites/oficio_mercearia_pratos.png) | Jogo | 1 | 596,6 | `1bcd13c80038802a50cb9579e1cfc883b214e19ee6e4e332346e6ded7e0b6340` |

## Godot no desktop · 20 pares completos

Base à esquerda, [fd739dec](https://github.com/yphelipe/Ilha-Viva/commit/fd739dec) à direita. Mesma câmera da saída da loja em s4_rua, pé em (808, 302) ao meio-dia. A terceira vista mostra a veneziana às 21h na chuva. Na casa, pé em (72, 126) e câmera em (136, 72). A escala de jogo corresponde a 1170 × 540, a escala nativa a 585 × 270. Abrir as imagens para ver os pixels originais. As partículas de chuva avançam durante a captura.

[Ensaio de câmera e destinos](../tools/rua_lucia.gd) · [Teste de passagem](../tools/passagem_alcova.gd)

### Avatar feminino

[Coordenadas e testes](padaria_moinho/vitrine/feminino.txt)

| Cena | Antes | Depois |
|---|---|---|
| Rua · sol 1× | [![Rua · sol · feminino · antes 1×](padaria_moinho/vitrine/antes_feminino_loja_sol_1x.png)](padaria_moinho/vitrine/antes_feminino_loja_sol_1x.png) | [![Rua · sol · feminino · depois 1×](padaria_moinho/vitrine/depois_feminino_loja_sol_1x.png)](padaria_moinho/vitrine/depois_feminino_loja_sol_1x.png) |
| Rua · chuva 1× | [![Rua · chuva · feminino · antes 1×](padaria_moinho/vitrine/antes_feminino_loja_chuva_1x.png)](padaria_moinho/vitrine/antes_feminino_loja_chuva_1x.png) | [![Rua · chuva · feminino · depois 1×](padaria_moinho/vitrine/depois_feminino_loja_chuva_1x.png)](padaria_moinho/vitrine/depois_feminino_loja_chuva_1x.png) |
| Loja fechada 1× | [![Loja fechada · feminino · antes 1×](padaria_moinho/vitrine/antes_feminino_loja_fechada_1x.png)](padaria_moinho/vitrine/antes_feminino_loja_fechada_1x.png) | [![Loja fechada · feminino · depois 1×](padaria_moinho/vitrine/depois_feminino_loja_fechada_1x.png)](padaria_moinho/vitrine/depois_feminino_loja_fechada_1x.png) |
| Alcova · dia 1× | [![Alcova · dia · feminino · antes 1×](padaria_moinho/vitrine/antes_feminino_quarto_720_1x.png)](padaria_moinho/vitrine/antes_feminino_quarto_720_1x.png) | [![Alcova · dia · feminino · depois 1×](padaria_moinho/vitrine/depois_feminino_quarto_720_1x.png)](padaria_moinho/vitrine/depois_feminino_quarto_720_1x.png) |
| Alcova · noite 1× | [![Alcova · noite · feminino · antes 1×](padaria_moinho/vitrine/antes_feminino_quarto_1260_1x.png)](padaria_moinho/vitrine/antes_feminino_quarto_1260_1x.png) | [![Alcova · noite · feminino · depois 1×](padaria_moinho/vitrine/depois_feminino_quarto_1260_1x.png)](padaria_moinho/vitrine/depois_feminino_quarto_1260_1x.png) |
| Rua · sol 2× | [![Rua · sol · feminino · antes 2×](padaria_moinho/vitrine/antes_feminino_loja_sol_2x.png)](padaria_moinho/vitrine/antes_feminino_loja_sol_2x.png) | [![Rua · sol · feminino · depois 2×](padaria_moinho/vitrine/depois_feminino_loja_sol_2x.png)](padaria_moinho/vitrine/depois_feminino_loja_sol_2x.png) |
| Rua · chuva 2× | [![Rua · chuva · feminino · antes 2×](padaria_moinho/vitrine/antes_feminino_loja_chuva_2x.png)](padaria_moinho/vitrine/antes_feminino_loja_chuva_2x.png) | [![Rua · chuva · feminino · depois 2×](padaria_moinho/vitrine/depois_feminino_loja_chuva_2x.png)](padaria_moinho/vitrine/depois_feminino_loja_chuva_2x.png) |
| Loja fechada 2× | [![Loja fechada · feminino · antes 2×](padaria_moinho/vitrine/antes_feminino_loja_fechada_2x.png)](padaria_moinho/vitrine/antes_feminino_loja_fechada_2x.png) | [![Loja fechada · feminino · depois 2×](padaria_moinho/vitrine/depois_feminino_loja_fechada_2x.png)](padaria_moinho/vitrine/depois_feminino_loja_fechada_2x.png) |
| Alcova · dia 2× | [![Alcova · dia · feminino · antes 2×](padaria_moinho/vitrine/antes_feminino_quarto_720_2x.png)](padaria_moinho/vitrine/antes_feminino_quarto_720_2x.png) | [![Alcova · dia · feminino · depois 2×](padaria_moinho/vitrine/depois_feminino_quarto_720_2x.png)](padaria_moinho/vitrine/depois_feminino_quarto_720_2x.png) |
| Alcova · noite 2× | [![Alcova · noite · feminino · antes 2×](padaria_moinho/vitrine/antes_feminino_quarto_1260_2x.png)](padaria_moinho/vitrine/antes_feminino_quarto_1260_2x.png) | [![Alcova · noite · feminino · depois 2×](padaria_moinho/vitrine/depois_feminino_quarto_1260_2x.png)](padaria_moinho/vitrine/depois_feminino_quarto_1260_2x.png) |

### Avatar masculino

[Coordenadas e testes](padaria_moinho/vitrine/masculino.txt)

| Cena | Antes | Depois |
|---|---|---|
| Rua · sol 1× | [![Rua · sol · masculino · antes 1×](padaria_moinho/vitrine/antes_masculino_loja_sol_1x.png)](padaria_moinho/vitrine/antes_masculino_loja_sol_1x.png) | [![Rua · sol · masculino · depois 1×](padaria_moinho/vitrine/depois_masculino_loja_sol_1x.png)](padaria_moinho/vitrine/depois_masculino_loja_sol_1x.png) |
| Rua · chuva 1× | [![Rua · chuva · masculino · antes 1×](padaria_moinho/vitrine/antes_masculino_loja_chuva_1x.png)](padaria_moinho/vitrine/antes_masculino_loja_chuva_1x.png) | [![Rua · chuva · masculino · depois 1×](padaria_moinho/vitrine/depois_masculino_loja_chuva_1x.png)](padaria_moinho/vitrine/depois_masculino_loja_chuva_1x.png) |
| Loja fechada 1× | [![Loja fechada · masculino · antes 1×](padaria_moinho/vitrine/antes_masculino_loja_fechada_1x.png)](padaria_moinho/vitrine/antes_masculino_loja_fechada_1x.png) | [![Loja fechada · masculino · depois 1×](padaria_moinho/vitrine/depois_masculino_loja_fechada_1x.png)](padaria_moinho/vitrine/depois_masculino_loja_fechada_1x.png) |
| Alcova · dia 1× | [![Alcova · dia · masculino · antes 1×](padaria_moinho/vitrine/antes_masculino_quarto_720_1x.png)](padaria_moinho/vitrine/antes_masculino_quarto_720_1x.png) | [![Alcova · dia · masculino · depois 1×](padaria_moinho/vitrine/depois_masculino_quarto_720_1x.png)](padaria_moinho/vitrine/depois_masculino_quarto_720_1x.png) |
| Alcova · noite 1× | [![Alcova · noite · masculino · antes 1×](padaria_moinho/vitrine/antes_masculino_quarto_1260_1x.png)](padaria_moinho/vitrine/antes_masculino_quarto_1260_1x.png) | [![Alcova · noite · masculino · depois 1×](padaria_moinho/vitrine/depois_masculino_quarto_1260_1x.png)](padaria_moinho/vitrine/depois_masculino_quarto_1260_1x.png) |
| Rua · sol 2× | [![Rua · sol · masculino · antes 2×](padaria_moinho/vitrine/antes_masculino_loja_sol_2x.png)](padaria_moinho/vitrine/antes_masculino_loja_sol_2x.png) | [![Rua · sol · masculino · depois 2×](padaria_moinho/vitrine/depois_masculino_loja_sol_2x.png)](padaria_moinho/vitrine/depois_masculino_loja_sol_2x.png) |
| Rua · chuva 2× | [![Rua · chuva · masculino · antes 2×](padaria_moinho/vitrine/antes_masculino_loja_chuva_2x.png)](padaria_moinho/vitrine/antes_masculino_loja_chuva_2x.png) | [![Rua · chuva · masculino · depois 2×](padaria_moinho/vitrine/depois_masculino_loja_chuva_2x.png)](padaria_moinho/vitrine/depois_masculino_loja_chuva_2x.png) |
| Loja fechada 2× | [![Loja fechada · masculino · antes 2×](padaria_moinho/vitrine/antes_masculino_loja_fechada_2x.png)](padaria_moinho/vitrine/antes_masculino_loja_fechada_2x.png) | [![Loja fechada · masculino · depois 2×](padaria_moinho/vitrine/depois_masculino_loja_fechada_2x.png)](padaria_moinho/vitrine/depois_masculino_loja_fechada_2x.png) |
| Alcova · dia 2× | [![Alcova · dia · masculino · antes 2×](padaria_moinho/vitrine/antes_masculino_quarto_720_2x.png)](padaria_moinho/vitrine/antes_masculino_quarto_720_2x.png) | [![Alcova · dia · masculino · depois 2×](padaria_moinho/vitrine/depois_masculino_quarto_720_2x.png)](padaria_moinho/vitrine/depois_masculino_quarto_720_2x.png) |
| Alcova · noite 2× | [![Alcova · noite · masculino · antes 2×](padaria_moinho/vitrine/antes_masculino_quarto_1260_2x.png)](padaria_moinho/vitrine/antes_masculino_quarto_1260_2x.png) | [![Alcova · noite · masculino · depois 2×](padaria_moinho/vitrine/depois_masculino_quarto_1260_2x.png)](padaria_moinho/vitrine/depois_masculino_quarto_1260_2x.png) |

## Provas de funcionamento de fd739dec

[Vídeo da passagem até a cama e volta](padaria_moinho/vitrine/alcova.mp4). Godot 4.6.3 no desktop, feminino acima, masculino abaixo. Cada quadro tem 1170 × 540 por avatar. Os 117 quadros a 20 Hz mostram o movimento pelo analógico com o HUD. O teste começa na rua junto à casa e a gravação mostra o trecho interno. O teste confere a tentativa de passar através da cama, o aviso transitório na tela, o save na alcova e o retorno à rua. A leitura da cama usa um aviso breve e não o painel de leitura das placas.

- Nos dois avatares, a rota da vila passou com 1.008 passos e 13 toques por percurso. Compra de sementes, conversa e retorno, com persistência. A carta e a baia de remendo seguem acessíveis. Pagamento uma vez, 45 moedas. A auditoria de Teo e galpão verificou 18 texturas.
- 1.696 movimentos nas plantas e 172 migrações de posição, sem falhas. Nas duas proporções de tela, zero interseções do rótulo na soleira e folga mínima de 6 pixels entre Teo e o cesto em 98 amostras por avatar.
- O teste da feira verificou a alternância do poste oeste e a circulação ao redor. A prova da vitrine confere o catálogo interativo, a posição de cada placa, a ligação da veneziana e da sacaria à fachada e os pixels do telhado fora do emblema.
- Sem mudanças no mapa, nas colisões, no preço dos serviços ou nos saves. Arte original aplicada por uso. Os resultados técnicos não substituem uma revisão visual da direção.

## Android de fd739decb59531c7cb1030d7e926369a49e05ee5

O [teste de inicialização](https://github.com/yphelipe/Ilha-Viva/actions/runs/49405789359) passou em modo avião no emulador x86_64 API 35 com suporte à ABI arm64-v8a. [APK ARM64 validado](https://github.com/yphelipe/Ilha-Viva/actions/runs/49405789359/artifacts/16814748927) · [Evidência Android](https://github.com/yphelipe/Ilha-Viva/actions/runs/49405789359/artifacts/16816256045). SHA-256 `7e1518fb9c5ef1d78dd0e4b0a53e901dbd062941778a2d588ad92e52b5315c50`. Sem prova em aparelho físico. As fotos de composição e o percurso dos dois avatares são do Godot no desktop.

| Medida comparável | f10ec2ed | fd739dec | Variação |
|---|---:|---:|---:|
| APK assinado em bytes | 41.253.821 | 41.267.728 | +13.907 (+0,013907 MB) |
| Texturas verificadas pela auditoria de ofícios | 78 | 85 | +7 |
| Texturas dos ofícios compactadas no APK, bytes | 39.120 | 41.802 | +2.682 |
| Estimativa de ganho elegível desde MM48, bytes | 361.311 | 364.828 | +3.517 |

Comparação fixa MM48 de 40.660.407 para 41.267.728 bytes (+0,607321 MB). Expansão parcial. Faltam pelo menos 19.635.172 bytes elegíveis até o marco líquido de 20 milhões. Não houve alteração de música ou compressão. A auditoria verifica presença e identidade das texturas no pacote. As comparações em cena verificam uso e visibilidade.

## CI concluída

A [execução 49405786750](https://github.com/yphelipe/Ilha-Viva/actions/runs/49405786750) passou em fd739dec. Testes, percurso MM49 e exportação Android concluídos. O ensaio de Lúcia e Teo passou com os dois perfis. A jogada renderizada registrou `QA_FIM falhas=0`, 73 quadros andando na chegada de Teo e deslocamento máximo de 1,85 px por quadro. Os critérios anteriores permanecem em vigor. O teste de desempenho e vazamento de nós também passou. Os commits de evidência posteriores não modificam o jogo exportado.
