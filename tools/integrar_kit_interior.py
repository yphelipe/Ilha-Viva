"""MM17-INT | Integra um KIT de interior (folha PixelLab 192x72 gerada sobre tools/guia_kit_interiores.py) em componentes independentes:
godot/art/sprites/kit_<nome>_{pisoA,pisoB,rosto,porta,soleira}.png. So RECORTE por coordenadas fixas (sem escalar/recolorir/espelhar); procedencia = ledger da folha.
python tools/integrar_kit_interior.py <nome> <folha.png> <ledger_id>"""
import hashlib, json, sys
from pathlib import Path
from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))
from guia_kit_interiores import POS  # noqa: E402

nome, folha, lid = sys.argv[1], Path(sys.argv[2]), sys.argv[3]
led = {e["id"]: e for e in json.loads((ROOT / "ledger/pixellab_ledger.json").read_text())["entries"]}
man_p = ROOT / "godot/art/MANIFEST.json"
man = json.loads(man_p.read_text())
sheet = Image.open(folha).convert("RGBA")
assert sheet.size == (192, 72), sheet.size
for k in ("pisoA", "pisoB", "rosto", "porta", "soleira"):
    x, y, w, h = POS[k]
    im = sheet.crop((x, y, x + w, y + h))
    p = ROOT / f"godot/art/sprites/kit_{nome}_{k}.png"
    im.save(p)
    man["assets"][f"sprites/kit_{nome}_{k}"] = {
        "file": str(p.relative_to(ROOT)), "w": w, "h": h, "sha256": hashlib.sha256(p.read_bytes()).hexdigest(),
        "pixellab_job": led[lid]["job_id"], "ledger_id": lid, "cost": 0.0,
        "source": f"recorte por coordenadas fixas da folha {lid} (custo registrado na origem; tools/integrar_kit_interior.py)",
        "status": "candidato", "note": f"componente de kit de interior '{nome}': {k}"}
man_p.write_text(json.dumps(man, indent=1, ensure_ascii=False) + "\n")
print("ok", nome)
