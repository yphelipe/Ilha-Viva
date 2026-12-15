#!/usr/bin/env bash
# O smoke de abertura é pré-requisito. Depois disso cada ensaio instala e
# restaura o próprio slot. Mostrar todos os erros, sem omitir o código de saída.
set -uo pipefail
falhou=0
provar_regiao() {
    local id="$1"
    shift
    echo "::notice title=Android offline::Início $id"
    if ! python3 -B "$@" 2>&1 | tee "boot_out/android/$id.txt"; then
        falhou=1
        tail -n 1 "boot_out/android/$id.txt" | cut -c1-340 | sed "s/^/::error title=Android $id::/"
    fi
}
provar_regiao mudas tools/mudas_android.py "$RUNNER_TEMP/mudas" boot_out/android/mudas
for regiao in broa mangue mel baunilha; do
    provar_regiao "$regiao" tools/quadra_android_g2b.py "$RUNNER_TEMP/$regiao.json" boot_out/android "--$regiao"
done
provar_regiao cura tools/cura_android.py "$RUNNER_TEMP/baunilha.json.tina" boot_out/android
provar_regiao vila tools/quadra_android_g2b.py boot_out/vila boot_out/android --vila
if [ "${GITHUB_REF_NAME:-}" = "novo-rpg/primeira-pescaria-galinheiro" ]; then
    provar_regiao poleiro tools/poleiro_android.py "$RUNNER_TEMP/poleiro" boot_out/android/poleiro
fi
exit "$falhou"
