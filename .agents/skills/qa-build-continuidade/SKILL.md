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


## Gate de qualidade M16+ | revisão documental 02/12/2026
Consultar `Ilha_Viva_Obsidian/docs/DIRETRIZES_PERMANENTES_E_GATES_DE_QUALIDADE.md` antes de cada macromissão. Registrar requisitos IV-01 a IV-17 aplicáveis, evidências e pendências; diferenciar implementado, testado e aprovado. CI não substitui avaliação artística, playtest independente nem Android físico. Antes de lançamento exigir portões técnico, artístico, experiência, dispositivo e comercial. Preservar GDD/Obsidian/AGENTS/skills mais recentes na sincronização. Godot é a plataforma atual; HTML anterior é histórico/oráculo. Não autoriza geração adicional, alteração de gameplay ou publicação.
