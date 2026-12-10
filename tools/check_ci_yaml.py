"""Gate local: o workflow do CI precisa ser YAML valido e cada passo ter `run` ou `uses`. Um YAML invalido faz o CI terminar em falha com ZERO jobs
(sem log), o que ja aconteceu em e5a7ae4 (nome de passo sem aspas com ': '). Rodar antes de todo push que toque .github/workflows."""
import sys
from pathlib import Path
try:
    import yaml
except ImportError:
    print("check_ci_yaml: PyYAML ausente (pip install pyyaml); gate NAO verificado")
    sys.exit(2)
p = Path(__file__).resolve().parents[1] / ".github/workflows/ci.yml"
try:
    d = yaml.safe_load(p.read_text())
except yaml.YAMLError as e:
    print(f"DEFEITO ci.yml invalido: {e}")
    sys.exit(1)
erros = []
for jn, j in (d.get("jobs") or {}).items():
    for i, s in enumerate(j.get("steps") or []):
        if "run" not in s and "uses" not in s:
            erros.append(f"{jn}[{i}] {s.get('name', '?')}: passo sem run/uses")
for e in erros:
    print("DEFEITO", e)
if erros:
    sys.exit(1)
print("CI_YAML_OK", sum(len(j.get("steps") or []) for j in d["jobs"].values()), "passos")
