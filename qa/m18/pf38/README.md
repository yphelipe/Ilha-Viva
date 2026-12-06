# Evidências PF38

Fonte final de validação: **`23f6ac57ce21e0bf226f593da559d982e5050186`**, Godot 4.6.3, M18-PF38. A produção foi implementada em `a6fc4406f2856d78cb9eb97ffdff1819c673788c`; a revisão seguinte corrige somente o teste temporal de bem-estar e preserva seu log em caso de falha. A [linhagem das fontes](source-lineage.json) identifica cada execução sem reatribuir provas antigas à revisão nova.

O [checkpoint CP-2026-12-06-PF38](../../../Ilha_Viva_Obsidian/docs/checkpoints/CP-2026-12-06-PF38.md) reúne causas, decisões, resultados, downloads e limites.

| Pasta | Evidência e escopo |
|---|---|
| [Cena anterior](baseline_scene/README.md) | PF37 não chegou ao cocho em 120 minutos observados; exit 0 significa sonda concluída. |
| [Modelo de manejo](model/README.md) | 133/0, contraste 133/39, primeiro dia 87/0 e correções de tempo/refeição. |
| [Rota](route/README.md) | 97/0; contato anterior 94/2 e rota reta insegura 97/16. |
| [HUD](ui/README.md) | 314/0 contra 314/84; integração com modal 90/0 e sono 5/0. |
| [Cena local](scene/README.md) | Roteiro completo 31/0 em headless, sem imagens; ave autônoma e recursos reais. |
| [Auditoria](audit/README.md) | Fotografia anterior à correção do atalho temporal, com limitações de paridade. |
| [Regressões iniciais](regression/README.md) | Quatro passes; timeout local M04 inconclusivo, depois aprovado no primeiro CI. |
| [Fixtures legadas](legacy-fixtures/README.md) | Ciclo de 400 dias, choca, proteção e desafio explícito de predação. |
| [Fixture de bem-estar](progress-fixture/README.md) | Falha original, causa, refeição pareada e três dias originais preservados. |
| [Gates restantes locais](remaining-regressions/README.md) | 42 grupos aprovados com ressalvas; cinco gates de imagem e smoke sem validação local por preparo incompleto. |
| [Workflows](workflows/README.md) | Auditoria estática e [mudança apenas na preservação de log](workflows/log-artifact-followup.json), sem alterar comandos/gates. |
| [Diagnóstico renderizado](diagnostico/README.md) | 36 capturas conferidas da fonte a6fc, 14 PNGs prioritários preservados e inspeção técnica concluída. |
| [Primeiro CI reprovado](ci-failure-a6fc4406/README.md) | Log integral, M04 aprovado e falha factual da comparação diária de bem-estar. |
| [CI final aprovado](ci-final/README.md) | APK/projeto, hashes e manifesto conferidos; 434 fontes do pacote verificadas, 33 logs, 50 capturas catalogadas e 12 imagens de manejo inspecionadas. |

<!-- PF38_BUILD_FECHADO -->
O [CI final 47610398565](https://github.com/yphelipe/Ilha-Viva/actions/runs/47610398565) foi aprovado em 06/12/2026 às 02h16, horário de Brasília. APK ARM64 de 76.057.144 bytes, projeto editável, hashes e manifesto em `userLandscape` (11) foram verificados. As duas larguras do manejo renderizado passaram com 37/0 e seis imagens cada. O [fechamento nativo](ci-final/README.md) preserva os métodos, resultados, avisos de V-Sync e a limitação dos logs distribuídos.

Contagens são asserções ou grupos executados, conforme cada relatório, e não números de defeitos independentes. Snapshots intermediários e negativos intencionais preservam o que ocorreu naquele momento. O diagnóstico usa recursos importados do APK PF37 com scripts atuais da sua fonte; o integrado reconstrói os recursos. A equivalência de deslocamento observado/LOD está demonstrada em 1×; o contrato de 10×/60× permanece aberto. Não há aprovação artística humana, playtest livre integral ou teste físico no Galaxy S23.
