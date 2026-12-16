# Paleta medida nas referencias (Stardew Valley) | 16/12/2026

Diretriz permanente de Yan. Medicao por `tools/paleta_stardew.py`; dados completos em `paleta_stardew_medida.json`; prancha em `producao/paleta_stardew/prancha_paleta.png`; caixas de auditoria (recortes das referencias com as caixas marcadas) ficam so no ambiente local, nao versionadas, para nao carregar pixels de terceiros no repositorio: `python3 tools/paleta_stardew.py` as regera.

**Uso:** orientar as artes originais PixelLab (HEX nas descricoes), conferir as artes existentes (`tools/auditar_paleta_jogo.py`) e os proximos lotes. Nenhum pixel de Stardew vai ao gerador nem ao jogo, nenhum filtro global.

## Metodo e limites
- Fonte: ZIP `imagens stardew` com 83 imagens (Biblioteca de arquivos de Yan), extraido em pasta temporaria.
- HUD, relogio, barra de ferramentas, energia, textos, dialogos, bordas, fundo preto/branco: fora das amostras (caixas marcadas a olho sobre grade; recorte util por imagem).
- Por material: **sombra** = mediana P5-P25, **base** = P40-P60, **luz** = P80-P97 da luminancia OKLab; **acentos** = cores de alto croma afastadas das tres faixas (>= 0,25 % dos pixels), nao as mais frequentes.
- Folhagem, agua e neve: regra de matiz (HSV) na cena util. Solo, madeira, telha, pedra, piso, parede, tecido, movel: dentro de caixas marcadas por inspecao visual (o agente marcou; Yan pode revisar nas imagens de caixas).
- **Lacunas honestas:** so 28 das 83 imagens foram amostradas; as demais sao sprites, retratos, menus, anuncios, mapas-resumo em escala reduzida ou ainda sem caixas por material (lista abaixo). Estacoes: sem amostra de primavera pura de interior, inverno so neve (sem telhas/solo de inverno), noite sem materiais de madeira/telha. Nada foi inventado para cobrir essas lacunas.

## Paleta (HEX)

| Material | Contexto | Sombra | Base | Luz | Acentos | Pixels | Imagens de origem |
|---|---|---|---|---|---|---|---|
| agua | ext inverno #7cbbde | `#234260` | `#3865ad` | `#7cbbde` | `#5b83e4` | 28720 | images (29).jpeg |
| agua | ext outono #1a4c58 | `#072730` | `#0e363e` | `#1a4c58` | - | 826 | images (49).jpeg |
| agua | ext outono #315270 | `#010e28` | `#17334c` | `#315270` | - | 3928 | images (16).jpeg |
| agua | ext primavera #3a99ae | `#103341` | `#0c6178` | `#3a99ae` | `#5ac1ff` | 10394 | images (11).jpeg, images (24).jpeg |
| agua | ext primavera_verao #0cb2cc | `#2a7598` | `#3888ba` | `#0cb2cc` | - | 206978 | images (10)(2).jpeg, images (19).jpeg, images (35).jpeg, images (37).jpeg, images (42).jpeg, images (43).jpeg, images (45).jpeg |
| agua | ext primavera_verao #2a78c1 | `#0b4e8d` | `#1863ac` | `#2a78c1` | - | 58346 | images (36).jpeg |
| agua | ext primavera_verao #227297 | `#041830` | `#0b365a` | `#227297` | - | 56813 | images (13)(2).jpeg, images (18)(2).jpeg, images (47).jpeg |
| agua | ext verao #25a9c1 | `#095166` | `#137481` | `#25a9c1` | - | 15596 | images (12).jpeg, images (21)(2).jpeg |
| asfalto | ext primavera #4a423c | `#483f3b` | `#49403b` | `#4a423c` | - | 2800 | images (50).jpeg |
| barranco | ext primavera_verao #6c6c1f | `#2b1906` | `#483310` | `#6c6c1f` | `#348c22` | 16424 | images (36).jpeg |
| barranco_musgo | ext primavera_verao #58a224 | `#4a3d0b` | `#715c12` | `#58a224` | - | 6328 | images (15)(2).jpeg |
| folhagem | ext outono #3ea14b | `#0c3e1e` | `#1e6736` | `#3ea14b` | - | 29423 | images (49).jpeg |
| folhagem | ext outono #4ca24c | `#063216` | `#1a542a` | `#4ca24c` | `#008200` | 1789 | images (16).jpeg |
| folhagem | ext primavera #57b42b | `#16501e` | `#348825` | `#57b42b` | - | 394294 | images (11).jpeg, images (24).jpeg, images (26).jpeg, images (38).jpeg, images (50).jpeg |
| folhagem | ext primavera_verao #63b426 | `#0e4e1a` | `#298127` | `#63b426` | - | 589779 | images (10)(2).jpeg, images (15)(2).jpeg, images (19).jpeg, images (35).jpeg, images (37).jpeg, images (42).jpeg, images (43).jpeg, images (45).jpeg |
| folhagem | ext primavera_verao #429832 | `#0b551f` | `#25791d` | `#429832` | - | 44355 | images (36).jpeg |
| folhagem | ext primavera_verao #76a510 | `#103411` | `#306219` | `#76a510` | - | 87931 | images (13)(2).jpeg, images (18)(2).jpeg, images (47).jpeg |
| folhagem | ext verao #8ecb1b | `#1c5112` | `#4b8b1e` | `#8ecb1b` | - | 158597 | images (12).jpeg, images (14).jpeg, images (21)(2).jpeg |
| folhagem_acento | ext primavera #f6bdfd | `#6e3a78` | `#a97fae` | `#f6bdfd` | `#4bb223` | 2536 | images (50).jpeg |
| folhagem_outono | ext outono #e6751b | `#42081f` | `#721925` | `#e6751b` | `#ffff00` `#ad0021` | 12809 | images.png |
| grama | ext primavera_verao #b5df18 | `#684d1e` | `#94bd06` | `#b5df18` | - | 1770 | images (10)(2).jpeg |
| grama | ext primavera_verao #41972f | `#095923` | `#247917` | `#41972f` | - | 7337 | images (36).jpeg |
| lenha | ext outono #b15e16 | `#5b140f` | `#79250d` | `#b15e16` | - | 9200 | images.png |
| madeira | ext primavera_verao #765c27 | `#573d12` | `#6d531f` | `#765c27` | - | 6087 | images (43).jpeg |
| movel_madeira | int #b77b44 | `#331f1d` | `#6d4c2b` | `#b77b44` | - | 4661 | images (20)(1).jpeg, images (23)(1).jpeg |
| neve | ext inverno #f7fefe | `#c7e7e9` | `#c9fbfb` | `#f7fefe` | - | 109232 | images (29).jpeg |
| parede_madeira | ext outono #faa549 | `#964a13` | `#e58d34` | `#faa549` | - | 3080 | images.png |
| parede_madeira | ext primavera #ce5632 | `#640916` | `#8d1b14` | `#ce5632` | - | 1477 | images (11).jpeg |
| parede_papel | int #a1c9d1 | `#7f231f` | `#9a4229` | `#a1c9d1` | - | 10638 | images (19)(1).jpeg, images (23)(1).jpeg |
| parede_papel | int #aef2bb | `#4c2f26` | `#8d8e6f` | `#aef2bb` | - | 9246 | images (22)(1).jpeg |
| parede_tijolo | int #b5967e | `#341c1a` | `#5e4633` | `#b5967e` | `#4c236a` `#125d93` | 1917 | images (20)(1).jpeg |
| pedra | ext outono #9c8f71 | `#493729` | `#7f745f` | `#9c8f71` | `#c6b98c` | 2369 | images.png |
| piso_ceramico | int #d98e61 | `#4e2a1e` | `#b66b46` | `#d98e61` | - | 6343 | images (19)(1).jpeg, images (20)(1).jpeg |
| piso_ceramico | int #5986af | `#030641` | `#02046d` | `#5986af` | - | 4981 | images (22)(1).jpeg |
| piso_madeira | ext outono #d77b1d | `#7f3a16` | `#c16b1b` | `#d77b1d` | - | 4160 | images.png |
| piso_madeira | int #c38e5a | `#745632` | `#b1753e` | `#c38e5a` | - | 2982 | images (23)(1).jpeg |
| piso_tijolo | ext primavera #c28148 | `#672f0c` | `#9d5c3e` | `#c28148` | - | 2286 | images (11).jpeg |
| solo_arado | ext primavera_verao #518958 | `#474c2b` | `#91561a` | `#518958` | - | 2940 | images (10)(2).jpeg |
| solo_terra | ext primavera #e8af2b | `#62a427` | `#e1a926` | `#e8af2b` | - | 2814 | images (50).jpeg |
| solo_terra | ext primavera_verao #fab112 | `#44881d` | `#c09d33` | `#fab112` | `#52ac25` | 14242 | images (10)(2).jpeg, images (15)(2).jpeg, images (43).jpeg |
| solo_terra | ext verao #f0af26 | `#2b610b` | `#e9a720` | `#f0af26` | - | 5900 | images (14).jpeg |
| tecido_flor_acento | ext primavera #e875d3 | `#410b3b` | `#771f6f` | `#e875d3` | - | 3457 | images (11).jpeg |
| tecido_sofa | int #637c67 | `#324737` | `#516b59` | `#637c67` | - | 2891 | images (20)(1).jpeg |
| tecido_sofa | int #a7d5bd | `#88b6ae` | `#99c7b2` | `#a7d5bd` | - | 2952 | images (22)(1).jpeg |
| tecido_tapete | int #8a8b5e | `#57391c` | `#617a4b` | `#8a8b5e` | `#9a553c` `#cc7d3e` | 1189 | images (23)(1).jpeg |
| telha | ext outono #b73c19 | `#89280c` | `#89280c` | `#b73c19` | - | 2880 | images.png |
| telha | ext primavera #d55329 | `#740a0f` | `#a12a16` | `#d55329` | - | 5161 | images (11).jpeg |
| telha | ext primavera_verao #c45930 | `#631a11` | `#8f2919` | `#c45930` | - | 5525 | images (10)(2).jpeg |

## Ruidos conhecidos (nao usar sem revisar)
- `piso_ceramico int #5986af` (sombra/base azul-marinho `#030641`/`#02046d`): a caixa pegou fundo do recorte; descartar ate remarcar.
- `solo_terra` com sombra verde (`#62a427`, `#44881d`): caixas pegaram grama na borda; valem luz/base dourada, nao a sombra.
- `parede_tijolo` acentos roxo/azul (`#4c236a`, `#125d93`): objetos de prateleira, nao parede.
- `neve` base `#c7e7e9` / luz `#c9fbfb` e sombra mais clara que a base por saturacao de cena de inverno; usar so como faixa clara.
- `lenha`, `folhagem_outono`, `parede_madeira ext outono`, `piso_madeira ext outono`, `pedra`, `telha outono` vem de UMA imagem (`images.png`): cobertura minima, tratar como amostra unica.
- Percentis medem imagem JPEG reduzida (artefatos de compressao); a paleta e orientacao de matiz/valor, nao tabela exata de pixels.


## Catalogo das 83 imagens

| # | Arquivo | Estado |
|---|---|---|
| 0 | images (1).png | fora: sprite de estufa isolado |
| 1 | images (10)(1).jpeg | pendente: mapa-resumo/interior em escala reduzida (caixas por material ainda nao marcadas) |
| 2 | images (10)(2).jpeg | amostrada: ext primavera_verao dia |
| 3 | images (10).jpeg | fora: folha de sprites de personagem (mod) |
| 4 | images (11)(1).jpeg | pendente: mapa-resumo/interior em escala reduzida (caixas por material ainda nao marcadas) |
| 5 | images (11)(2).jpeg | pendente: exterior modificado (jardim) |
| 6 | images (11).jpeg | amostrada: ext primavera dia |
| 7 | images (12)(1).jpeg | pendente: mapa-resumo/interior em escala reduzida (caixas por material ainda nao marcadas) |
| 8 | images (12)(2).jpeg | pendente: exterior modificado (bosque) |
| 9 | images (12).jpeg | amostrada: ext verao dia |
| 10 | images (13)(1).jpeg | pendente: mapa-resumo/interior em escala reduzida (caixas por material ainda nao marcadas) |
| 11 | images (13)(2).jpeg | amostrada: ext primavera_verao noite |
| 12 | images (13).jpeg | pendente: mapa-resumo/interior em escala reduzida (caixas por material ainda nao marcadas) |
| 13 | images (14)(1).jpeg | pendente: mapa-resumo/interior em escala reduzida (caixas por material ainda nao marcadas) |
| 14 | images (14)(2).jpeg | pendente: mapa-resumo/interior em escala reduzida (caixas por material ainda nao marcadas) |
| 15 | images (14).jpeg | amostrada: ext verao dia |
| 16 | images (15)(1).jpeg | pendente: exterior outono/estufa - caixas por material pendentes |
| 17 | images (15)(2).jpeg | amostrada: ext primavera_verao dia |
| 18 | images (15).jpeg | pendente: mapa-resumo/interior em escala reduzida (caixas por material ainda nao marcadas) |
| 19 | images (16)(1).jpeg | pendente: mapa-resumo/interior em escala reduzida (caixas por material ainda nao marcadas) |
| 20 | images (16)(2).jpeg | fora: diagrama de upgrades |
| 21 | images (16).jpeg | amostrada: ext outono noite |
| 22 | images (17)(1).jpeg | pendente: mapa-resumo/interior em escala reduzida (caixas por material ainda nao marcadas) |
| 23 | images (17)(2).jpeg | pendente: mapa-resumo/interior em escala reduzida (caixas por material ainda nao marcadas) |
| 24 | images (17).jpeg | pendente: mapa-resumo/interior em escala reduzida (caixas por material ainda nao marcadas) |
| 25 | images (18)(1).jpeg | pendente: mapa-resumo/interior em escala reduzida (caixas por material ainda nao marcadas) |
| 26 | images (18)(2).jpeg | amostrada: ext primavera_verao noite |
| 27 | images (18).jpeg | fora: folha de sprites |
| 28 | images (19)(1).jpeg | amostrada: int - dia |
| 29 | images (19)(2).jpeg | pendente: mapa-resumo/interior em escala reduzida (caixas por material ainda nao marcadas) |
| 30 | images (19).jpeg | amostrada: ext primavera_verao dia |
| 31 | images (20)(1).jpeg | amostrada: int - dia |
| 32 | images (20)(2).jpeg | pendente: mapa-resumo/interior em escala reduzida (caixas por material ainda nao marcadas) |
| 33 | images (20).jpeg | pendente: mapa-resumo/interior em escala reduzida (caixas por material ainda nao marcadas) |
| 34 | images (21)(1).jpeg | pendente: mapa-resumo/interior em escala reduzida (caixas por material ainda nao marcadas) |
| 35 | images (21)(2).jpeg | amostrada: ext verao dia |
| 36 | images (21).jpeg | fora: retratos e sprites |
| 37 | images (22)(1).jpeg | amostrada: int - noite |
| 38 | images (22)(2).jpeg | pendente: mapa-resumo/interior em escala reduzida (caixas por material ainda nao marcadas) |
| 39 | images (22).jpeg | pendente: mapa-resumo/interior em escala reduzida (caixas por material ainda nao marcadas) |
| 40 | images (23)(1).jpeg | amostrada: int - dia |
| 41 | images (23)(2).jpeg | pendente: mapa-resumo/interior em escala reduzida (caixas por material ainda nao marcadas) |
| 42 | images (23).jpeg | pendente: mina (caverna) |
| 43 | images (24)(1).jpeg | pendente: mapa-resumo/interior em escala reduzida (caixas por material ainda nao marcadas) |
| 44 | images (24)(2).jpeg | pendente: exterior com marcacao vermelha sobreposta |
| 45 | images (24).jpeg | amostrada: ext primavera dia |
| 46 | images (25)(1).jpeg | pendente: exterior - caixas pendentes |
| 47 | images (25).jpeg | fora: folha de animais |
| 48 | images (26)(1).jpeg | pendente: mapa-resumo/interior em escala reduzida (caixas por material ainda nao marcadas) |
| 49 | images (26).jpeg | amostrada: ext primavera dia |
| 50 | images (27)(1).jpeg | pendente: mapa-resumo/interior em escala reduzida (caixas por material ainda nao marcadas) |
| 51 | images (27).jpeg | pendente: fazenda no outono - caixas pendentes |
| 52 | images (28)(1).jpeg | pendente: mapa-resumo/interior em escala reduzida (caixas por material ainda nao marcadas) |
| 53 | images (28).jpeg | fora: anuncio com faixa de texto |
| 54 | images (29)(1).jpeg | pendente: mapa-resumo/interior em escala reduzida (caixas por material ainda nao marcadas) |
| 55 | images (29).jpeg | amostrada: ext inverno dia |
| 56 | images (30).jpeg | pendente: mapa-resumo/interior em escala reduzida (caixas por material ainda nao marcadas) |
| 57 | images (31).jpeg | pendente: menu de habilidades sobre a cena |
| 58 | images (32).jpeg | pendente: interior noturno do bar - caixas pendentes |
| 59 | images (33).jpeg | fora: evento com faixa de anuncio |
| 60 | images (34).jpeg | fora: menu de personagem |
| 61 | images (35).jpeg | amostrada: ext primavera_verao dia |
| 62 | images (36).jpeg | amostrada: ext primavera_verao entardecer |
| 63 | images (37).jpeg | amostrada: ext primavera_verao dia |
| 64 | images (38).jpeg | amostrada: ext primavera dia |
| 65 | images (39).jpeg | pendente: estacao de trem |
| 66 | images (40).jpeg | fora: anuncio |
| 67 | images (41).jpeg | pendente: centro comunitario interior - caixas pendentes |
| 68 | images (42).jpeg | amostrada: ext primavera_verao dia |
| 69 | images (43).jpeg | amostrada: ext primavera_verao dia |
| 70 | images (44).jpeg | pendente: praia |
| 71 | images (45).jpeg | amostrada: ext primavera_verao dia |
| 72 | images (46).jpeg | pendente: dialogo sobre a cena |
| 73 | images (47).jpeg | amostrada: ext primavera_verao noite |
| 74 | images (48).jpeg | pendente: mapa-resumo/interior em escala reduzida (caixas por material ainda nao marcadas) |
| 75 | images (49).jpeg | amostrada: ext outono dia |
| 76 | images (50).jpeg | amostrada: ext primavera dia |
| 77 | images (51).jpeg | fora: folha de sprites |
| 78 | images (52).jpeg | fora: retrato ampliado |
| 79 | images (53).jpeg | pendente: dialogo sobre a cena |
| 80 | images (54).jpeg | pendente: visao isometrica de mod |
| 81 | images(1).png | pendente: mapa-resumo/interior em escala reduzida (caixas por material ainda nao marcadas) |
| 82 | images.png | amostrada: ext outono dia |
