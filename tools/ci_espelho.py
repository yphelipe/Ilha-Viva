"""Espelho local da CI: executa os PROPRIOS blocos `run:` do ci.yml que chamam o Godot (com as guardas `grep`, `tee`, `ERROR:` etc.).
Motivo: em b0a15f3 a CI falhou por um aviso de saida do engine (`ERROR: 7 resources still in use at exit`) que a suite local
(so rc/falhas) nao via; a guarda `grep ERROR:` do passo da CI viu. Rodar este espelho (ao menos nos passos novos) antes de empurrar.

Uso: python3 tools/ci_espelho.py [--filtro TEXTO ...] [--godot CAMINHO] [--limite SEG]
  sem --filtro roda todos os passos com Godot (~15 min); com --filtro roda os passos cujo nome contem o texto.
Sai com 1 se algum passo falhar (mesmo criterio da CI: bash -e)."""
import argparse
import os
import subprocess
import sys
import time
from pathlib import Path

try:
    import yaml
except ImportError:
    print("ci_espelho: PyYAML ausente (pip install pyyaml)")
    sys.exit(2)

RAIZ = Path(__file__).resolve().parents[1]


def passos_godot(filtros, render=False):
    d = yaml.safe_load((RAIZ / ".github/workflows/ci.yml").read_text())
    out = []
    for jn, j in (d.get("jobs") or {}).items():
        for s in j.get("steps") or []:
            run = s.get("run") or ""
            # Passos renderizados (xvfb-run) so entram com --render: o job MM49 roda neles a rota e o QA da costa.
            if render and "xvfb-run" in run and "--export" not in run:
                pass
            elif "$GODOT" not in run or "--headless" not in run:
                continue
            if "--export" in run:         # exportar APK exige keystore/templates que so a CI configura: fora do espelho (e verificado la)
                continue
            nome = str(s.get("name", "?"))
            if filtros and not any(f.lower() in nome.lower() for f in filtros):
                continue
            out.append((jn, nome, run))
    return out


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--filtro", action="append", default=[])
    ap.add_argument("--render", action="store_true", help="inclui os passos renderizados com xvfb-run (job MM49)")
    ap.add_argument("--godot", default=os.environ.get("GODOT", "/tmp/claude-0/godot/Godot_v4.6.3-stable_linux.x86_64"))
    ap.add_argument("--limite", type=int, default=300)
    a = ap.parse_args()
    passos = passos_godot(a.filtro, a.render)
    if not passos:
        print("ci_espelho: nenhum passo encontrado para o filtro", a.filtro)
        return 2
    antes = {p for p in RAIZ.iterdir()}
    env = dict(os.environ, GODOT=a.godot, GITHUB_WORKSPACE=str(RAIZ), RUNNER_TEMP=os.environ.get("RUNNER_TEMP", "/tmp"))  # a CI define GITHUB_WORKSPACE; sem isso os passos abrem /tools/*.gd
    falhas = []
    for jn, nome, run in passos:
        t0 = time.time()
        try:
            r = subprocess.run(["bash", "-e", "-c", run], cwd=RAIZ, env=env, capture_output=True, text=True, timeout=a.limite)
            ok = r.returncode == 0
            cauda = (r.stdout + r.stderr)[-600:]
        except subprocess.TimeoutExpired:
            ok, cauda = False, "TIMEOUT"
        print(("ESPELHO_OK   " if ok else "ESPELHO_FALHA"), f"{time.time() - t0:5.1f}s", nome[:90])
        if not ok:
            falhas.append(nome)
            print("   ...", cauda.replace("\n", "\n   "))
    for p in RAIZ.iterdir():          # os passos gravam *.log na raiz (tee): limpa so o que nasceu aqui
        if p not in antes and p.is_file() and p.suffix == ".log":
            p.unlink()
    print(f"ESPELHO_FIM passos={len(passos)} falhas={len(falhas)}")
    return 1 if falhas else 0


if __name__ == "__main__":
    sys.exit(main())
