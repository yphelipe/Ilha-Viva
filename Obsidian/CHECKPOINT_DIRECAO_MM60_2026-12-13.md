# Checkpoint de direção | 13/12/2026 | Após MM60, antes do gate artístico

**Status do documento:** checkpoint de decisões e ações realmente feitas nesta rodada, não aprovação do jogo.

## O que foi confirmado, não repetir
- Repositório: `yphelipe/Ilha-Viva`. Branch ativa de implementação `novo-rpg/mm60-missao-costa-viva` com HEAD de referência `c6c5d9224a225baae9b17290f97d21ab56c58b58` (confirmado via GitHub nesta sessão).
- CI focal MM60 verde: https://github.com/yphelipe/Ilha-Viva/actions/runs/49186141109
- Android boot verde: https://github.com/yphelipe/Ilha-Viva/actions/runs/49186141183
- CI geral do HEAD verde e APK gerado: https://github.com/yphelipe/Ilha-Viva/actions/runs/49186141142
- Inspeção visual humana e playtest livre de novato **não concluídos**. MM60 segue em revisão na issue #12. Não repetir diagnóstico antigo dizendo que Vigia/quintais/habitats não estão no código: reauditar HEAD real.
- Dados mapeados: `farm_layout.json` de 128 x 72 tiles, 961 objetos e dez perfis regionais; 6 interiores cadastrados (casa, mercearia, Teo, Bento, estufa, celeiro), alguns condicionais. Esse é inventário de dados, não certificado de conteúdo concluído.
- Causa técnica provável para margens pretas na oficina: sala 15x10 tiles em viewport 480x270 com fundo escuro em `world_view.gd`; **não reproduzida nem corrigida** em controle Android.
- Arte autoral definitiva PixelLab, perspectiva frontal 3/4, tile 16px, protagonista 26-30px úteis, interiores separados, sem combate, Android offline em paisagem, mesma identidade do app. Preservar processos e saldos PixelLab e a reserva de 300, sem gastos nesta rodada.
- Histórias masculina/feminina distintas são requisito; não duplicar linhas de progresso nem apagar saves.

## Decisão nova de direção de produto
- O usuário delegou a condução criativa e a priorização do Ilha Viva, com interrupções somente em decisões realmente obrigatórias; isso **não** implica dizer que Codex recebe tarefas automaticamente ou que arte foi aprovada.
- Objetivo: jogo autoral que possa competir em organização, qualidade, profundidade e retenção com Stardew Valley; não correr para lançar nem polir indefinidamente. Não copiar assets ou conteúdo.
- Promessa candidata: "Sua fazenda ajuda a transformar uma ilha viva, e a ilha lembra o que você fez".
- Pilares: mundo transformável com consequências; ecologia legível, não violenta; moradores com histórias e memória.
- Regras: corrigir geografia, fachadas, interiores e vida da primeira semana antes de multiplicar volume; toda feature tem uso real, feedback, saves e captura em contexto. Fatos, hipóteses e propostas ficam separados.
- Direção detalhada em `Obsidian/DIRECAO_CRIATIVA_ILHA_VIVA_2026.md`. Cronograma e banco de ideias na issue #15.

## O que foi executado nesta rodada
1. Auditado o inventário do mapa, a régua 16 px, as 10 zonas, interiores, skill `stardew-game-director`, skill `stardew-visual`, GDD e o checkpoint antigo.
2. Criada a branch **documental isolada** `novo-rpg/direcao-criativa-e-checkpoint-mm60` partindo de `c6c5d92`, sem mudar arquivos executáveis da MM60.
3. Adicionado `Obsidian/DIRECAO_CRIATIVA_ILHA_VIVA_2026.md` com fantasia, topologia, cena, ciclos de 3 min / 15 min / 7 dias / estação / ano, ordem de entrega e gates.
4. Este checkpoint foi criado como registro de retomada. A inclusão na ponta de `00_CHECKPOINT.md` será verificada antes de encerrar.
5. **Não houve** arte nova, consumo de PixelLab, alteração de `godot/`, rodada de Godot local nem teste físico com jogadores.

## Prioridade em execução e próximos atos sem reiniciar o trabalho
1. Revisar HEAD real de `novo-rpg/mm60-missao-costa-viva` e CI, progresso da issue #12. Exigir comparativo visual 1x/2x, navegação e gameplay real da Vigia; não homologar por CI.
2. Encaminhar a issue #14 para playtest controlado real, com perfil de novato, veterano e possível comprador, em checkpoint isolado após estabilizar a MM60. A simulação do agente não substitui jogadores humanos.
3. Após aprovação da MM60, entrar no gate G1 da issue #15: cinco cenas canônicas e piloto completo de uma residência + um negócio (Bento é candidato útil de diagnóstico).
4. No gate G2 executar primeira semana naturalmente jogável e medir onde novatos param, sem hacks nem teleporte.
5. Expandir NPCs, construções, ecossistema, estações e relações somente após pilotos de qualidade, sem desconsiderar o GDD existente.

## Protocolo obrigatório de nova conversa
Conferir em ordem: `AGENTS.md` -> `Obsidian/00_CHECKPOINT.md` (seção mais recente) -> este checkpoint -> `Obsidian/DIRECAO_CRIATIVA_ILHA_VIVA_2026.md` -> `Obsidian/GDD_FAZENDA.md` -> issues [#12](https://github.com/yphelipe/Ilha-Viva/issues/12), [#13](https://github.com/yphelipe/Ilha-Viva/issues/13), [#14](https://github.com/yphelipe/Ilha-Viva/issues/14), [#15](https://github.com/yphelipe/Ilha-Viva/issues/15) -> HEAD e CI do GitHub. **A branch documental não é o HEAD de produção**, e o commit registrado neste checkpoint é apenas referência temporal. Reunir alterações somente com verificação de conflito e aceitação.
