"""MM17-INT | Separa uma FOLHA DE MOVEIS (PixelLab, tools/guia_moveis_interiores.py) em sprites independentes godot/art/sprites/mov_<folha>_<nome>.png.
Somente deteccao de componentes conexos por alfa e RECORTE da caixa de cada peca (sem escalar, recolorir ou espelhar); procedencia = ledger da folha.
  python tools/integrar_moveis_interior.py <folha> <png> <ledger_id> --lista                      (imprime os componentes: indice, caixa, tamanho)
  python tools/integrar_moveis_interior.py <folha> <png> <ledger_id> nome0,nome1,...             (nomes na ordem de --lista; '-' ignora)"""
import hashlib, json, sys
from pathlib import Path
from collections import deque
from PIL import Image
import numpy as np

ROOT = Path(__file__).resolve().parents[1]


def componentes(a, min_px=40):
    h, w = a.shape
    vis = np.zeros((h, w), bool)
    out = []
    for y in range(h):
        for x in range(w):
            if a[y, x] > 0 and not vis[y, x]:
                q = deque([(x, y)]); vis[y, x] = True; xs = []; ys = []
                while q:
                    cx, cy = q.popleft(); xs.append(cx); ys.append(cy)
                    for dx in (-2, -1, 0, 1, 2):          # tolerancia de 2 px: une os fiapos da mesma peca
                        for dy in (-2, -1, 0, 1, 2):
                            nx, ny = cx + dx, cy + dy
                            if 0 <= nx < w and 0 <= ny < h and a[ny, nx] > 0 and not vis[ny, nx]:
                                vis[ny, nx] = True; q.append((nx, ny))
                if len(xs) >= min_px:
                    out.append((min(xs), min(ys), max(xs) + 1, max(ys) + 1, len(xs)))
    # ordem de leitura: faixas de 40 px em y, depois x
    out.sort(key=lambda b: (b[1] // 40, b[0]))
    return out


if __name__ == "__main__":
    folha, png, lid = sys.argv[1], Path(sys.argv[2]), sys.argv[3]
    im = Image.open(png).convert("RGBA")
    if np.array(im)[..., 3].min() == 255:         # folha com fundo opaco (MANTER_FUNDO): remove SOMENTE o fundo liso por inundacao a partir das bordas (cor exata do canto)
        a = np.array(im); bg = tuple(a[0, 0]); H, W = a.shape[:2]
        vis = np.zeros((H, W), bool); q = deque([(x, y) for x in range(W) for y in (0, H - 1)] + [(x, y) for y in range(H) for x in (0, W - 1)])
        while q:
            x, y = q.popleft()
            if not (0 <= x < W and 0 <= y < H) or vis[y, x] or tuple(a[y, x]) != bg:
                continue
            vis[y, x] = True; a[y, x, 3] = 0
            q.extend([(x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)])
        im = Image.fromarray(a)
        print("fundo liso removido por inundacao:", bg, int(vis.sum()), "px")
    comps = componentes(np.array(im)[..., 3])
    if len(sys.argv) < 5 or sys.argv[4] == "--lista":
        for i, (x0, y0, x1, y1, n) in enumerate(comps):
            print(i, (x0, y0, x1, y1), f"{x1 - x0}x{y1 - y0}", n, "px")
        sys.exit(0)
    nomes = sys.argv[4].split(",")
    # 'esq|X|dir' = o componente (duas pecas encostadas) e cortado na coluna X da folha; cada metade vira uma peca (corte reto, sem alterar pixels)
    sub = []
    for nome, c in zip(nomes, comps):
        if "|" in nome:
            a, X, b = nome.split("|"); X = int(X); x0, y0, x1, y1, n = c
            sub += [(a, (x0, y0, X, y1, n)), (b, (X, y0, x1, y1, n))]
        else:
            sub.append((nome, c))
    assert len(nomes) == len(comps), (len(nomes), len(comps))
    nomes = [a for a, _ in sub]; comps = [c for _, c in sub]
    led = {e["id"]: e for e in json.loads((ROOT / "ledger/pixellab_ledger.json").read_text())["entries"]}
    man_p = ROOT / "godot/art/MANIFEST.json"
    man = json.loads(man_p.read_text())
    for nome, (x0, y0, x1, y1, n) in zip(nomes, comps):
        if nome == "-":
            continue
        rec = im.crop((x0, y0, x1, y1))
        bb = rec.getbbox()
        rec = rec.crop(bb) if bb else rec
        p = ROOT / f"godot/art/sprites/mov_{folha}_{nome}.png"
        rec.save(p)
        man["assets"][f"sprites/mov_{folha}_{nome}"] = {
            "file": str(p.relative_to(ROOT)), "w": rec.width, "h": rec.height, "sha256": hashlib.sha256(p.read_bytes()).hexdigest(),
            "pixellab_job": led[lid]["job_id"], "ledger_id": lid, "cost": 0.0,
            "source": f"recorte por componente conexo de alfa da folha {lid} (custo registrado na origem; tools/integrar_moveis_interior.py)",
            "status": "candidato", "note": f"movel independente '{nome}' da folha de moveis '{folha}'"}
    man_p.write_text(json.dumps(man, indent=1, ensure_ascii=False) + "\n")
    print("ok", folha, nomes)
