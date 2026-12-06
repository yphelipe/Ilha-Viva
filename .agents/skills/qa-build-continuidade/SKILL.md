---
name: qa-build-continuidade
description: Validar missão, regressão, HTML offline, desempenho e continuidade entre chats sem retrabalho.
---

# qa-build-continuidade

Status: procedimento inicial v1; validar e refinar com evidência de cada missão.

1. Conferir HEAD, ESTADO_ATUAL e CHECKPOINT_CONTINUIDADE; ler skills relevantes. Não recomeçar nem substituir base/arte aprovada; preservar builds históricos e hashes.
2. Definir escopo integrado com critérios objetivos, revisar diferenças e riscos. Executar testes do módulo e regressões anteriores no ambiente disponível; registrar comando, saída, falhas e ambiente. Não confundir teste em JS isolado com CI/Node ou Android físico.
3. Gerar HTML offline real quando houver alteração jogável; confirmar tamanho, caminho, abertura, assets, controles táteis, save, console, viewport e offline conforme disponibilidade. Não enviar HTML histórico como novo. Medir desempenho quando possível; 60 FPS S23 e 30 FPS intermediário são metas.
4. Atualizar GDD, Obsidian, decisões, diário, roadmap, estado, checkpoint mestre e snapshot datado. Atualizar VERSION apenas para build real. Registrar hashes, commit, próximos passos, evidências e lacunas.
5. Após solução repetível, atualizar skill correspondente com gatilho, método, teste, falha evitada e commit. Não promover hipótese a procedimento validado; manter status e histórico. Não guardar segredos.
Saída: commit, HTML se aplicável, relatório honesto de testes e checkpoint verificado.

## Decisão de plataforma | HTML primeiro, Godot posteriormente
Decisão explícita do usuário: manter HTML5/JavaScript como plataforma atual de desenvolvimento, visualização e testes no celular; usar Godot somente em etapa posterior. Cada missão que alterar comportamento jogável deve publicar um HTML autônomo e atualizado para download/teste, com link direto ao arquivo, identificação da versão, escopo e limitações. Laboratório diagnóstico não substitui o campo jogável. Priorizar integração do campo, protagonista original, animações e cenário em pixel art sem abandonar o motor científico. Separar simulação determinística, dados, assets, saves e apresentação; manter contratos de unidades, ticks, schema e cenários de regressão independentes da engine para futura portabilidade. A migração só começa após decisão explícita do usuário e validação do gameplay em HTML. Godot 4 é a direção prevista; GDScript é sugestão técnica provisória, não linguagem decidida nem versão da engine fixada. Não criar projeto Godot ou APK agora. Esta revisão apenas registra a decisão, sem alteração de código/build/teste.

## Fluxo híbrido permanente: Codex + ChatGPT
Decisão do usuário em 28/11/2026: desenvolver o mesmo jogo em ambos os ambientes, mantendo o HTML como formato comum executável e portátil até a migração futura autorizada para Godot. O repositório é a fonte de verdade; não criar versões paralelas incompatíveis nem reiniciar o jogo quando o limite do Codex acabar. Antes de trabalhar, verificar HEAD, branches, checkpoint e alterações pendentes; preservar trabalho local e sincronizar sem sobrescrever. Cada ambiente entrega alterações incrementais testadas e publicadas, com caminho, commit, build HTML autônomo, dependências/arte incorporadas e instruções de abertura no celular. Manter o campo jogável integrado, não substituir por laboratório diagnóstico. Registrar o último estado funcional, testes realizados e bloqueios; o próximo ambiente retoma exatamente desse ponto. Se publicação ou acesso a arquivos grandes falhar, registrar limitação e entregar artefato/diff acessível quando possível; não alegar sincronização, execução real ou testes não realizados. Não depender de acesso ao ambiente privado do outro agente. Evitar trabalho concorrente na mesma branch; usar branches de trabalho e integrar seletivamente com testes. O Codex não precisa aguardar autorização para cada microetapa da missão vigente. ChatGPT continua implementação real quando Codex estiver indisponível, dentro das ferramentas acessíveis. GDD, Obsidian e skills refletem resultados e decisões; documentação curta não substitui entrega funcional. Esta atualização registra o fluxo, sem novo build.

## Aprendizado CP-11
Executar testes do modelo antes de empacotar. Se atlas/HTML não estiverem acessíveis, não substituir o campo por diagnóstico; manter último build, criar pipeline reproduzível e reportar falta de execução. Separar commit de código, artefato e teste real do navegador. Não confundir workflow escrito com workflow executado.

CP-11 confirmado: Campo 03 compilado e entregue como HTML/artefato CI; run 46151967224, SHA-256 77fc75da07e8cb05c8a0a282b54184d9b1f60ccd85cfcd2cfce49ccd4dd9752a. 20 testes Chromium e testes Node/atlas aprovados. Sem teste Android físico. Ver checkpoint mestre para evidências e limites.

## Aprendizado CP-12
Cobertura orgânica é transferência interna, não fertilizante criado. Testar estoques agregados (solo + inventário), limites da fonte e cisterna, reimportação de saves com campos opcionais. Validar interação tátil real, proximidade, release/cancel, orientação e zoom no browser. Parâmetros de gameplay não são calibração científica.

## Aprendizado CP-23

Conservar o HTML anterior com hash conhecido e reexecutar sua própria suíte. Carregar o HTML anterior em Chromium para produzir saves reais, migrá-los na nova versão e avançar o relógio após a migração. Ver Campo 14 e Campo 15, qa/test14.py e qa/test15.py.

## Campo 19 | CP-27

Reproduzir a interrupção de rota pressionando Avançar dia duas vezes na mesma janela visual. Para testar sprites, medir solicitações, draws e perdas e checar alfa real dos quadros. Caminhar pela porta, tentar atravessar paredes, alternar arte, e recarregar dentro dos ambientes na mesma geometria. Ver qa/test19.py.

## Campo 20 | CP-28

Coloque o protagonista junto ao extremo dianteiro de uma fachada oblíqua e verifique a ordem de desenho na coluna dos pés. Reexecute a suíte integrada sobre o novo HTML com diretório de evidência próprio.


## Godot M02
Publicar projeto editável após importação/smoke, independentemente do SDK Android. Configurar SDK explicitamente; registrar logs e SHA dos templates. Não promover APK nem afirmar teste físico até evidência. A ausência de falhas no cache de texturas não prova qualidade visual da animação. Preservar oráculo Campo 20.


## Aprendizado CP-36 (Godot M04)
- Se push ou Actions estiverem indisponíveis, rodar `tools/m04_local_pipeline.sh`: importação, testes, smoke, piscada, 14 capturas, vídeo Movie Maker, APK com `apksigner` e ZIP.
- Registrar o bloqueio e não declarar CI.
- No Movie Maker, os loops por `physics_frame` rodam a 60 Hz mesmo com `--fixed-fps 30`; dimensionar os roteiros por quadros de física.


## Aprendizado CP-37 (Godot M05)
- `tools/m05_local_pipeline.sh` reproduz o CI localmente (testes, marcha, smoke, capturas, vídeos por espécie, APK, ZIP).
- Confirmar o CI da etapa anterior antes de alterar o código. Hipótese sem medida não entra no relatório (a de "quadros quase iguais" foi refutada por contagem de pixels).

## Lições comprovadas no M08 (CI e entrega)
- Tudo que gera `godot/data` precisa estar no pipeline do CI (`animal_sets.py` encadeia as etapas; `world_art.py` → `paisagem_props.py` → `paisagem_ground.py`). Reconstrua `godot/data` do zero antes de confiar no CI (use `CHROMIUM_PATH` para o import do Campo 20).
- O passo de **release** do GitHub falhou de forma intermitente com HTTP 403 mesmo com `contents: write`, depois de todos os testes passarem: o passo agora repete (`retry`) e o ZIP não bloqueia o APK; leia o passo que falhou antes de culpar o código.
- Teste headless que carrega textura nova precisa de `--import` antes (senão "No loader found").
- Teste headless sem cena não prova o fluxo do jogador: mantenha um autoteste do fluxo real (`--campaign --fluxo`, xvfb). No M08 ele achou 2 defeitos (novo jogo sem criador; cenas condicionadas ao dia do calendário, que começa em 100). Condições de história devem usar **progresso**, nunca o dia absoluto.
- (M09.2) Testes headless que "travam" quase sempre são erro de parse/script: rode com saída em arquivo (`> log 2>&1`) e leia `SCRIPT ERROR`. Simulação headless não move os nós: para aves, posicione as aves no galinheiro no teste (no jogo os nós reportam a posição). Teste de reprodução precisa de ração comprada e coletada, senão a choca é abandonada por fome (e o teste passa sem chocar se a asserção for frouxa).
- (M11) Erros 422 da API PixelLab não custam crédito, mas o guarda registra o id como falho: use id novo na nova tentativa. Parâmetros que `create-image-pixen` aceita: description, image_size (quadrado se um lado < 32), no_background, view, outline, detail ("highly detailed"), seed; NÃO aceita `shading` nem `text_guidance_scale` (isso é do `map-objects`). Teste prolongado: `longa_tests` (400 dias, determinismo e save/load) deve ficar no CI.
- (M12) Não apague pastas de capturas com `rm dist/.../*` (a verificação de segurança bloqueia o comando inteiro): grave em pasta nova. Teste visual de efeitos precisa de captura que realmente os mostre (posicione a câmera/herói junto dos efeitos).
- (M16 paisagem) `window/handheld/orientation=6` NÃO basta: permite retrato em sensor. Use 4 (sensor landscape) e confira no APK exportado (`aapt2 dump xmltree ... | grep screenOrientation`; o Godot exporta orientation=4 como userLandscape = 11, aceitos 0/6/8/11; o aapt2 imprime o valor em decimal; passo do CI). Viewport: altura 360 fixa, `stretch aspect=expand` e `ui_layout.gd` (largura extra, margens de segurança, painéis 640×360 centralizados); valide em captura 2340×1080 (`xvfb-run -s "-screen 0 2340x1080x24" ... --resolution 2340x1080`). Região 2 do mundo entra no pipeline do CI (`povoado_mapa.py` depois de `paisagem_ground.py`; `mapa_icones.py` reduz o chão e as miniaturas). Mudança de grafo/posição exige versão e migração de save com teste (`povoado_tests.gd`): quem estava em casa reaparece na casa nova, quem estava na rua continua onde estava, memória/economia intactas.
- (M17) Matriz IV-01..IV-18 obrigatória em toda entrega (`MATRIZ_IV_M17.md`: status não iniciado/em andamento/implementado/testado/aprovado, com links). Auditoria técnica incremental registra arquivo/linha/reprodução/severidade/correção/teste (`AUDITORIA_TECNICA_M17.md`). CI verde e painel interno não são aprovação artística nem teste físico.
- (M17 boot/CI) Travamento na tela inicial = custo no `_ready`: meça com `_boot_mark`/`user://boot_log.txt` e reprove no smoke (códigos 43/44); construa água em blocos sob demanda; entre etapas do boot `await get_tree().process_frame` (apenas `RenderingServer.force_draw` não atualiza os canvas items). `godot/.gitignore` com `build/` ocultou `art_pixellab/m15/build/` do CI/APK: após alterar `.gitignore`, rode `git check-ignore -v` nos diretórios de arte. Portas/colisores: um registro canônico (`Layout.lot_record`), testado por `door_checks` (igualdade, passagem livre, chegada física com `test_move`, bloqueio no colisor). Depois de trocar PNGs, `godot --headless --editor --import --quit`, senão o cache mostra a arte velha. Nunca declare correção do S23 sem teste físico.

## Aprendizados M18 (QA visual)
- Escala de imagem nas capturas 1170×540: px da imagem = px do mundo × zoom × (altura_img / altura_viewport_lógico 360); errar isso mascarou defeitos.
- Vento/vegetação animada gera ruído quadro a quadro: medir oclusão com máscara "herói visível × herói oculto", não com diferença de quadros.
- Reproduzir antes de corrigir, com a mesma câmera (`--antesdepois`, `--terreno`, `--visaogeral`); automatizar no CI: varredura de oclusão, `acesso_checks` (faixa porta→trilha por colisão real), `tools/costuras_audit.py` (rio/trilha contínuos nas emendas de região).
- Emendas entre regiões: regiões 2–4 vêm do atlas, a 1 é arte aprovada; descontinuidades vêm de features do atlas sem correspondente na região 1 (rio ~18 px deslocado, trilhas que param antes da borda).
- **Física de interiores do povoado:** `smoke_m06.povoado_checks` (código 48) anda com o herói real fora→porta→estação→porta→fora e prova que paredes laterais/fundo barram dos dois lados; `colisao_checks` (47) roda `qa_colisoes.entradas` (flood-fill, entrada só pelo vão) e `sobreposicoes` (prédios, decoração sólida, cercas, objetos, trilhas). Teste de dados `interiores_povoado_tests` no CI. Cuidado: erro de script em teste headless deixa o processo pendurado até o timeout (não é lentidão: ler o log).
- **Auditoria que pega o que o olho não pega:** a primeira rodada de `sobreposicoes` achou polígonos de rio vizinhos repetindo a mesma pedra na emenda (dois sólidos no mesmo ponto) e trilhas que terminam sobre a aresta da porta (tolerância explícita de 6 px só nesse caso).

## Aprendizados PF-37 (fluxo real e apresentação)

- Acionar os callbacks de produção no QA de interface, sem copiar o comportamento do botão para a fixture. Medir bloqueio imediatamente após Fechar/Cancelar obra, antes do próximo `_process`, e durante o fade; verificar gesto anterior e velocidade residual com a física real. Ver `modal_ui_tests.gd`.
- Reproduzir dois toques dentro da mesma espera assíncrona de sono; exigir uma noite e uma notificação de conclusão. Ver `sleep_scene_tests.gd`.
- Separar o percurso com orçamento inicial de fixtures que concedem estoque, dinheiro ou reformas. Gravar e recarregar depois de entregas que mudam matéria, além de conferir saldo e inventário. Ver `first_day_tests.gd` e `qa_first_day.gd`.
- Conferir o rótulo exibido contra a ação e o estado físico em ambos os sentidos. Na PF-37, o diagnóstico inicial passou, mas a imagem mostrou Abrir/Fechar invertidos; a fonte seguinte passou a exigir também esses rótulos. Preservar a captura anterior e o negativo, não apenas o resultado verde.
- Distinguir produção e conservação no modelo de deslocamento espontâneo em cena. Posicionar uma ave no abrigo pode servir a um teste isolado de reprodução, mas não comprova que o animal entregue encontra abrigo e alimento sozinho. Registrar essa limitação sem promover o teste a playtest físico.

Evidência e fontes: `Ilha_Viva_Obsidian/docs/checkpoints/CP-2026-12-05-PF37.md`, `qa/m18/pf37/`. Preservar os gates de S23 e revisão humana.

## Aprendizados PF-38 (manejo espacial e tempo)

- Usar o cocho e o abrigo do mapa canônico. Verificar acesso físico, propriedade e estado da construção antes de alimentação/proteção; distância ao centro do prédio não comprova acesso. Preservar lacres de outras casas e a porta real.
- No percurso de autonomia, comprar a ave e a ração pelas APIs reais, acompanhar chegada/sono, caminho observado, porta fechada/aberta, consumo, ameaça/retomada e save. Não atribuir posição, destino, saciedade ou recurso à ave para completar esse percurso. Reservar posições dirigidas a fixtures espaciais isoladas, declaradas como tais. Isso limita a recomendação histórica M09.2 acima.
- Separar sonda geométrica de movimento: planejar com varredura do corpo e executar com física. Reproduzir contato tangente após recuperação; uma margem de segurança não é penetração real. Manter negativos de corpo dentro do sólido, porta fechada e vão estreito.
- Conferir duração e balanço separadamente. C/N conservados não excluem alimentação extra sem tempo na virada do dia. Testar também a continuidade de uma refeição em subpassos, sem mudar os parâmetros nutricionais para compensar interrupção da lógica. Indicadores de ingestão que zeram na virada exigem comparação dentro da mesma janela: tempo de caminhada e sementes disponíveis podem explicar uma fração matinal menor mesmo com reserva corporal maior. Comprovar débito de ração e usar controles que preservem as demais fontes de alimento.
- Usar `--fixed-fps 60` no roteiro baseado em `physics_frame`, explicitar a relação minutos/quadros e testar o relógio 1×. Não estender paridade observado/LOD a 10×/60× sem prova própria; o contrato de aceleração permanece pendente.
- Medir geometria de HUD depois de atualizar o conteúdo, no mesmo quadro, com alertas múltiplos, fonte ampliada, duas mãos e margens. Confirmar nas capturas reais de ambas as larguras; asserção de retângulo não substitui inspeção visual.
- Verificar a premissa de um teste prolongado antes de alterar o modelo: fome pode impedir um teste de predação; fuga rápida exige tempo suficiente para o retorno lento. Guardar esses diagnósticos como falhas da fixture quando a evidência assim mostrar.

Fontes e provas: `godot/scripts/qa_husbandry.gd`, `godot/scripts/tests/husbandry_tests.gd`, `godot/scripts/tests/animal_route_tests.gd`, `qa/m18/pf38/` e `Ilha_Viva_Obsidian/docs/checkpoints/CP-2026-12-06-PF38.md`. Não promover dados de Linux/CI a aprovação humana, S23 ou calibração biológica.

## Aprendizados PF-40 (carga, HUD e contrato de QA)

- Ao carregar um mundo, reconciliar os relógios e a apresentação de runtime com o estado efetivamente decodificado. Testar save anterior, futuro, novo jogo e carga inválida pelo callback real; comparar o modelo imediatamente após a carga e depois do primeiro intervalo novo. Não reaplicar tempo da sessão anterior nem inventar frações que o schema não grava. Preservar os chamadores de reset usados por cinemáticas.
- Tratar resíduos de ponto flutuante do relógio exibido somente na apresentação quando a simulação já está dentro da tolerância. Usar margem absoluta explícita, testar fração real, fronteiras de hora e meia-noite, e comparar estado/calendário antes e depois. Não mudar o calendário compartilhado apenas para corrigir uma string do HUD.
- Selecionar velocidade pelas mesmas ações da UI usadas no jogo; conferir taxa, texto do botão e relógio visível na cena capturada. Manter negativo que conserve a taxa física e reproduza só o rótulo obsoleto, para provar que o critério detecta o defeito visual.
- Exigir que o retorno do QA rejeite defeitos, seleção vazia, imagem ausente, máscara vazia e falha de escrita. Exercitar negativo conhecido e restauração dos campos dirigidos, inclusive sala e eventos de porta. Distinguir o retorno da função dos filtros externos já existentes no CI; não atribuir ao pipeline uma aprovação que suas próprias regras impediam.
- Identificar imagens sintéticas usadas para testar um critério. Reservar `rendered=true` à aquisição válida de viewport. Registrar que o ensaio arquitetônico oculta outros atores e cobre fachadas; não estender seus resultados a árvores, múltiplas copas ou aprovação artística.
- Ao recuperar recursos de APK para diagnóstico, fixar seu hash, impedir cópia de código/bytecode e preservar os arquivos rastreados. Comparar o alvo importado antes de reutilizar metadados, mantendo os UIDs e parâmetros do checkout. Executar importação limpa no pipeline nativo e arquivar separadamente evidência gráfica e controles sintéticos.

Procedimentos exercitados na fonte `c8a4e2fac8f6b9e9ed3922f5010c3428980c5e38`; comandos, baselines, negativos e limites em `qa/m18/pf40/` e `Ilha_Viva_Obsidian/docs/checkpoints/CP-2026-12-06-PF40.md`. Conferir o estado de CI e aprovação no checkpoint, sem inferi-lo da presença deste procedimento.

