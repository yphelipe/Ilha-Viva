# Auditoria retroativa de paleta por conjunto | 16/12/2026

Diretriz de Yan: a paleta medida (`PALETA_STARDEW_MEDIDA.md`) vale para o jogo inteiro, inclusive o que ja foi feito ou aprovado. Esta e a **triagem** automatica por conjunto (`python3 tools/auditar_paleta_jogo.py`); ela nao aprova nem reprova arte: aponta onde olhar em cena contra a referencia.

Metodo: distancia OKLab de cada pixel opaco ate a rampa sombra-base-luz (e acentos) dos materiais esperados; razao de croma conjunto/referencia; classes de cor. Tolerancia 0,06 OKLab. Pranchas dos conjuntos em `producao/paleta_stardew/conjuntos/`.

| Conjunto | Arquivos | Veredito | Dentro da rampa | Razao de croma | Direcao | Verde | Marrom/laranja | Bege | Azul/turquesa | Verm./coral |
|---|---|---|---|---|---|---|---|---|---|---|
| terreno_solo_grama | 128 | **CONFORME** | 80.5 % | 0.92 | croma compativel | 70.0 | 14.9 | 5.0 | 0.0 | 0.8 |
| agua | 16 | **REVISAR** | 39.9 % | 1.13 | croma compativel | 43.0 | 1.6 | 0.1 | 53.8 | 0.0 |
| vegetacao | 46 | **DIVERGENTE** | 50.6 % | 0.5 | mais dessaturado que a referencia | 33.1 | 19.8 | 1.4 | 8.3 | 14.7 |
| culturas | 25 | **DIVERGENTE** | 59.8 % | 0.51 | mais dessaturado que a referencia | 27.9 | 19.6 | 0.6 | 5.2 | 18.8 |
| fachadas_construcoes | 67 | **DIVERGENTE** | 64.1 % | 0.45 | mais dessaturado que a referencia | 2.6 | 29.8 | 3.3 | 8.0 | 26.0 |
| aderecos_oficio | 9 | **CONFORME** | 65.1 % | 1.0 | croma compativel | 0.7 | 48.1 | 3.9 | 9.2 | 23.1 |
| interiores_salas | 40 | **REVISAR** | 88.5 % | 0.63 | mais dessaturado que a referencia | 0.2 | 47.6 | 3.6 | 3.9 | 13.5 |
| mobiliario | 56 | **CONFORME** | 65.7 % | 1.05 | croma compativel | 1.4 | 38.9 | 3.6 | 7.4 | 24.0 |
| pecas_de_ambiente | 219 | **REVISAR** | 79.8 % | 0.72 | mais dessaturado que a referencia | 6.3 | 28.4 | 11.7 | 4.1 | 25.2 |
| objetos_exteriores | 34 | **CONFORME** | 58.6 % | 0.87 | croma compativel | 5.7 | 37.2 | 5.7 | 9.0 | 23.1 |
| animais | 40 | **SEM_MEDICAO_POR_MATERIAL** | - % | 0.73 | croma abaixo da media geral das cenas de referencia | 0.0 | 52.3 | 0.7 | 1.2 | 22.0 |
| personagens | 612 | **SEM_MEDICAO_POR_MATERIAL** | - % | 0.57 | croma abaixo da media geral das cenas de referencia | 7.2 | 22.3 | 4.4 | 14.5 | 19.6 |
| retratos | 5 | **SEM_MEDICAO_POR_MATERIAL** | - % | 0.57 | croma abaixo da media geral das cenas de referencia | 7.3 | 26.7 | 5.5 | 6.9 | 24.6 |
| icones_itens | 47 | **SEM_MEDICAO_POR_MATERIAL** | - % | 0.63 | croma abaixo da media geral das cenas de referencia | 3.6 | 32.7 | 5.3 | 2.3 | 26.9 |

## Estado por conjunto, evidencia e pendencias (registro cumulativo)

| Conjunto | Estado | Evidencia visual | Pendencia / acao |
|---|---|---|---|
| terreno_solo_grama | triado: compativel | `producao/paleta_stardew/conjuntos/terreno_solo_grama.png` | Verificar em cena por estacao e por regiao; coral/praia (`coral_mm60`) e o mais distante. |
| agua | triado: revisar | `producao/paleta_stardew/conjuntos/agua.png` | Lagoa mais clara/cinza que as aguas medidas (turquesa `#0cb2cc`/azul `#1863ac`); comparar em cena, bordas e reflexo; refazer por PixelLab se confirmado. |
| vegetacao | triado: divergente (croma 0,5x) | `producao/paleta_stardew/conjuntos/vegetacao.png` | Folhagem menos saturada que a medida (`#298127`/`#63b426`); incluir `arvore_a` recem-integrada. Refazer por habitat/estacao via PixelLab com HEX no prompt, sem filtro. |
| culturas | triado: divergente (croma 0,5x) | `producao/paleta_stardew/conjuntos/culturas.png` | Culturas devem ter verdes vivos e frutos em acento; refazer estagios mais frios/fracos (nabo, tomate). |
| fachadas_construcoes | triado: divergente (croma 0,45x apos separar personagem, poco e aderecos em 16/12/2026; antes 0,44x: a contaminacao nao explicava a divergencia) | `producao/paleta_stardew/conjuntos/fachadas_construcoes.png` | As tres fachadas p21 ja entram no conjunto; as piores continuam casa_d, fachada_casad_p2, galinheiro e as fachadas p21 (parede creme nao tem material equivalente na paleta medida). Telhados/paredes precisam de cor em grande superficie (verde-folha, ardosia-azulada, terracota) alem de madeira; planejado nas tres fachadas da vila e depois galinheiro/casa/celeiro/estufa. |
| aderecos_oficio | sem triagem anterior | `producao/paleta_stardew/conjuntos/aderecos_oficio.png` | Separado de fachadas em 16/12/2026: bancadas, cubas, mostruarios e tecidos de oficio; ver croma abaixo. |
| interiores_salas | triado: revisar (croma 0,63x) | `producao/paleta_stardew/conjuntos/interiores_salas.png` | Pisos/paredes mais dessaturados que as salas medidas; carregar cor da fachada para dentro; recompor mercearia, oficina, Teo. |
| mobiliario | triado: compativel | `producao/paleta_stardew/conjuntos/mobiliario.png` | Conferir moveis de oficio individualmente em sala. |
| pecas_de_ambiente | triado: revisar | `producao/paleta_stardew/conjuntos/pecas_de_ambiente.png` | Pecas de oficio/kit de interior: piores arquivos listados abaixo. |
| objetos_exteriores | triado: compativel | `producao/paleta_stardew/conjuntos/objetos_exteriores.png` | Conferir objetos de feira/servico em cena. |
| animais | sem medicao por material | `producao/paleta_stardew/conjuntos/animais.png` | Referencia de animais nao amostrada (folha de sprites). Croma abaixo da media geral: revisar pelagem/penas em cena. |
| personagens | sem medicao por material | `producao/paleta_stardew/conjuntos/personagens.png` | Pele/cabelo/roupas sem referencia medida; croma 0,57x da media geral. Comparar cor de roupa e contraste com a paisagem; so alterar com aprovacao de Yan (identidade aprovada). |
| retratos | sem medicao por material | `producao/paleta_stardew/conjuntos/retratos.png` | Idem personagens. |
| icones_itens | sem medicao por material | `producao/paleta_stardew/conjuntos/icones_itens.png` | Icones de itens e UI; croma 0,63x da media; comparar com itens de referencia. |

## Piores arquivos por conjunto (candidatos a refazer em PixelLab)

- **terreno_solo_grama**: `terrain/coral_mm60/llll.png` (0.146), `terrain/coral_mm60/llul.png` (0.118), `terrain/coral_mm60/lull.png` (0.109), `terrain/coral_mm60/ulll.png` (0.106), `terrain/coral_mm60/ulul.png` (0.082)
- **agua**: `terrain/lagoa/llll.png` (0.169), `terrain/lagoa/ulll.png` (0.143), `terrain/lagoa/llul.png` (0.142), `terrain/lagoa/lull.png` (0.14), `terrain/lagoa/lllu.png` (0.135)
- **vegetacao**: `sprites/jacaranda_f1.png` (0.094), `sprites/lenha_f1.png` (0.082), `sprites/capim_alto_f1.png` (0.08), `sprites/flor_b.png` (0.079), `sprites/sementeira_tinturaria_cabo.png` (0.072)
- **culturas**: `sprites/cultura_nabo_0.png` (0.153), `sprites/cultura_tomate_2.png` (0.147), `sprites/cultura_nabo_2.png` (0.105), `sprites/cultura_tomate_3.png` (0.091), `sprites/cultura_mandioca_0.png` (0.059)
- **fachadas_construcoes**: `sprites/casa_d.png` (0.1), `sprites/fachada_casad_p2.png` (0.095), `sprites/galinheiro_casa_amp_obra1.png` (0.094), `sprites/fachada_mercearia_p21.png` (0.093), `sprites/galinheiro_casa_poedeiras.png` (0.088)
- **aderecos_oficio**: `sprites/bancada_enseada_fibras.png` (0.108), `sprites/urdidura_tinturaria_cabo.png` (0.108), `sprites/mostruario_tinturaria_cabo.png` (0.08), `sprites/faixa_enseada_fibras.png` (0.064), `sprites/bancadas_tinturaria_cabo.png` (0.059)
- **interiores_salas**: `sprites/kit_benef_rosto.png` (0.075), `sprites/kit_vidro_pisoA.png` (0.066), `sprites/kit_vidro_rosto.png` (0.061), `sprites/kit_casa_pisoB.png` (0.059), `sprites/teo_int_cama.png` (0.057)
- **mobiliario**: `sprites/mov_casad_lareira.png` (0.118), `sprites/mov_casad_banqueta_a.png` (0.093), `sprites/mov_casad_prateleira_potes.png` (0.093), `sprites/mov_casad_banqueta_b.png` (0.093), `sprites/mov_loja_sacos.png` (0.086)
- **pecas_de_ambiente**: `sprites/oficio_encosta_florada.png` (0.1), `sprites/oficio_rota_lambril.png` (0.09), `sprites/oficio_rota_piso.png` (0.08), `sprites/oficio_oficina_bascula.png` (0.078), `sprites/kit_vidro_porta.png` (0.071)
- **objetos_exteriores**: `sprites/servico_cafe_mm49.png` (0.099), `sprites/carta_pescadores.png` (0.084), `sprites/estandarte_colheita_mm49.png` (0.082), `sprites/mesa_feira_f1.png` (0.078), `sprites/bomba_gotejo_mm49.png` (0.077)

## Arte nao classificada (precisa de regra ou e lixo)

0 PNG(s): 

## Conjuntos definidos por codigo (luz, clima, HUD)

Cores literais (`Color(`) por pasta de scripts: `ui` 256, `world` 89, `tests` 3, `scripts` 1.

Luz por dados (`godot/data/ambiente_luz.json`, um CanvasModulate por cena): exterior dia = (1,1,1) das 07:30 as 17:00; noite = (0.42,0.48,0.78) azul-violeta; crepusculo (0.95,0.72,0.6). Clima multiplica: nublado (0.88,0.90,0.97), chuva (0.72,0.79,0.92), neve (0.90,0.94,1). Interiores de dia entre (0.98-1.0, 0.96-1.0, 0.90-0.98), isto e, quase neutros e levemente quentes.

Situacao: **pendente de medicao em cena**. A comparacao correta e cena inteira por hora/estacao contra as cenas de referencia da mesma luz (noite 11,21,73,26; inverno 55; por estacao). Nenhum valor foi alterado por esta triagem.

## Honestidade do metodo

- Rampa de 3 pontos por material e coarse; um sprite pode estar "fora" por ter sombra mais escura ou acento legitimo. Por isso o veredito manda para revisao em cena, nao para refacao automatica.
- Materiais nao medidos nas referencias (peixe, penas, pele, cabelo, vidro, metal azulado) aparecem como SEM_MEDICAO_POR_MATERIAL e so tem croma geral.
- Estacoes: a paleta tem primavera/verao/outono/inverno desiguais; conjuntos sazonais precisam ser comparados por estacao na revisao visual.

