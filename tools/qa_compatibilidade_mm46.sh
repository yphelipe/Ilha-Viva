#!/usr/bin/env bash
# Aponte o primeiro argumento para a pasta godot da revisão 7641f92 já importada.
set -euo pipefail
legado="${1:?Informe a pasta godot da MM45}"
raiz="$(cd "$(dirname "$0")/.." && pwd)"
export XDG_DATA_HOME="$(mktemp -d)"
trap 'rm -rf -- "$XDG_DATA_HOME"' EXIT
: "${GODOT:=godot}"
executar() {
    local projeto="$1" cena="$2" selo="$3"
    local arq="$XDG_DATA_HOME/$cena.log"
    timeout 90 "$GODOT" --headless --path "$projeto" -s "$raiz/tools/$cena.gd" 2>&1 | tee "$arq"
    grep -q "^$selo" "$arq"
    if grep -Eq 'ERROR:|SCRIPT ERROR|Parse Error|ObjectDB instances were leaked' "$arq"; then exit 1; fi
}
executar "$legado" criar_legado_mm45 LEGADO_MM45_OK
executar "$raiz/godot" ler_legado_mm46 MIGRACAO_MM46_OK
executar "$raiz/godot" viagem_cancoes_mm46 'VIAGEM_OK quadros='
