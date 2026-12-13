#!/usr/bin/env bash
# Lê APKs validados ou a medição da exportação se o percurso no emulador falhou.
set -euo pipefail
destino="${1:?diretório dos relatórios}"
mkdir -p "$destino"
temporario="$(mktemp -d)"
base=""
for par in MM42:49110131859 MM43:49113516472 MM44:49114464725 MM44R:49115014878 MM45:49117574436 MM46:49117796171 MM46-ROCA:49118588191 MM47:49120687640 MM48:49125841324; do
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
    if ! timeout 65 gh run download "$run" -n Fazenda-APK-Android-boot-validado \
        -D "$temporario/$rotulo" 2>"$temporario/$rotulo.log"; then
        echo "::warning::APK $rotulo indisponível no run $run. Medida histórica ausente."
        continue
    fi
    # Falha de integridade é bloqueante, mesmo quando o arquivo tem o tamanho esperado.
    apk="$temporario/$rotulo/Fazenda.apk"
    if ! env -u GH_TOKEN python -B tools/medir_apk_mm45.py "$apk" \
        --aviso --rotulo "$rotulo" > "$temporario/$rotulo.json"; then
        if [[ "$rotulo" == MM47 || "$rotulo" == MM48 ]]; then
            echo "::error::A referência assinada $rotulo falhou na auditoria."
            exit 1
        fi
        echo "::warning::APK $rotulo incompatível com o relatório histórico."
        continue
    fi
    cp "$temporario/$rotulo.json" "$destino/$rotulo.json"
    if [[ "$rotulo" == MM48 ]]; then
        base="$apk"
    fi
done
if [[ -n "${2:-}" && -n "$base" ]]; then
    mv "$base" "$2"
fi
