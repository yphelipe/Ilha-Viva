# Não perder a última leitura boa se o emulador interromper o pipe do adb.
# Cada tentativa tem prazo. Falha persistente continua vermelha.
ler_logcat() {
  local destino="$1" tentativa
  for tentativa in 1 2 3; do
    if timeout 25 adb logcat -d -v brief > "$destino.tmp" && test -s "$destino.tmp"; then
      mv "$destino.tmp" "$destino"
      return 0
    fi
    echo "Logcat indisponível na tentativa $tentativa" >&2
    sleep 2
  done
  return 1
}
