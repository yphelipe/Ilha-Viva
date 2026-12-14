# MM62 | Enquadramento de interiores: diagnóstico geométrico e critérios de reconstrução

**Data:** 13/12/2026, horário de Brasília. **Natureza:** QA informativo de apresentação em branch isolada, NÃO é alteração de gameplay ou aceite visual. Base estável da MM60: c6c5d9224a225baae9b17290f97d21ab56c58b58.

## Achado reproduzível

O projeto Godot declara viewport base 480x270 (`godot/project.godot`, `canvas_items`, aspect `expand`) e tile 16 px. `world_view.gd`, função `_no_sala`, desenha um ColorRect de cor escura cobrindo a área atrás dos interiores separados. `mostrar_local` centraliza as salas menores no viewport e mantém escala nativa. Portanto, os interiores pequenos merecem inspeção específica das regiões exteriores à arte.

| Interior | Grade | Área da arte | Cobertura da base 480x270 | Fora da arte | Margem lateral por lado | Margem superior/inferior por lado |
|---|---|---|---:|---:|---:|---:|
| Casa | 16x12 | 256x192 | 37,9% | 62,1% | 112 px | 39 px |
| Mercearia | 16x12 | 256x192 | 37,9% | 62,1% | 112 px | 39 px |
| Casa de Teo | 11x9 | 176x144 | 19,6% | 80,4% | 152 px | 63 px |
| Oficina de Bento | 15x10 | 240x160 | 29,6% | 70,4% | 120 px | 55 px |
| Estufa | 14x10 | 224x160 | 27,7% | 72,3% | 128 px | 55 px |
| Celeiro | 15x10 | 240x160 | 29,6% | 70,4% | 120 px | 55 px |

Essas porcentagens são **matemática do retângulo lógico**, não pixels pretos efetivamente medidos em uma captura nem uma avaliação de ergonomia. Em Android widescreen, `aspect=expand` pode alterar a área útil. Não presumir que esticar sprites ou preencher o fundo com padrões resolveria a qualidade. A saída definitiva requer composição visual, circulação e cenografia real.

## Entrega técnica

- `tools/auditar_enquadramento_interiores.mjs`: identifica salas não contínuas, calcula retângulos de arte, cobertura e margens, classifica risco e reporta se o renderer contém o fundo escuro.
- `tools/test_auditar_enquadramento_interiores.mjs`: verifica dimensões, exclusão de salas contínuas, métricas de Teo/Bento, limites e entradas inválidas.
- `.github/workflows/qa-enquadramento-interiores.yml`: executa teste e publica relatórios Markdown e JSON. A métrica é informativa e deliberadamente não bloqueia a CI até termos evidência visual humana.

## Correções que deverão ser avaliadas depois da costa (#18)

1. **Casa de Teo e oficina de Bento:** reproduzir o problema no APK com captura 1x/2x, mesmo HUD/câmera, mostrar porta, NPC, bancada e área de circulação. Marcar como deficiência de apresentação se o fundo escuro dominar.
2. **Arquitetura antes de sprites:** desenhar áreas com função (sala, dormitório, cozinha, balcão, estoque, circulação) e associar as portas do exterior ao interior sem copiar plantas de Stardew. Aumentar somente se a lógica do edifício justificar, não para melhorar porcentagem.
3. **Acabamento PixelLab:** usar linguagem de `interior_casa_d`, 16 px/tile, perspectiva 3/4 ortogonal, móveis com colisão e luz coerente. Não esticar arte, não adicionar texturas emprestadas e não gastar crédito antes do piloto.
4. **Aceite:** entrar, interagir, cruzar as divisões, sair, salvar/reabrir e inspecionar texto/iluminação/oclusão no Android. Capturas antes/depois comparáveis e aprovação humana, além de testes técnicos.

## Continuidade e anti-conflito

MM60 é a base observada, não nova aprovação. Codex recebeu a missão G1, issue #18, referente ao **piloto da costa**, e segue dono dos arquivos dessa região. Esta branch altera somente verificador, testes, workflow e documento; não modifica `godot/`, assets, ledger, save ou o roteiro ativo. Integrar quando seguro, sem merges automáticos, e usar este relatório como insumo para o **piloto C de interiores**, após os gates A e B do roadmap #15.

Referências de projeto: `AGENTS.md`; `Obsidian/G1_REFERENCIAS_E_MISSAO_VISUAL_CODEX.md` (PR #16); `Obsidian/DIRETRIZ_PERMANENTE_ARQUITETURA_ESPACIAL.md`; #13, #15, #18; PR #17.
