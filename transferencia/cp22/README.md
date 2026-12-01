# Transferência CP-22 | Codex e Claude Code

Repositório existente, branch `missao/campo-continental`. A main é anterior. Não sobrescrever nem reiniciar o jogo.

## Importação

O usuário deve enviar nesta pasta os dois ZIPs independentes:
- Ilha_Viva_CP22_Parte_1.zip — 24.615.175 bytes, 366 arquivos.
- Ilha_Viva_CP22_Parte_2.zip — 24.613.323 bytes, 357 arquivos.

O conjunto contém os 723 arquivos do pacote compacto CP-22, sem alteração de conteúdo. Os arquivos ainda não estão no repositório neste commit. Após ambos aparecerem aqui, na raiz do checkout execute:

```sh
python transferencia/cp22/importar.py
cd runtime/campo-continental
python -m pip install -r requirements.txt
python restaurar_sprites.py
python build.py
```

Leia README.md e MISSAO_CLAUDE.md do diretório importado e execute os testes QA conforme README. Não confundir a verificação de integridade com teste de gameplay. O importador verifica SHA-256 dos ZIPs, 723 entradas únicas e hash original do Campo 14, não sobrescreve destino existente. Depois de validar, versionar os arquivos de trabalho e iniciar Campo 15, mantendo HTML5 offline, sem Godot até autorização. Os ZIPs são insumos de transferência, não a arquitetura definitiva; evitar incluí-los nos builds. Manter GDD, Obsidian, skills e relatório de entrega.
