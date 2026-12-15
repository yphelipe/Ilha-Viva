#!/usr/bin/env bash
# Playtest com entrada REAL (X11/XTEST via xdotool) no Godot grafico sob Xvfb: sem teleporte, sem item injetado, sem chamada ao modelo de simulacao,
# sem save pre-montado. Cada carreira usa um HOME isolado (save proprio). O agente so ve capturas de tela e so envia teclas/cliques.
# Uso: jogar.sh start <nome_carreira> | stop | hold <tecla> <ms> | tap <tecla> | click <x> <y> | tap_n <tecla> <n> | shot <arquivo.png> | rec_start <arquivo.mp4> | rec_stop
set -u
RAIZ="${RAIZ:-/home/user/novo-rpg}"; D="${PT_DISPLAY:-:77}"; GODOT="${GODOT:-/tmp/claude-0/godot/Godot_v4.6.3-stable_linux.x86_64}"
W="${PT_W:-1170}"; H="${PT_H:-540}"
export DISPLAY="$D"
cmd="${1:-}"; shift || true
case "$cmd" in
  start)
    nome="$1"; home="/tmp/pt_$nome"; mkdir -p "$home"
    pgrep -f "Xvfb $D" >/dev/null || (nohup Xvfb "$D" -screen 0 ${W}x${H}x24 >/tmp/pt_xvfb.log 2>&1 &)
    sleep 1
    (cd "$RAIZ" && HOME="$home" XDG_DATA_HOME="$home/.local/share" XDG_CONFIG_HOME="$home/.config" nohup "$GODOT" --path godot --resolution ${W}x${H} --position 0,0 --rendering-driver opengl3 --audio-driver Dummy >"/tmp/pt_$nome.log" 2>&1 &)
    echo "iniciado $nome (HOME=$home)";;
  stop) pkill -f "godot.*--path godot --resolution ${W}x${H} --position" ; pkill -f "ffmpeg.*x11grab" ; echo parado;;
  hold) xdotool keydown "$1"; sleep "$(python3 -c "print($2/1000)")"; xdotool keyup "$1";;
  tap) xdotool keydown "$1"; sleep 0.08; xdotool keyup "$1";;
  tap_n) for i in $(seq 1 "$2"); do xdotool keydown "$1"; sleep 0.08; xdotool keyup "$1"; sleep 0.25; done;;
  click) xdotool mousemove "$1" "$2"; sleep 0.1; xdotool mousedown 1; sleep 0.12; xdotool mouseup 1;;
  shot) import -window root "$1";;
  rec_start) nohup ffmpeg -y -loglevel error -f x11grab -framerate 10 -video_size ${W}x${H} -i "$D" -c:v libx264 -preset ultrafast -pix_fmt yuv420p "$1" >/tmp/pt_ffmpeg.log 2>&1 & echo "gravando $1";;
  rec_stop) pkill -INT -f "ffmpeg.*x11grab"; sleep 1; echo "gravacao encerrada";;
  *) echo "uso: start|stop|hold|tap|tap_n|click|shot|rec_start|rec_stop"; exit 2;;
esac
