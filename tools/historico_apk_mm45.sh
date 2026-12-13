#!/usr/bin/env bash
# Lê APKs validados ou a medição da exportação se o percurso no emulador falhou.
set -euo pipefail
destino="${1:?diretório dos relatórios}"
mkdir -p "$destino"
temporario="$(mktemp -d)"
for par in MM42:49110131859 MM43:49113516472 MM44:49114464725 MM44R:49115014878 MM45:49117574436 MM46:49117796171 MM46-ROCA:49118588191 MM47:49120687640; do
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
# Mesmo APK assinado que concluiu os dois prólogos da MM47.
if [[ -n "${2:-}" && -f "$temporario/MM47/Fazenda.apk" ]]; then
    base="$temporario/MM47/Fazenda.apk"
    test "$(stat -c %s "$base")" = 40626033
    echo "671d59e0be1dfdd91670929d61eb5c765054fa1ef816669c112551a03557e202  $base" | sha256sum -c -
    mv "$base" "$2"
fi
