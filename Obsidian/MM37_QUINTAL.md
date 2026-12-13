# MM37 | Do quintal à loja de Lúcia

[APK ARM64 testado, em ZIP](https://github.com/yphelipe/Ilha-Viva/actions/runs/49049958246/artifacts/16649096338) · [Caminhada e colheita, 13,35 s](evidencias/mm37/partida/colheita.mp4) · [Galinheiro e chuva, 13,10 s](evidencias/mm37/partida/aves.mp4) · [PR 7](https://github.com/yphelipe/Ilha-Viva/pull/7)

Extraia Fazenda.apk do artefato do GitHub Actions. A compilação de teste usa `com.ynoviq.fazenda.quintal37`. Pode coexistir com MM35 e MM36. Cada instalação tem seus próprios saves. O teste de compatibilidade usa cópias dos arquivos antigos.

## Primeiro minuto no Android

| MM36 às 6h | MM37 às 6h |
|---|---|
| [![Saída anterior](evidencias/mm36/android/fazenda.png)](evidencias/mm36/android/fazenda.png) | [![Saída atual](evidencias/mm37/android/fazenda.png)](evidencias/mm37/android/fazenda.png) |

Em Vida livre, Clássico, pular introdução, saia com o lote vazio. Desça para a borda superior da horta. Toque o primeiro quadrado com a enxada, selecione a semente e depois o regador. O pulso no chão marca onde a ferramenta acertou. Com a Mão, toque o caminho até a lagoa. O analógico interrompe a caminhada e dá controle na soleira da loja.

[Mapa e destino](evidencias/mm37/android/destino.png) · [Rega](evidencias/mm37/android/regar.png) · [Retomada e caminhada](evidencias/mm37/android/retomada.png) · [Dados lidos do slot 1](evidencias/mm37/android/percurso.json)

## Três comparações com câmera fixa

O [roteiro original da MM36](../tools/fazenda_mm36.gd) rodou nas duas árvores de código com Godot 4.6.3. Sol às 11h15, 1152 × 648, foco (288,162), personagem (168,254). De cima para baixo, início sem plantas, primavera e outono com 40 plantas cada. As safras preparadas para comparar a composição existem apenas neste ensaio.

| MM36 · 26b0294 | MM37 · 5ad4450 |
|---|---|
| [![Início antes](evidencias/mm37/antes/inicio.png)](evidencias/mm37/antes/inicio.png) | [![Início depois](evidencias/mm37/depois/inicio.png)](evidencias/mm37/depois/inicio.png) |
| [![Primavera antes](evidencias/mm37/antes/primavera.png)](evidencias/mm37/antes/primavera.png) | [![Primavera depois](evidencias/mm37/depois/primavera.png)](evidencias/mm37/depois/primavera.png) |
| [![Outono antes](evidencias/mm37/antes/outono.png)](evidencias/mm37/antes/outono.png) | [![Outono depois](evidencias/mm37/depois/outono.png)](evidencias/mm37/depois/outono.png) |

- **Saída.** Girassóis em grupo e intervalos sem tufos liberam a vista do pé e da borda do canteiro. Pedra e terra se encontram na saída, na trilha até a água e na esquina da vila. A margem continua disponível para pescar e encher o regador.
- **Pomar.** Quatro troncos mudaram de lugar para separar copas. As seis laranjeiras do quintal e as seis ao sul passaram pelo teste de colher e aguardar rebrota. O grupo mais perto da lagoa deixa uma abertura entre as árvores.
- **Galinheiro.** Cocho sob a janela, passagem das aves à direita e fardo após a ampliação. A fachada original continua menor que a casa. A portinhola ainda é pequena na tela do telefone. O cocho alimenta com ração e mantém os ovos disponíveis para coleta.
- **Outono.** Compare a fileira inferior direita. A mandioca de 26 × 28 trazia argila nas sete linhas finais. O encaixe usa as 21 primeiras e desce o caule sete pixels. As abóboras e tomates preservam as massas densas. A planta que intercepta o corpo acima dos pés fica translúcida durante a passagem.

## Uma roça ao longo de cinco dias

| Primeiro nabo | Safra | Depois de colher |
|---|---|---|
| ![Rega](evidencias/mm37/partida/primeiro_nabo.png) | ![Três fileiras](evidencias/mm37/partida/safra.png) | ![Quatro colhidos](evidencias/mm37/partida/colheita.png) |

[Início com a personagem](evidencias/mm37/partida/inicio.png) · [Roteiro](../tools/percurso_mm37.gd)

A personagem usou as 12 sementes iniciais em fileiras de 5, 4 e 3. O vídeo corta da primeira rega para o quinto dia. Entre os trechos, o teste plantou o restante, chamou a rotina de dormir quatro vezes, regou e verificou a recarga da lavoura. Quatro nabos entraram no inventário. O teste compara alvo, energia e contagem da ação com um segundo toque durante o movimento. Houve colheita nos dois sentidos, com caminhada nos corredores.

Os dois vídeos são capturas automatizadas do Godot para Linux, HUD normal, câmera de partida, 1170 × 540, 20 quadros por segundo, sem áudio. O controle usa vetor analógico e eventos de toque. A cadência fixa serve para inspecionar ações. As medições do emulador estão abaixo.

## Aves, ampliação e irrigação

| Pastagem | Obra entregue | Após abastecer |
|---|---|---|
| ![Galinha no pasto](evidencias/mm37/partida/pasto.png) | ![Vazio](evidencias/mm37/rota/reforma.png) | ![Cheio](evidencias/mm37/rota/abastecido.png) |

O [ensaio da ave](../tools/aves_mm37.gd) prepara moedas e progresso de Vola em slot descartável, compra a galinha e alterna chuva, sol e chuva. No quadro 110, a ave consumiu uma touceira em (312,184) sem gastar ração. No 262, estava recolhida pelo mesmo acesso (344,136). A posição de circulação é reconstruída ao carregar. A porta ocupada bloqueia a saída e aves recolhidas liberam o chão. A reserva do próximo passo resolveu o impasse entre aves. Dois ciclos com oito passaram sem sobreposição.

A prova das obras também antecipa recursos em teste. Compra, entrega e recarga usam a economia da carreira. A ampliação mostra o fardo e seis vagas. O piso de serviço surge com a irrigação. A recarga preservou primeiro o reservatório vazio e depois 24 de água.

## Percurso com o personagem

Cada célula abre a captura com HUD. Foram onze trechos a pé por condição. O teste confere passos e colisões, cancela a primeira rota com o analógico, entra na mercearia e volta à célula livre (50,18).

| Condição | Porta | Remessa | Horta | Água | Aves | Pomar | Loja |
|---|---|---|---|---|---|---|---|
| Sol | [Porta](evidencias/mm37/rota/sol_casa.png) | [Remessa](evidencias/mm37/rota/sol_04.png) | [Horta](evidencias/mm37/rota/sol_07.png) | [Lagoa](evidencias/mm37/rota/sol_26.png) | [Aves](evidencias/mm37/rota/sol_18.png) | [Pomar](evidencias/mm37/rota/sol_27.png) | [Lúcia](evidencias/mm37/rota/sol_49.png) |
| Chuva | [Porta](evidencias/mm37/rota/chuva_casa.png) | [Remessa](evidencias/mm37/rota/chuva_04.png) | [Horta](evidencias/mm37/rota/chuva_07.png) | [Lagoa](evidencias/mm37/rota/chuva_26.png) | [Aves](evidencias/mm37/rota/chuva_18.png) | [Pomar](evidencias/mm37/rota/chuva_27.png) | [Lúcia](evidencias/mm37/rota/chuva_49.png) |
| Entardecer | [Porta](evidencias/mm37/rota/tarde_casa.png) | [Remessa](evidencias/mm37/rota/tarde_04.png) | [Horta](evidencias/mm37/rota/tarde_07.png) | [Lagoa](evidencias/mm37/rota/tarde_26.png) | [Aves](evidencias/mm37/rota/tarde_18.png) | [Pomar](evidencias/mm37/rota/tarde_27.png) | [Lúcia](evidencias/mm37/rota/tarde_49.png) |
| Neve | [Porta](evidencias/mm37/rota/inverno_casa.png) | [Remessa](evidencias/mm37/rota/inverno_04.png) | [Horta](evidencias/mm37/rota/inverno_07.png) | [Lagoa](evidencias/mm37/rota/inverno_26.png) | [Aves](evidencias/mm37/rota/inverno_18.png) | [Pomar](evidencias/mm37/rota/inverno_27.png) | [Lúcia](evidencias/mm37/rota/inverno_49.png) |

## Emulador, save e desempenho

[Execução Android](https://github.com/yphelipe/Ilha-Viva/actions/runs/49049958246) · [Abertura](evidencias/mm37/android/start.txt) · [120 quadros](evidencias/mm37/android/quadros.txt) · [Intervalos de marcha](evidencias/mm37/android/marcha.txt)

Android 15, API 35, x86_64 com tradução ARM64, ANGLE e SwiftShader. O APK contém apenas arm64-v8a. O arquivo baixado passou na verificação ZIP e nas assinaturas v2 e v3. O SHA-256 confere com o da instalação no emulador.

`d8fd2887d2e4e1633dcf192b3eaaf6325b6d38155ebe3d45ea07b312baed2673`

O percurso da MM35 abriu o mapa, marcou o destino, caminhou, lavrou, plantou e regou. O slot contém um único nabo regado em (7,13), energia 93 e água 15. Após retomar a atividade, quatro gestos de 4,2 s produziram 20, 22, 22 e 22 intervalos. A mediana variou de 150,06 a 164,16 ms e o p95 de 163,13 a 218,19 ms. A amostra curta inicial de quatro intervalos está no registro separado das quatro marchas.

| Android | Atividade a frio | Mediana inicial | p95 inicial |
|---|---:|---:|---:|
| [MM36](MM36_QUINTAL.md) | 6,10 s | 342,65 ms | — |
| [MM37 inicial](https://github.com/yphelipe/Ilha-Viva/actions/runs/49049048498) | 6,04 s | 328,48 ms | 471,96 ms |
| MM37 final | 4,12 s | 211,07 ms | 313,98 ms |

A abertura mede a atividade Android. O registro de 120 quadros é separado. A instalação final consumiu 514.501 KiB de PSS na amostra. Houve 343 chamadas de desenho na abertura e 285–286 na marcha longa. A renderização por software e a tradução de arquitetura limitam a interpretação. Os executores variam e a caminhada ainda é lenta. Falta medir em GPU móvel, inclusive no S23.

### Controle Linux com renderização por software

Godot 4.6.3, Xvfb, llvmpipe, 1170 × 540, três threads do rasterizador, 300 quadros em cada fase. O teste de Linux usa o tempo até o primeiro quadro. Valores em ms.

| Ordem | Abertura | p95 parado | Média em marcha | p95 em marcha |
|---|---:|---:|---:|---:|
| A · MM36 | 10052 | 150,93 | 158,35 | 367,50 |
| A · MM37 | 10476 | 475,33 | 185,75 | 379,66 |
| B · MM37 | 11138 | 177,01 | 142,99 | 394,43 |
| B · MM36 | 5284 | 187,21 | 102,71 | 195,45 |

**O teste local falhou nas quatro execuções.** A meta segue em p95 abaixo de 100 ms. Na ordem B, a fração de tempo de CPU tomada pelo hipervisor foi de 36,7% na MM37 e 35,9% na MM36. O p95 de caminhada da candidata foi maior em ambas as ordens. A dispersão exige nova medição em hardware estável. A contagem de nós se manteve em 2712 após 25 ciclos de telas na candidata. Foram 380 chamadas de desenho contra 383 na base.

O código reutiliza os materiais de piso, calcula a vizinhança uma vez por célula, compartilha a fonte de shader sazonal e reaproveita as pegadas durante cada comando. Foram mantidos os sprites, a escala, a iluminação e a meta. A próxima medição deve separar tempo de CPU e GPU no mesmo telefone com o mesmo save e o mesmo percurso.

## Reprodução e controle de qualidade

- [Regressão MM37](../godot/scripts/tests/mm37_tests.gd) local, com e sem renderização. Lote, pomares, ocupação, estoque, irrigação, rota e quatro condições passaram. [Cinco saves reais da MM36](evidencias/mm37/migracao.txt) mantiveram a cultura. Quatro posições sobre troncos foram corrigidas e a posição livre permaneceu intacta.
- A regeneração por make_layout.py não alterou o JSON. Passaram check_art, check_escala, check_personagens, check_implantacao (868 objetos), check_mundo_mm24 (444 estados) e check_plantas_funcionais. O controle legado MM24 cobre 21 destinos. O mapa atual confere os 23, incluindo as duas paradas de leitura. As duas origens seguem cobertas.
- Circulação com 46 travessias e sete portas, 203 verificações. HUD com 276. Passaram também enxada, cultivos, controle por toque, colisões de atores, portais, salvamento de sala, rotina, manejo, pastagem e irrigação.
- [Falha intermediária do Android](https://github.com/yphelipe/Ilha-Viva/actions/runs/49049663119) com saída 255 durante coleta de logs. A execução final passou. O reforço posterior do coletor tenta três vezes e preserva o último arquivo íntegro. Validado localmente com adb simulado para falha transitória e persistente, fora do APK testado.

Para reproduzir, importe primeiro o projeto no Godot 4.6.3. Execute na raiz com uma pasta descartável e tela disponível. Os vídeos usam as sequências quadro%04d.png e ave%04d.png a 20 fps.

```bash
export XDG_DATA_HOME="$(mktemp -d)"
ROTA_OUT="$XDG_DATA_HOME/rota" godot --path godot --resolution 1170x540 -s res://scripts/tests/mm37_tests.gd
MM37_OUT="$XDG_DATA_HOME/filme" godot --path godot --fixed-fps 20 --resolution 1170x540 -s "$PWD/tools/percurso_mm37.gd"
AVES_OUT="$XDG_DATA_HOME/aves" godot --path godot --fixed-fps 20 --resolution 1170x540 -s "$PWD/tools/aves_mm37.gd"
```

Para [testar os saves](../tools/legado_mm37.gd), use o mesmo diretório descartável e o caminho absoluto desse script com `--headless -s`. Rode com `GRAVAR=1` no projeto de 26b0294 e sem a variável em 5ad4450.

## Referências e orçamento

[Missão e quatro referências externas](MM37_MISSAO_CODEX.md) · [Comparações anteriores](MM36_QUINTAL.md) · [Registro de gastos e especificação](../ledger/MM37.md)

As páginas oficiais de mídia e imprensa, 3DJuegos e Kotaku devolveram HTTP 403 neste ambiente. A composição se baseou nos estudos registrados no projeto e nas capturas comparáveis. O objetivo foi separar massas de copas e plantações, conservar a silhueta da casa e deixar a trilha chegar a um uso concreto. Nenhum recurso externo foi incorporado. Zero créditos gastos. O relatório de arte mantém quatro itens inferiores e um sem verificação, com zero eliminatórios. O aceite artístico continua com Yan.

## Histórico e CI

A ponta remota inicial do PR 7 era `26b029423758408d40dcc051ed2c85d916147b8a`, com `57d4dce` no histórico. A implementação em `novo-rpg/mm36-fazenda` passou por [quintal e cultivos](https://github.com/yphelipe/Ilha-Viva/commit/946f481), [toque e ocupação](https://github.com/yphelipe/Ilha-Viva/commit/7b8f99c) e [compatibilidade com saves](https://github.com/yphelipe/Ilha-Viva/commit/5ad445070130443b35babc381b03154b9da2355c). A branch auxiliar `novo-rpg/mm17-android-boot-mm37-quintal` acionou o teste do emulador no mesmo código. O fechamento de evidências e ferramentas não altera godot/.

| CI Linux | Abertura | p95 parado | p95 em marcha |
|---|---:|---:|---:|
| [MM36](https://github.com/yphelipe/Ilha-Viva/actions/runs/49045953118/job/150863308283) | 1619 ms | 21,17 ms | 21,38 ms |
| [MM37 no PR](https://github.com/yphelipe/Ilha-Viva/actions/runs/49049958472) | 2059 ms | 25,23 ms | 27,85 ms |
| [MM37 na auxiliar](https://github.com/yphelipe/Ilha-Viva/actions/runs/49049958230) | 1950 ms | 24,86 ms | 26,65 ms |

As duas execuções de QA da MM37 terminaram com zero falhas, 2178 verificações do mapa e 149 das origens. O p95 passa na CI e ficou acima da referência MM36. [Saída dos testes locais](evidencias/mm37/testes.txt) · [Tempos locais e falhas](evidencias/mm37/linux.txt).
