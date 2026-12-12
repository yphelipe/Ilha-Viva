"""Auditoria offline de identidade do elenco. Não gera arte nem aprova estética.

Compara os PNGs autorais do manifesto em escala nativa, alinhados pelo centro
inferior do recorte opaco. Silhueta igual é alerta, não certificado de clone.
--prancha exporta uma montagem de revisão, jamais um asset de produção.
"""
import argparse
import hashlib
import itertools
import json
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parents[1]
DIRS = ("south", "north", "east", "west")
FIELDS = ("nome", "papel", "silhueta", "roupa", "personalidade", "situacao")
SIZE = 128


def load_json(path):
    return json.loads((ROOT / path).read_text(encoding="utf-8"))


def normalize(im):
    rgba = np.asarray(im.convert("RGBA"))
    yy, xx = np.where(rgba[:, :, 3] >= 128)
    if not len(xx):
        raise ValueError("imagem sem pixels opacos")
    x0, y0, x1, y1 = int(xx.min()), int(yy.min()), int(xx.max()) + 1, int(yy.max()) + 1
    crop = rgba[y0:y1, x0:x1].copy()
    h, w = crop.shape[:2]
    if w > SIZE or h > SIZE:
        raise ValueError("recorte excede o canvas de auditoria")
    mask = crop[:, :, 3] >= 128
    crop[~mask] = 0
    aligned = np.zeros((SIZE, SIZE, 4), dtype=np.uint8)
    x = (SIZE - w) // 2
    aligned[SIZE-h:, x:x+w] = crop
    return aligned, (w, h, int(mask.sum()))


def compare(a, b):
    ma, mb = a[:, :, 3] >= 128, b[:, :, 3] >= 128
    inter, union = ma & mb, ma | mb
    overlap = float(inter.sum() / union.sum())
    delta = (float(np.abs(a[inter, :3].astype(np.int16) - b[inter, :3].astype(np.int16)).mean() / 255)
             if inter.any() else 1.0)
    identical = bool(np.array_equal(a, b))
    return overlap, delta, identical


def asset_image(man, key):
    a = man[key]
    if a.get("status") in ("rejeitado", "placeholder") or not a.get("ledger_id") or not a.get("sha256"):
        raise ValueError(f"{key}: sem procedência válida")
    p = (ROOT / a["file"]).resolve()
    p.relative_to(ROOT)
    if hashlib.sha256(p.read_bytes()).hexdigest() != a["sha256"]:
        raise ValueError(f"{key}: hash divergente")
    with Image.open(p) as im:
        return im.convert("RGBA")


def montage(profiles, images, out):
    # Montagem analítica de arte própria, sem interpolação ou alteração dos originais.
    cols = len(profiles)
    w, h = 184, 410
    canvas = Image.new("RGB", (w * cols, h), "#e7ddc7")
    d = ImageDraw.Draw(canvas)
    for i, p in enumerate(profiles):
        x = i * w
        d.text((x + 8, 8), p["nome"], fill="#251e1a")
        d.text((x + 8, 24), p["id"], fill="#44352b")
        for n, dr in enumerate(DIRS):
            y = 50 + (n // 2) * 92
            px = x + 8 + (n % 2) * 88
            d.rectangle((px, y, px + 79, y + 74), fill="#a2ae99")
            im = images.get((p["id"], dr))
            if im:
                sc = max(1, min(72 // im.width, 72 // im.height))
                a = im.resize((im.width * sc, im.height * sc), Image.Resampling.NEAREST)
                canvas.paste(a, (px + (80-a.width)//2, y + 72-a.height), a)
            else:
                d.text((px + 4, y + 24), "Sem pose", fill="#483026")
            d.text((px + 4, y + 76), dr, fill="#251e1a")
        im = images.get((p["id"], "retrato"))
        if im:
            sc = max(1, min(128 // im.width, 142 // im.height))
            a = im.resize((im.width * sc, im.height * sc), Image.Resampling.NEAREST)
            canvas.paste(a, (x + (w-a.width)//2, 248), a)
        else:
            d.text((x+8, 272), "Sem retrato nesta ficha", fill="#483026")
    out.parent.mkdir(parents=True, exist_ok=True)
    canvas.save(out)


def self_test():
    a = np.zeros((32,32,4), dtype=np.uint8)
    a[4:20,7:17] = [20,40,60,255]
    b = np.zeros_like(a)
    b[8:24,10:20] = [20,40,60,255]
    aa = normalize(Image.fromarray(a))[0]
    bb = normalize(Image.fromarray(b))[0]
    assert compare(aa,bb) == (1.0,0.0,True), "translação não pode disfarçar clone"
    b[8:24,10:20,:3] = [200,100,80]
    bb = normalize(Image.fromarray(b))[0]
    assert compare(aa,bb)[0] == 1 and not compare(aa,bb)[2], "recolor mantém silhueta"
    b[8:14,10:14] = 0
    bb = normalize(Image.fromarray(b))[0]
    assert 0 < compare(aa,bb)[0] < 1, "forma diferente detectável"
    try:
        normalize(Image.new("RGBA",(32,32)))
    except ValueError:
        pass
    else:
        raise AssertionError("vazio deveria ser recusado")
    print("IDENTIDADE_ELENCO_AUTO_TESTE_OK")


def audit(out=None):
    cfg = load_json("tools/identidade_elenco.json")
    assert cfg["schema"] == 1
    profiles = cfg["atores"]
    ids = [p["id"] for p in profiles]
    assert len(ids) == len(set(ids)) and ids
    man = load_json("godot/art/MANIFEST.json")["assets"]
    anim = load_json("godot/data/catalogo_animacoes.json")["atores"]
    ret = load_json("godot/data/retratos.json")["atores"]
    active = {k for k, v in anim.items() if v["familia"] == "characters"}
    assert active <= set(ids), f"novos rigs sem ficha: {active - set(ids)}"
    normalized, images, errors = {}, {}, []
    missing = []
    for p in profiles:
        id_ = p["id"]
        assert all(isinstance(p[k], str) and p[k].strip() for k in FIELDS)
        prefix = p["prefixo"]
        assert prefix.startswith(("characters/", "candidatos/"))
        for dr in DIRS:
            k = f"{prefix}/Idle_rotations_{dr}"
            if k not in man:
                missing.append(f"{id_}: pose nativa {dr} ausente")
                continue
            im = asset_image(man,k)
            v, dims = normalize(im)
            normalized[id_,dr] = v
            images[id_,dr] = im
            frames = [key for key in man if key.startswith(f"{prefix}/anim_walk/{dr}_")
                      and man[key].get("status") not in ("rejeitado","placeholder")]
            print(f"POSE {id_}/{dr} corpo={dims} walk={len(frames)}")
            if not frames:
                missing.append(f"{id_}: caminhada nativa {dr} ausente")
        if (id_,"south") not in normalized:
            errors.append(f"{id_}: sem pose frontal")
        portrait = p["retrato"]
        if portrait:
            im = asset_image(man,portrait)
            normalized[id_,"retrato"] = normalize(im)[0]
            images[id_,"retrato"] = im
        want = set(p["expressoes"])
        live = ret.get(id_, {})
        lack = sorted(want - set(live))
        if lack:
            missing.append(f"{id_}: retratos ainda não cadastrados no runtime: {', '.join(lack)}")
    pairs = []
    for a,b in itertools.combinations(ids,2):
        for dr in (*DIRS,"retrato"):
            if (a,dr) not in normalized or (b,dr) not in normalized:
                continue
            iou,delta,dup=compare(normalized[a,dr],normalized[b,dr])
            pairs.append((iou,delta,a,b,dr))
            if dup:
                errors.append(f"clone opaco exato: {a}/{b}/{dr}")
            elif iou == 1 or (iou >= .90 and delta <= .10):
                print(f"REVISAR_IDENTIDADE {a}/{b}/{dr} IoU={iou:.3f} deltaRGB={delta:.3f}")
    for iou,delta,a,b,dr in sorted(pairs,key=lambda v:(-v[0],v[1]))[:20]:
        print(f"PAR {a}/{b}/{dr} IoU={iou:.3f} deltaRGB={delta:.3f}")
    for msg in missing:
        print("LACUNA",msg)
    if out:
        montage(profiles,images,out)
    for msg in errors:
        print("DEFEITO",msg)
    print(f"IDENTIDADE_ELENCO {'FALHA' if errors else 'OK'} fichas={len(ids)} pares={len(pairs)} lacunas={len(missing)}")
    print("Métrica de triagem; aprovação humana de silhueta, rosto, proporção, animação e expressão continua obrigatória.")
    return int(bool(errors))


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--self-test",action="store_true")
    parser.add_argument("--prancha",type=Path)
    args=parser.parse_args()
    self_test()
    if not args.self_test:
        raise SystemExit(audit(args.prancha))


if __name__=="__main__":
    main()
