# CP22 | Importação leve alternativa
Se os dois ZIPs grandes falharem, enviar apenas Ilha_Viva_CP22_Base_Leve.zip (3.281.484 bytes, 148 arquivos) nesta pasta. Base completa de gameplay Campo14, fontes, 135 imagens runtime, QA e missão. Não contém os 560 recortes complementares, baseline13 ou fontes históricas, preservados nos pacotes locais anteriores.
Na raiz do checkout:
```sh
python transferencia/cp22/importar_leve.py
cd runtime/campo-continental
python -m pip install -r requirements.txt
python qa/test14.py
```
Importador valida ZIP e reconstrói HTML com hash CP22. Base leve reconstruída localmente e 23 testes Chromium aprovados, sem erros JS ou rede. O importador novo deve ser executado no checkout; não foi testado lá. Não rodar restaurar_sprites.py nesta opção. Leia LEIA_PRIMEIRO.md e MISSAO_CLAUDE.md. Iniciar Campo15 priorizando lógica e imagens existentes, sem alegar acesso ao acervo complementar. Não executar ambos os importadores no mesmo destino. Não migrar para Godot. ZIP leve ainda precisa de upload do usuário; commit atual contém instruções e importador, não o binário. 
