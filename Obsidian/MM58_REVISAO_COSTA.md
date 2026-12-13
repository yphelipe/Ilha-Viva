# MM58 | Sete originais e leitura das placas

**Para decisão visual de Yan** • Banco no mirante e taboa na margem norte da lagoa. Os dois são candidatos externos. Cinco outros usos foram reprovados. O APK conserva todos os desenhos ativos. O que muda na partida é a leitura das placas.

## Comparações a 1× e 2×

Clique em cada vista para abrir o mesmo quadro a 2×. Capturas do Godot 4.6.3 com a protagonista, na mesma câmera e iluminação dentro de cada par. O cenário usa 16 px por célula e a protagonista tem 28 px de altura útil. As posições de teste do mobiliário e dos marcos só existem na simulação das vistas. O ensaio do banco e da rede compara as texturas com as referências da vila, sem instalar serviços ou obstáculos no mapa.

### Banco de Teo • candidato

| Banco da vila, 37 × 27 | Piloto do mirante, 36 × 23 |
|---|---|
| [![](evidencias/mm58/familias/banco_base_frente_1x.png)](evidencias/mm58/familias/banco_base_frente_2x.png) | [![](evidencias/mm58/familias/banco_piloto_frente_1x.png)](evidencias/mm58/familias/banco_piloto_frente_2x.png) |
| [![](evidencias/mm58/familias/banco_base_atras_1x.png)](evidencias/mm58/familias/banco_base_atras_2x.png) | [![](evidencias/mm58/familias/banco_piloto_atras_1x.png)](evidencias/mm58/familias/banco_piloto_atras_2x.png) |

Na posição (112,54), a madeira lavada fica mais clara que a da vila. As pernas têm o mesmo apoio e o assento aparece de cima. A personagem passa pelos dois lados da fileira de duas células. Antes de promover, validar o uso com Teo e a posição definitiva junto à trilha.

### Taboa • candidata apenas na margem norte de água doce

| Taboa atual, 26 × 28 | Piloto, 25 × 27 |
|---|---|
| [![](evidencias/mm58/familias/taboa_base_norte_1x.png)](evidencias/mm58/familias/taboa_base_norte_2x.png) | [![](evidencias/mm58/familias/taboa_piloto_norte_1x.png)](evidencias/mm58/familias/taboa_piloto_norte_2x.png) |
| [![](evidencias/mm58/familias/taboa_base_margem_1x.png)](evidencias/mm58/familias/taboa_base_margem_2x.png) | [![](evidencias/mm58/familias/taboa_piloto_margem_1x.png)](evidencias/mm58/familias/taboa_piloto_margem_2x.png) |

Em (30,10) as espigas aparecem contra a grama. A leitura das folhas finas a 1× merece atenção. Reprovo o encaixe em (26,16), onde o bambu encobre parte do tufo. O teste de movimento nesse segundo ponto confirmou a passagem sobre a planta e a água bloqueada a leste. O ensaio não espalha a taboa no litoral salgado.

### Usos reprovados

| Referência do Ilha Viva | Piloto no mesmo quadro |
|---|---|
| [![](evidencias/mm58/feminino_base_sol_1x.png)](evidencias/mm58/feminino_base_sol_2x.png) | [![](evidencias/mm58/feminino_piloto_sol_1x.png)](evidencias/mm58/feminino_piloto_sol_2x.png) |
| [![](evidencias/mm58/familias/pandano_base_frente_1x.png)](evidencias/mm58/familias/pandano_base_frente_2x.png) | [![](evidencias/mm58/familias/pandano_piloto_frente_1x.png)](evidencias/mm58/familias/pandano_piloto_frente_2x.png) |
| [![](evidencias/mm58/familias/lucia_base_1x.png)](evidencias/mm58/familias/lucia_base_2x.png) | [![](evidencias/mm58/familias/lucia_piloto_1x.png)](evidencias/mm58/familias/lucia_piloto_2x.png) |
| [![](evidencias/mm58/familias/rocha_base_atras_1x.png)](evidencias/mm58/familias/rocha_base_atras_2x.png) | [![](evidencias/mm58/familias/rocha_piloto_atras_1x.png)](evidencias/mm58/familias/rocha_piloto_atras_2x.png) |
| [![](evidencias/mm58/familias/rede_base_atras_1x.png)](evidencias/mm58/familias/rede_base_atras_2x.png) | [![](evidencias/mm58/familias/rede_piloto_atras_1x.png)](evidencias/mm58/familias/rede_piloto_atras_2x.png) |

* [Placa](MM58_PLACA_PONTA.md) • O painel diagonal não comunica a seta. A leitura pelos quatro lados funciona.
* Pandano • 50 × 72 ultrapassa o máximo de 48 × 56. Há solo incorporado às raízes e a copa invade a trilha.
* Lúcia • O Bitforge entregou uma figura inteira de 55 × 89 com touca, sem os óculos e o coque. A moldura de 64 × 64 não comporta o corpo. Conferidos o [sprite sul](../godot/art/characters/lucia/Idle_rotations_south.png), o retrato B e a [expressão da MM32](evidencias/mm58/familias/lucia_mm32_2x.png). Somente a paleta permitida do sprite sul entrou no pedido.
* Rocha • 36 × 28 fica entre a pedra pequena de até 28 × 20 e a grande a partir de 38 × 30. O volume é mais escuro que a costa. O ensaio de oclusão usou um apoio central experimental.
* Rede • Há apoios verticais e espaço atrás, mas faltam malha e boias. A faixa opaca entre os postes se parece com uma rede de descanso.

## Rastreabilidade

O vínculo HTTP já funcional da sessão foi usado apenas no processo do cliente. O cliente, os segredos e as permissões permaneceram inalterados. Os sete pedidos síncronos passaram individualmente pela prévia sem cobrança, consulta autenticada, lançamento único, conferência do retorno e conciliação de saldo. O servidor retornou a imagem na própria resposta. Os identificadores terminados em `:sync` são recibos locais e não IDs de jobs assíncronos. Não houve reenvio.

**783,6 → 776,6 créditos.** Sete débitos de 1. Reserva de 300. Conferência do último lançamento em 13/12/2026 às 23h13 UTC. No total acumulado do ledger, H3 objetos consumiu 12 de 15, H3 vegetação e terreno 16 de 30, H4 personagens 4 de 30. Nenhum limite foi transferido.

| Ordem e PNG | Caixa útil | Opacos / transparentes | Saldo após | Commit |
|---|---:|---:|---:|---|
| 1. [placa_ponta_mm58](../art_rejeitados/mm58/placa_ponta_mm58.png) | 18 × 30 | 256 / 284 | 782,6 | [065b4c3](https://github.com/yphelipe/Ilha-Viva/commit/065b4c3) |
| 2. [pandano_ponta_mm58](../art_rejeitados/mm58/pandano_ponta_mm58.png) | 50 × 72 | 2100 / 1500 | 781,6 | [e275877](https://github.com/yphelipe/Ilha-Viva/commit/e275877) |
| 3. [retrato_lucia_sorriso_mm58](../art_rejeitados/mm58/retrato_lucia_sorriso_mm58.png) | 55 × 89 | 2832 / 2063 | 780,6 | [5cc98f2](https://github.com/yphelipe/Ilha-Viva/commit/5cc98f2) |
| 4. [banco_mirante_mm58](../art_candidatos/mm58/banco_mirante_mm58.png) | 36 × 23 | 590 / 238 | 779,6 | [4468686](https://github.com/yphelipe/Ilha-Viva/commit/4468686) |
| 5. [rocha_mare_mm58](../art_rejeitados/mm58/rocha_mare_mm58.png) | 36 × 28 | 679 / 329 | 778,6 | [fd1f093](https://github.com/yphelipe/Ilha-Viva/commit/fd1f093) |
| 6. [rede_boias_ponta_mm58](../art_rejeitados/mm58/rede_boias_ponta_mm58.png) | 48 × 32 | 879 / 657 | 777,6 | [9bc6568](https://github.com/yphelipe/Ilha-Viva/commit/9bc6568) |
| 7. [taboa_ponta_mm58](../art_candidatos/mm58/taboa_ponta_mm58.png) | 25 × 27 | 192 / 483 | 776,6 | [c427b37](https://github.com/yphelipe/Ilha-Viva/commit/c427b37) |

Os [recibos](evidencias/mm58/recibos.json) identificam PNG original, resposta, hash SHA-256 e recorte. O [auditor](../tools/auditar_mm58.py) verifica a conta, a escala e cada pixel RGBA comparado ao original sem a margem transparente. Todos têm alfa binário. Nenhuma imagem foi esticada. As cinco máscaras de volumes em tools/guias ficam fora da exportação. O contrato dos seis ensaios independentes não atribui aceite ao anterior. A fila está encerrada.

## Percurso e leitura no celular

| Antes da correção | Depois da correção |
|---|---|
| ![](evidencias/mm58/antes/feminino_nota_1.png) | ![](evidencias/mm58/passeio/feminino_nota_1.png) |
| ![](evidencias/mm58/antes/masculino_caderno.png) | ![](evidencias/mm58/passeio/masculino_caderno.png) |

O aviso da primeira placa terminava fora da tela. Avançando rapidamente, as leituras anteriores se sobrepunham ao diálogo. Agora uma faixa com quebra por palavras acompanha o lado livre do relógio. O boletim da manhã aguarda, a nova leitura substitui a anterior e a conversa fecha a faixa. A primeira placa tinha 90 caracteres, a segunda 69. Ambas respeitam o limite de 64 no mapa e no gerador.

**Como jogar.** No dia 7 ou 21, fora do inverno, com sol ou céu nublado, siga pela costa até a Ponta. Espere a chegada de Teo ao mirante. Com a mão equipada, use A na placa de entrada (103,61), no mirante (110,55) e no bosque (112,66). Volte a falar com ele na Ponta. Na prova de primavera, Teo chegou ao mirante às 13h e foi reencontrado no bosque às 15h20.

**Regressão.** No Godot 4.6.3 Linux, o [percurso em 1170 × 540](evidencias/mm58/passeio) saiu da fazenda e voltou à célula (7,9). Foram 1.449 passos de simulação por avatar, sem mover Teo ou o jogador por atalho. A prova repetiu cada toque de leitura e verificou o save após cada placa. O encontro rendeu 15 pontos de amizade uma única vez. A recarga preservou o registro. A repetição da conversa e o retorno foram testados na partida original.

As [15 suítes e provas em cena](evidencias/mm58/qa.txt) incluem 54 casos de primeira leitura e repetição nas larguras lógicas 480, 540 e 585. O mapa passou em 444 configurações com 32 destinos. A captura usa perfil isolado, sem conta PixelLab. Para reproduzir em um projeto importado com display gráfico, executar estes comandos na raiz.

```sh
python3 -B tools/test_mm58_pixellab.py
python3 -B tools/auditar_mm58.py
python3 -B tools/check_mundo_mm24.py
GODOT=godot bash tools/qa_ponta_mm58.sh
```

A pasta de saída contém 94 comparações individuais a 1× ou 2× e 12 imagens do passeio. No repositório também ficam dois quadros anteriores à correção do HUD. Não há importação desses arquivos pelo Godot. A ficha de entrega e os resultados Android estão no [checkpoint](00_CHECKPOINT.md).
