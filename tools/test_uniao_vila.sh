#!/usr/bin/env bash
# Verifica se a mesma partida sobrevive ao encerramento do processo do jogo.
set -euo pipefail
: "${GODOT:=godot}"
raiz="$(cd "$(dirname "$0")/.." && pwd)"
out="${QA45_OUT:-$raiz/qa_out/mm45}"
dados="$(mktemp -d)"
trap 'rm -rf -- "$dados"' EXIT
mkdir -p "$out"
export XDG_DATA_HOME="$dados" HOME="$dados"
# Opcionalmente fornecer um projeto MM52 já importado para a primeira gravação.
export UNIAO_ORIGEM=atual
if [[ $# -gt 0 ]]; then export UNIAO_ORIGEM=legado; fi
for fase in gravar retomar; do
    projeto="$raiz/godot"
    if [[ "$fase" == gravar && "$UNIAO_ORIGEM" == legado ]]; then projeto="$1"; fi
    log="$out/uniao_mm54-$UNIAO_ORIGEM-$fase.log"
    UNIAO_MM54="$fase" timeout 90 "$GODOT" --headless --path "$projeto" -s "$raiz/tools/uniao_vila.gd" 2>&1 | tee "$log"
    grep -q "^UNIAO_MM54_OK $fase partidas=2 " "$log"
    if grep -Eq 'SCRIPT ERROR|Parse Error|Compile Error|ERROR:' "$log"; then exit 1; fi
done
