"""Auditoria de fachadas PixelLab. Mede arte e atlas; não aprova estética ou cena Godot."""
import argparse
import json
from pathlib import Path
from PIL import Image, ImageDraw


def read(path):
    return json.loads(path.read_text(encoding="utf-8"))


def measure(path):
    with Image.open(path) as src:
        im = src.convert("RGBA")
    mask = im.getchannel("A").point(lambda v: 255 if v >= 128 else 0)
    box = mask.getbbox()
    if not box:
        raise ValueError("arte sem pixels com alfa >= 128")
    crop = im.crop(box)
    hsv = crop.convert("RGB").convert("HSV")
    hist_s = hsv.getchannel("S").histogram(mask.crop(box))
    hist_v = hsv.getchannel("V").histogram(mask.crop(box))
    n = sum(hist_s)
    return {"canvas": list(im.size), "bbox": list(box),
            "opaco": list(crop.size), "saturacao_media": round(sum(i*v for i,v in enumerate(hist_s))/n/255, 3),
            "valor_medio": round(sum(i*v for i,v in enumerate(hist_v))/n/255, 3)}, crop


def check_axis(observed, target, tolerance):
    return target > 0 and abs(observed-target) <= target*tolerance/100 + 1


def audit(root, runtime=False):
    godot = root / "godot"
    design = godot / "design"
    registry = read(design / "estados_visuais_m06.json")["estruturas"]
    scale = read(design / "escala_ativos_m15.json")
    interiors = read(design / "interiores_m06.json")["cômodos"]
    hero = scale["protagonista_altura_px"]
    errors, pending, rows, pictures = [], [], [], []
    # Coverage comes from the actual registry, not a handpicked gallery.
    for building in interiors:
        if not registry.get(building):
            errors.append(f"{building}: sem estados registrados")
    for building, variants in registry.items():
        if building not in interiors and not any(v.get("sprite") for v in variants.values()):
            continue  # fences are not exterior building textures
        origin = godot / "art_pixellab/construcoes" / building / "origem.json"
        expected = read(origin) if origin.is_file() else None
        if not expected or not all(expected.get(k, 0) > 0 for k in ("w", "h")):
            pending.append(f"{building}: falta contrato externo w/h validado; não inferir alvo pelo PNG atual")
            expected = None
        for state, entry in variants.items():
            key = f"{building}/{state}"
            name = entry.get("sprite", "")
            if not name.startswith("res://art_pixellab/"):
                errors.append(f"{key}: variante sem arte PixelLab registrada")
                continue
            try:
                data, crop = measure(godot / name[6:])
            except (OSError, ValueError) as e:
                errors.append(f"{key}: {e}")
                continue
            data.update(id=key, source=name, origin_contract=expected, hero_ratio=[round(x/hero, 2) for x in data["opaco"]])
            # origem.json is the existing canvas placement contract, NOT an architectural approval.
            if expected and data["canvas"] != [expected["w"], expected["h"]]:
                errors.append(f"{key}: canvas diverge do contrato de origem")
            rows.append(data)
            pictures.append((key, crop))
    # The runtime atlas contains the resized art for M15 buildings, unlike the source canvas.
    if runtime:
        atlas = read(godot / "data/world_art.json")["sprites"]
        field = read(godot / "data/field.json")
        footprints = {b["id"]: b["corners"] for b in field["buildings"]}
        for building in interiors:
            if building not in footprints:
                errors.append(f"{building}: sem pegada no mapa gerado")
                continue
            xs = [float(p[0]) for p in footprints[building]]
            width = max(xs)-min(xs)
            for r in rows:
                if r["id"].startswith(building+"/"):
                    r["footprint_width"] = round(width, 2)
                    if r["opaco"][0] + 1 < width * (1-scale["tolerancia_pct"]["w"]/100):
                        errors.append(f'{r["id"]}: largura opaca insuficiente para pegada')
        for ident, spec in scale["ativos"].items():
            if spec["cat"] != "construcao":
                continue
            key = "x_"+ident
            if key not in atlas:
                errors.append(f"{key}: construção da régua ausente no atlas")
                continue
            e = atlas[key]
            try:
                data, crop = measure(godot / "data" / e["file"])
            except (OSError, ValueError, KeyError) as exc:
                errors.append(f"{key}: {exc}")
                continue
            data.update(id=key, source=e["file"], target_width=spec["alvo_px"], hero_ratio=[round(x/hero, 2) for x in data["opaco"]])
            if data["canvas"] != e["size"]:
                errors.append(f"{key}: tamanho do atlas diverge do arquivo")
            if spec["eixo"] != "w":
                errors.append(f"{key}: eixo arquitetônico não tratado")
            elif not check_axis(data["opaco"][0], spec["alvo_px"], scale["tolerancia_pct"]["w"]):
                errors.append(f'{key}: largura opaca {data["opaco"][0]} fora do alvo {spec["alvo_px"]}')
            rows.append(data)
            pictures.append((key, crop))
    else:
        pending.append("atlas e pegadas ainda não medidos; execute --runtime após gerar os dados")
    pending.append("aprovação artística, porta/interior, colisões, transformação global e cena real exigem QA Godot e revisão humana")
    return {"rows": rows, "errors": errors, "pending": pending, "runtime_data": runtime, "hero_px": hero, "art_approved": False}, pictures


def sheet(pictures, hero, path):
    if not pictures:
        return
    cell_w = max(220, max(im.width for _,im in pictures)+30)
    cell_h = max(im.height for _,im in pictures)+55
    cols = 3
    canvas = Image.new("RGBA", (cols*cell_w, ((len(pictures)+cols-1)//cols)*cell_h), (112,136,94,255))
    draw = ImageDraw.Draw(canvas)
    for i,(name,im) in enumerate(pictures):
        x, y = (i%cols)*cell_w+8, (i//cols)*cell_h
        bottom = y+cell_h-31
        canvas.alpha_composite(im,(x,bottom-im.height))
        draw.line((x+im.width+8,bottom-hero,x+im.width+8,bottom), fill="white", width=2)
        draw.text((x,bottom+4), f"{name} {im.width}x{im.height}", fill="white")
    canvas.save(path)


def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("--root", type=Path, default=Path(__file__).resolve().parents[1])
    p.add_argument("--runtime", action="store_true")
    p.add_argument("--output", type=Path, default=Path("qa/arquitetura_m18"))
    args = p.parse_args()
    report, pics = audit(args.root, args.runtime)
    args.output.mkdir(parents=True, exist_ok=True)
    (args.output/"relatorio.json").write_text(json.dumps(report, ensure_ascii=False, indent=2), encoding="utf-8")
    sheet(pics, report["hero_px"], args.output/"prancha.png")
    print(json.dumps({k:v for k,v in report.items() if k!="rows"}, ensure_ascii=False))
    return int(bool(report["errors"]))


if __name__ == "__main__":
    raise SystemExit(main())
