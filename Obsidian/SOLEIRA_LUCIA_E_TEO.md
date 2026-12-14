# Entrada da mercearia e chegada de Teo

[Estoque, varal e galpão](ESTOQUE_E_FIBRAS.md) · [Caminhada por frequência](padaria_moinho/soleira/movimento.txt)

## Um percurso e duas janelas de medição

Godot 4.6.3, dia 3 às 7h30, tempo limpo. O diagnóstico usa a simulação do jogo e os dois avatares. Os resultados coincidiram. A primeira contagem segue a observação de `qa_play.gd` após a primeira aparição até entrar na célula da lagoa. A segunda vai do pé na porta (968, 190) ao pé no destino (1048, 158). Na curva, soma os dois segmentos ortogonais. A velocidade nominal de Teo permanece 34 px/s.

| Hz simulados | Quadros andando na primeira janela | Tempo | Distância entre amostras | Média | Percurso integral | Tempo integral | Média integral |
|---:|---:|---:|---:|---:|---:|---:|---:|
| 10 | 31 | 3,20 s | 107,61 px | 33,63 px/s | 112 px | 3,30 s | 33,94 px/s |
| 20 | 64 | 3,20 s | 108,70 px | 33,97 px/s | 112 px | 3,30 s | 33,94 px/s |
| 30 | 96 | 3,20 s | 108,48 px | 33,90 px/s | 112 px | 3,30 s | 33,94 px/s |
| 60 | 192 | 3,20 s | 108,71 px | 33,97 px/s | 112 px | 3,30 s | 33,94 px/s |

A primeira medição perde o deslocamento inicial, corta a curva no quadro da mudança de direção e pode terminar antes da parada completa. Na jogada local da base b0497613 com renderização por software, 287 verificações passaram e uma falhou. Foram 31 quadros andando, maior passo 4,04 px. O teste original exige mais de 60 quadros e passo abaixo de 12 px. Ele continua intacto. A prova adicional a taxas controladas verifica o limite físico por passo, a duração, o caminho e a chegada. Essas taxas são da simulação e não representam FPS medidos em aparelho.

## Leitura e circulação

O nome da ferramenta foi para a faixa superior da mercearia, do lado oposto ao relógio. Ao sair, volta ao slot. A e B continuam com 44 × 44 e 30 × 30 unidades lógicas. Os mesmos gestos passaram da rua para a loja, do fundo da loja à saída e de volta à rua. Antes, o rótulo cruzava duas células da soleira nas quatro vistas internas de cada avatar. Depois, zero interseções.

A nassa foi assentada no fundo da faixa de armazenamento da sala de cartas. O vão e a luz foram junto para o lado da chapa. A posição do móvel no plano físico continua nas mesmas três células. A distância vertical mínima entre as caixas de contorno passou de −7 px para +6 px. A medida usa o recorte opaco da textura animada, 98 amostras por avatar incluindo os dois formatos. A cena usa chuva para que Teo esteja em casa na passagem da rotina das 9h para as 10h. A carta permanece interativa. O ensaio inicia na rua junto a cada propriedade. A caminhada completa pela vila é testada separadamente.

Arte PixelLab já em uso. Nenhum pedido adicional. As imagens abaixo são capturas integrais de desktop, mesmo pé, horário, clima, câmera e controles, em zoom de jogo. A coluna esquerda registra b0497613.

### Avatar feminino

[Medições da base](padaria_moinho/soleira/s3feminino.txt) · [Medições da revisão](padaria_moinho/soleira/s4feminino.txt)

| Cena | Antes | Depois |
|---|---|---|
| 16∶9 · entrada | [![feminino · entrada · 960](padaria_moinho/soleira/s3_feminino_960_entrada.png)](padaria_moinho/soleira/s3_feminino_960_entrada.png) | [![feminino · entrada · 960](padaria_moinho/soleira/s4_feminino_960_entrada.png)](padaria_moinho/soleira/s4_feminino_960_entrada.png) |
| 16∶9 · saída | [![feminino · saida · 960](padaria_moinho/soleira/s3_feminino_960_saida.png)](padaria_moinho/soleira/s3_feminino_960_saida.png) | [![feminino · saida · 960](padaria_moinho/soleira/s4_feminino_960_saida.png)](padaria_moinho/soleira/s4_feminino_960_saida.png) |
| 16∶9 · rua | [![feminino · rua · 960](padaria_moinho/soleira/s3_feminino_960_rua.png)](padaria_moinho/soleira/s3_feminino_960_rua.png) | [![feminino · rua · 960](padaria_moinho/soleira/s4_feminino_960_rua.png)](padaria_moinho/soleira/s4_feminino_960_rua.png) |
| 16∶9 · cesto | [![feminino · cesto · 960](padaria_moinho/soleira/s3_feminino_960_cesto.png)](padaria_moinho/soleira/s3_feminino_960_cesto.png) | [![feminino · cesto · 960](padaria_moinho/soleira/s4_feminino_960_cesto.png)](padaria_moinho/soleira/s4_feminino_960_cesto.png) |
| 16∶9 · passo | [![feminino · passo · 960](padaria_moinho/soleira/s3_feminino_960_passo.png)](padaria_moinho/soleira/s3_feminino_960_passo.png) | [![feminino · passo · 960](padaria_moinho/soleira/s4_feminino_960_passo.png)](padaria_moinho/soleira/s4_feminino_960_passo.png) |
| 19,5∶9 · entrada | [![feminino · entrada · 1170](padaria_moinho/soleira/s3_feminino_1170_entrada.png)](padaria_moinho/soleira/s3_feminino_1170_entrada.png) | [![feminino · entrada · 1170](padaria_moinho/soleira/s4_feminino_1170_entrada.png)](padaria_moinho/soleira/s4_feminino_1170_entrada.png) |
| 19,5∶9 · saída | [![feminino · saida · 1170](padaria_moinho/soleira/s3_feminino_1170_saida.png)](padaria_moinho/soleira/s3_feminino_1170_saida.png) | [![feminino · saida · 1170](padaria_moinho/soleira/s4_feminino_1170_saida.png)](padaria_moinho/soleira/s4_feminino_1170_saida.png) |
| 19,5∶9 · rua | [![feminino · rua · 1170](padaria_moinho/soleira/s3_feminino_1170_rua.png)](padaria_moinho/soleira/s3_feminino_1170_rua.png) | [![feminino · rua · 1170](padaria_moinho/soleira/s4_feminino_1170_rua.png)](padaria_moinho/soleira/s4_feminino_1170_rua.png) |
| 19,5∶9 · cesto | [![feminino · cesto · 1170](padaria_moinho/soleira/s3_feminino_1170_cesto.png)](padaria_moinho/soleira/s3_feminino_1170_cesto.png) | [![feminino · cesto · 1170](padaria_moinho/soleira/s4_feminino_1170_cesto.png)](padaria_moinho/soleira/s4_feminino_1170_cesto.png) |
| 19,5∶9 · passo | [![feminino · passo · 1170](padaria_moinho/soleira/s3_feminino_1170_passo.png)](padaria_moinho/soleira/s3_feminino_1170_passo.png) | [![feminino · passo · 1170](padaria_moinho/soleira/s4_feminino_1170_passo.png)](padaria_moinho/soleira/s4_feminino_1170_passo.png) |

### Avatar masculino

[Medições da base](padaria_moinho/soleira/s3masculino.txt) · [Medições da revisão](padaria_moinho/soleira/s4masculino.txt)

| Cena | Antes | Depois |
|---|---|---|
| 16∶9 · entrada | [![masculino · entrada · 960](padaria_moinho/soleira/s3_masculino_960_entrada.png)](padaria_moinho/soleira/s3_masculino_960_entrada.png) | [![masculino · entrada · 960](padaria_moinho/soleira/s4_masculino_960_entrada.png)](padaria_moinho/soleira/s4_masculino_960_entrada.png) |
| 16∶9 · saída | [![masculino · saida · 960](padaria_moinho/soleira/s3_masculino_960_saida.png)](padaria_moinho/soleira/s3_masculino_960_saida.png) | [![masculino · saida · 960](padaria_moinho/soleira/s4_masculino_960_saida.png)](padaria_moinho/soleira/s4_masculino_960_saida.png) |
| 16∶9 · rua | [![masculino · rua · 960](padaria_moinho/soleira/s3_masculino_960_rua.png)](padaria_moinho/soleira/s3_masculino_960_rua.png) | [![masculino · rua · 960](padaria_moinho/soleira/s4_masculino_960_rua.png)](padaria_moinho/soleira/s4_masculino_960_rua.png) |
| 16∶9 · cesto | [![masculino · cesto · 960](padaria_moinho/soleira/s3_masculino_960_cesto.png)](padaria_moinho/soleira/s3_masculino_960_cesto.png) | [![masculino · cesto · 960](padaria_moinho/soleira/s4_masculino_960_cesto.png)](padaria_moinho/soleira/s4_masculino_960_cesto.png) |
| 16∶9 · passo | [![masculino · passo · 960](padaria_moinho/soleira/s3_masculino_960_passo.png)](padaria_moinho/soleira/s3_masculino_960_passo.png) | [![masculino · passo · 960](padaria_moinho/soleira/s4_masculino_960_passo.png)](padaria_moinho/soleira/s4_masculino_960_passo.png) |
| 19,5∶9 · entrada | [![masculino · entrada · 1170](padaria_moinho/soleira/s3_masculino_1170_entrada.png)](padaria_moinho/soleira/s3_masculino_1170_entrada.png) | [![masculino · entrada · 1170](padaria_moinho/soleira/s4_masculino_1170_entrada.png)](padaria_moinho/soleira/s4_masculino_1170_entrada.png) |
| 19,5∶9 · saída | [![masculino · saida · 1170](padaria_moinho/soleira/s3_masculino_1170_saida.png)](padaria_moinho/soleira/s3_masculino_1170_saida.png) | [![masculino · saida · 1170](padaria_moinho/soleira/s4_masculino_1170_saida.png)](padaria_moinho/soleira/s4_masculino_1170_saida.png) |
| 19,5∶9 · rua | [![masculino · rua · 1170](padaria_moinho/soleira/s3_masculino_1170_rua.png)](padaria_moinho/soleira/s3_masculino_1170_rua.png) | [![masculino · rua · 1170](padaria_moinho/soleira/s4_masculino_1170_rua.png)](padaria_moinho/soleira/s4_masculino_1170_rua.png) |
| 19,5∶9 · cesto | [![masculino · cesto · 1170](padaria_moinho/soleira/s3_masculino_1170_cesto.png)](padaria_moinho/soleira/s3_masculino_1170_cesto.png) | [![masculino · cesto · 1170](padaria_moinho/soleira/s4_masculino_1170_cesto.png)](padaria_moinho/soleira/s4_masculino_1170_cesto.png) |
| 19,5∶9 · passo | [![masculino · passo · 1170](padaria_moinho/soleira/s3_masculino_1170_passo.png)](padaria_moinho/soleira/s3_masculino_1170_passo.png) | [![masculino · passo · 1170](padaria_moinho/soleira/s4_masculino_1170_passo.png)](padaria_moinho/soleira/s4_masculino_1170_passo.png) |

## Resultado da revisão f10ec2ed

A execução local de Godot 4.6.3 a 30 Hz simulados completou a jogada com 96 quadros andando, passo máximo 1,13 px e zero falhas. Na [jogada da CI](https://github.com/yphelipe/Ilha-Viva/actions/runs/49402554356), 86 quadros, máximo 1,69 px, zero falhas. Em ambos os avatares, compra, conversa e retorno em 1.008 passos e 13 toques. 1.696 movimentos e 172 migrações sem erro.

O [emulador Android API 35](https://github.com/yphelipe/Ilha-Viva/actions/runs/49402554236) passou com APK ARM64 de 41.253.821 bytes, +0,000000 MB sobre b0497613. SHA-256 `1315bb2ebefe11e2386ff9c3f4bd1866c8dffd781a5880d122559d89e78e16cd`. Auditoria de 78 texturas, 39.120 bytes compactados. Frente à MM48, +593.414 bytes físicos, estimativa de +361.311 elegíveis, faltam pelo menos 19.638.689. Essa versão antecede as artes da vitrine e alcova.
