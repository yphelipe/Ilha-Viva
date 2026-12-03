"""Coleta de referências visuais de Stardew Valley (site oficial e wiki) para ANÁLISE de qualidade (escala, perspectiva, legibilidade, composição).
Uso interno de estudo: pasta `referencias/` fica fora de godot/ (não é importada pelo Godot nem vai ao APK). Não copiar sprites; não integrar ao jogo.
  python3 tools/referencias_stardew.py  -> baixa e grava referencias/stardew_valley/manifesto.json
"""
import re, json, hashlib, urllib.request, urllib.parse, pathlib, time
ROOT = pathlib.Path(__file__).resolve().parent.parent / "referencias" / "stardew_valley"
UA = {"User-Agent": "Mozilla/5.0 (pesquisa de referencia visual interna)"}
WIKI = "https://stardewvalleywiki.com"
OFICIAL = "https://www.stardewvalley.net"
def get(url, binary=False):
    import subprocess
    err = None
    for i in range(3):
        time.sleep(0.6)
        r = subprocess.run(["curl", "-sS", "-L", "-m", "60", "-A", "Mozilla/5.0 (reference research)", "-w", "\n%{http_code}", url], capture_output=True)
        body, _, code = r.stdout.rpartition(b"\n")
        if code.strip() == b"200":
            return body if binary else body.decode("utf-8", "ignore")
        err = code.strip() or r.stderr[:80]; time.sleep(3)
    print("FALHA", url, err); return None
def hashpath(name):
    n = name.replace(" ", "_"); m = hashlib.md5(n.encode()).hexdigest()
    return f"{WIKI}/mediawiki/images/en/{m[0]}/{m[:2]}/{urllib.parse.quote(n)}"
GRUPOS = {
 "construcoes_externas": ("Fachadas e volumes rurais: casa em 3 estágios, celeiro, galinheiro, galpão, estábulo, moinho, lagoa. Ensina volume, telhado, porta, base e leitura por tile.",
     ["Farmhouse", "Barn", "Coop", "Shed", "Buildings"], r"^(House_\(tier_\d\)|Barn|Big_Barn|Deluxe_Barn|Coop|Big_Coop|Deluxe_Coop|Shed|Big_Shed|Horse_Stable|Stable|Mill|Fish_Pond|Plank_Cabin_Stage_1|Log_Cabin|Stone_Cabin|Silo|Well)\.png$"),
 "interiores_casa": ("Interiores da casa em 3 estágios e variações: piso, paredes de corte, cama, mesa, cozinha, lareira, circulação. Ensina densidade, alinhamento a grade, parede de fundo legível.",
     ["Farmhouse"], r"^(House_indoors_\(tier_\d\)|Cellar_Inside|Corner_Room|Beach_Farmhouse_Interior|Forest_Farmhouse_Interior|Meadowlands_Farmhouse_Interior|Hill-top_Farmhouse_Interior|Riverland_Farmhouse_Interior|Wilderness_Farmhouse_Interior|Four_Corners_Farmhouse_Interior|Dining_room|Open_dining_room|Opened_bedroom|Farmhouse_with_Cubby|Farmhouse_with_Attic|Sebastian%27s_Room_Interior)\.png$"),
 "interiores_comercio_servico": ("Lojas e serviços: loja geral, ferreiro, clínica, carpinteiro, taverna. Ensina balcão, prateleiras, circulação do cliente, paredes de corte e identidade por ofício.",
     ["Pierre's_General_Store", "Blacksmith", "Harvey's_Clinic", "Carpenter's_Shop", "The_Stardrop_Saloon", "Marnie's_Ranch"], r"(?i)(General_Store|Blacksmith|Clinic|Carpenter|Saloon|Ranch)\w*\.png$"),
 "interiores_galpao_celeiro": ("Interior de celeiro/galinheiro/galpão: cocho, feno, baias, ferramentas. Ensina organização funcional e densidade menor, piso de madeira, luz.",
     ["Barn", "Coop", "Shed", "Big_Shed"], r"(?i)(interior|inside|indoors)\w*\.png$"),
 "mobilia_e_decoracao": ("Móveis e decoração: camas, mesas, cadeiras, estantes, armários, tapetes, lareiras. Ensina proporção do móvel em relação ao personagem, paleta por material, contorno e sombra.",
     ["Furniture"], r"(?i)(Bed|Table|Chair|Bookcase|Dresser|Fireplace|Couch|Sofa|Rug|Lamp|Cabinet|Counter|Stove|Fridge|Shelf|Window|Painting|Bench|Wardrobe|Chest|Armchair|Bookshelf|Stool|Desk|Piano|Candle)[\w\-\(\)%27]*\.png$"),
 "terreno_e_caminhos": ("Leitura do terreno e dos caminhos: pisos, trilhas, cercas, mapa da fazenda. Ensina composição de acessos, bordas e densidade de props.",
     ["Flooring", "Fences", "Farm_Maps"], r"(?i)^(\w*Path|Wood_Path|Stepping_Stone_Path|Brick_Floor|Flooring_0[1-6]|Wood_Fence|Stone_Fence|Iron_Fence|Hardwood_Fence|Gate|Farm_Map_Selection|Standard_Farm|Riverland_Farm|Forest_Farm|Hill-top_Farm|Wilderness_Farm|Four_Corners_Farm|Beach_Farm)\.(png|jpg)$"),
}
def main():
    ROOT.mkdir(parents=True, exist_ok=True)
    man = {"aviso": "Material (c) ConcernedApe. Coletado SOMENTE como referencia interna de qualidade (analise de escala, perspectiva, legibilidade, composicao). Nao copiar, nao integrar ao jogo/APK, nao redistribuir. Pasta fora de godot/.",
           "fontes": {"oficial": OFICIAL + "/press", "wiki": WIKI}, "itens": []}
    vistos = set()
    html = get(OFICIAL + "/press") or ""
    pasta = ROOT / "oficial_presskit"; pasta.mkdir(exist_ok=True)
    for rel in sorted(set(re.findall(r'(/presskit/Stardew%20Valley/images/[^"\']+\.png)', html))):
        nome = urllib.parse.unquote(rel.split("/")[-1])
        if "logo" in nome.lower(): continue
        d = get(OFICIAL + rel, True)
        if not d: continue
        (pasta / nome).write_bytes(d)
        man["itens"].append({"grupo": "oficial_presskit", "arquivo": f"oficial_presskit/{nome}", "url": OFICIAL + rel, "bytes": len(d), "sha256": hashlib.sha256(d).hexdigest(),
                             "finalidade": "Capturas oficiais de imprensa: composicao de cena completa (fazenda de dia/entardecer), densidade, iluminacao e leitura do terreno."})
    for g, (fin, paginas, filtro) in GRUPOS.items():
        pasta = ROOT / g; pasta.mkdir(exist_ok=True)
        nomes = set()
        for pg in paginas:
            h = get(f"{WIKI}/{urllib.parse.quote(pg)}") or ""
            for f in re.findall(r'href="/File:([^"]+\.(?:png|PNG|jpg))"', h):
                nomes.add(f)
            if g == "mobilia_e_decoracao":      # a página de móveis usa <img> direto (sem link /File:)
                for f in re.findall(r'/mediawiki/images/en/[0-9a-f]/[0-9a-f]{2}/([^"\'/ ]+\.png)', h):
                    nomes.add(f)
        cap = 70 if g == "mobilia_e_decoracao" else 10**6
        for f in sorted(nomes):
            if sum(1 for i in man["itens"] if i["grupo"] == g) >= cap: break
            if not re.search(filtro, f) or f in vistos: continue
            if re.search(r"(?i)(PaintMask|Marker\d|Site-|Gold|Maplocation|_Portrait|Icon|Sprite_)", f): continue
            u = hashpath(urllib.parse.unquote(f))
            d = get(u, True)
            if not d or len(d) < 200 or len(d) > 600_000: continue
            vistos.add(f)
            nome = urllib.parse.unquote(f).replace(" ", "_")
            (pasta / nome).write_bytes(d)
            man["itens"].append({"grupo": g, "arquivo": f"{g}/{nome}", "url": u, "bytes": len(d), "sha256": hashlib.sha256(d).hexdigest(), "finalidade": fin})
        print(g, sum(1 for i in man["itens"] if i["grupo"] == g))
    (ROOT / "manifesto.json").write_text(json.dumps(man, ensure_ascii=False, indent=1))
    print("total", len(man["itens"]), "bytes", sum(i["bytes"] for i in man["itens"]))
if __name__ == "__main__":
    main()
