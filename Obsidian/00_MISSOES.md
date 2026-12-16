# Ilha Viva | Fila de produção

**Próxima missão: M05 · Arquitetura restante**

[A mente do jogo](MENTE_DO_JOGO.md) · Antes de cada tarefa, registre no diário com `--nota` e `--revisao` o plano abaixo. Ao encerrar, registre o resultado observado.

Referência e fonte | Acerto a preservar | Problema ou oportunidade local | Solução original | Teste antes/depois e critério de sucesso

2 OK · 2 parcial · 28 a fazer · 32 no total

A numeração M01–M32 organiza a produção daqui em diante. Os códigos MM antigos permanecem como histórico. A fazer significa que falta conferir o conjunto, mesmo quando parte do código já existe.

## Pendências preservadas

- **M02 · Vila de Lúcia, Bento e Teo** · Liberar a soleira de Lúcia, verificar a escada de Teo e a cobertura de Bento, comparar interiores e fachadas em condições iguais e provar ida e volta e testes por peça.
- **M04 · Circulação e comandos** · Teste físico em aparelho, aceite visual do Yan, tamanhos APK/ZIP das revisões novas

## Direção e diagnóstico

### M01 · Direção da ilha e paleta · OK

- A. Registrar universo fictício e diretrizes de arte original
- B. Publicar amostra por material e inventário de divergências com limitações

Registro de 2026-12-16 · 4d11b8ab

- A. GDD_FAZENDA.md e REVISAO_VISUAL_EM_CENA.md registram a ilha fictícia e a direção de arte.
- B. PALETA_STARDEW_MEDIDA.md e AUDITORIA_PALETA_JOGO.md registram a amostra de 28 das 83 referências e as limitações. A aplicação global está em M26.

### M02 · Vila de Lúcia, Bento e Teo · PARCIAL

- A. Comparar fachadas e interiores mobiliados com câmera e luz equivalentes
- B. Validar entradas, quintais, sombra e seis peças individualmente em cena

Registro de 2026-12-16 · Lote 21 em avaliação, revisão 4d11b8ab

- A. grade3.png mostra três fachadas distintas. lucia_antes e lucia_depois têm enquadramentos diferentes. int3.png ainda apresenta madeira predominante.
- B. A sobreposição dos sacos exige teste. Falta comprovar o conjunto dos seis testes individuais.

### M03 · Estabilidade da partida · OK

- A. Reproduzir o passo 6 de caminhar, plantar e dormir, corrigir a causa ou demonstrar resolução
- B. Passar a sequência após recarga e confirmar CI da revisão sem afrouxar testes

Registro de 2026-12-16 · a3d36350 (prova em 30bf9d0a)

- A. Passo 6 reproduzido e corrigido na causa (trilha do pátio e critério chegada contínua). CI 49844621922 de 30bf9d0a verde: MM49 passo 6 com os dois avatares, PARTIDA_SETE_DIAS_OK saves_relidos=7, QA em cena real QA_FIM falhas=0, quatro PASS recarregou.
- B. Recarga provada nos quatro PASS recarregou e nos sete saves relidos; testes não afrouxados nos limiares de colisão e recarga. Ressalva divulgada: na 03B o critério chegada contínua trocou quadros_andando>60 (oscilava 91/68/59) por distância >90 px e salto <12 px; medido 108,1 px, maior passo 1,13 px/quadro (margem fina). Pendências visuais e físicas seguem separadas em M02/M29.


## Mundo e controles

### M04 · Circulação e comandos · PARCIAL

- A. Percorrer vila, ruína, costa e fazenda nos dois sentidos com toque e analógico
- B. Testar portas com moradores, cancelar toque e eliminar bloqueios e pés flutuantes

Registro de 2026-12-16 · a3d36350+adendo2 (CI 7782b194 verde)

- A. Rotas por avatar e controle (simulação): M04_ROTA_OK x4 (feminino/masculino x analógico 2224 quadros / toque 2604) em vila, ruína, costa e fazenda nos dois sentidos; portas com moradores em posições distintas (543 casos), cancelamento/retomada do toque, troca de comando, saída e recarga (447 casos); saída ocupada por morador libera em 0,05 a 0,30 s, ave/zebu 4,10 s, após recarga 0,05 a 0,10 s sem teleporte; bugs reproduzidos e corrigidos na causa (porta muda, paredes invisíveis nos cantos de telhado, saída bloqueada por animal); pés flutuantes: 608 quadros, <=1 px, nenhum encontrado. Adendo 2: casa do Teo assentada no chão (derivado de arte PixelLab, candidato), reserva de lenha do Bento na lateral livre, antes/depois com interface móvel visível ao meio-dia e à noite nos dois avatares. CI 7782b194 verde; espelho local do CI 86 passos OK.
- B. Falta, sem prova: teste físico em aparelho Android com toque real (issue #14), aceite visual do Yan nas fachadas do Teo e da oficina, classificação do toque corretivo e células inalcançáveis da tinturaria. Tudo acima é simulação em Godot sem cabeça, não teste físico. Gasto PixelLab: 0.

### M05 · Arquitetura restante · A FAZER

- A. Diferenciar casa inicial, padaria, moinho e demais serviços por silhueta e função
- B. Conferir plantas, escadas, anexos, quintais, portões e acesso em cena

### M06 · Terreno e regiões · A FAZER

- A. Revisar trilhas, relevo, rio, cachoeira, praia, lagoa e áreas abertas por habitat
- B. Verificar margens, transições, repetição e rotas sem obstáculos invisíveis

### M07 · Estações, clima e luz · A FAZER

- A. Mostrar quatro estações, outono alaranjado e lago congelado no inverno
- B. Validar previsão, chuva, vento, transição dia/noite e leitura das interações

### M08 · Mapa e interface móvel · A FAZER

- A. Testar minimapa, zoom, mochila, diário e menus com textos longos
- B. Conferir alcance dos botões e legibilidade com HUD no S23


## Fazenda e economia

### M09 · Solo e plantio · A FAZER

- A. Cavar, regar, plantar e colher com bordas contínuas e solo coerente
- B. Recarregar canteiros e conferir crescimento e virada de estação

### M10 · Compra de animais · A FAZER

- A. Encomendar galinha e zebu em carreira normal com custo, prazo e vaga visíveis
- B. Testar entrega, falta de vaga, saldo insuficiente e recarga sem duplicação

### M11 · Criação e diversidade · A FAZER

- A. Conferir espécies previstas no GDD, abrigo, alimentação, crescimento e vínculo
- B. Validar produção, reprodução aplicável, venda, rotinas e animações por espécie

### M12 · Casa e cozinha · A FAZER

- A. Comprar cada reforma com efeito útil e mudança visível dentro e fora
- B. Testar cama, fogão, portas, móveis e persistência por nível

### M13 · Obras rurais · A FAZER

- A. Conferir galinheiro, celeiro, silo, estufa e demais instalações previstas
- B. Provar custo, construção, uso recorrente e capacidade após recarga

### M14 · Ferramentas e ofícios · A FAZER

- A. Validar progressão de ferramentas, irrigação e processamento
- B. Comparar tempo de trabalho antes e depois e uso dos produtos

### M15 · Pesca, coleta e exploração · A FAZER

- A. Testar habitats, reposição da lagoa e rotas de coleta sem combate
- B. Demonstrar alternativas sazonais para progresso sem especialização obrigatória

### M16 · Comércio e equilíbrio · A FAZER

- A. Validar estoques, entregas, preços, feira e encomendas
- B. Simular iniciante e veterano por estações, corrigir travas e falta de objetivos tardios


## Moradores e narrativa

### M17 · Elenco e rotinas · A FAZER

- A. Diferenciar moradores por retratos, expressões, profissão e agenda
- B. Verificar conversa, horários, chuva, trabalho e retorno para casa sem duplicação

### M18 · Origens e primeira semana · A FAZER

- A. Jogar os dois inícios com pistas próprias, carta e diário
- B. Concluir semana sem teleporte e verificar independência do modo livre

### M19 · Cenas e persistência · A FAZER

- A. Validar câmera, caminhada, fala, retrato e devolução do controle
- B. Pular cena sem escolher pelo jogador e recarregar sem repetir efeitos

### M20 · História principal · A FAZER

- A. Definir capítulos originais, conflito, pistas, condições e desfechos no GDD
- B. Jogar cada capítulo por ambas as origens com alternativa para quem não cria animais

### M21 · Escolhas e obras da vila · A FAZER

- A. Provar duas decisões defensáveis e opção de adiar com efeitos diferentes
- B. Conferir rotina, diálogo e serviço no dia seguinte, após sete dias e na festa

### M22 · Amizade e família · A FAZER

- A. Validar amizade, romance, convivência, adoção e separação conforme GDD
- B. Conservar agenda e projetos próprios após mudança e testar recarga

### M23 · Destinos dos moradores · A FAZER

- A. Definir e testar permanência, partida, sobrevivência e perdas conforme roteiro aprovado
- B. Sinalizar consequências irreversíveis e garantir sucessão de serviços e missões

### M24 · Festivais e calendário · A FAZER

- A. Verificar festas sazonais e participação dos moradores conforme escolhas
- B. Testar segundo ano, ausências, mudanças e retomada de eventos

### M25 · Desfechos e continuidade · A FAZER

- A. Completar cada final previsto e mostrar efeitos da origem e decisões
- B. Continuar jogando após os créditos com projetos de longo prazo


## Validação e lançamento

### M26 · Revisão visual global · A FAZER

- A. Revisar cada conjunto da auditoria por referência e cena com origem PixelLab
- B. Fechar divergências de ambientes, elenco, animações, efeitos e interface com provas

### M27 · Partidas e migração · A FAZER

- A. Carregar partidas antigas e novas nos modos e dificuldades disponíveis
- B. Testar interrupção, retomada, transição de ano e proteção contra perdas

### M28 · Experiência completa · A FAZER

- A. Executar roteiro da issue 14 como iniciante e veterano registrando limitações
- B. Resolver ou retestar achados e concluir carreira normal de ponta a ponta

### M29 · Android real · A FAZER

- A. Instalar e abrir offline em S23 físico, validar toque, áudio e retomada
- B. Medir desempenho, memória e falhas em sessão longa com clima e vila

### M30 · Conteúdo e distribuição · A FAZER

- A. Auditar origem, licenças, créditos, conteúdo útil e tamanho sem música frente à meta de 400 MB
- B. Comparar APKs equivalentes e eliminar arquivos inúteis, segredos e recursos de teste

### M31 · Candidato final · A FAZER

- A. Conferir todas as pendências anteriores, CI e regressões na mesma revisão
- B. Gerar pacote assinado, verificar hash, instalação, atualização e plano de recuperação

### M32 · Encerramento do jogo · A FAZER

- A. Conferir aceite final, versão, notas, documentação e evidências de todas as missões
- B. Arquivar pacote validado e checkpoint recuperável. Publicação externa depende de autorização própria

## Como atualizar

Na raiz, rode `python3 tools/missoes.py` para consultar. Registre a entrega no mesmo commit do painel e do histórico. Use `--revisao` para identificar a versão avaliada e indique testes, imagens ou documentos em cada resultado. A avaliação é humana. O script verifica os campos e organiza a fila.

Modelo de registro, substituindo os valores entre sinais de menor e maior.

```sh
python3 tools/missoes.py <numero> PARCIAL --revisao "<versão>" --a "<resultado A>" --b "<resultado B>" --falta "<ação pendente>"
python3 tools/missoes.py <numero> OK --revisao "<versão>" --a "<prova A>" --b "<prova B>"
```

OK exige 100% dos critérios, com testes e aceite aplicáveis. Em caso de falha ou bloqueio, marcar PARCIAL, explicar o que falta e seguir. A fila passa pelas inéditas e depois retoma as parciais por ordem do último registro. Corrigir pendências antes se necessário. Se uma regressão invalidar uma entrega, registrar PARCIAL sem apagar o OK anterior. M31 e M32 não fecham com lacunas anteriores.

[Diário](00_DIARIO_DE_BORDO.md) · [GDD](GDD_FAZENDA.md) · [Checkpoint](00_CHECKPOINT.md) · [Histórico](missoes.jsonl) · [Escopo](../tools/escopo_ilha_viva.txt)
