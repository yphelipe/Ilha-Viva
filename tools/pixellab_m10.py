"""M10, pedidos individuais. Sem --executar só valida, sem rede ou geração."""
import argparse
import base64
import hashlib
import io
import os
from pathlib import Path

from PIL import Image

import pl
import pl_metodo as metodo
from pixellab_saldo import consultar

CASA = 'godot/art/sprites/casa_d.png'
HASH = '23f62bef9149feab3b053170e0604a9eb7bb93e7b6ab1c313caa85963ef36074'
DESTINO = 'art_candidatos/m10'
CELEIRO = ("Match the reference farmhouse's pixel art technique precisely, individual crisp 1-pixel dark outlines, "
           "fine staggered rows of small shingles, texture of warm sunlit boards. Draw a NEW building. "
           "Front-facing cattle barn on a tropical island farm, straight horizontal baseline and eaves. "
           "Elevated frontal RPG view with a broad steep roof surface visible, no side wall. "
           "Fill the canvas from ridge to fieldstone foundation. A tall hayloft gable over the RIGHT two thirds, "
           "and a smaller attached roof over the left third with a shuttered amber window. "
           "Wide double plank barn doors with diagonal braces at ground level centered TWO THIRDS across from the left, "
           "under the hayloft. Warm clay shingles #c45930 with umber lower edges, weathered honey timber #e58d34, "
           "rafters casting cool plum shadows under thick projecting eaves. Slatted loft vent with golden hay. "
           "Strong light from upper left. Isolated building, no yard, no characters, no text.")
ZEBU = ("A pixel art turnaround sprite sheet for a tropical farming game. EXACTLY three separated standing poses "
        "in one horizontal row of three 32 by 32 cells, one complete animal per cell. Same small sturdy adult female "
        "zebu cow with a single rounded high hump over her shoulders, golden caramel hide with a deep chestnut shadow, "
        "a cream muzzle, two short ivory horns, a dark tufted tail and four clearly separated slender legs with dark hooves. "
        "FIRST shows her full side profile facing right, head right, four DISTINCT legs slightly staggered with daylight "
        "between all four hooves. SECOND front view looking directly at the viewer. THIRD back view walking away. "
        "Quiet neutral stance on all four feet, common baseline, uniform height 26 pixels, tiny overhead view, "
        "thin dark brown pixel outlines, light from upper left. No ground, shadows, text or borders.")
IDENTIDADE = ("Single sturdy female zebu cow for a warm classic 2D pixel art farming RPG, Bos indicus. "
              "Large high rounded shoulder hump, honey brown coat, rich chestnut shadow, small golden highlights, "
              "black eyes, tan muzzle, short cream upcurved horns, wide ears, dark tufted thin tail. "
              "Compact sturdy body, natural slender lower legs, distinct dark hooves. Dark brown single pixel contour. "
              "Light from top left. Clean clusters of pixels, limited palette. Fill the canvas. "
              "Adult, calm, four feet firmly planted, neutral pose. Isolated. No grass, ground, cast shadow or text. ")
PIECES = {
    'zebu_norte': (28,28,10548, "Rear view of a sturdy golden chestnut female zebu cow facing north, standing with four spread legs. "
                   "Raised rump, high shoulder hump seen between her two small ivory horns, brown ears to each side. "
                   "Tail swishing to the side. Two outer back legs and two inner front legs clearly seen spaced apart "
                   "under the belly, dark brown hooves with a slit of empty space between every leg. "
                   "Facing directly away from the viewer. Warm copper hide, dark brown pixel outline and light from top left, "
                   "full body isolated on transparent background."),
    'feno_baia': (24,24,10251, "A compact rectangular bale of dry golden cattle hay bundled tightly in two brown sisal ropes. "
                  "Front-facing RPG pixel art asset from slightly above. Level broad horizontal front, small upper plane visible, "
                  "thin straw ends poking out. Honey ochre, sunlit pale wheat on top, cool brown shade at the base, "
                  "single dark contour. Light from top left. No floor, ground, characters or text."),
    'zebu_frente': (24,28,10348, IDENTIDADE + "Facing straight toward the viewer from slightly above. Round muzzle centered, "
                    "hump visible behind the head. See four SEPARATE legs from the front: a wide stance for both forelegs and "
                    "two darker hind legs slightly tucked inside with four dark hooves visible, narrow air gaps between them."),
    'zebu_dorso': (24,28,10448, IDENTIDADE + "Strict rear view facing directly away from the viewer, back of two ears and horns visible "
                   "above the rounded shoulder hump, golden rump and thin tail dangling to left. Four distinct dark hooves visible "
                   "underneath, two inner forelegs slightly raised and two outer hind legs. Air gaps between all four legs."),
    'zebu_perfil': (32, 28, 10248, IDENTIDADE + "Full body side view facing RIGHT, tail on left, head elevated and looking right. "
                    "All FOUR legs in clear view. Two forelegs and two rear legs visibly staggered. "
                    "A narrow gap of clear sky between each leg. Far pair dark chocolate, near pair ochre. "
                    "Hooves intact all at the same ground line. Doorway silhouette between forelegs and hind pair."),
    'zebu_tres': (96, 32, 10148, ZEBU),
    'celeiro_empena': (144, 88, 10151, CELEIRO),
}


def montar(nome):
    w, h, seed, desc = PIECES[nome]
    corpo = dict(description=desc, image_size=dict(width=w, height=h), seed=seed, no_background=True)
    origens = {}
    if nome == 'zebu_norte':
        corpo.update(direction="north", view="low top-down", outline=metodo.OUTLINE,
                     detail="highly detailed", enhance_prompt=False)
    if nome.startswith('celeiro_'):
        fonte = (pl.ROOT / CASA).read_bytes()
        if hashlib.sha256(fonte).hexdigest() != HASH:
            raise ValueError("Casa de referência divergente")
        casa = Image.open(io.BytesIO(fonte)).convert("RGBA")
        caixa = casa.crop(casa.getbbox())
        dado = io.BytesIO()
        caixa.save(dado, format='PNG')
        corpo.update(style_image=dict(image=dict(type="base64", format="png", base64=base64.b64encode(dado.getvalue()).decode()),
                                     size=dict(width=caixa.width, height=caixa.height),
                                     usage_description="Finish, pixel scale, outlines, material highlights and shadows"),
                     style_options=dict(color_palette=True, outline=True, detail=True, shading=True))
        origens['/style_image/image'] = [CASA]
        return 'arquitetura', 'construcao', corpo, origens
    if nome == 'feno_baia':
        return 'objetos_ui', 'objeto', corpo, origens
    return 'fauna', 'animal', corpo, origens


def produzir(nome, executar):
    cat, familia, corpo, origens = montar(nome)
    sid = f"{nome}_m10"
    ident = f"H4_{sid}"
    dest = Path(DESTINO, sid + '.png')
    entradas = pl.load_ledger()['entries']
    if (pl.ROOT / dest).exists() or any(x['id'] == ident for x in entradas):
        raise SystemExit("Original já solicitado. Consulte o manifesto e o ledger.")
    motor = 'pixen' if nome == 'zebu_norte' else 'proflash_create'
    rota = metodo.CUSTOS[motor]['endpoint']
    def enviar(ativo):
        os.environ["PL_GO"] = "1" if ativo else "0"
        return pl.paid(ident, "H4", cat, metodo.custo(motor), rota, corpo, note=corpo["description"][:160],
                       familia=familia, origens=origens, custo_chave=motor)
    if not enviar(False)[1].get("dry_run"):
        raise SystemExit("Pré-validação recusada")
    if not executar:
        return
    cod, msg = consultar()
    print(msg, flush=True)
    w, h = PIECES[nome][:2]
    if motor == 'pixen':
        st, cotacao = 200, {"total": metodo.custo(motor)}
    else:
        st, cotacao = pl.call("GET", f"/pro-flash/cost?operation=create&width={w}&height={h}")
    if cod or st != 200 or cotacao.get('total') not in ((1,) if motor == 'pixen' else (5, 6)):
        raise SystemExit("Conferir saldo, pendências e cotação")
    ok, res, e = enviar(True)
    if not ok:
        raise SystemExit("Reconciliar, sem repetir")
    dados = base64.b64decode(pl.images_in(res, [])[0])
    (pl.ROOT / dest).parent.mkdir(exist_ok=True, parents=True)
    with (pl.ROOT / dest).open('xb') as f:
        f.write(dados)
    pl.register('m10/original/' + sid, dest.as_posix(), e, "PixelLab " + rota, corpo['description'])
    print(ident, e['job_id'], e['actual'], e['balance_after'], hashlib.sha256(dados).hexdigest(),
          Image.open(io.BytesIO(dados)).convert('RGBA').getbbox(), flush=True)
    if e['actual'] != cotacao['total'] or consultar()[0]:
        raise SystemExit("Conferir a liquidação antes de qualquer novo pedido")


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('peca', choices=PIECES)
    parser.add_argument('--executar', action='store_true')
    opt = parser.parse_args()
    pl.TOKEN_ENV = 'PIXELLAB_HTTP_TOKEN'
    produzir(opt.peca, opt.executar)
