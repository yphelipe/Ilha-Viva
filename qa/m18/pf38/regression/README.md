# PF38: regressões locais selecionadas

Godot 4.6.3, headless, áudio Dummy e um `XDG_DATA_HOME` isolado por suíte. Os hashes do código ficaram estáveis durante estas execuções, anteriores à correção atribuída para o complemento alimentar diário.

| Suíte | Resultado |
| --- | --- |
| pecuaria_tests | Exit 0, M09_PECUARIA_OK, sem erros |
| gait_tests | Exit 0, M05_GAIT_OK, sem erros |
| ia_tests | Exit 0, M08_IA_OK, sem erros |
| reimplantacao_tests | Exit 0, M17_REIMPLANTACAO_OK, sem erros |
| run_tests | **Inconclusivo:** timeout local de 180 s, sem marcador final nem erro observado |

O M04 não foi reexecutado localmente. Os logs já preservados de PF36/PF37 registraram sucesso em 183,706 s e 256,290 s, ambos acima da janela local. A matriz possui 11 cenários somando 49 anos simulados, além de oráculos de clima/solo, determinismo e save. O gate completo de 900 s no CI integrado continua obrigatório. `all_passed=false` no manifesto expressa a ausência do quinto resultado completo, não uma asserção M04 que tenha falhado.

A partir da raiz do repositório, o formato comum é:

```sh
"$GODOT" --headless --audio-driver Dummy --path godot --script res://scripts/tests/pecuaria_tests.gd
```

Substitua o script pela suíte correspondente e use diretório temporário XDG próprio. Cada `*-execution.json` contém os argumentos e resultados reais. JSON e logs foram preservados literalmente; caminhos absolutos internos são proveniência histórica. `manifest.json` lista os arquivos presentes com caminhos relativos à raiz e SHA256. Não há diretórios XDG neste pacote.
