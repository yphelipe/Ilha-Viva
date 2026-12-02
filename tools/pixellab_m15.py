"""M15 produção em lote (PixelLab, create-image-pixen, 1 geração por peça, fundo transparente). Lê jobs de um JSON e roda em série sob o guard de orçamento.
  python tools/pixellab_m15.py <jobs.json> [max_jobs]
Cada job: {name, group, cat, w, h, desc, view?, outline?, seed?, detail?}. Saída: godot/art_pixellab/m15/<group>/<name>_v1.png (+ resposta no ledger).
Fase: sobras anteriores primeiro (lot2 paisagem, lot3 fauna/moradores/ações), depois lot4 (autorização M15). Peças já existentes são puladas;
ids que falham não são reutilizados (sufixo de tentativa). Rejeitadas ou não integradas NÃO contam como conteúdo concluído."""
import sys, json, base64
sys.path.insert(0, 'tools')
import pixellab_client as P
import escala_m15 as ESC   # adendo de escala: o canvas de geração vem da régua universal, nunca do palpite
LEFT = {("terrain_flora", "lot2"): 40, ("fauna", "lot3"): 40, ("characters", "lot3"): 24, ("actions", "lot3"): 14}
def used(phase, cat):
    L = P.load_ledger(); t = 0.0
    for e in L["entries"]:
        if e["phase"] == phase and e["category"] == cat:
            t += e["estimate"] if e["status"] in ("reserved", "submitted") else (e.get("actual") or 0)
    return t
def pick_phase(cat):
    for (c, ph), cap in LEFT.items():
        if c == cat and used(ph, c) + 1 <= cap + 1e-9:
            return ph
    return "lot4"
def run(jobs, maxn=10**6):
    done = 0
    for j in jobs:
        if done >= maxn: break
        out = P.ART / "m15" / j["group"]; out.mkdir(parents=True, exist_ok=True)
        dest = out / f"{j['name']}_v1.png"
        if dest.exists(): continue
        if j["name"] not in ESC.A:
            print("SEM ENTRADA NA RÉGUA (escala_ativos_m15.json):", j["name"]); continue
        cw, ch = ESC.canvas_for(j["name"])
        body = {"description": j["desc"], "image_size": {"width": cw, "height": ch}, "no_background": True,
                "view": j.get("view", "low top-down"), "outline": j.get("outline", "single color outline"), "detail": j.get("detail", "highly detailed")}
        if j.get("seed"): body["seed"] = j["seed"]
        cat = j["cat"]; ph = pick_phase(cat)
        tent = j.get("tent", "a")
        ok, r, e = P.paid(f"m15_{j['group']}_{j['name']}_{tent}", cat, ph, 1, "/create-image-pixen", body, note=f"M15 {j['group']} {j['name']}")
        if ok:
            img = (r.get("last_response") or r).get("image") or (r.get("last_response") or {}).get("images", [None])[0]
            if isinstance(img, dict): img = img.get("base64")
            dest.write_bytes(base64.b64decode(img)); done += 1
            print("ok", j["group"], j["name"], ph, flush=True)
        else:
            print("FALHOU", j["name"], json.dumps(r)[:200], flush=True)
            if "guard" in r: break
    print("geradas", done)
if __name__ == "__main__":
    run(json.load(open(sys.argv[1])), int(sys.argv[2]) if len(sys.argv) > 2 else 10**6)
