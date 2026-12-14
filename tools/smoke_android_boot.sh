#!/usr/bin/env bash
# Somente emulador CI descartavel: nao opera no telefone de Yan.
set -euo pipefail
source tools/logcat_mm37.sh
APK="$1"
OUT="$2"
PKG="$(sed -n 's/^package\/unique_name="\(.*\)"/\1/p' godot/export_presets.cfg)"
[[ "$PKG" = "com.ynoviq.fazenda.ilha51" ]]
mkdir -p "$OUT"
# Validar o binário que vai ao emulador, além do preset e do nome de arquivo.
VERSAO="$(sed -n 's/^version\/code=\([0-9]*\)$/\1/p' godot/export_presets.cfg)"
[[ "$VERSAO" =~ ^[1-9][0-9]*$ ]] && (( VERSAO >= 52 )) || exit 1
"${ANDROID_HOME}/build-tools/35.0.0/aapt2" dump badging "$APK" > "$OUT/badging.txt"
grep -F "package: name='$PKG' versionCode='$VERSAO' versionName='0.1.$VERSAO-debug'" "$OUT/badging.txt"
grep -Fx "application-label:'Ilha Viva'" "$OUT/badging.txt"
"${ANDROID_HOME}/build-tools/35.0.0/apksigner" verify --print-certs "$APK" > "$OUT/certificado.txt"
adb wait-for-device
adb shell getprop ro.product.cpu.abilist | tee "$OUT/abi.txt"
adb shell getprop ro.build.version.release | tee "$OUT/android.txt"
CI_QEMU=0
if test "${GITHUB_ACTIONS:-}" = true && test "$(adb shell getprop ro.kernel.qemu | tr -d '\r')" = 1; then
  CI_QEMU=1
  # O tutorial do SO cobre o jogo na primeira abertura de um emulador limpo.
  adb shell settings put secure immersive_mode_confirmations confirmed
  # Mesmo formato do Pixel 5, renderização por software em escala inteira 2x.
  adb shell wm size 540x1170
  adb shell wm density 220
  sleep 8
fi
# A instalação incremental no emulador chegou a atualizar o pacote em
# plena inicialização. Completar a instalação e aguardar o fim da primeira
# configuração do Android antes de abrir a Activity, sem repetir aberturas.
adb install --no-incremental -r "$APK" | tee "$OUT/install.txt"
if test "$CI_QEMU" = 1; then
  test "$(adb shell getprop sys.boot_completed | tr -d '\r')" = 1
  sleep 36
fi
adb logcat -c
adb shell am force-stop "$PKG"
ACT="$(adb shell cmd package resolve-activity --brief -a android.intent.action.MAIN -c android.intent.category.LAUNCHER "$PKG" | tr -d '\r' | tail -1)"
case "$ACT" in "$PKG/"*) ;; *) echo "Activity invalida: $ACT"; exit 1;; esac
adb shell am start -W -n "$ACT" | tee "$OUT/start.txt"
OK=0
for i in $(seq 1 45); do
  ler_logcat "$OUT/logcat.txt"
  if grep -F 'ILHA_VIVA_BOOT_FRAME' "$OUT/logcat.txt" && grep -F 'ILHA_VIVA_BOOT_READY|criacao' "$OUT/logcat.txt"; then
    OK=1
    break
  fi
  sleep 2
done
# Amostra de abertura no emulador. Nenhuma entrada ou criação de save.
if test "$OK" = 1; then
  for i in $(seq 1 30); do
    ler_logcat "$OUT/logcat.txt"
    if grep -F ILHA_VIVA_ANDROID_120 "$OUT/logcat.txt" > "$OUT/quadros.txt"; then
      cat "$OUT/quadros.txt"
      break
    fi
    sleep 2
  done
  adb shell dumpsys meminfo "$PKG" > "$OUT/memoria.txt"
  adb shell dumpsys gfxinfo "$PKG" framestats > "$OUT/gfxinfo.txt"
fi
# A tela de criação precisa estar exposta. Janela do launcher travada não é jogo.
if test "$CI_QEMU" = 1 && test "$OK" = 1; then
  python tools/percurso_android_mm35.py "$OUT" "$PKG" --preparar
fi
# Evidencias mesmo em falha.
adb shell dumpsys activity activities > "$OUT/activities.txt"
adb exec-out screencap -p > "$OUT/android-boot.png"
ler_logcat "$OUT/logcat.txt"
test "$OK" = 1
adb shell pidof "$PKG" | tee "$OUT/pid.txt" | grep -E '[0-9]+'
grep -E "(mResumedActivity|topResumedActivity).*$PKG" "$OUT/activities.txt"
if grep -E 'SCRIPT ERROR:|Parse Error:|Compile Error:|ShaderGLES3: Program linking failed|shader failed to compile|GL_MAX_FRAGMENT_UNIFORM_VECTORS' "$OUT/logcat.txt"; then exit 1; fi
python tools/check_boot_imagem.py "$OUT/android-boot.png"
echo ANDROID_BOOT_OK

# A prova interativa preserva os logs inclusive quando a leitura do save falha.
if test "$CI_QEMU" = 1; then
  estado=0
  python tools/percurso_android_mm35.py "$OUT" "$PKG" 2>&1 | tee "$OUT/percurso.log" || estado=$?
  if test "$estado" != 0; then
    # Registrar o último quadro sem reenviar a ação que falhou.
    adb exec-out screencap -p > "$OUT/falha-percurso.png" || echo "Sem quadro após falha"
  fi
  # MM37: depois de validar o slot original da MM35, retomar e medir
  # marcha mais longa na faixa livre ao norte da horta (2x, 1170×540).
  if test "$estado" = 0; then
    adb shell am start -W -n "$ACT" > "$OUT/retomada.txt"
    sleep 4
    for x in 210 30 210 30; do
      adb shell input swipe 110 380 "$x" 380 4200
      sleep 1
    done
    adb exec-out screencap -p > "$OUT/retomada.png"
  fi
  ler_logcat "$OUT/logcat-percurso.txt"
  grep ILHA_VIVA_MARCHA "$OUT/logcat-percurso.txt" | tee "$OUT/marcha.txt" || echo "Sem intervalos consecutivos de marcha"
  if grep -E 'SCRIPT ERROR:|Parse Error:|Compile Error:|ShaderGLES3: Program linking failed|shader failed to compile|GL_MAX_FRAGMENT_UNIFORM_VECTORS' "$OUT/logcat-percurso.txt"; then exit 1; fi
  if test "$estado" = 0 && [[ "$PKG" = "com.ynoviq.fazenda.origens38" || "$PKG" = "com.ynoviq.fazenda.pistas39a" || "$PKG" = "com.ynoviq.fazenda.quintal39b" || "$PKG" = "com.ynoviq.fazenda.quintal40" || "$PKG" = "com.ynoviq.fazenda.varanda40b" || "$PKG" = "com.ynoviq.fazenda.passagem40c" || "$PKG" = "com.ynoviq.fazenda.quintal41" || "$PKG" = "com.ynoviq.fazenda.rotina42" || "$PKG" = "com.ynoviq.fazenda.ilha51" ]]; then
    python tools/aberturas_android_mm38.py "$OUT" "$PKG" 2>&1 | tee "$OUT/aberturas.log" || estado=$?
  fi
  if test "$estado" = 0; then
    grep -q '^ANDROID_CAMINHOS_ANTES_DA_PAUSA ' "$OUT/percurso.log"
    grep -q '^ANDROID_CAMINHOS ' "$OUT/percurso.log"
    grep -q '^ANDROID_CAMINHOS_RETOMADA ' "$OUT/aberturas.log"
  fi
  exit "$estado"
fi
