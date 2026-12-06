# PF38: rota física e contato recuperado

Godot 4.6.3. Positivo final: **97 verificações, 0 falhas**, exit 0 e `PF38_ANIMAL_ROUTE_OK`. O ensaio anterior à correção falhou em **2 de 94 verificações**; ele encerra a travessia quando a rota está vazia, daí a contagem menor. O negativo `--negative-direct` produziu **16 falhas esperadas em 97 verificações**, exit 1, ao trocar somente as rotas retornadas na fixture por segmentos retos inseguros.

A correção aceita o ponto já fora do sólido após a recuperação física: consultas pontuais usam margem zero; todos os segmentos continuam varridos com a margem real e `recovery_as_collision=true`. Origem/destino dentro de móvel, porta fechada e corpo largo continuam bloqueados. Planejar não move nem reconfigura o corpo.

`animal_route_tested.gd` e `animal_route_tests_tested.gd` são cópias dos arquivos efetivamente testados. `animal_route_before.gd` foi reconstruído pela inversão exata da pequena correção, e seu SHA256 coincide com o hash anterior registrado. As fontes de execução ficam em `godot/scripts/animal_route.gd` e `godot/scripts/tests/animal_route_tests.gd`, relativas à raiz do repositório.

Comando reproduzível a partir da raiz, apontando `GODOT` para o executável 4.6.3 e escolhendo um `XDG_DATA_HOME` temporário separado:

```sh
"$GODOT" --headless --audio-driver Dummy --path godot --script res://scripts/tests/animal_route_tests.gd
"$GODOT" --headless --audio-driver Dummy --path godot --script res://scripts/tests/animal_route_tests.gd -- --negative-direct
```

`contact-probe.gd`/`.log` medem a diferença entre margem e penetração. A busca tem malha de 6 px, limite de 4.096 expansões e 40.000 consultas. O caso de contato percorreu o desvio real com 20 expansões e 104 consultas, cerca de 0,54 ms nesta máquina. Isso não prova o percurso completo na fazenda nem o desempenho Android.

Os logs, JSON e comandos originais foram preservados literalmente. Caminhos absolutos dentro deles são proveniência da sessão, não dependências portáveis; `manifest.json` mapeia cada cópia para um caminho relativo à raiz. Os diretórios XDG não foram incluídos. O `out` fixo do probe também pertence ao ensaio original: use uma cópia temporária para repeti-lo.
