"""Expansão da biblioteca de referências de Stardew Valley (estudo interno; fora de godot/, fora do APK). Mescla no manifesto existente.
  python3 tools/referencias_stardew_ext.py
Cada item recebe `serve_para` (frentes de produção do Ilha Viva) além de grupo/finalidade/origem/hash."""
import re, json, hashlib, urllib.parse, pathlib, sys, collections
sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import referencias_stardew as R
ROOT = R.ROOT
MAXB = 450_000
NPCS = ["Abigail","Marnie","Robin","Harvey","Clint","Gus","Pierre","Leah","Sam","Haley","Emily","Elliott","Willy","Linus","Evelyn","George","Caroline","Jodi","Alex","Penny","Maru","Sebastian","Shane","Lewis","Demetrius","Pam","Vincent","Jas","Kent","Krobus","Wizard","Dwarf","Sandy"]
EXPR = r"(_(Neutral|Happy|Blush|Annoyed|Surprised|Thinking|Concerned|Sad|Angry|Love))?"
GRUPOS = {
 "personagens_npcs": (["personagem","rosto","npc"], "Retratos e expressões de NPCs: leitura facial em poucos pixels, olhos, sobrancelha e boca como principais sinais de emoção, cabelo como silhueta.",
     [f"{n}" for n in NPCS], lambda page: rf"^{re.escape(page)}{EXPR}\.png$", 120),
 "personagem_roupas_chapeus": (["personagem","customizacao"], "Chapéus, camisas e calças como peças independentes: silhueta e cor por material, contorno escuro quente, leitura no tamanho nativo.",
     ["Hats","Shirts","Pants","Shoes"], lambda page: r"(?i)^(?!Site-|Gold|Silver|Iridium)[\w\-%27\(\)]+\.png$", 28),
 "animais_e_pets": (["fauna","animacao"], "Animais de fazenda e pets: silhueta por espécie, poucas cores, olho legível, escala relativa ao personagem.",
     ["Animals","Chicken","Cow","Pig","Sheep","Goat","Rabbit","Duck","Horse","Cat","Dog","Turtle"], lambda page: r"(?i)^(Brown|White|Blue|Void|Golden|Black|Gold)?_?(Chicken|Cow|Pig|Sheep|Goat|Rabbit|Duck|Horse|Cat|Dog|Turtle|Cat_\d|Dog_\d|Baby\w*)[\w]*\.(png|gif)$", 60),
 "arvores_vegetacao": (["vegetacao","ambiente"], "Árvores por estágio, tocos por estação, flores e arbustos: volume da copa, base legível, variação sazonal sem ruído.",
     ["Trees","Flowers","Bushes","Fiber","Weeds"], lambda page: r"(?i)(_Stage_\d|_stump|Tree|Bush|Blue_Jazz|Tulip|Poppy|Sunflower|Daffodil|Dandelion|Crocus|Sweet_Pea|Fairy_Rose|Summer_Spangle|Leek|Fiber|Weeds)[\w\-]*\.png$", 60),
 "construcoes_cabanas_e_lojas": (["arquitetura","fachadas"], "Cabanas em 3 estágios e fachadas de lojas/serviços: evolução visual por estágio, materiais distintos, porta e telhado como identidade.",
     ["Cabin","Pierre's_General_Store","Robin","Marnie","Pelican_Town","Greenhouse","Stable","Silo","Community_Center","Willy's_Fish_Shop","Blacksmith","Harvey's_Clinic"], lambda page: r"(?i)(_Cabin_Stage_\d|General_Store|Carpenter|Ranch|Greenhouse|Stable|Silo|Community_Center|Fish_Shop|Blacksmith|Clinic|Bookseller|Museum|Library|Adventurer|Saloon)[\w\-%27]*\.png$", 50),
 "ui_hud_menus": (["ui","legibilidade"], "Inventário, calendário, ícones de clima/estado e HUD: painéis com borda dupla, ícones grandes, contraste alto, agrupamento claro.",
     ["Inventory","Weather","Calendar","Energy","Journal","Quests"], lambda page: r"(?i)^(Inventory_(Parts|Tab)|Status\w+|Calendar_\w+|Weather_Report\w*|Energy\w*|Health\w*|Clock\w*|Journal\w*)\.png$", 45),
 "iluminacao_clima_estacoes_animacoes": (["ambiente","animacao","clima"], "Clima e estações em movimento (chuva, neve, vento, tempestade) e ciclo sazonal: partículas leves, tinta de cor por estação, sem poluir a leitura.",
     ["Weather","Spring","Summer","Fall","Winter","Seasons"], lambda page: r"(?i)(Animated\.gif|Calendar_Flag_Anim\.gif|Season\w*\.png|Calendar_(Spring|Summer|Fall|Winter)\.png)$", 30),
}
SERVE = {"personagens_npcs": "personagem, rosto, NPC", "personagem_roupas_chapeus": "personagem, customização", "animais_e_pets": "fauna, animação",
 "arvores_vegetacao": "vegetação, ambiente", "construcoes_cabanas_e_lojas": "arquitetura, fachadas", "ui_hud_menus": "UI, legibilidade",
 "iluminacao_clima_estacoes_animacoes": "clima, estações, animação", "oficial_presskit": "composição, ambiente, UI, luz",
 "construcoes_externas": "arquitetura, fachadas, composição", "interiores_casa": "interiores, móveis, composição espacial",
 "interiores_comercio_servico": "interiores, composição espacial", "interiores_galpao_celeiro": "interiores, arquitetura rural",
 "mobilia_e_decoracao": "móveis, decoração", "terreno_e_caminhos": "terreno, caminhos, cercas, composição"}
def main():
    mpath = ROOT / "manifesto.json"
    man = json.loads(mpath.read_text())
    vistos = {i["arquivo"] for i in man["itens"]}
    for g, (tags, fin, paginas, mk, cap) in GRUPOS.items():
        pasta = ROOT / g; pasta.mkdir(exist_ok=True)
        n = sum(1 for i in man["itens"] if i["grupo"] == g)
        for pg in paginas:
            if n >= cap: break
            h = R.get(f"{R.WIKI}/{urllib.parse.quote(pg)}") or ""
            nomes = set(re.findall(r'href="/File:([^"]+\.(?:png|PNG|jpg|gif))"', h))
            nomes |= set(re.findall(r'/mediawiki/images/en/[0-9a-f]/[0-9a-f]{2}/([^"\'/ ]+\.(?:png|PNG|jpg|gif))', h))
            filtro = mk(pg)
            for f in sorted(nomes):
                if n >= cap: break
                if re.search(r"(?i)(Site-|Maplocation|Marker\d|PaintMask|Gold_Quality|Silver_Quality|Iridium_Quality|_Icon\.png|Timeline)", f): continue
                if not re.search(filtro, f): continue
                nome = urllib.parse.unquote(f).replace(" ", "_")
                rel = f"{g}/{nome}"
                if rel in vistos: continue
                d = R.get(R.hashpath(urllib.parse.unquote(f)), True)
                if not d or len(d) < 120 or len(d) > MAXB: continue
                (pasta / nome).write_bytes(d); vistos.add(rel); n += 1
                man["itens"].append({"grupo": g, "arquivo": rel, "url": R.hashpath(urllib.parse.unquote(f)), "bytes": len(d), "sha256": hashlib.sha256(d).hexdigest(), "finalidade": fin, "serve_para": SERVE[g]})
        print(g, n, flush=True)
    for i in man["itens"]:
        i.setdefault("serve_para", SERVE.get(i["grupo"], ""))
    cont = collections.Counter(i["grupo"] for i in man["itens"])
    byt = collections.Counter()
    for i in man["itens"]: byt[i["grupo"]] += i["bytes"]
    man["categorias"] = {g: {"itens": cont[g], "bytes": byt[g], "serve_para": SERVE.get(g, "")} for g in sorted(cont)}
    man["total"] = {"itens": sum(cont.values()), "bytes": sum(byt.values())}
    mpath.write_text(json.dumps(man, ensure_ascii=False, indent=1))
    print("TOTAL", man["total"])
if __name__ == "__main__":
    main()
