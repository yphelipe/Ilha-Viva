"""Confronta metas de função e formato, sem depender dos arquivos privados."""
from collections import Counter
import csv
from hashlib import sha256
from io import StringIO
import json
from pathlib import Path
import sys

from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
EXTERIOR = "Maps/spring_outdoorsTileSheet.xnb"
LEGADO = {
    "lar_sotao_duplo": "houses", "galinheiro_casa_poedeiras": "Coop",
    "galinheiro_casa_amp_abrigo": "Big Coop", "galinheiro_casa_amp_completo": "Deluxe Coop",
    "celeiro_m10": "Barn", "estufa_f3": "Greenhouse",
    "escora": "Big Coop", "estaleiro": "Deluxe Coop", "casa_despacho": "Big Shed",
    "telha_mare": "Beach Cabin", "ferros_bento": "Shed", "acessos": "Coop",
    "portinhola": "Coop", "poco_barro": "Well",
}


def meta(anterior):
    n = anterior.split("/")[-1].removeprefix("r21_")
    if n in LEGADO:
        return "Buildings/" + LEGADO[n] + ".xnb"
    if n.startswith("copa_"):
        if "pinheiro" in n:
            forma = "tree3_spring"
        elif any(a in n for a in ("palmeira", "coqueiro", "bananeira", "ravenala", "pandano")):
            forma = "tree_palm2" if "coqueiro" in n else "tree_palm"
        elif any(a in n for a in ("baoba", "tamarindo", "bambu")):
            forma = "tree8_spring"
        else:
            forma = "tree1_spring"
        return "TerrainFeatures/" + forma + ".xnb"
    if n.startswith("horta_"):
        return "TileSheets/crops.xnb"
    if n.startswith("feira_") or n == "broa":
        return "Maps/springobjects.xnb"
    if n in ("viveiro_vidro", "sala_feno"):
        return "Maps/farmhouse_tiles.xnb"
    if n == "chama_mare":
        return "TileSheets/critters.xnb"
    if n.startswith("oficio_"):
        return "TileSheets/furniture.xnb"
    return EXTERIOR


def gravar(path, conteudo):
    p = ROOT / path
    if "--check" in sys.argv:
        assert p.read_text(encoding="utf8") == conteudo, path + " precisa ser atualizado"
    else:
        p.write_text(conteudo, encoding="utf8")


def main():
    with (ROOT / "ledger/Ilha_Viva_Tres_Pastas.csv").open(encoding="utf-8-sig") as arq:
        lista = list(csv.DictReader(arq, delimiter=";"))
    tipos = Counter(l["Tipo"] for l in lista)
    dups = [l for l in lista if l["Duplicata de"]]
    assert len(lista) == 3702 and Counter(d["Tipo"] for d in dups) == {"Texture2D": 6, "Dictionary": 23, "Dados": 3, "SpriteFont": 1}
    assert tipos["Texture2D"] == 1019 and tipos[".png"] == 24
    arte = {x["Referência"]: (i, x) for i, x in enumerate(lista, 2)
            if x["Tipo"] in ("Texture2D", ".png") and not x["Duplicata de"]}
    assert len(arte) == 1037
    desc = json.loads((ROOT / "godot/art/MANIFEST.json").read_text())["assets"]
    locais = json.loads((ROOT / "ledger/arte_local.json").read_text())["assets"]
    linhas = StringIO()
    tabela = csv.writer(linhas, delimiter=";", lineterminator="\n")
    tabela.writerow(["PNG Ilha Viva", "Uso local", "Largura", "Altura", "Colunas", "Linhas",
                     "Largura do quadro", "Altura do quadro", "SHA256 local", "Linha no CSV",
                     "Analogia de função", "Largura de referência", "Altura de referência"])
    usos = Counter()
    imagens = set()
    for chave, a in locais.items():
        nome = desc[chave]["file"]
        alvo = a.get("meta_csv") or meta(chave)
        ref, linha = arte[alvo]
        usos[alvo] += 1
        im = Image.open(ROOT / nome).convert("RGBA")
        w, h = im.size
        n = a.get("quadros", 4 if chave.endswith("chama_mare") else 1)
        assert (w, h) == (a["w"], a["h"]) and w % n == 0
        assert a["sha256"] == sha256((ROOT / nome).read_bytes()).hexdigest()
        assinatura = (im.size, sha256(im.tobytes()).digest())
        assert assinatura not in imagens, nome
        imagens.add(assinatura)
        quadros = [im.crop((i*w//n, 0, (i+1)*w//n, h)) for i in range(n)]
        assert all(q.getbbox() for q in quadros) and len({q.tobytes() for q in quadros}) == n, nome
        tabela.writerow([nome, desc[chave]["note"], w, h, n, 1, w//n, h, a["sha256"], ref,
                         alvo, linha["Largura"], linha["Altura"]])
    gravar("ledger/Cobertura_Atelies.csv", linhas.getvalue())
    texto = ["# Inventário de desenhos locais", "",
             "[Arquivo, uso, medidas em pixels, quadros e SHA-256](../ledger/Cobertura_Atelies.csv) · "
             "[Inventário original](../ledger/Ilha_Viva_Tres_Pastas.csv)", "",
             f"{len(imagens)} PNGs locais distintos associados por função a {len(usos)} entradas visuais. "
             f"{len(arte)-len(usos)} entradas ainda sem associação. Uma folha pode servir de régua para várias "
             "peças ou estados. A associação indica o que comparar, sem atestar cobertura integral da folha. "
             "A divisão em quadros na tabela é do Ilha Viva. O CSV original só mede a imagem inteira.",
             "", "## Todos os caminhos por tipo", "", "| Tipo | Caminhos |", "|---|---:|"]
    for tipo, n in tipos.most_common():
        texto.append(f"| {tipo} | {n} |")
    for tipo in ("Texture2D", ".png"):
        medidas = Counter((int(l["Largura"]), int(l["Altura"])) for l in lista if l["Tipo"] == tipo)
        texto.extend(["", f"## {tipo} · {len(medidas)} tamanhos", "",
                      "| Pixels | Caminhos | Duplicatas sinalizadas |", "|---|---:|---:|"])
        for (w, h), n in sorted(medidas.items()):
            dup = sum(d["Tipo"] == tipo and (int(d["Largura"]), int(d["Altura"])) == (w, h) for d in dups)
            texto.append(f"| {w} × {h} | {n} | {dup} |")
    texto.extend(["", "## Metas de comparação", "", "| Arquivo | Pixels | PNGs locais |", "|---|---|---:|"])
    for alvo, quantidade in sorted(usos.items()):
        l = arte[alvo][1]
        texto.append(f"| `{alvo}` | {l['Largura']} × {l['Altura']} | {quantidade} |")
    gravar("Obsidian/COBERTURA_92.md", "\n".join(texto)+"\n")
    print("COBERTURA_OK", len(imagens), len(usos), len(arte)-len(usos))


if __name__ == "__main__":
    main()
