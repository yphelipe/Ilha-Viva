#!/usr/bin/env bash
# Rodar na raiz do repositório importado, com DISPLAY real ou xvfb-run.
set -euo pipefail
out="${M09_OUT:-$PWD/qa_out/m09}"
export M09_OUT="$out"
mkdir -p "$out"
saves=$(mktemp -d "${RUNNER_TEMP:-/tmp}/solo-m09.XXXXXXXX")
falha() {
  echo "::error title=M09::Falha em ${log##*/} ($1)"
  tail -n 10 "$log" | cut -c1-175 | sed 's/^/::notice title=Fim da prova M09::/' || true
  exit 1
}
rodar() {
  local caso=$1 esperado=$2 tela=$3
  local chave="$caso-${ROTA_AVATAR:-ui}-$tela"
  local log="$out/$chave.log"
  local motor=(--rendering-driver opengl3 --disable-vsync)
  if [[ $caso == janelas_m09 || $caso == coletas_m09 || $caso == ciclo_m09 ]]; then motor=(--headless); fi
  export XDG_DATA_HOME="$saves/$chave"
  timeout 240 "${GODOT:-godot}" --path godot --resolution "$tela" --audio-driver Dummy "${motor[@]}" \
    -s "$PWD/tools/$caso.gd" 2>&1 | tee "$log" || falha "processo $?"
  grep -q "^$esperado" "$log" || falha "faltou $esperado"
  if grep -E 'SCRIPT ERROR|ERROR:|ObjectDB instances leaked' "$log"; then falha "erro do Godot"; fi
  echo "::notice title=M09::${log##*/} · $(grep -m1 "^$esperado" "$log")"
}
unset ROTA_AVATAR FILME_M09 M09_BASE M09_ANTES
rodar titulo_m09 TITULO_M09_OK 1170x540
rodar sombras_m09 SOMBRAS_M09_OK 1170x540
rodar canteiro_m09 'CANTEIRO_M09_OK base=false' 585x270
for nome in fileiras vizinho noite; do test -s "$out/$nome.png"; done
rodar horta_mm45 HORTA_MM45_OK 1170x540
for tela in 480x270 585x270 1170x540; do
  rodar estufa_m09 ESTUFA_M09_OK "$tela"
done
rodar janelas_m09 JANELAS_M09_OK 1170x540
for ROTA_AVATAR in feminino masculino; do
  export ROTA_AVATAR
  rodar toque_m09 "TOQUE_M09_OK $ROTA_AVATAR recusas=26" 1170x540
  rodar ciclo_m09 "CICLO_M09_OK $ROTA_AVATAR " 1170x540
  rodar mira_solo_m09 "MIRA_SOLO_M09_OK $ROTA_AVATAR" 585x270
  for alvo in cerca valida tronco agua; do test -s "$out/mira_${alvo}_$ROTA_AVATAR.png"; done
done
unset ROTA_AVATAR
rodar margens_m09 MARGENS_M09_OK 585x270
ROTA_AVATAR=feminino rodar pista_chuva_m09 PISTA_CHUVA_M09_OK 585x270
rodar coletas_m09 COLETAS_OK 1170x540
