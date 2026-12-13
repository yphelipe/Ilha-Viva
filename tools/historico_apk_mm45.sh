#!/usr/bin/env bash
# Lê apenas APKs dos jobs de boot de origem. Mantém os binários fora do artefato.
set -euo pipefail
destino="${1:?diretório dos relatórios}"
mkdir -p "$destino"
temporario="$(mktemp -d)"
for par in MM42:49110131859 MM43:49113516472 MM44:49114464725 MM44R:49115014878; do
    rotulo="${par%:*}"
    run="${par#*:}"
    if timeout 65 gh run download "$run" -n Fazenda-APK-Android-boot-validado \
        -D "$temporario/$rotulo" 2>"$temporario/$rotulo.log" &&
        env -u GH_TOKEN python -B tools/medir_apk_mm45.py "$temporario/$rotulo/Fazenda.apk" \
            --aviso --rotulo "$rotulo" > "$temporario/$rotulo.json"; then
        cp "$temporario/$rotulo.json" "$destino/$rotulo.json"
    else
        echo "::warning::APK $rotulo indisponível no run $run. Medida histórica ausente."
    fi
done
