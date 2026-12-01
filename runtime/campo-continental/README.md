# Ilha Viva / Vale do Amieiro | Transferência para Claude Code
Data: 30/11/2026. Base de gameplay: CP-22, Campo Continental 14.

## Início rápido
1. Leia MISSAO_CLAUDE.md e os documentos/skills do repositório.
2. `python build.py` reconstrói o HTML offline com os assets incorporados.
3. Compare SHA-256 com baseline (1f28430d301b323ae4c04c71f726f359636abb1af67b8d777dcde8b160e3f37d).
4. Instale Playwright/Pillow e Chromium se necessário; `python qa/test14.py`. Use CHROMIUM_PATH para o caminho do navegador. Os testes são específicos do Campo 14, não uma regressão histórica completa.
5. Abra o HTML no navegador, em retrato e paisagem. A raiz contém o HTML reconstruído; baseline contém versões imutáveis de referência. Os arquivos de src e assets/runtime são a fonte editável. Não edite o HTML gerado diretamente.

## Integração ao GitHub
Repo yphelipe/Ilha-Viva, branch missao/campo-continental. A branch tem documentação CP-22, mas não o Campo14 funcional. Importar este pacote em diretório novo, por exemplo play/campo14-source/, após inspecionar o HEAD e o diff. Não sobrescrever a main nem a base Madagascar. Não forçar push. Publicar código e assets runtime após validação, em commit próprio. O ZIP de artes originais é complementar, não necessário para executar o Campo14. Não publicar duplicatas enormes do acervo; organizar fontes aprovadas por espécie.

## O que foi feito hoje
Corrigido caminho do build histórico; reconstrução idêntica do Campo14. Separados HTML, CSS, JS e imagens sem alteração de gameplay. Assets referenciados por identificadores estáveis neste pacote, com hash e dimensões. Nenhum novo sistema de gameplay foi implementado nessa transferência. O arquivo QA anterior foi reexecutado na base reconstruída.
