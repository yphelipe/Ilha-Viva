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
