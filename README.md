# Ilha Viva | YNOVIQ Studios

**Retomada obrigatória entre conversas:** abra [CHECKPOINT_CONTINUIDADE.md](Ilha_Viva_Obsidian/docs/CHECKPOINT_CONTINUIDADE.md) e confira o HEAD da branch indicada pela vigência mais recente, preservando alterações locais e o histórico. Atualize o checkpoint mestre e crie snapshot datado após cada missão.

## Continuidade atual | Godot M18-PF37

Godot 4.6.3 é a engine principal. A fonte `3ff8d3c8e9f5c9dfe662cb63074be16295a1e719`, na branch `claude/chatgpt-m18-continuidade`, corrige controles modais, sono, atualização dos moradores, saves após venda de madeira, elegibilidade de cultivos, ícone bovino e legenda da porta.

O [checkpoint PF-37](Ilha_Viva_Obsidian/docs/checkpoints/CP-2026-12-05-PF37.md) identifica o APK de teste, projeto editável, resultados de CI, capturas, hashes e limites. A [evidência versionada](qa/m18/pf37/README.md) preserva os testes positivos/negativos e as comparações. Para reconstruir o projeto Godot, seguir [REBUILD_GODOT.md](REBUILD_GODOT.md). O teste físico no Galaxy S23, a aprovação artística humana e as demais pendências do M18 continuam separados da validação técnica.

Downloads da fonte final, com integrado e diagnóstico concluídos: [APK Android ARM64](https://github.com/yphelipe/Ilha-Viva/releases/download/godot-m05-3ff8d3c8/Ilha_Viva_M05.apk) e [projeto Godot editável](https://github.com/yphelipe/Ilha-Viva/releases/download/godot-m05-3ff8d3c8/Ilha_Viva_Godot_M05.zip). PF-38 deve verificar o manejo autônomo da galinha e corrigir a sobreposição preexistente PF-37.V5 entre o aviso de sede e a informação do cocho.

## Campo Continental 20 | Referência histórica de regressão

Abra ou baixe o [HTML offline do Vale do Amieiro](runtime/campo-continental/Ilha_Viva_Campo_Continental_20.html). Para reconstruir e executar o QA, siga as instruções em [runtime/campo-continental](runtime/campo-continental/README.md). O Campo 14 importado permanece disponível como referência reproduzível no commit de base.

## Base histórica v0.47

> **Vigência 27/11/2026:** cenário continental fictício dos EUA substitui Madagascar e Amazônia; ler `Ilha_Viva_Obsidian/docs/AMBIENTACAO_EUA.md` (ou `docs/AMBIENTACAO_EUA.md` dentro do vault). Campo 05/v0.47 é base histórica. Preservar protagonista e animações, substituir terreno, fauna, flora e dados ecológicos; não confundir piloto científico com build jogável.

Base v0.47 importada da versão aprovada Campo 05. RPG 2D de simulação ecológica e vida rural inspirado em Madagascar, offline, Android prioritário.

## Executar a base histórica
`python tools/build.py` gera o HTML autônomo `play/Ilha_Viva_Campo_05.html`. Abra o arquivo no navegador. O visualizador do lêmure está em `play/Ilha_Viva_Lemur_Movimentos_05.html`.

## QA da base histórica
`python -m pip install -r requirements.txt` e `python -m playwright install chromium`. Execute `python tests/regression.py` e `python tests/test_new.py`. Se houver Chromium instalado, use a variável `CHROMIUM_PATH`. Resultados históricos: 72 verificações na v0.47, não confundí-los com resultados novos.

## Continuidade
`AGENTS.md`, `ESTADO_ATUAL.md` e `Ilha_Viva_Obsidian/INICIO.md` são pontos de entrada. A fonte histórica da v0.47 é `src/field.template.html` + `src/ecosystem/` + `assets/runtime/`. O HTML é saída gerada. O Obsidian mantém toda a documentação e o histórico; scripts antigos são referência, não pipeline ativo. O pacote original do Gemini fica em `assets/original/lemur_catta/` após importar as partes.

## Biblioteca de skills | CP-2026-11-27-02
Ler `Ilha_Viva_Obsidian/docs/SKILLS_PROJETO.md` e `.agents/skills/` antes de cada missão. Seis skills iniciais versionadas: pixel art rural, animação biomecânica, pesquisa ecológica, motor científico, IA autônoma e QA/build/continuidade. Atualizar procedimentos com aprendizado comprovado e regressões; criar skills novas quando houver necessidade reutilizável. Não assumir descoberta automática. Preservar pixel art autoral, realismo, escala e protagonista. Nesta revisão, somente documentação/procedimentos; M48-A continua parcial, sem novo HTML, arte ou testes executados.
