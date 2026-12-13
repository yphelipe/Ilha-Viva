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
# MM47, revisão 8ba331e, artefato 16679405795 da CI. O valor de referência
# é o tamanho do APK assinado, não o ZIP que o contém. Mesmo se o artefato
# expirar, manter a referência identificada sem simular um APK anterior.
run47=49119811798
bytes47=40626033
sha47=bef3d28a040e9b500ab0f1bf6919f4a7f1a7b350da8e880d4ebbce23224b03a7
apk47="$temporario/CI47/Fazenda.apk"
if timeout 65 gh run download "$run47" -n Fazenda-APK-debug \
    -D "$temporario/CI47" 2>"$temporario/CI47.log"; then
    printf '%s  %s\n' "$sha47" "$apk47" | sha256sum -c -
    test "$(stat -c %s "$apk47")" = "$bytes47"
    env -u GH_TOKEN python -B tools/medir_apk_mm45.py "$apk47" > "$destino/MM47.json"
    echo "::notice title=APK MM47::bytes=$bytes47 sha256=$sha47 run=$run47"
    if [[ -n "${2:-}" ]]; then
        mv "$apk47" "$2"
    fi
else
    echo "::warning::APK da MM47 indisponível. Apenas a medição histórica do run $run47 será comparada."
    printf '{"bytes":%s,"sha256":"%s","run":%s,"somente_referencia":true}\n' \
        "$bytes47" "$sha47" "$run47" > "$destino/MM47.json"
fi
