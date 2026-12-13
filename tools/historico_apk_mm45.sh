#!/usr/bin/env bash
# Lê APKs validados ou a medição da exportação se o percurso no emulador falhou.
set -euo pipefail
destino="${1:?diretório dos relatórios}"
mkdir -p "$destino"
temporario="$(mktemp -d)"
for par in MM42:49110131859 MM43:49113516472 MM44:49114464725 MM44R:49115014878 MM45:49117574436 MM46:49117796171 MM46-ROCA:49118588191; do
    rotulo="${par%:*}"
    run="${par#*:}"
    # As duas execuções originais chegaram ao emulador e falharam no ensaio.
    # Recuperar somente as medidas assinadas registradas antes do boot, sem
    # declarar uma aprovação Android ou usar o ZIP como tamanho do jogo.
    if [[ "$rotulo" == MM45 || "$rotulo" == MM46* ]]; then
        if timeout 65 gh run download "$run" -n android-boot-evidencias \
            -D "$temporario/$rotulo" 2>"$temporario/$rotulo.log" &&
            env -u GH_TOKEN python -B tools/medir_apk_mm45.py "$temporario/$rotulo/medidas.json" \
                --evidencia --rotulo "$rotulo" --aviso > "$temporario/$rotulo.json"; then
            cp "$temporario/$rotulo.json" "$destino/$rotulo.json"
        else
            echo "::warning::Relatório $rotulo indisponível ou incompatível no run $run."
        fi
        continue
    fi
    if timeout 65 gh run download "$run" -n Fazenda-APK-Android-boot-validado \
        -D "$temporario/$rotulo" 2>"$temporario/$rotulo.log" &&
        env -u GH_TOKEN python -B tools/medir_apk_mm45.py "$temporario/$rotulo/Fazenda.apk" \
            --aviso --rotulo "$rotulo" > "$temporario/$rotulo.json"; then
        cp "$temporario/$rotulo.json" "$destino/$rotulo.json"
    else
        echo "::warning::APK $rotulo indisponível no run $run. Medida histórica ausente."
    fi
done
# A CI de 655a92b publicou o APK debug assinado. Conferir o tamanho
# antes de usá-lo como base binária. O emulador usa outro certificado.
if [[ -n "${2:-}" ]] && timeout 65 gh run download 49117796175 -n Fazenda-APK-debug \
    -D "$temporario/CI46" 2>"$temporario/CI46.log" &&
    [[ "$(stat -c %s "$temporario/CI46/Fazenda.apk")" == 40604885 ]]; then
    mv "$temporario/CI46/Fazenda.apk" "$2"
fi
