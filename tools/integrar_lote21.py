"""Integra no jogo as pecas do lote 21 (candidatos PixelLab em art_candidatos/lote21) depois da revisao em cena.
Processamento permitido (nao desenha nada): recorta o canvas transparente ao retangulo opaco da peca; os pixels de cor sao 100% os devolvidos pela PixelLab.
Registra origem, custo, job e hash no MANIFEST (status candidato: aceite artistico e de Yan).
  python tools/integrar_lote21.py <id> [<id>...]
"""
import hashlib, json, sys
from pathlib import Path
from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
SPR = "godot/art/sprites/"
# id do candidato -> (arquivo final, ledger id, uso)
MAPA = {
    "lucia_fachada": ("fachada_mercearia_p21", "Fachada da Mercearia da Lucia: empena escalonada, toldo listrado coral, hortifruti na frente, telhado verde-folha"),
    "teo_fachada": ("fachada_casa_teo_p21", "Fachada da Casa do Teo: empena alta sobre palafitas, telhado azul-ardosia, esquadrias turquesa, galpao recuado das redes"),
    "of_fachada2": ("fachada_oficina_p21", "Fachada da Oficina do Bento: volume lateral baixo com vigas aparentes e area de trabalho coberta, telha terracota, ferragens de aco azulado, mansarda integrada"),
    "bento_cavalete": ("bento_cavalete", "Cavalete de carpinteiro com tabua e serrote (quintal do Bento)"),
}


def integrar(pid):
    final, uso = MAPA[pid]
    cand = ROOT / "art_candidatos/lote21" / f"{pid}.png"
    im = Image.open(cand).convert("RGBA")
    a = im.getchannel("A").point(lambda v: 255 if v > 25 else 0)
    box = a.getbbox()
    out = im.crop(box)
    saida = ROOT / SPR / f"{final}.png"
    out.save(saida)
    resposta = json.loads((ROOT / "godot/art/_respostas" / f"H4_p21_{pid}.json").read_text())
    man_p = ROOT / "godot/art/MANIFEST.json"
    man = json.loads(man_p.read_text(encoding="utf-8"))
    man["assets"]["sprites/" + final] = {
        "file": SPR + final + ".png", "w": out.width, "h": out.height, "sha256": hashlib.sha256(saida.read_bytes()).hexdigest(),
        "pixellab_job": resposta["id"], "ledger_id": f"H4_p21_{pid}", "cost": float(resposta["usage"]["generations"]),
        "source": "PixelLab /create-image-pro-flash (lote 21, style_image = recorte da casa_d, paleta medida em HEX no prompt)",
        "status": "candidato", "canvas_original": [im.width, im.height], "recorte": list(box),
        "note": "Criacao pro-flash com style_image = recorte da casa_d (traco, sombreado e textura) sem herdar a paleta marrom (color_palette=false); cores pela paleta medida das referencias descritas em HEX no prompt (nenhum pixel de terceiros enviado). Recorte ao retangulo opaco (processamento, sem pixels desenhados).",
        "uso": uso + ". Aceite artistico pendente de Yan."}
    man_p.write_text(json.dumps(man, indent=1, ensure_ascii=False) + "\n", encoding="utf-8")
    print("integrado", pid, "->", final, out.size, "custo", resposta["usage"]["generations"])


if __name__ == "__main__":
    for p in sys.argv[1:]:
        integrar(p)
