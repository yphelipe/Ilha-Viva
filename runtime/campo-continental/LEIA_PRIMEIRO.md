# Campo 14 | CP-22 base leve
Esta base tem o jogo completo, fontes editáveis, 135 imagens runtime e testes. O acervo adicional de 560 recortes, baseline13 e fontes históricas continuam nos pacotes anteriores e não são necessários para executar esta versão. Não executar restaurar_sprites.py nesta base, pois o acervo não está incluído. Leia MISSAO_CLAUDE.md e a documentação do repositório.

1. Execute python build.py. Confira SHA-256 1f28430d301b323ae4c04c71f726f359636abb1af67b8d777dcde8b160e3f37d.
2. Instale requirements.txt e Chromium; execute python qa/test14.py.
3. Inicie Campo15 sem migração Godot. O HTML gerado é saída de build; editar src e assets/runtime.
