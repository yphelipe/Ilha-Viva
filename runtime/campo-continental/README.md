# Ilha Viva | Vale do Amieiro

## Campo Continental 19

Baixe [Ilha_Viva_Campo_Continental_19.html](Ilha_Viva_Campo_Continental_19.html) e abra em um navegador compatível com documentos locais. O HTML contém o mapa, o JavaScript e a arte. Use teclado ou analógico para caminhar. Entre pela porta da casa, do celeiro, do galinheiro ou do depósito para ver o interior no mesmo mapa.

```sh
python -m pip install -r requirements.txt
python -m playwright install chromium
python build.py
python qa/test19.py
```

Se já houver Chromium instalado, use `CHROMIUM_PATH`. Os testes e screenshots ficam em `qa/evidence19`. O workflow reconstrói e executa as versões anteriores para regressão. Os Campos [14](Ilha_Viva_Campo_Continental_14.html) e [15](Ilha_Viva_Campo_Continental_15.html) permanecem disponíveis.

Edite `src/layout.js` para geometria e interiores, `src/motion.js` para movimento e reações, e `src/game.js`/ `src/fauna.js` para integração e ecologia. Consulte o [relatório Campo 19](../../Ilha_Viva_Obsidian/docs/CAMPO_19_RELATORIO.md).

## Histórico de continuidade
# Ilha Viva | Vale do Amieiro

## Campo Continental 15

Abra [Ilha_Viva_Campo_Continental_15.html](Ilha_Viva_Campo_Continental_15.html) no navegador. No celular, baixe o arquivo e abra em um navegador que aceite páginas HTML locais. Os sprites e o código estão incorporados. Use **Avançar dia** ou **Tempo automático** para acompanhar o vale. O caderno de campo permite exportar e importar partidas em JSON.

Nesta pasta, com Python 3 e Chromium:

```sh
python -m pip install -r requirements.txt
python -m playwright install chromium
python build.py
python qa/test15.py
```

Use `CHROMIUM_PATH` para um Chromium já instalado. A suíte gera capturas e métricas em `qa/evidence15/`. Edite `src/game.js`, `src/fauna.js`, CSS e template. O HTML é gerado.

O [Campo 14](Ilha_Viva_Campo_Continental_14.html) mantém o SHA-256 original CP-22. Para reconstruí-lo, use o commit `a4c0e63` em outro checkout. O teste `qa/test14.py` continua validando o HTML 14 preservado. A base leve contém 135 PNGs de runtime. Os 560 recortes complementares e as fontes históricas seguem nos pacotes anteriores.

O [relatório técnico](../../Ilha_Viva_Obsidian/docs/CAMPO_15_RELATORIO.md) descreve o modelo, os testes e as limitações.


## CP-24 | Campo 16 em implementação integrada

Módulo `runtime/campo-continental/src/aquatic.js`: sete trechos do riacho, água em L, O₂ em g, C/N em kg, temperatura, entradas externas explícitas, advecção de água/O₂/N, algas, detritos, decomposição aeróbia, evaporação e troca gasosa. Tick diário integrado, painel por linha do mapa e migração de saves Campo 15. O modelo de lagoa é cenário unitário, não mapa jogável. Coleta continua no sistema terrestre anterior, sem conexão com a vazão aquática. Parâmetros sintéticos, sem calibração; sem peixes, pesca, lago visual ou gelo. Modelo executado em V8 nesta sessão: 4810 verificações, 730 dias determinísticos, resíduo máximo 3.3178366720676422e-9 (unidades por balanço); sintaxe do código integrado compilada. Node CLI, HTML 16 e Chromium 16 ainda não verificados nesta sessão; workflow atualizado para gerar e testar, mantendo HTML 14/15. VERSION e último build oficial permanecem Campo 15 até evidência do novo build. Próxima ação: verificar CI, publicar HTML 16, conectar hidrologia/coleta e desenvolver lago/peixes após validação. Preservar os 135 PNGs e investigar extinção no Campo 15.

Referências: https://www.usgs.gov/water-science-school/science/dissolved-oxygen-and-water e https://www.epa.gov/national-aquatic-resource-surveys/indicators-dissolved-oxygen .


## CP-25 | Campo 17, legibilidade e oficina de sprites

Prioridade do usuário: HTML realmente jogável, mapa organizado e arte em paralelo à ciência. UI em quatro abas (Fazenda, Animais, Mapa, Caderno), joystick sobre o cenário, HUD de localização e dicas, controles de tempo separados; relatórios técnicos recolhidos. Mapa de orientação com posição e câmera. Removida duplicação visual dos canteiros e reduzido ruído de grama/decorativos na sede; água visual vinculada ao estoque aquático do trecho, sem alterar coleta ou balanços. Nenhum sprite aprovado alterado; mapa/colisões existentes preservados. art/review.py gera catálogo offline de 135 PNGs com hashes e três candidatos autorais (taboa, junco e boia) não integrados, para revisão. Não há pesca funcional nova. Campo 16 confirmado verde pelo Actions run 46551209035; Campo 17 sintaxe JS validada, build e regressão Chromium pendentes. Workflow reproduz baseline 16 em checkout separado, testa 14/15/16/17 e publica HTMLs de teste como pré-release (não lançamento comercial). VERSION oficial não alterado até validação. Próximo: avaliar screenshots, aprovar lotes de sprite e reconstruir bairros/biomas com rotas, interiores, atividades, NPCs e transição de regiões; resolver equilíbrio fauna antes de adicionar predadores. Não transformar mundo inteiro num único canvas.


## CP-26 | Campo 18: correções de continuidade visual e fuga

Feedback do jogador: sprites piscam/desaparecem, mapa sem organização, falta de interiores e comportamento de fauna indiferente a predadores. Implementados preload de todos os quadros originais HERO, fallback de quadro carregado/último quadro, diagnóstico, atualização da parada, animação contínua durante a janela de rotas, correção de índice florestal, galos parados e marcha visual após fim de deslocamento. Coelhos tentam aumentar distância do predador com rotas navegáveis; rota de fuga após caça é concatenada em vez de sobrescrever; esquilos e cardeais interrompem alimentação próxima à raposa. Parâmetros experimentais, comportamento diário e sem reação em tempo real ainda; galinhas/vaca não receberam fuga nesta revisão. Não declarar piscar resolvido em Android até teste do usuário. Campo 17 aprovado no Actions run 46552414738. Campo 18 sintaxe JS verificada; regressão Chromium/build pendente. Interior contínuo por ocultação de telhado e planejamento regional definidos como prioridade na missão Codex; nenhum interior funcional novo nesta revisão. Nenhuma nova arte aprovada. Manter saves, pivôs, atlas e balanços. VERSION oficial permanece até validar. Ver [[MISSAO_CODEX_CAMPO_19]].
