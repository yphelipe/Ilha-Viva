# MM41 | A fazenda muda com o trabalho do jogador

**Ilha Viva · Missão de produção para o Codex · 13/12/2026**

Ao sair de casa, o jogador deve reconhecer onde dar ração, por onde passam as aves, onde começar a cavar e como chegar à água. Depois de uma semana, deve conseguir apontar no próprio lote o que mudou por causa das suas decisões. Entregue essa sequência jogável em Godot 4.6.3, offline, em Android ARM64 paisagem, com a identidade de Madagascar e sem combate.

Em `yphelipe/Ilha-Viva`, abra uma branch de trabalho a partir da ponta de `novo-rpg/mm40c-passagem`. Registre a revisão inicial, confira a CI e preserve os trabalhos concorrentes. Mantenha a base e a principal intactas. Leia [AGENTS.md](../AGENTS.md), as duas skills de direção e arte ali indicadas, o [GDD](GDD_FAZENDA.md), a [retomada](00_RETOMADA_PROJETO.md), a [MM40](MM40_QUINTAL.md), o [estudo dos mapas](MM30_MEMORIA_E_ENGENHARIA_REVERSA.md) e o [catálogo das 83 imagens](MM40B_83_REFERENCIAS.md). Preencha a ficha de experiência da skill antes de alterar a cena.

## Antes de alterar a circulação

Confira a [correção de passagem](MM40C_PASSAGEM.md). Rode `tools/desvio_mm40c.gd` e `tools/toque_mm40c.gd` com a versão de Godot do projeto. Mantenha a saída entre aves quando uma delas ocupa parte da célula do jogador. Teste a situação inversa, com a ave entrando no caminho depois do toque. Se a trilha for interrompida, recalcule pelo pé atual, respeite o cancelamento pelo analógico e pare quando não houver saída segura. Confirme em uma cena com o bando em movimento. Não permita atalhos pela porteira fechada nem passagem automática por portas de interiores.

## Abra primeiro a mesma fazenda em dois estados

| Dia 68, às 11h15, com sol e câmera fixa | Dia 68, mesmas condições, com 40 plantas preparadas |
|---|---|
| [![Roça livre](evidencias/mm40b/dia.png)](evidencias/mm40b/dia.png) | [![Roça cultivada](evidencias/mm40b/outono.png)](evidencias/mm40b/outono.png) |

O lote em repouso agora tem terra clara e trechos de grama. O encontro entre as pedras e a terra ainda termina em pontas soltas. No lote cheio, as fileiras maiores se juntam e dificultam distinguir qual pé está pronto. Nas duas cenas, o telhado do galinheiro parece uma faixa escura ao lado da casa, as laranjeiras repetem o desenho dos frutos e a cerca da direita termina solta ao lado da pedra. A MM40B corrigiu a orientação das travessas, liberou a fachada durante o manejo e deu profundidade à lagoa. Preserve esses avanços.

Confira [o manejo anterior](evidencias/mm40/depois/cocho.png), [o manejo na MM40B](evidencias/mm40b/manejo.png) e [a ampliação](evidencias/mm40b/ampliado.png). Aproxime o personagem da porta e depois caminhe de volta ao canteiro para avaliar as duas construções juntas no zoom de jogo. A inspeção do sprite isolado é apenas a primeira etapa.

## Como usar as referências de Yan

Para cada mudança, anote na ficha os números consultados, a pista visual observada, a decisão para a ilha, a captura correspondente e o que aconteceu durante a partida. Use os números do catálogo na ordem do ZIP. Os pares 10 e 36, 14 e 20 são cópias exatas. As vistas 46 e 50, 52 e 67 têm enquadramentos relacionados. A 04 identifica um mod, a 21 é um diagrama, a 25 é uma montagem e a 82 é um mapa ilustrado. Essas imagens ajudam a formular hipóteses sobre uso e organização. Meça distâncias, colisões e tempo na nossa simulação. Mantenha os pixels comerciais fora do gerador, do repositório e do APK.

| Pergunta para testar sem legendas | Imagens do catálogo | Evidência exigida na ilha |
|---|---|---|
| Onde o jogador trabalha e por onde as aves saem? | 03, 07, 51, 52, 83 | Casa, portas, cocho, ave e jogador no mesmo quadro antes e depois da reforma |
| Qual pedaço de terra já recebeu a enxada? | 16, 24, 76 | Mesma célula livre, seca, regada, brotada e após colher |
| Onde acaba o tronco e começa a passagem? | 30, 46, 50, 65 | Caminhada atrás, ao lado e à frente de cada variante de copa |
| Onde virar para encher o regador? | 10, 18, 64, 70, 77 | Travessia nas duas direções com o lote original e ampliado |
| Como encontrar a porta com pouca luz? | 12, 15, 27, 74 | Comparação com horário, personagem e câmera idênticos, com e sem luz local |

A prova Android da MM40C segue a mesma célula em [mira](evidencias/mm40c/roca.png), [sulco](evidencias/mm40c/lavrar.png), [semente](evidencias/mm40c/plantar.png) e [rega](evidencias/mm40c/regar.png). Repita a sequência na primavera e no outono. Observe o contraste da semente sobre a terra úmida e verifique se a mira ainda indica o alvo numa fileira alta. Para conferir o estado anterior, use também as imagens da MM40B com [a cena ao sair de casa](evidencias/mm40b/android/fazenda.png) e [a edição das passagens depois de plantar](evidencias/mm40b/android/quintal_editado.png).

## 1. Galinheiro e casa na escala de jogo

Mantenha `casa_d` e `interior_casa_d` intactos. Abra a [régua nativa](evidencias/mm40/depois/escala.png). A área desenhada da casa mede 106 × 87 pixels, o G8 mede 90 × 69 e a laranjeira atual mede 42 × 54. A grade é de 16 pixels e a altura útil do protagonista fica entre 26 e 30. Compare as áreas opacas a 1×, alinhadas pelos pés. Inclua o personagem masculino e a fazendeira, a galinha, a cerca e as copas com e sem fruto. Conserve a vista frontal longitudinal, o beiral horizontal e a perspectiva vigente.

1. Produza uma amostra original de fachada PixelLab. Dê ao telhado uma face iluminada com material legível, espessura na borda, ventilação e sombra curta sobre a parede. Diferencie a porta alta de manejo, o cocho com borda visível e a portinhola baixa com rampa apoiada. Faça a base encontrar o chão. Use a casa para julgar o acabamento em cena. Dê ao abrigo das aves materiais e silhueta próprios.
2. Em `world_view.gd` e `servico_quintal.gd`, confira o encaixe na área de seis por quatro células a partir de x=17, entre y=4 e y=7. Preserve o gatilho humano em (18,7), o cocho em (19,7) e (20,7), a portinhola em (21,7) e a saída do bando em (21,8). Remova a duplicação de detalhes já presentes na arte nova. Atualize em `luz_varanda.gd` os recortes do vidro e a origem da iluminação. Verifique as camadas pela base dos pés.
3. Na ampliação, a mudança que mais chama a atenção hoje é o fardo amarelo da altura da porta. Faça as duas vagas extras aparecerem como área abrigada, com cobertura lateral sustentada e feno guardado fora da circulação. Compare compra, noite da entrega e recarga. Teste ovos prontos, ração insuficiente, chocadeira, pintinhos, chuva e volta do bando. A abertura deve acompanhar o estado real das aves.
4. Faça a mesma revisão de volume na mercearia, na oficina e na casa de Teo, vistas em `lucia.png` e `agua_fonte_68.png` do artefato `luzes-mm40b`. Verifique vitrine, bancada e anexo de redes. Preserve a identidade de cada local e a entrega de Lúcia. Só avance para outra família de fachada após avaliar o primeiro exemplar em cena e confirmar o escopo autorizado.

## 2. Pomar e limites do terreiro

O [estudo de apoio](MM39B_POMAR.md) indica uma base larga. Em [vista frontal](evidencias/mm40/depois/pomar_4.png) a raiz e a mancha sob o tronco se confundem. Produza primeiro um exemplar PixelLab de raiz curta, sombra de contato separada e copa assimétrica. Após revisão, complete três silhuetas adultas com e sem frutos e uma fase jovem para plantios novos. A colheita deve retirar os frutos sem deslocar a árvore. Distribua por identificador estável, com iluminação consistente.

Preserve as seis laranjeiras do quintal e as seis do sul, a maturidade das partidas antigas e o calendário de renovação. Teste os 48 lados dos troncos. A base permite 47 aproximações e o oeste de `pomar0` toca o galinheiro. Confira a atenuação das 12 copas atrás do personagem, a flor em (32,5) e a coleta das 29 flores após recarga. Corrija a sobreposição visual de folhagem e tronco sem reduzir a colisão para caber na imagem.

Na porteira, mantenha a folha recolhida ao norte quando aberta. Agrupe capim baixo e terra pisada junto às extremidades de (19,12), (20,12), (25,10) e (25,11). Deixe claro o desvio em (19,11). Todo trecho que parecer uma barreira precisa corresponder à colisão. Confira o toque de (18,10) para (19,10), o bloqueio ao fechar sobre um ocupante e a volta da feira.

## 3. Transformar o chão pelas ações do jogador

Use `passagens_roca.gd` e o estado do solo na simulação como fonte da verdade. Em `piso_rural.gd`, `quintal_mm36.gd`, `solo_canteiro.gd` e `servico_quintal.gd`, separe a leitura da terra disponível, da trilha compactada e do sulco. Deixe os agrupamentos de folhas e pedrinhas nas bordas, mantendo o centro livre para enxergar a primeira enxadada. Faça os sulcos se unirem entre vizinhos. A rega precisa continuar visível sob as plantas. No contato da ferramenta, atualize apenas a célula afetada e as juntas vizinhas.

Dê um destino às pontas do piso do editor. Use terra batida para receber a pedra perto da casa e da curva para a lagoa. Quando o jogador retirar as pedras, preserve a escolha em todas as seis linhas do editor. Conserve o espaço para manobrar entre as culturas altas. Teste a mira sobre uma planta madura com outras três atrás dela, nas quatro direções.

Compare [a margem no outono](evidencias/mm40b/agua_lagoa_68.png) e [o gelo](evidencias/mm40b/agua_lagoa_91.png). A lagoa já apresenta três profundidades. Na margem oeste, torne reconhecível o acesso entre vegetação e água. Varie a largura da terra exposta junto às pedras e agrupe os juncos fora do ponto de uso. Preserve os trechos de água que continuam líquidos no inverno.

### Ensaio de transformação do lote

Parta de [lote_mm40b.gd](../tools/lote_mm40b.gd), já integrado à CI com 270 verificações de alcance. Amplie a cobertura sem perder o retorno à partida menor ou a identidade do chão após a recarga. Use partidas temporárias e aponte onde o estado foi preparado. Para cada linha, capture o antes, o depois e a recarga com a mesma câmera. Compare estado persistido, textura reconstruída, alcance por toque e rota percorrida.

| Estado | Ação e resultado verificável |
|---|---|
| Dia 1, 60 células originais | Percorrer Cruzamento, Dois corredores, Só terra e edição individual. Ler de volta as seis linhas. Proteger o que já estiver plantado. |
| Primeira enxadada | Escavar uma pedra, plantar, regar, repetir a rega e cancelar um gesto. A pedra sai apenas do alvo. Verificar energia, água e sementes antes e depois de cada ação. |
| Primeira semana | Plantar cinco nabos, vender um e reservar quatro para Lúcia. Conferir pagamento único, reflexo na mercearia e reencontro após salvar. |
| Dias 11 e 68 | Comparar zero e 40 cultivos em cada dia, com o mesmo sol. Repetir a colheita no meio de fileiras altas e verificar o solo que reaparece. |
| Roça leste | Passar de 60 para 70 e 80 lugares. A primeira faixa ocupa x=22 a 26 e y=15 a 16, a segunda y=13 a 14. Retirar o piso antigo da expansão. Manter o editor nas 60 células originais. |
| Retorno a uma partida menor | Carregar o lote inicial após o maior. Recuperar as dez células da trilha, conferir os 97 pixels contínuos até a margem e abastecer em (26,15) olhando para (27,15). |
| Abrigo ampliado e pomar colhido | Recarregar com ovo disponível e ave em trânsito. Conferir lotação, produção, rota válida do bando reconstruído e ausência de segunda colheita antes da renovação. |

## 4. Luz, movimento e entrega

Compare [entardecer](evidencias/mm40b/entardecer.png), [noite sem luz local](evidencias/mm40b/noite_sem_luz.png) e [noite iluminada](evidencias/mm40b/noite.png). No entardecer, o laranja aproxima a cor da trilha e a do canteiro. Ajuste o contraste local nas bifurcações. À noite, mantenha o brilho nas janelas e soleiras, a mata distante escura e a mercearia apagada depois do fechamento. Repita sob chuva e ao entrar e sair da casa.

- Registre antes e depois com `tools/fazenda_mm36.gd`, foco (288,162), resolução 1152 × 648 e sol às 11h15. Repita a sequência de manejo com controles em 1170 × 540. Grave a confirmação da ração junto da indicação do cocho após a ação real. Valide o texto e a visibilidade naquele quadro para impedir que o aviso anterior da porteira passe pelo mesmo teste.
- Filme da casa à porteira, ao cocho, ao pomar, à roça e à água. Registre o primeiro minuto de Vida livre sem teletransporte. Informe cortes e estados preparados. Reexecute as duas origens e as quatro escolhas da MM38. Meça tempo, toques errados e desvios. Se não houver sessão humana, identifique os resultados como ensaios automatizados.
- Preserve os testes obrigatórios da CI. Rode `check_escala.py`, `check_apoio_mm34.py`, `check_composicao.py`, as suítes de solo, caminhos, HUD e toque, os ensaios MM40 e os cinco de MM40B para cerca, rótulo, água, varanda e lote. Repita `tools/base_costa_mm39.gd` com sol, chuva, feira, aves e porteira aberta. Compare as seis rotas costeiras e as 4.044 células ligadas com a porteira fechada ou 4.045 com ela aberta. Investigue qualquer diferença antes de atualizar uma expectativa.
- Execute `tools/marcha_mm40.gd` e `tools/custo_mm40.gd`. Meça mediana e p95 no mesmo equipamento, cenário, renderizador e intervalo. Informe o número de quadros. Reutilize texturas e evite recompor o chão a cada quadro. Separe o vídeo de 20 quadros por segundo da medição do tempo real.
- Garanta que o trabalho de filmagem rode na nova branch. A condição atual de `ci.yml` procura `mm40b` no nome. Valide o APK exato em Android 15 com identificador de teste isolado, mantendo o aplicativo anterior. Confira assinatura, SHA-256, conteúdo com `tools/auditar_conteudo_mm38.py`, abertura, percurso, pausa e retomada. Separe resultados de Linux, emulador e Galaxy S23 físico.

## Produção PixelLab e aceite

Antes de qualquer geração, leia o [método PixelLab](METODO_GERACAO_PIXELLAB.md), [as permissões de referência](../tools/ativos_referencia.json) e o [ledger](../ledger/pixellab_ledger.json). Consulte o acervo, os trabalhos pendentes, o saldo autenticado e os tetos autorizados por lote e categoria. Mantenha **300 créditos de reserva**. Esta missão não cria verba. Respeite os limites de uso de cada paleta e as exceções por arquivo, hash, campo e finalidade. A comparação visual com a casa não autoriza enviar `casa_d` ao gerador.

Valide previamente o método e o custo. Faça uma chamada paga por vez, registre o identificador, guarde o resultado fora da pasta ativa e confira a cobrança real. Se houver divergência ou tarefa pendente, concilie antes de outra chamada. Revise o exemplar a 1× dentro da cena antes de multiplicar. Preserve o conjunto anterior até validar o novo por inteiro. Com acesso indisponível ou autorização insuficiente, conclua as mudanças de composição, interação e testes com o acervo permitido. Liste cada arte pendente e o impedimento específico.

Entregue commits separados, comparações com os números do catálogo, vídeo, APK testado e registros vinculados à revisão correta. Atualize o GDD, o checkpoint, o manifesto quando houver arte nova e o [registro de aprendizado](REGISTRO_APRENDIZADO_GAME_DESIGN.md). Diferencie o que entrou no APK, o que foi exercitado e o que ainda depende de inspeção. O aceite visual final cabe a Yan.
