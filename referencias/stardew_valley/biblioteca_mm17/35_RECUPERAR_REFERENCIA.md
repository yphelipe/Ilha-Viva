# MM20 | Recuperar a referência original em qualquer retomada

11/12/2026. Biblioteca de arquivos do Yan: localizar por listagem de metadados (nome/data), inclusive paginação, e não depender exclusivamente de busca textual que pode omitir APKS. O histórico confirmou o upload em 10/12. A Biblioteca mostrou `Stardew Valley_1.6.15.3_245.apks` e `Stardew Valley_1.6.15.3_245(1).apks`, ambas com 419.940.074 bytes. Recuperar a segunda pelo identificador real da listagem, materializar os bytes na sessão e conferir o arquivo antes de estudar. Se inacessível, tentar a primeira; não baixar de terceiros ou pedir envio novamente antes de esgotar a Biblioteca.

## Verificação direta nesta sessão
- Cópia `(1)` recuperada, 419940074 bytes em disco.
- SHA-256: `36339b68b29f150bb1381ebddc2de3aecd0c60691265ef87af5521307673ef4a`, igual à referência histórica integral.
- ZIP legível: base.apk 4858693 bytes, split_config.arm64_v8a.apk 53857797, split_content.apk 361158047, manifest.json 882.
- Não foi verificada a assinatura Android, nem executado novo CRC completo dos splits nesta rodada. Hash coincide com cópia integral anteriormente conferida. Não houve instalação ou nova decodificação de recursos nesta entrega.

## Retomada
Executar o laboratório existente `tools/lab_xnb_catalogos_refletivos.py` com o APKS recuperado; retomar lacunas da matriz `cobertura_referencia_mm19.json`, com prioridade para análise estrutural de tBIN, recursos fora dos catálogos centrais, metadata e contratos de código, bancos de áudio e testes observáveis. Separar dado estrutural, interpretação e execução. Publicar somente métricas e soluções autorais, nunca APK, DLL, XNB, mapas, textos, imagens, áudio ou código comercial. Não presumir que o contêiner ou o ambiente Android permanece entre chats. Esta nota não altera o jogo, arte, saves, ledger ou autorização de geração.
